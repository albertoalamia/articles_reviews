#!/usr/bin/env python3
"""Rebuild the six ROC curves of Fig. 3 of Kong et al. 2026 (P004) from the raster, step by step.

Stage 2. An empirical ROC curve of 55 patients and 36 controls is a staircase on a lattice:
36 steps to the right (one per control) and 55 steps up (one per patient). Read from the origin,
the staircase is the list of the participants in decreasing order of the regional value, with
only their group. This script recovers that list for each of the six regions.

Input : data/raw/figures/fig3_roc_p9.png   (native raster, hash in data/raw/EXTRACTION_LOG.md)
        data/raw/table4_roc.csv            (AUC, 95% interval, sensitivity and specificity)
Output: data/derived/fig3_roc_steps.csv      one row per curve and control: patients above it
        data/derived/fig3_roc_sequences.csv  one row per curve and participant, highest value first
        data/derived/fig3_roc_report.json    calibration and the number of candidates at each step
Run   : from the nix shell, any working directory:
        python3 BMCPsychiatry_brain_function_adolescent_social_anxiety_Kong_2026/tools/digitise_roc.py
        The environment variable P004_DERIVED redirects the output folder (scratch runs).
        --overlay FILE writes the raster with the rebuilt curves drawn on it, for a check by eye;
        the paper's licence allows no adaptations, so that file stays outside the repository.

Method (each step is counted in the report)
  1. Calibration. The grey gridlines at 0.2, 0.4, 0.6 and 0.8 give pixel = a + b * value on each
     axis, hence the pixel of every lattice column (k / 36) and row (j / 55).
  2. Ink. A lattice edge is inked when coloured pixels (saturation above 0.2) lie along it.
     Horizontal edge (k, j): between columns k and k + 1 at row j. Vertical edge (k, j): at
     column k between rows j and j + 1.
  3. Paths. A curve is a monotone path on inked edges from (0, 0) to (36, 55). For each curve
     the script lists every such path that also gives
       a. the AUC of Table 4 to three decimals;
       b. the sensitivity and specificity of Table 4 as a corner of the path, and that corner
          as a maximum of sensitivity + specificity - 1 (the "optimal cutoff" of the paper);
       c. the 95% interval of Table 4 to three decimals, with the nonparametric standard error
          of Hanley and McNeil (1982) computed from the path.
  4. Own colour. Where a curve runs alone its own colour is seen. A path is kept only if it
     passes on every horizontal edge that shows the hue of its curve. The rule is not applied
     to the green curve (ALFF, Occipital_Mid_L): yellow drawn over teal reads as green, and
     with the rule no green path meets Table 4 (counted in the report).
  5. Coverage. Every inked edge belongs to at least one curve. The script counts the sets of six
     paths that leave no inked edge unexplained and stops unless there is exactly one.

Limits: two participants of different groups with the same value would draw a diagonal segment,
which the lattice does not allow; none is needed here. Ties within a group leave no trace.
"""
import argparse
import csv
import itertools
import json
import os
import sys

import numpy as np
from PIL import Image

# Constants ----

N_CONTROLS = 36   # steps to the right
N_PATIENTS = 55   # steps up

GRID_VALUES = [0.2, 0.4, 0.6, 0.8]   # labelled gridlines on both axes
# Pixel window in which the gridlines are searched: inside the panel, clear of the axes and of
# the frame, whose light edges would count as gridlines.
SEARCH_ROWS = (55, 860)
SEARCH_COLUMNS = (125, 930)

SATURATION_INK = 0.20    # a pixel is coloured above this saturation (the grey grid is below)
EDGE_INSET = 5           # pixels left out at both ends of an edge (other curves cross there)
HALF_WIDTH = 2           # an edge is searched within this many pixels on each side
INK_HORIZONTAL = 0.5     # share of the columns of a horizontal edge that must hold colour
INK_VERTICAL = 0.3       # same for the rows of a vertical edge (the pale diagonal crosses some)

SATURATION_HUE = 0.22    # pixels counted for the own-colour rule
HUE_HALF_LENGTH = 6      # columns on each side of the middle of a step
HUE_MIN_PIXELS = 15      # pixels of the hue needed to say that the colour is seen

# Hue window (degrees) of each curve, from the legend of the figure.
HUE_WINDOWS = {
    ("Cerebellum_6_R", "ALFF"): (195, 230),    # blue
    ("Occipital_Sup_L", "ALFF"): (332, 356),   # red
    ("Occipital_Mid_L", "ALFF"): (95, 145),    # green
    ("Parietal_Sup_R", "ALFF"): (5, 32),       # orange
    ("Occipital_Mid_L", "ReHo"): (45, 70),     # yellow
    ("Occipital_Mid_R", "ReHo"): (158, 185),   # teal
}

# The curve for which the own-colour rule is not used (step 4 of the method).
NO_OWN_COLOUR_RULE = ("Occipital_Mid_L", "ALFF")

Z_95 = 1.959964

ARTICLE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


# Reading ----

def read_table4(path):
    """Table 4 as a dictionary: curve -> AUC, interval, and the reported corner in counts."""
    targets = {}
    with open(path, newline="") as handle:
        for row in csv.DictReader(handle):
            curve = (row["region"], row["measure"])
            targets[curve] = {
                "auc": float(row["auc"]),
                "ci_low": float(row["ci_low"]),
                "ci_high": float(row["ci_high"]),
                "patients_above": round(float(row["sensitivity_pct"]) / 100 * N_PATIENTS),
                "controls_above": N_CONTROLS - round(float(row["specificity_pct"]) / 100 * N_CONTROLS),
            }
    return targets


def saturation_and_hue(image):
    """Saturation (0 to 1) and hue (degrees) of every pixel of an RGB array."""
    red = image[:, :, 0]
    green = image[:, :, 1]
    blue = image[:, :, 2]
    highest = image.max(axis=2)
    lowest = image.min(axis=2)
    spread = np.maximum(highest - lowest, 1)
    saturation = (highest - lowest) / np.maximum(highest, 1)
    hue_sixths = np.where(
        highest == red,
        ((green - blue) / spread) % 6,
        np.where(highest == green, (blue - red) / spread + 2, (red - green) / spread + 4),
    )
    return saturation, hue_sixths * 60


# Step 1: calibration ----

def gridline_centres(grey_count, n_expected):
    """Centres of the runs of grey along one axis, in pixel order; n_expected of them."""
    threshold = 0.5 * grey_count.max()
    positions = np.where(grey_count > threshold)[0]
    runs = []
    for position in positions:
        if runs and position - runs[-1][-1] <= 2:
            runs[-1].append(position)
        else:
            runs.append([position])
    if len(runs) != n_expected:
        sys.exit(f"calibration: {len(runs)} gridlines found, {n_expected} expected")
    centres = [float(np.mean(run)) for run in runs]
    return centres


def calibrate(image):
    """Pixel of value 0 and of value 1 on each axis, from the four labelled gridlines."""
    close_channels = (
        (np.abs(image[:, :, 0] - image[:, :, 1]) < 12)
        & (np.abs(image[:, :, 1] - image[:, :, 2]) < 12)
    )
    light_grey = close_channels & (image[:, :, 0] > 150) & (image[:, :, 0] < 215)
    panel = light_grey[SEARCH_ROWS[0]:SEARCH_ROWS[1], SEARCH_COLUMNS[0]:SEARCH_COLUMNS[1]]
    x_lines = gridline_centres(panel.sum(axis=0), len(GRID_VALUES))
    y_lines = gridline_centres(panel.sum(axis=1), len(GRID_VALUES))
    x_lines = [centre + SEARCH_COLUMNS[0] for centre in x_lines]
    y_lines = [centre + SEARCH_ROWS[0] for centre in y_lines]
    # Rows grow downwards: the first gridline from the top is the largest value.
    x_slope, x_origin = np.polyfit(GRID_VALUES, x_lines, 1)
    y_slope, y_origin = np.polyfit(GRID_VALUES[::-1], y_lines, 1)
    x_residual = np.max(np.abs(np.polyval([x_slope, x_origin], GRID_VALUES) - x_lines))
    y_residual = np.max(np.abs(np.polyval([y_slope, y_origin], GRID_VALUES[::-1]) - y_lines))
    return {
        "x_gridlines_px": x_lines,
        "y_gridlines_px": y_lines,
        "x_at_0": float(x_origin),
        "x_at_1": float(x_origin + x_slope),
        "y_at_0": float(y_origin),
        "y_at_1": float(y_origin + y_slope),
        "max_residual_px": float(max(x_residual, y_residual)),
    }


def column_pixel(calibration, k):
    """Pixel column of lattice column k (k controls passed)."""
    return calibration["x_at_0"] + (calibration["x_at_1"] - calibration["x_at_0"]) * k / N_CONTROLS


def row_pixel(calibration, j):
    """Pixel row of lattice row j (j patients passed)."""
    return calibration["y_at_0"] + (calibration["y_at_1"] - calibration["y_at_0"]) * j / N_PATIENTS


# Step 2: ink ----

def ink_on_edges(coloured, calibration):
    """Share of each lattice edge that holds coloured pixels: horizontal and vertical arrays."""
    horizontal = np.zeros((N_CONTROLS, N_PATIENTS + 1))
    vertical = np.zeros((N_CONTROLS + 1, N_PATIENTS))
    for k in range(N_CONTROLS):
        first_column = int(round(column_pixel(calibration, k))) + EDGE_INSET
        last_column = int(round(column_pixel(calibration, k + 1))) - EDGE_INSET
        for j in range(N_PATIENTS + 1):
            row = int(round(row_pixel(calibration, j)))
            block = coloured[row - HALF_WIDTH:row + HALF_WIDTH + 1, first_column:last_column + 1]
            horizontal[k, j] = block.any(axis=0).mean()
    for k in range(N_CONTROLS + 1):
        column = int(round(column_pixel(calibration, k)))
        for j in range(N_PATIENTS):
            first_row = int(round(row_pixel(calibration, j + 1))) + EDGE_INSET
            last_row = int(round(row_pixel(calibration, j))) - EDGE_INSET
            block = coloured[first_row:last_row + 1, column - HALF_WIDTH:column + HALF_WIDTH + 1]
            vertical[k, j] = block.any(axis=1).mean()
    return horizontal, vertical


# Step 3: paths ----
#
# A path is a tuple of 36 levels: levels[k] is the number of patients ranked above the
# (k + 1)-th highest control, that is, the height of the curve between columns k and k + 1.

def auc_of(levels):
    """Area under the staircase."""
    return sum(levels) / (N_CONTROLS * N_PATIENTS)


def interval_of(levels):
    """95% interval of the AUC with the nonparametric standard error of Hanley and McNeil."""
    heights = np.array(levels, dtype=float)
    auc = heights.sum() / (N_CONTROLS * N_PATIENTS)
    # For each control, the share of the patients ranked above it.
    share_above_control = heights / N_PATIENTS
    # Patients entering at column k have k controls above them, so 1 - k / 36 below.
    patients_at_column = np.diff(np.concatenate([[0], heights, [N_PATIENTS]]))
    share_below_patient = 1 - np.arange(N_CONTROLS + 1) / N_CONTROLS
    # Q1: two patients above one control; Q2: one patient above two controls.
    q_one = np.mean(share_above_control ** 2)
    q_two = np.sum(patients_at_column * share_below_patient ** 2) / N_PATIENTS
    variance = (
        auc * (1 - auc)
        + (N_PATIENTS - 1) * (q_one - auc ** 2)
        + (N_CONTROLS - 1) * (q_two - auc ** 2)
    ) / (N_CONTROLS * N_PATIENTS)
    standard_error = np.sqrt(variance)
    return auc - Z_95 * standard_error, auc + Z_95 * standard_error


def has_reported_corner(levels, target):
    """Is the reported sensitivity and specificity a corner of the path with the largest Youden index?"""
    youden = [levels[k] / N_PATIENTS - k / N_CONTROLS for k in range(N_CONTROLS)]
    corner = target["controls_above"]
    on_path = levels[corner] == target["patients_above"]
    is_maximum = abs(max(youden) - youden[corner]) < 1e-9
    return on_path and is_maximum


def same_to_three_decimals(value, printed):
    """Does a value round to the printed three-decimal number?"""
    return abs(round(value, 3) - printed) < 1e-9


def paths_on_ink(inked_horizontal, inked_vertical, target):
    """Every monotone path on inked edges whose AUC rounds to the one of Table 4."""
    lowest_sum = (target["auc"] - 0.0005) * N_CONTROLS * N_PATIENTS - 1e-6
    highest_sum = (target["auc"] + 0.0005) * N_CONTROLS * N_PATIENTS + 1e-6
    found = []

    def vertical_run_inked(k, from_level, to_level):
        return all(inked_vertical[k, j] for j in range(from_level, to_level))

    def extend(k, last_level, running_sum, levels):
        remaining = N_CONTROLS - k
        if running_sum + remaining * last_level > highest_sum:
            return
        if running_sum + remaining * N_PATIENTS < lowest_sum:
            return
        if k == N_CONTROLS:
            if lowest_sum <= running_sum <= highest_sum and vertical_run_inked(k, last_level, N_PATIENTS):
                found.append(tuple(levels))
            return
        for level in range(last_level, N_PATIENTS + 1):
            if inked_horizontal[k, level] and vertical_run_inked(k, last_level, level):
                extend(k + 1, level, running_sum + level, levels + [level])

    extend(0, 0, 0, [])
    return found


# Step 4: own colour ----

def own_colour_levels(saturation, hue, calibration, hue_window):
    """For each step k, the level at which the hue of the curve is seen, or None."""
    in_window = (saturation > SATURATION_HUE) & (hue >= hue_window[0]) & (hue < hue_window[1])
    seen_levels = []
    for k in range(N_CONTROLS):
        middle = column_pixel(calibration, k + 0.5)
        first_column = int(round(middle - HUE_HALF_LENGTH))
        last_column = int(round(middle + HUE_HALF_LENGTH))
        pixels_by_level = []
        for j in range(N_PATIENTS + 1):
            row = int(round(row_pixel(calibration, j)))
            block = in_window[row - HALF_WIDTH:row + HALF_WIDTH + 1, first_column:last_column + 1]
            pixels_by_level.append(int(block.sum()))
        best_level = int(np.argmax(pixels_by_level))
        if pixels_by_level[best_level] >= HUE_MIN_PIXELS:
            seen_levels.append(best_level)
        else:
            seen_levels.append(None)
    return seen_levels


def follows_own_colour(levels, seen_levels):
    """Does the path pass on every edge where the hue of its curve is seen?"""
    return all(seen is None or levels[k] == seen for k, seen in enumerate(seen_levels))


# Step 5: coverage ----

def edges_of(levels):
    """The set of lattice edges a path runs on."""
    edges = set()
    last_level = 0
    for k, level in enumerate(list(levels) + [N_PATIENTS]):
        for j in range(last_level, level):
            edges.add(("vertical", k, j))
        if k < N_CONTROLS:
            edges.add(("horizontal", k, level))
        last_level = level
    return edges


def covering_sets(candidates, inked_edges):
    """Every choice of one path per curve that leaves no inked edge without a curve."""
    curves = list(candidates)
    candidate_edges = {
        curve: [(levels, edges_of(levels)) for levels in candidates[curve]] for curve in curves
    }
    # An edge that only one curve can reach must be on the path of that curve.
    changed = True
    while changed:
        changed = False
        for edge in inked_edges:
            able = [
                curve for curve in curves
                if any(edge in edges for _, edges in candidate_edges[curve])
            ]
            if len(able) == 1:
                curve = able[0]
                kept = [pair for pair in candidate_edges[curve] if edge in pair[1]]
                if len(kept) < len(candidate_edges[curve]):
                    candidate_edges[curve] = kept
                    changed = True
    n_combinations = 1
    for curve in curves:
        n_combinations *= len(candidate_edges[curve])
    if n_combinations > 2_000_000:
        sys.exit(f"too many combinations left to enumerate: {n_combinations}")
    solutions = []
    for combination in itertools.product(*[candidate_edges[curve] for curve in curves]):
        covered = set().union(*[edges for _, edges in combination])
        if all(edge in covered for edge in inked_edges):
            solutions.append({curve: pair[0] for curve, pair in zip(curves, combination)})
    return solutions


# Output ----

def sequence_of(levels):
    """Groups of the 91 participants from the highest value to the lowest."""
    groups = []
    last_level = 0
    for level in list(levels) + [N_PATIENTS]:
        groups.extend(["SAD"] * (level - last_level))
        groups.append("HC")
        last_level = level
    # The last "HC" closes the lattice and is not a participant.
    return groups[:-1]


def write_overlay(image_path, calibration, solution, overlay_path):
    """The raster with the rebuilt curves as thin black lines, shifted by 4 pixels."""
    from PIL import ImageDraw
    picture = Image.open(image_path).convert("RGB")
    draw = ImageDraw.Draw(picture)
    for levels in solution.values():
        points = [(column_pixel(calibration, 0) + 4, row_pixel(calibration, 0) - 4)]
        for k, level in enumerate(list(levels) + [N_PATIENTS]):
            points.append((column_pixel(calibration, k) + 4, row_pixel(calibration, level) - 4))
            if k < N_CONTROLS:
                points.append((column_pixel(calibration, k + 1) + 4, row_pixel(calibration, level) - 4))
        draw.line(points, fill=(0, 0, 0), width=1)
    picture.save(overlay_path)


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--overlay", help="write the raster with the rebuilt curves to this file")
    arguments = parser.parse_args()

    image_path = os.path.join(ARTICLE_DIR, "data/raw/figures/fig3_roc_p9.png")
    table4_path = os.path.join(ARTICLE_DIR, "data/raw/table4_roc.csv")
    derived_dir = os.environ.get("P004_DERIVED", os.path.join(ARTICLE_DIR, "data/derived"))

    image = np.asarray(Image.open(image_path).convert("RGB")).astype(float)
    targets = read_table4(table4_path)
    saturation, hue = saturation_and_hue(image)

    # Step 1.
    calibration = calibrate(image)

    # Step 2.
    horizontal_share, vertical_share = ink_on_edges(saturation > SATURATION_INK, calibration)
    inked_horizontal = horizontal_share >= INK_HORIZONTAL
    inked_vertical = vertical_share >= INK_VERTICAL
    inked_edges = [
        ("horizontal", k, j)
        for k in range(N_CONTROLS) for j in range(N_PATIENTS + 1) if inked_horizontal[k, j]
    ] + [
        ("vertical", k, j)
        for k in range(N_CONTROLS + 1) for j in range(N_PATIENTS) if inked_vertical[k, j]
    ]
    doubtful_edges = int(
        ((horizontal_share > 0.1) & (horizontal_share < 0.9)).sum()
        + ((vertical_share > 0.1) & (vertical_share < 0.9)).sum()
    )

    # Steps 3 and 4, curve by curve.
    candidates = {}
    seen = {}
    counts = {}
    for curve, target in targets.items():
        with_auc = paths_on_ink(inked_horizontal, inked_vertical, target)
        with_corner = [levels for levels in with_auc if has_reported_corner(levels, target)]
        with_interval = []
        for levels in with_corner:
            low, high = interval_of(levels)
            if same_to_three_decimals(low, target["ci_low"]) and same_to_three_decimals(high, target["ci_high"]):
                with_interval.append(levels)
        seen[curve] = own_colour_levels(saturation, hue, calibration, HUE_WINDOWS[curve])
        with_colour = [levels for levels in with_interval if follows_own_colour(levels, seen[curve])]
        if curve == NO_OWN_COLOUR_RULE:
            candidates[curve] = with_interval
        else:
            candidates[curve] = with_colour
        counts[curve] = {
            "paths_on_ink_with_auc": len(with_auc),
            "and_reported_corner": len(with_corner),
            "and_interval": len(with_interval),
            "and_own_colour": len(with_colour),
            "own_colour_rule_used": curve != NO_OWN_COLOUR_RULE,
            "steps_with_own_colour_seen": sum(level is not None for level in seen[curve]),
        }

    # Step 5.
    solutions = covering_sets(candidates, inked_edges)

    report = {
        "image": os.path.relpath(image_path, ARTICLE_DIR),
        "lattice": {"controls": N_CONTROLS, "patients": N_PATIENTS},
        "calibration": calibration,
        "inked_edges": {
            "horizontal": int(inked_horizontal.sum()),
            "vertical": int(inked_vertical.sum()),
            "with_share_between_0.1_and_0.9": doubtful_edges,
        },
        "candidates": {f"{curve[0]} ({curve[1]})": counts[curve] for curve in targets},
        "sets_of_six_paths_covering_all_ink": len(solutions),
    }

    if len(solutions) != 1:
        json.dump(report, sys.stdout, indent=2)
        sys.exit(f"\n{len(solutions)} solutions: nothing written")
    solution = solutions[0]

    # How each step of each curve was settled: seen in its own colour, or by the constraints.
    for curve in targets:
        agree = sum(
            level is not None and solution[curve][k] == level for k, level in enumerate(seen[curve])
        )
        report["candidates"][f"{curve[0]} ({curve[1]})"]["steps_of_solution_in_own_colour"] = agree
        low, high = interval_of(solution[curve])
        report["candidates"][f"{curve[0]} ({curve[1]})"]["solution"] = {
            "auc": round(auc_of(solution[curve]), 5),
            "ci_low": round(float(low), 5),
            "ci_high": round(float(high), 5),
        }

    os.makedirs(derived_dir, exist_ok=True)
    with open(os.path.join(derived_dir, "fig3_roc_steps.csv"), "w", newline="") as handle:
        writer = csv.writer(handle, lineterminator="\n")
        writer.writerow(["region", "measure", "control_rank", "patients_above", "seen_in_own_colour"])
        for curve in targets:
            for k, level in enumerate(solution[curve]):
                writer.writerow([curve[0], curve[1], k + 1, level, str(seen[curve][k] == level).upper()])
    with open(os.path.join(derived_dir, "fig3_roc_sequences.csv"), "w", newline="") as handle:
        writer = csv.writer(handle, lineterminator="\n")
        writer.writerow(["region", "measure", "rank_from_highest", "group"])
        for curve in targets:
            for rank, group in enumerate(sequence_of(solution[curve]), start=1):
                writer.writerow([curve[0], curve[1], rank, group])
    with open(os.path.join(derived_dir, "fig3_roc_report.json"), "w") as handle:
        json.dump(report, handle, indent=2)
        handle.write("\n")

    if arguments.overlay:
        write_overlay(image_path, calibration, solution, arguments.overlay)

    for curve in targets:
        print(f"{curve[0]} ({curve[1]}):", counts[curve])
    print("sets of six paths covering all ink:", len(solutions))
    print("written to", derived_dir)


if __name__ == "__main__":
    main()
