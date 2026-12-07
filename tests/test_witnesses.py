"""Run from the repository root with python -m unittest discover -s tests -v."""

from fractions import Fraction
from math import log
import unittest

from examples import witnesses


def slope_near(function, point=0.5, step=1e-5):
    return (function(point + step) - function(point - step)) / (2 * step)


class WitnessTests(unittest.TestCase):
    def test_shared_gate_target_on_the_second_axis(self):
        for ray_position in (-3, 0, 5):
            self.assertEqual(witnesses.rank_one_target((0, ray_position, 0)), (ray_position, 0, 0))
        self.assertEqual(witnesses.rank_one_target((2, 3, 5)), (7, 6, 10))

    def test_gaussian_moment(self):
        self.assertEqual(witnesses.gaussian_moment_coefficients(1), (1, Fraction(3, 2)))
        self.assertEqual(witnesses.gaussian_moment_coefficients(6), (Fraction(7, 2), 4))

    def test_same_spectral_mode_falls_on_different_sides_of_the_cutoffs(self):
        paper_cutoff, appendix_cutoff = witnesses.spectral_cutoffs(32)
        self.assertLess(paper_cutoff, appendix_cutoff)
        self.assertAlmostEqual(appendix_cutoff / paper_cutoff, 32 ** 0.75)

    def test_random_length_and_frozen_objectives(self):
        self.assertAlmostEqual(slope_near(witnesses.rollout_objective), -0.5, places=8)
        self.assertEqual(slope_near(witnesses.frozen_rollout_objective), 0)

    def test_two_row_variance_gap(self):
        self.assertEqual(witnesses.two_row_variance_gap(), Fraction(1, 512))

    def test_layer_weight_cancellation(self):
        for layer_count in (1, 2, 3, 4, 11, 64):
            weights = witnesses.layer_weights(layer_count)
            self.assertEqual(sum(weights), 0)
            for left, right in zip(weights, weights[1:]):
                self.assertEqual(right - left, Fraction(2, layer_count))

    def test_four_leaf_sequence_gradient(self):
        self.assertAlmostEqual(slope_near(witnesses.sequence_divergence), log(4/3) / 2, places=8)
