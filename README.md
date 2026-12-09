# Swift code coverage on GitHub — demo

[![CI](https://github.com/doc4d/swift-code-coverage-demo/actions/workflows/ci.yml/badge.svg)](https://github.com/doc4d/swift-code-coverage-demo/actions/workflows/ci.yml)
[![coverage](https://img.shields.io/endpoint?url=https://raw.githubusercontent.com/doc4d/swift-code-coverage-demo/badges/coverage.json)](https://github.com/doc4d/swift-code-coverage-demo/blob/badges/coverage-summary.md)

This repository shows the **repository code coverage view** that GitHub added to Code Quality
([changelog, 2026-12-04](https://github.blog/changelog/2026-12-04-repository-code-coverage-view-is-now-in-public-preview/))
on a small Swift package.

The library code under [`Sources/Toolbox`](Sources/Toolbox) is deliberately **not fully tested**
(`StringUtils.snakeCased`, `BankAccount.applyInterest`, the frozen-account paths and some `Temperature.feeling`
branches have no tests), so the coverage view has uncovered lines to show.

## What GitHub's code coverage feature gives you

| Feature | Where to see it |
|---|---|
| **Total line coverage** of the default branch, from the latest uploaded reports. Several reports (one per language or test suite) are merged, and a line covered twice counts once. | **Security and quality** tab → **Code quality** → *Code coverage* card → **View insights** |
| **Coverage history**, a line chart over 14, 30 or 90 days (updated once a day) | same page, *Line coverage over time* |
| **Filters** by `language` and `label`, matching the inputs given to the upload action | same page |
| **Coverage target** set by admins and maintainers. It is display only and does not block merges. | gear icon next to *Total line coverage* |
| **Pull request comment** from `github-code-quality[bot]`: PR coverage against the default branch, plus the files that gained or lost coverage | on every PR |
| **Restrict code coverage** ruleset rule, to require coverage uploads on PRs | Settings → Rules |

> Public preview. It needs **Code Quality** enabled on the repository (Settings → Security → Code quality)
> and is available on GitHub Team and GitHub Enterprise Cloud.

## See it live

- **Repository coverage view:** [Security and quality → Code quality → Standard findings](https://github.com/doc4d/swift-code-coverage-demo/security/quality).
  On the *Code coverage* card, click **View insights** to see total line coverage, history and the coverage target.
- **Pull request comment:** [PR #1](https://github.com/doc4d/swift-code-coverage-demo/pull/1) adds missing tests.
  `github-code-quality[bot]` posts the comparison with `main`:

  | main | demo/more-tests | +/- |
  |---|---|---|
  | 83% | 97% | **+14%** |

  with a per-file breakdown (`BankAccount.swift` 74% → 100%, `StringUtils.swift` 63% → 100%).
- **Per-file report from the last `main` build:** [coverage-summary.md](https://github.com/doc4d/swift-code-coverage-demo/blob/badges/coverage-summary.md)
  (also in each run's job summary).

## How the pipeline works

[`.github/workflows/ci.yml`](.github/workflows/ci.yml):

```mermaid
flowchart LR
  A[build-and-test<br/>ubuntu + macOS<br/>swift build / swift test] --> B[coverage<br/>swift test --enable-code-coverage]
  B --> C[llvm-cov JSON → Cobertura XML<br/>scripts/llvm-cov-to-cobertura.py]
  C --> D[actions/upload-code-coverage@v1<br/>→ GitHub coverage view + PR comment]
  C --> E[job summary + artifact]
  C --> F[badge job<br/>badges branch → shields.io]
```

1. **Build & test** runs on Linux and macOS, in debug and release.
2. **Coverage** runs `swift test --enable-code-coverage`. SwiftPM writes an llvm-cov JSON export
   (`swift test --show-codecov-path` gives its location).
3. GitHub accepts **only Cobertura XML**, so [`scripts/llvm-cov-to-cobertura.py`](scripts/llvm-cov-to-cobertura.py)
   converts the report. It needs no dependencies and gives the same per-line numbers as `llvm-cov show`.
   It also writes a Markdown table for the job summary and a shields.io badge JSON.
4. **`actions/upload-code-coverage@v1`** sends the report to GitHub:

   ```yaml
   permissions:
     contents: read
     code-quality: write   # the only elevated permission needed

   - uses: actions/upload-code-coverage@v1
     with:
       file: coverage/coverage.xml
       language: Swift
       label: code-coverage/swift-test
   ```

   It runs on pushes to `main`, which set the baseline, and on pull requests, which are compared with it.
   Pull requests from forks are skipped, because their token cannot upload.
5. On `main`, the **badge** job pushes `coverage.json` and `coverage-summary.md` to the orphan
   [`badges`](https://github.com/doc4d/swift-code-coverage-demo/tree/badges) branch. The badge above reads that file.
   GitHub's feature has no badge of its own yet.

## Run it locally

```sh
swift test --enable-code-coverage
python3 scripts/llvm-cov-to-cobertura.py "$(swift test --show-codecov-path)" \
  -o coverage/coverage.xml --summary coverage/summary.md
cat coverage/summary.md
```

## Project layout

```
Sources/Toolbox/        MathUtils, StringUtils, Stack, BankAccount, Temperature
Tests/ToolboxTests/     Swift Testing suites (partial on purpose)
scripts/                llvm-cov JSON → Cobertura converter
.github/workflows/      CI: build, test, coverage upload, badge
```
