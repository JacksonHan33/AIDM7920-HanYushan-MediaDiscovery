#!/usr/bin/env python3
"""Read-only Phase1 reconstruction; write only aggregate Phase2 reuse evidence.

Run from any directory with Python, NumPy and SciPy installed. No network,
participant identifiers, timestamps or free-text responses enter the outputs.
"""
import csv
import hashlib
import json
import math
import platform
import re
from collections import Counter
from pathlib import Path

import numpy as np
import scipy
from scipy import stats

ROOT = Path(__file__).resolve().parents[2]
OUTPUT = ROOT / "analysis/phase2_catalog/phase1-reuse.json"
TABLE = ROOT / "analysis/phase2_catalog/tables/phase1-reuse.csv"


def read_csv(path):
    with path.open(newline="", encoding="utf-8-sig") as stream:
        reader = csv.reader(stream)
        headers = [header.strip() for header in next(reader)]
        rows = list(reader)
    if any(len(row) != len(headers) for row in rows):
        raise ValueError(f"Unexpected row width in {path.name}")
    return headers, rows


def columns(headers, name, count):
    # Accept both repeated CSV headers and pandas-style duplicate suffixes (.1).
    found = [i for i, header in enumerate(headers)
             if re.sub(r"\.\d+$", "", header.strip()) == name]
    if len(found) != count:
        raise ValueError(f"Expected {count} occurrences of {name!r}, got {len(found)}")
    return found


def numeric(value):
    try:
        return float(value)
    except ValueError:
        return math.nan


def time_type(value):
    number = numeric(value)
    if math.isnan(number):
        return "missing_or_nonnumeric"
    if not math.isfinite(number):
        return "nonfinite"
    return "numeric_positive" if number > 0 else "numeric_nonpositive"


def summarize(pairs):
    a, b = np.array(pairs, dtype=float).T
    if not np.isfinite(a).all() or not np.isfinite(b).all():
        raise ValueError("Missing/nonfinite transparency rating in selected set")
    if not ((a >= 1).all() and (a <= 7).all() and (b >= 1).all() and (b <= 7).all()):
        raise ValueError("Transparency rating outside 1–7")
    d = a - b
    n = len(d)
    sd = float(d.std(ddof=1))
    se = sd / math.sqrt(n)
    margin = float(stats.t.ppf(.975, n - 1)) * se
    test = stats.ttest_rel(a, b, alternative="two-sided")
    wilcoxon = stats.wilcoxon(d, zero_method="wilcox", correction=False,
                             alternative="two-sided", method="auto")
    return {
        "n": n, "vp_mean": float(a.mean()), "mf_mean": float(b.mean()),
        "vp_sd": float(a.std(ddof=1)), "mf_sd": float(b.std(ddof=1)),
        "diff_mean_vp_minus_mf": float(d.mean()), "diff_sd": sd,
        "diff_ci95": [float(d.mean() - margin), float(d.mean() + margin)],
        "paired_t": float(test.statistic), "df": n - 1,
        "p_two_sided_nominal": float(test.pvalue), "cohens_dz": float(d.mean() / sd),
        "wilcoxon": {"statistic": float(wilcoxon.statistic),
                     "p_two_sided_nominal": float(wilcoxon.pvalue),
                     "method_requested": "auto", "zero_method": "wilcox",
                     "continuity_correction": False,
                     "note": "SciPy chooses method; ties/zeros and version can affect p-values."},
        "differences": {"positive": int((d > 0).sum()), "zero": int((d == 0).sum()),
                        "negative": int((d < 0).sum())},
    }


def main():
    source_paths = [ROOT / "data/raw/survey_raw_google_form.csv",
                    ROOT / "data/cleaned/survey.csv", ROOT / "analysis/results.json"]
    raw_headers, raw_rows = read_csv(source_paths[0])
    headers, rows = read_csv(source_paths[1])
    published = json.loads(source_paths[2].read_text())
    proto = columns(headers, "Which prototype did you just use?", 2)
    times = columns(headers, 'Paste here the time (in seconds) shown on the final "You picked" screen', 2)
    trans = columns(headers, "The system clearly explained why it recommended this title.", 2)
    pain = columns(headers, "What's your biggest pain point when looking for something to watch?", 1)[0]
    preference = columns(headers, "If you had to keep just one, which would you actually use?", 1)[0]
    known = {"VibePick (chat)", "MoodFlix (filter)"}
    sets = {"legacy_time_valid_assumed_opposite": [],
            "exploratory_label_consistent_time_valid": [],
            "exploratory_all_label_consistent": []}
    all_order, retained_order = Counter(), Counter()
    pair_labels, exclusions, excluded_values = Counter(), Counter(), Counter()
    same_all = same_retained = invalid_labels = 0
    for row in rows:
        first, second = (row[i].strip() for i in proto)
        pair_labels[f"{first} -> {second}"] += 1
        all_order[first] += 1
        known_labels = first in known and second in known
        invalid_labels += not known_labels
        same = first == second
        same_all += same
        # Deliberately reproduce legacy float parsing and >0, without unit repair.
        time_valid = all(numeric(row[i]) > 0 for i in times)
        # Legacy mapping never consults the second label.
        a, b = (trans if "VibePick" in first else trans[::-1])
        pair = (numeric(row[a]), numeric(row[b]))
        if time_valid:
            sets["legacy_time_valid_assumed_opposite"].append(pair)
            retained_order[first] += 1
            same_retained += same
        else:
            types = tuple(time_type(row[i]) for i in times)
            exclusions[" / ".join(types)] += 1
            for i in times:
                if time_type(row[i]) != "numeric_positive":
                    excluded_values[row[i].strip()] += 1
        if known_labels and not same:
            sets["exploratory_all_label_consistent"].append(pair)
            if time_valid:
                sets["exploratory_label_consistent_time_valid"].append(pair)
    results = {name: summarize(pairs) for name, pairs in sets.items()}
    old = results["legacy_time_valid_assumed_opposite"]
    reference = published["transparency"]
    comparisons = {"n": old["n"] == reference["n"] == published["n_paired"]}
    for field, ref in [("vp_mean", "vp_mean"), ("mf_mean", "mf_mean"),
                       ("diff_mean_vp_minus_mf", "diff_mean"), ("paired_t", "t"),
                       ("p_two_sided_nominal", "p"), ("cohens_dz", "cohens_dz")]:
        comparisons[field] = math.isclose(old[field], reference[ref], rel_tol=1e-10, abs_tol=1e-12)
    comparisons["wilcoxon_p"] = math.isclose(old["wilcoxon"]["p_two_sided_nominal"],
                                            reference["wilcoxon_p"], rel_tol=1e-10, abs_tol=1e-12)
    if not all(comparisons.values()):
        raise ValueError(f"Legacy reconstruction differs from published results: {comparisons}")
    def counts(index):
        return {label: {"n": count, "denominator": len(rows), "percent": count / len(rows) * 100}
                for label, count in sorted(Counter(row[index].strip() for row in rows).items())}
    report = {
        "audit": "Bounded Phase1 reuse audit; frozen inputs unchanged",
        "software": {"python": platform.python_version(), "numpy": np.__version__,
                     "scipy": scipy.__version__},
        "inputs": [{"path": str(path.relative_to(ROOT)), "sha256": hashlib.sha256(path.read_bytes()).hexdigest()}
                   for path in source_paths],
        "script_sha256": hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
        "source_comparison": {"raw_rows": len(raw_rows), "cleaned_rows": len(rows),
                              "stripped_headers_equal": raw_headers == headers,
                              "csv_cell_values_equal": raw_rows == rows},
        "schema": {"matching": "stripped header text with optional numeric duplicate suffix; occurrence order",
                   "prototype_headers": [headers[i] for i in proto],
                   "time_headers": [headers[i] for i in times],
                   "transparency_headers": [headers[i] for i in trans]},
        "analysis_rules": {
            "legacy": "First label containing VibePick maps first block to VP; otherwise second block to VP. Second label ignored. Retain both float-parsed times >0 for all outcomes.",
            "label_consistent": "Both labels recognized and different; first-label mapping then unambiguous at label level, not proof of exposure.",
            "sensitivities": "Exploratory only, not replacements for the frozen analysis or independent confirmation.",
            "ci": "Unadjusted two-sided 95% Student-t interval for mean within-row VP-minus-MF difference.",
        },
        "sample_flow": {"all_rows": len(rows), "legacy_retained": old["n"],
                        "timing_excluded": len(rows) - old["n"],
                        "same_label_all": same_all, "same_label_retained": same_retained,
                        "unrecognized_label_rows": invalid_labels,
                        "prototype_label_pairs": dict(pair_labels),
                        "timing_exclusion_type_pairs": dict(exclusions),
                        "excluded_time_tokens_counts": dict(excluded_values)},
        "transparency": results,
        "published_reconstruction_checks": comparisons,
        "aggregates": {"painpoints": counts(pain), "preference": counts(preference),
                       "first_prototype_all": dict(all_order),
                       "first_prototype_legacy_retained": dict(retained_order)},
        "reuse_limits": [
            "Single 1–7 self-report explanation-clarity item, not a validated multi-item transparency score established here.",
            "Legacy attribution is unresolved for same-label rows; row pairing does not establish completed exposure or unique participants.",
            "Timing exclusions are parsed from strings, not assumed zero/negative; timing validity filters transparency too.",
            "All p-values and intervals are nominal/unadjusted; multiple outcomes and sensitivities create multiplicity. No independent replication.",
            "Order is imbalanced; no order/carryover adjustment. Prototype packages do not isolate explanation wording.",
            "No preregistration timing or recruitment verification; no participant identity or recruitment channel inferred.",
            "No evidence here proves native app benefit, stress reduction, clinical effects, retention or benefit of breathing/decoration/health integration.",
            "Old reference 3 remains excluded unless independently verified; this script performs no literature verification.",
        ],
        "privacy": "Aggregate outputs only; no participant IDs, timestamps or free-text responses. No private device data accessed.",
    }
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_text(json.dumps(report, ensure_ascii=False, indent=2, allow_nan=False) + "\n")
    TABLE.parent.mkdir(parents=True, exist_ok=True)
    fields = ["analysis_set", "n", "vp_mean", "mf_mean", "diff_mean_vp_minus_mf", "ci95_low", "ci95_high",
              "paired_t", "df", "p_two_sided_nominal", "cohens_dz", "wilcoxon_statistic", "wilcoxon_p_nominal"]
    with TABLE.open("w", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=fields)
        writer.writeheader()
        for name, result in results.items():
            flat = {field: result[field] for field in fields if field in result}
            flat.update(analysis_set=name, ci95_low=result["diff_ci95"][0], ci95_high=result["diff_ci95"][1],
                        wilcoxon_statistic=result["wilcoxon"]["statistic"],
                        wilcoxon_p_nominal=result["wilcoxon"]["p_two_sided_nominal"])
            writer.writerow(flat)
    print(json.dumps({"json": str(OUTPUT), "table": str(TABLE), "sample_flow": report["sample_flow"],
                      "transparency": results}, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
