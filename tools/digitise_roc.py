#!/usr/bin/env python3
"""Rebuild the empirical ROC curves of a published figure from its raster, step by step.

An empirical ROC curve of P positives (patients) and N negatives (controls) is a staircase on a
lattice: N steps to the right (one per negative) and P steps up (one per positive). Read from
the origin, the staircase is the list of the participants in decreasing order of the score,
with only their group. This script recovers that list for each curve of the figure, using the
numbers the paper prints for each curve (AUC, its 95% interval, sensitivity and specificity at
the reported cut-off) to choose among the paths the ink allows.

Written for Fig. 3 of Kong et al. 2026 (P004, stage 2) and moved to tools/ on 2026-12-19 with
the figure's own values in a settings file, so that any paper can use it.

Usage (from the nix shell, repo root):

    python3 tools/digitise_roc.py <article>/data/raw/figures/<figure>.json [--out DIR] [--overlay FILE]

Settings file (JSON, beside the raster; paths in it are relative to the article folder, which
is `article_dir` relative to the settings file):
    article_dir, image, table, output_dir, output_prefix, output_env (name of an environment
    variable that redirects the output folder for scratch runs; --out does the same),
    n_negatives, n_positives, label_negative, label_positive, grid_values, search_rows,
    search_columns, the thresholds (saturation_ink, edge_inset, half_width, ink_horizontal,
    ink_vertical, saturation_hue, hue_half_length, hue_min_pixels), and `curves`: one entry per
    curve with `region`, `measure`, `hue_window` (degrees, from the legend) and
    `own_colour_rule` (false where two colours drawn over each other read as this one).
    The table is a CSV with columns region, measure, auc, ci_low, ci_high, sensitivity_pct,
    specificity_pct (one row per curve).
Output, in output_dir, named with output_prefix:
    <prefix>_steps.csv      one row per curve and negative: positives ranked above it
    <prefix>_sequences.csv  one row per curve and participant, highest score first
    <prefix>_report.json    calibration and the number of candidates at each step
    --overlay FILE writes the raster with the rebuilt curves drawn on it, for a check by eye;
    it is an adaptation of the figure, so that file stays outside the repository.
    The column names of the CSVs keep the words of the first use (control, patient).

Method (each step is counted in the report)
  1. Calibration. The grey gridlines at grid_values give pixel = a + b * value on each axis,
     hence the pixel of every lattice column (k / N) and row (j / P).
  2. Ink. A lattice edge is inked when coloured pixels (saturation above saturation_ink) lie
     along it. Horizontal edge (k, j): between columns k and k + 1 at row j. Vertical edge
     (k, j): at column k between rows j and j + 1.
  3. Paths. A curve is a monotone path on inked edges from (0, 0) to (N, P). For each curve
     the script lists every such path that also gives
       a. the printed AUC to three decimals;
       b. the printed sensitivity and specificity as a corner of the path, and that corner as
          a maximum of sensitivity + specificity - 1 (an "optimal cutoff");
       c. the printed 95% interval to three decimals, with the nonparametric standard error
          of Hanley and McNeil (1982) computed from the path.
  4. Own colour. Where a curve runs alone its own colour is seen. A path is kept only if it
     passes on every horizontal edge that shows the hue of its curve. The rule is switched off
     per curve in the settings (`own_colour_rule`) where an overprint of two other colours
     reads as the curve's hue; the report counts the paths with and without it.
  5. Coverage. Every inked edge belongs to at least one curve. The script counts the sets of
     paths, one per curve, that leave no inked edge unexplained and stops unless there is
     exactly one.

Limits: two participants of different groups with the same score would draw a diagonal segment,
which the lattice does not allow. Ties within a group leave no trace. A figure whose interval
is not the Hanley-McNeil one, or whose cut-off is not the Youden maximum, needs step 3 changed.
"""
import argparse
import csv
import itertools
import json
import os
import sys

import numpy as np
from PIL import Image

# Settings ----
#
# Filled by configure() from the settings file of the figure; the names are those the functions
# below use. Nothing here is specific to a paper.

N_CONTROLS = None        # negatives: steps to the right
N_PATIENTS = None        # positives: steps up
LABEL_NEGATIVE = None    # group label of the negatives in the sequences file
LABEL_POSITIVE = None    # group label of the positives
GRID_VALUES = None       # labelled gridlines on both axes
SEARCH_ROWS = None       # pixel window in which the gridlines are searched: inside the panel,
SEARCH_COLUMNS = None    # clear of the axes and of the frame
SATURATION_INK = None    # a pixel is coloured above this saturation (the grey grid is below)
EDGE_INSET = None        # pixels left out at both ends of an edge (other curves cross there)
HALF_WIDTH = None        # an edge is searched within this many pixels on each side
INK_HORIZONTAL = None    # share of the columns of a horizontal edge that must hold colour
INK_VERTICAL = None      # same for the rows of a vertical edge
SATURATION_HUE = None    # pixels counted for the own-colour rule
HUE_HALF_LENGTH = None   # columns on each side of the middle of a step
HUE_MIN_PIXELS = None    # pixels of the hue needed to say that the colour is seen
HUE_WINDOWS = None       # hue window (degrees) of each curve
NO_OWN_COLOUR_RULE = None  # the curves for which the own-colour rule is not used

Z_95 = 1.959964

NUMBER_WORDS = ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten"]


def configure(settings):
    """Copy the settings of the figure into the module-level names."""
    global N_CONTROLS, N_PATIENTS, LABEL_NEGATIVE, LABEL_POSITIVE, GRID_VALUES
    global SEARCH_ROWS, SEARCH_COLUMNS, SATURATION_INK, EDGE_INSET, HALF_WIDTH
    global INK_HORIZONTAL, INK_VERTICAL, SATURATION_HUE, HUE_HALF_LENGTH, HUE_MIN_PIXELS
    global HUE_WINDOWS, NO_OWN_COLOUR_RULE
    N_CONTROLS = int(settings["n_negatives"])
    N_PATIENTS = int(settings["n_positives"])
    LABEL_NEGATIVE = settings["label_negative"]
    LABEL_POSITIVE = settings["label_positive"]
    GRID_VALUES = list(settings["grid_values"])
    SEARCH_ROWS = tuple(settings["search_rows"])
    SEARCH_COLUMNS = tuple(settings["search_columns"])
    SATURATION_INK = settings["saturation_ink"]
    EDGE_INSET = settings["edge_inset"]
    HALF_WIDTH = settings["half_width"]
    INK_HORIZONTAL = settings["ink_horizontal"]
    INK_VERTICAL = settings["ink_vertical"]
    SATURATION_HUE = settings["saturation_hue"]
    HUE_HALF_LENGTH = settings["hue_half_length"]
    HUE_MIN_PIXELS = settings["hue_min_pixels"]
    HUE_WINDOWS = {}
    NO_OWN_COLOUR_RULE = set()
    for curve_settings in settings["curves"]:
        curve = (curve_settings["region"], curve_settings["measure"])
        HUE_WINDOWS[curve] = tuple(curve_settings["hue_window"])
        if not curve_settings.get("own_colour_rule", True):
            NO_OWN_COLOUR_RULE.add(curve)


# Reading ----

def read_table4(path):
    """The printed table as a dictionary: curve -> AUC, interval, and the reported corner in counts."""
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
    """Groups of the participants from the highest value to the lowest."""
    groups = []
    last_level = 0
    for level in list(levels) + [N_PATIENTS]:
        groups.extend([LABEL_POSITIVE] * (level - last_level))
        groups.append(LABEL_NEGATIVE)
        last_level = level
    # The last negative closes the lattice and is not a participant.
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
    parser.add_argument("settings", help="settings file of the figure (JSON, beside the raster)")
    parser.add_argument("--out", help="write the outputs to this folder (scratch runs)")
    parser.add_argument("--overlay", help="write the raster with the rebuilt curves to this file")
    arguments = parser.parse_args()

    with open(arguments.settings) as handle:
        settings = json.load(handle)
    configure(settings)
    settings_dir = os.path.dirname(os.path.abspath(arguments.settings))
    ARTICLE_DIR = os.path.normpath(os.path.join(settings_dir, settings["article_dir"]))
    prefix = settings["output_prefix"]

    image_path = os.path.join(ARTICLE_DIR, settings["image"])
    table4_path = os.path.join(ARTICLE_DIR, settings["table"])
    derived_dir = os.path.join(ARTICLE_DIR, settings["output_dir"])
    if settings.get("output_env"):
        derived_dir = os.environ.get(settings["output_env"], derived_dir)
    if arguments.out:
        derived_dir = arguments.out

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
        if curve in NO_OWN_COLOUR_RULE:
            candidates[curve] = with_interval
        else:
            candidates[curve] = with_colour
        counts[curve] = {
            "paths_on_ink_with_auc": len(with_auc),
            "and_reported_corner": len(with_corner),
            "and_interval": len(with_interval),
            "and_own_colour": len(with_colour),
            "own_colour_rule_used": curve not in NO_OWN_COLOUR_RULE,
            "steps_with_own_colour_seen": sum(level is not None for level in seen[curve]),
        }

    # Step 5.
    solutions = covering_sets(candidates, inked_edges)

    n_curves = len(targets)
    n_curves_word = NUMBER_WORDS[n_curves] if n_curves < len(NUMBER_WORDS) else str(n_curves)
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
        f"sets_of_{n_curves_word}_paths_covering_all_ink": len(solutions),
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
    with open(os.path.join(derived_dir, f"{prefix}_steps.csv"), "w", newline="") as handle:
        writer = csv.writer(handle, lineterminator="\n")
        writer.writerow(["region", "measure", "control_rank", "patients_above", "seen_in_own_colour"])
        for curve in targets:
            for k, level in enumerate(solution[curve]):
                writer.writerow([curve[0], curve[1], k + 1, level, str(seen[curve][k] == level).upper()])
    with open(os.path.join(derived_dir, f"{prefix}_sequences.csv"), "w", newline="") as handle:
        writer = csv.writer(handle, lineterminator="\n")
        writer.writerow(["region", "measure", "rank_from_highest", "group"])
        for curve in targets:
            for rank, group in enumerate(sequence_of(solution[curve]), start=1):
                writer.writerow([curve[0], curve[1], rank, group])
    with open(os.path.join(derived_dir, f"{prefix}_report.json"), "w") as handle:
        json.dump(report, handle, indent=2)
        handle.write("\n")

    if arguments.overlay:
        write_overlay(image_path, calibration, solution, arguments.overlay)

    for curve in targets:
        print(f"{curve[0]} ({curve[1]}):", counts[curve])
    print(f"sets of {n_curves_word} paths covering all ink:", len(solutions))
    print("written to", derived_dir)


if __name__ == "__main__":
    main()
