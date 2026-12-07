"""Reproduce the recorded PDF crops and the seven ICML comparisons from locally supplied PDFs."""

import argparse
import hashlib
import json
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def check(condition, message):
    if not condition:
        raise SystemExit(message)


def verify_file(path, expected_digest):
    with path.open("rb") as stream:
        actual = hashlib.file_digest(stream, "sha256").hexdigest()
    check(actual == expected_digest, f"PDF hash mismatch for {path.name}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pdf-dir", type=Path, required=True, help="directory containing the versioned arXiv PDFs")
    parser.add_argument("--render", action="store_true", help="compare RGB pixel hashes using pdftoppm and Pillow")
    parser.add_argument("--icml", action="store_true", help="also check the PMLR PDF and its regions")
    parser.add_argument("--export-dir", type=Path, help="optionally save newly rendered arXiv excerpts")
    args = parser.parse_args()
    if args.export_dir and not args.render:
        parser.error("--export-dir requires --render")
    manifest = json.loads((ROOT / "evidence" / "page-regions.json").read_text(encoding="utf-8"))
    papers = {paper["id"]: paper for paper in manifest["papers"]}
    regions = {region["id"]: region for region in manifest["regions"]}
    check(len(regions) == len(manifest["regions"]), "Duplicate region identifier")
    paths = {}
    for key, paper in papers.items():
        paths[key] = args.pdf_dir / (paper["arxiv"] + ".pdf")
        verify_file(paths[key], paper["pdf_sha256"])
    proceedings = manifest["proceedings"]
    if args.icml:
        paths["icml"] = args.pdf_dir / proceedings["filename"]
        verify_file(paths["icml"], proceedings["pdf_sha256"])
    print(f"Verified {len(paths)} source PDF hashes.")
    if not args.render:
        return
    from PIL import Image, ImageChops
    if args.export_dir:
        args.export_dir.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as temporary:
        def crop(paper_id, page_number, box):
            prefix = Path(temporary) / f"{paper_id}-{page_number}"
            image_file = prefix.with_suffix(".png")
            if not image_file.exists():
                subprocess.run(["pdftoppm", "-f", str(page_number), "-l", str(page_number),
                                "-singlefile", "-r", str(manifest["dpi"]), "-png",
                                str(paths[paper_id]), str(prefix)], check=True)
            with Image.open(image_file) as page:
                check(page.size == (1224, 1584), f"Unexpected page size for {paper_id} page {page_number}")
                pixels_per_point = manifest["dpi"] / 72
                return page.crop(tuple(round(value * pixels_per_point) for value in box)).convert("RGB")
        for region in regions.values():
            paper, number = papers[region["paper"]], region["page"]
            check(1 <= number <= paper["pages"] and region["url"] == paper["url"] + f"#page={number}",
                  f"Inconsistent page reference for {region['id']}")
            excerpt = crop(paper["id"], number, region["box_points"])
            check(hashlib.sha256(excerpt.tobytes()).hexdigest() == region["rgb_sha256"], f"Different pixels for {region['id']}")
            if args.export_dir:
                excerpt.save(args.export_dir / (region["id"] + ".png"))
        print(f"Reproduced {len(regions)} arXiv regions with identical RGB pixels.")
        if args.icml:
            for comparison in proceedings["regions"]:
                region = regions[comparison["region"]]
                arxiv_crop = crop(region["paper"], region["page"], region["box_points"])
                press_crop = crop("icml", comparison["page"], region["box_points"])
                difference = ImageChops.difference(press_crop, arxiv_crop).getbbox()
                box = list(difference) if difference else None
                check(box == comparison["difference_box_pixels"], f"Changed proceedings comparison for {region['id']}")
            print(f"Reproduced {len(proceedings['regions'])} ICML edition comparisons.")


if __name__ == "__main__":
    main()
