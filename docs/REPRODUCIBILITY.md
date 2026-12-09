# Reproducibility and scientific regression — SeekNSee v0.2.5

**Status (December 2026):** the scientific baseline, edge-case tests, four frozen regression scenarios, reviewer fixtures, and isolated R dependency restore have been exercised successfully on Linux. A remote GitHub Actions scientific-validation run was reported as successful for commit `519f5a6`. This does **not** establish reproduction of the manuscript's 198 assertions or proteome-scale benchmarks, independent peptide detectability, complete GUI acceptance, or every platform-specific release artifact.

## Provenance of the frozen scientific baseline

- Original source commit: `fff3fc7f2daf714e75dbbe4b6eec8f428e833b1e` (`main` when publication preparation began).
- Original `app/app.R` SHA-256 before comment-only documentation: `3cd007d023e6e0ddd59908a74accb156b709c8693d3dd9e7567694db0b907c27`.
- Software version: `0.2.5`.
- Algorithm identifier: `2026-09-enzyme-aware-missed-cleavages-p1prime-1`.
- Frozen snapshot: `tests/scientific_regression/v0.2.5_full_outputs.rds`.
- Snapshot SHA-256: `689c7b71785f0a42782ec5801f29898799dfac66ccce76b406e1f60faf44c83b`.

The four fixed, small synthetic scenarios are: reference Trypsin with one missed cleavage; external Trypsin/P with two missed cleavages and full-sequence exception policy; external AspN with zero missed cleavages under strict absence; and external Trypsin with zero missed cleavages and custom rule configuration.

In aggregate they yield **39 candidate instances and 468 candidate-rule records (12 per instance)**. Comparison covers every field and row of `candidates`, `rule_trace`, `target_summary`, configuration and the seven pre-export workbook tables. Only the explicitly runtime-specific `R version` and `Run date/time` fields in `Run_summary` are normalized.

## R environment and dependency management

The documented Linux reference environment includes:

| Component | Recorded version |
| --- | --- |
| R | 4.5.0 |
| shiny | 1.14.0 |
| dplyr | 1.2.1 |
| stringr | 1.6.0 |
| writexl | 1.5.4 |

`renv.lock` is present and version-controlled. Its contents have been parsed, and an isolated restore of the project dependency environment was performed and used to execute the scientific tests. This supersedes the earlier documentation statement that transitive dependencies had not yet been locked. Other operating systems and redistributable bundled builds require their own evidence.

To restore dependencies from a clean checkout, use an R installation appropriate for the lockfile and inspect the proposed package changes before proceeding:

```bash
Rscript -e 'install.packages("renv", repos="https://cloud.r-project.org")'
Rscript -e 'renv::restore(project = ".", prompt = TRUE)'
```

This operation manages packages for the target project environment; perform it in a clean clone when validating the release rather than replacing an unrelated working environment.

## Repeat the available checks

From the repository root:

```bash
Rscript -e 'invisible(parse(file="app/app.R")); cat("PASS syntax\n")'
Rscript tests/scientific_regression/test_baseline.R
Rscript tests/scientific_regression/test_edge_cases.R
Rscript tests/scientific_regression/compare_full_outputs.R compare
Rscript example-data/verify_fixtures.R
sha256sum tests/scientific_regression/v0.2.5_full_outputs.rds
```

The local evidence covers **23 functional assertions**, **49 edge-case assertions**, and **four independent full-output regression scenarios**. The reviewer fixtures were also checked against the frozen baseline. These categories should be reported separately, rather than summed into a claim of 198 assertions.

**Never run** `compare_full_outputs.R capture` on a modified implementation to make comparisons pass. The baseline snapshot is deliberately frozen and must only be changed through a separately reviewed baseline-update procedure.

For comment-only edits to `app/app.R`, an additional syntax-tree comparison can demonstrate that the executable R expressions remain unchanged:

```bash
git show fff3fc7:app/app.R > /tmp/seeknsee_original_app.R
Rscript -e 'stopifnot(identical(parse("/tmp/seeknsee_original_app.R", keep.source=FALSE), parse("app/app.R", keep.source=FALSE))); cat("PASS executable expressions unchanged\n")'
```

This comparison does **not** apply to subsequent modularization; refactoring requires independent equivalence tests and review.

## GitHub Actions evidence

The repository includes `.github/workflows/scientific-validation.yml`, which runs the scientific validation on Linux. A successful GitHub Actions execution was reported for commit **`519f5a6`** on Ubuntu 24.04. This is historical evidence for that commit, **not** a guarantee that branches `docs/jpr-reviewer-example-v025`, any subsequent documentation change, or the eventual `main` release candidate already passed CI. The exact run URL and final-release SHA should be archived during release preparation.

## Verified vs. not yet verified

| Domain | Evidence status |
| --- | --- |
| Linux functional/edge-case tests | Passed locally: 23 + 49 assertions. |
| Four frozen scientific regressions | Passed locally; 39 candidates and 468 rule rows compared. |
| Reviewer fixture consistency | Passed locally against frozen baseline. |
| Dependency restoration | `renv.lock` present; isolated restore exercised. |
| Remote Linux CI | Successful run reported for `519f5a6`; final-commit rerun pending. |
| 198 assertions and proteome-scale paper benchmarks | Original scripts/logs/datasets not yet independently reproduced. |
| Experimental peptide detectability | Not established by rule-based prioritization or these tests. |
| Shiny GUI end-to-end acceptance | Requires a separately recorded reviewer walkthrough. |
| Windows, Ubuntu bundled distributions; macOS | Binary artifacts, checksums and platform acceptance evidence require release review; a Linux source-code CI run does not certify installers. |
| Very large XLSX exports | Worksheet row preflight is not yet implemented; limitation documented and code change deferred. |

## Scientific and release limitations

- Matching the frozen outputs verifies internal **software equivalence in four synthetic settings**, not predictive performance in experimental DIA/DDA measurements.
- The default Excel report contains seven sheets; the current preflight protects against oversized cell text but does not explicitly check Excel's **1,048,576-row worksheet limit**, and no lossless alternative large-scale export is currently documented. Avoid unlimited-scale export claims.
- The reviewed reference proteome and manuscript-scale benchmark datasets are not included in this repository. Any performance claims require separately pinned, accessible provenance, scripts, and results.
- Public distribution depends on approval of copyright ownership, GNU GPL variant, authorship/citation metadata, third-party notices, and release access policy.

## Release gate

Before tagging a public scientific release, record the exact commit, passing CI run, frozen snapshot integrity, tested source-installation and reviewer experience, platform evidence for any distributed binaries, agreed license and citation metadata, and the precise match between the manuscript and reproducible results. Do not substitute the 72 currently documented functional/edge-case assertions for the manuscript's historical 198-assertion claim without explicitly revising the manuscript.

See [VALIDATION.md](VALIDATION.md) for the evidence hierarchy, status of outstanding claims, and a test-execution record template.
