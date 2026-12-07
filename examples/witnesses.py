"""Small independent calculations for the six notes. The general proofs are in Lean."""

from fractions import Fraction
from itertools import product
from math import log


def rank_one_target(input_vector):
    """Apply the desired DeepCrossAttention map in the paper's three coordinates."""
    first, second, third = input_vector
    gate = max(first, 0)
    return second + gate * first, gate * second, gate * third


def gaussian_moment_coefficients(dimension):
    """Use reflection and the Gaussian fourth moment to evaluate B.6 for unit weight."""
    if dimension < 1:
        raise ValueError("dimension must be positive")
    axial_term = Fraction(3, 2)
    orthogonal_term = Fraction(dimension - 1, 2)
    return Fraction(dimension + 1, 2), axial_term + orthogonal_term


def spectral_cutoffs(window_start):
    """Return theorem and appendix cutoffs with the same numerator and N = 32s."""
    if window_start < 1:
        raise ValueError("window_start must be positive")
    window_length = 32 * window_start
    step_multiplier = 0.5
    decay_exponent = 0.25
    def cutoff(scale):
        return log(window_length) / (step_multiplier * scale ** (1 - decay_exponent))
    return cutoff(window_length), cutoff(window_start)


def rollout_objective(stop_probability):
    """REOPOLD equation (16), with one length-one and one length-two trajectory."""
    continuation_probability = 1 - stop_probability
    return (stop_probability * log(0.5 / stop_probability)
            + continuation_probability / 2 * log(0.5 / continuation_probability))


def frozen_rollout_objective(stop_probability, stop_credit=0, continue_credit=0):
    """Freeze credits at the reference policy and vary only importance weights."""
    return stop_probability * stop_credit + (1 - stop_probability) * continue_credit / 2


def two_row_variance_gap():
    """Enumerate all 16 ordered two-row datasets. Features and noise are independent."""
    learning_rate = Fraction(1, 2)
    row_space = tuple(product((0, 1), (-1, 1)))
    squared_error = Fraction(0)
    for dataset in product(row_space, repeat=2):
        weight = Fraction(0)
        for feature, label_noise in dataset:
            weight += learning_rate * feature * (label_noise - feature * weight)
        squared_error += weight ** 2
    exact_risk = squared_error / (len(row_space) ** 2 * 4)
    mean_update = 1 - learning_rate / 2
    proxy_risk = learning_rate ** 2 / 8 * (1 + mean_update ** 2)
    return exact_risk - proxy_risk


def layer_weights(layer_count):
    """Adjacent terms differ by 2/L. Reflected terms have opposite signs."""
    if layer_count < 1:
        raise ValueError("layer_count must be positive")
    return [Fraction(2 * one_based_index - 1 - layer_count, layer_count)
            for one_based_index in range(1, layer_count + 1)]


def sequence_divergence(branch_probability):
    """Compute KL by enumerating the four leaf probabilities, with a matching branch B."""
    student = (branch_probability / 2, branch_probability / 2,
               (1 - branch_probability) / 2, (1 - branch_probability) / 2)
    teacher = (1/8, 3/8, 1/4, 1/4)
    return sum(mass * log(mass / reference) for mass, reference in zip(student, teacher))
