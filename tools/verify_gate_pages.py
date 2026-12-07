"""Verify the diagram, equations and supporting text in both DCA PDF editions."""

import argparse
import hashlib
import json
import subprocess
import tempfile
from pathlib import Path

from PIL import Image

from verify_evidence import ROOT, check, verify_file


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pdf-dir", type=Path, required=True,
                        help="directory with the ICML PDF and arXiv v2 PDF")
    args = parser.parse_args()
    evidence = ROOT / "evidence"
    records = json.loads((evidence / "page-regions.json").read_text(encoding="utf-8"))
    crops = json.loads((evidence / "gate-pages.json").read_text(encoding="utf-8"))
    arxiv = next(paper for paper in records["papers"] if paper["id"] == "deep-cross-attention")
    icml = records["proceedings"]
    pdfs = {"ICML": (icml["filename"], icml["pdf_sha256"]),
            "arXiv": (arxiv["arxiv"] + ".pdf", arxiv["pdf_sha256"])}
    for filename, digest in pdfs.values():
        verify_file(args.pdf_dir / filename, digest)
    print("Verified both PDF file hashes.")

    with tempfile.TemporaryDirectory() as temporary:
        for region in crops["regions"]:
            number = str(region["page"])
            box = tuple(round(v * crops["dpi"] / 72) for v in region["box_points"])
            for edition, (filename, _) in pdfs.items():
                prefix = Path(temporary) / f"{edition}-{number}"
                image_path = prefix.with_suffix(".png")
                if not image_path.exists():
                    subprocess.run(["pdftoppm", "-f", number, "-l", number, "-singlefile", "-r",
                                    str(crops["dpi"]), "-png", str(args.pdf_dir / filename),
                                    str(prefix)], check=True)
                with Image.open(image_path) as page:
                    check(page.size == (1224, 1584), f"Unexpected page size for {edition} p. {number}")
                    pixels = page.crop(box).convert("RGB").tobytes()
                check(hashlib.sha256(pixels).hexdigest() == region["rgb_sha256"],
                      f"Pixel mismatch in {edition} p. {number} for {region['id']}")
            print(f"Identical reference pixels in both editions for {region['id']} (p. {number}).")


if __name__ == "__main__":
    main()
