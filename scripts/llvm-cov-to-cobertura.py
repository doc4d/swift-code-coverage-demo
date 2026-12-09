#!/usr/bin/env python3
"""Convert the llvm-cov JSON export produced by `swift test --enable-code-coverage`
into a Cobertura XML report (the format GitHub's code coverage view expects).

Usage:
    scripts/llvm-cov-to-cobertura.py <codecov.json> -o coverage.xml \
        [--source-dir Sources] [--summary summary.md] [--badge badge.json]

Line coverage is derived from llvm-cov "segments" with the same algorithm llvm-cov
uses for its own line view (LineCoverageStats), so the numbers match `llvm-cov report`.
"""
import argparse
import json
import os
import sys
import time
import xml.etree.ElementTree as ET


def line_hits(segments):
    """Return {line_number: execution_count} for every executable line."""
    # segment = [line, col, count, has_count, is_region_entry, (is_gap_region)]
    by_line = {}
    for seg in segments:
        by_line.setdefault(seg[0], []).append(seg)
    if not segments:
        return {}

    result = {}
    wrapped = None
    first, last = segments[0][0], segments[-1][0]
    for line in range(first, last + 1):
        line_segs = by_line.get(line, [])

        def is_start_of_region(s):
            gap = s[5] if len(s) > 5 else False
            return (not gap) and s[3] and s[4]

        min_region_count = sum(1 for s in line_segs if is_start_of_region(s))
        start_of_skipped = bool(line_segs) and not line_segs[0][3] and line_segs[0][4]
        mapped = (not start_of_skipped) and ((wrapped is not None and wrapped[3]) or min_region_count > 0)
        if mapped:
            count = wrapped[2] if wrapped is not None else 0
            for s in line_segs:
                if is_start_of_region(s):
                    count = max(count, s[2])
            result[line] = count
        if line_segs:
            wrapped = line_segs[-1]
    return result


def rate(covered, total):
    return covered / total if total else 1.0


def main():
    p = argparse.ArgumentParser()
    p.add_argument("json")
    p.add_argument("-o", "--output", default="coverage.xml")
    p.add_argument("--source-dir", default="Sources")
    p.add_argument("--summary")
    p.add_argument("--badge")
    args = p.parse_args()

    root = os.getcwd()
    src_prefix = os.path.join(root, args.source_dir) + os.sep
    with open(args.json) as f:
        data = json.load(f)

    files = []
    for entry in data["data"][0]["files"]:
        path = os.path.realpath(entry["filename"])
        if not path.startswith(os.path.realpath(src_prefix)):
            continue  # skip tests, generated code, dependencies
        rel = os.path.relpath(path, root)
        files.append((rel, line_hits(entry["segments"])))
    files.sort()

    if not files:
        sys.exit(f"no files under {args.source_dir}/ found in {args.json}")

    total_valid = sum(len(h) for _, h in files)
    total_covered = sum(1 for _, h in files for c in h.values() if c > 0)

    cov = ET.Element("coverage", {
        "line-rate": f"{rate(total_covered, total_valid):.4f}",
        "branch-rate": "0", "lines-covered": str(total_covered),
        "lines-valid": str(total_valid), "branches-covered": "0", "branches-valid": "0",
        "complexity": "0", "version": "1.9", "timestamp": str(int(time.time())),
    })
    ET.SubElement(ET.SubElement(cov, "sources"), "source").text = "."
    packages = ET.SubElement(cov, "packages")

    by_pkg = {}
    for rel, hits in files:
        by_pkg.setdefault(os.path.dirname(rel), []).append((rel, hits))
    for pkg_name, pkg_files in sorted(by_pkg.items()):
        pv = sum(len(h) for _, h in pkg_files)
        pc = sum(1 for _, h in pkg_files for c in h.values() if c > 0)
        pkg = ET.SubElement(packages, "package", {
            "name": pkg_name.replace(os.sep, "."), "line-rate": f"{rate(pc, pv):.4f}",
            "branch-rate": "0", "complexity": "0"})
        classes = ET.SubElement(pkg, "classes")
        for rel, hits in pkg_files:
            fc = sum(1 for c in hits.values() if c > 0)
            cls = ET.SubElement(classes, "class", {
                "name": os.path.splitext(os.path.basename(rel))[0], "filename": rel,
                "line-rate": f"{rate(fc, len(hits)):.4f}", "branch-rate": "0", "complexity": "0"})
            ET.SubElement(cls, "methods")
            lines = ET.SubElement(cls, "lines")
            for n in sorted(hits):
                ET.SubElement(lines, "line", {"number": str(n), "hits": str(hits[n]), "branch": "false"})

    ET.indent(cov)
    with open(args.output, "wb") as f:
        f.write(b'<?xml version="1.0" ?>\n<!DOCTYPE coverage SYSTEM "http://cobertura.sourceforge.net/xml/coverage-04.dtd">\n')
        ET.ElementTree(cov).write(f, encoding="utf-8")

    pct = 100 * rate(total_covered, total_valid)
    print(f"Line coverage: {pct:.2f}% ({total_covered}/{total_valid}) -> {args.output}")

    if args.summary:
        with open(args.summary, "w") as f:
            f.write(f"## Code coverage: {pct:.2f}%\n\n")
            f.write("| File | Lines | Covered | Coverage |\n|---|---:|---:|---:|\n")
            for rel, hits in files:
                fc = sum(1 for c in hits.values() if c > 0)
                f.write(f"| `{rel}` | {len(hits)} | {fc} | {100 * rate(fc, len(hits)):.1f}% |\n")
            f.write(f"| **Total** | **{total_valid}** | **{total_covered}** | **{pct:.2f}%** |\n")

    if args.badge:
        color = "brightgreen" if pct >= 90 else "green" if pct >= 80 else "yellow" if pct >= 70 else "orange" if pct >= 50 else "red"
        with open(args.badge, "w") as f:
            json.dump({"schemaVersion": 1, "label": "coverage", "message": f"{pct:.1f}%", "color": color}, f)


if __name__ == "__main__":
    main()
