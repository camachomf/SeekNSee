# SeekNSee verification and scientific regression (v0.2.5)

> **Status — evidence-backed technical documentation (December 2026).** The v0.2.5 baseline and edge-case tests, four frozen full-output regression scenarios, and reviewer-fixture checks have passed locally. A scientific-validation GitHub Actions run was reported as successful for commit `519f5a6` on Linux. This document is **not** evidence that the manuscript's historical 198 assertions, proteome-scale benchmarks, experimental peptide detectability, or all release platforms have been independently reproduced.

## Evidence levels and scope

Different kinds of verification address different questions; they must not be treated as interchangeable:

1. **Functional and edge-case assertions:** selected FASTA validation, enzymatic digestion, coordinates, missed-cleavage behavior, rule states, scoring, and specificity cases.
2. **Frozen scientific regression:** complete comparisons of candidate, trace, target-summary, configuration, and pre-export workbook tables against the unchanged v0.2.5 scientific reference.
3. **Integration, interface, and export:** application startup, user interactions, file generation and integrity, and output-format constraints; these require separate end-to-end evidence.
4. **Manuscript-scale reproduction:** complete input datasets, exact processing settings, benchmark and evaluation scripts, results, and provenance necessary to reproduce quantitative claims.

## Verification already performed

| Evidence | Executable / artifact | Recorded outcome | Boundary of the claim |
| --- | --- | --- | --- |
| Baseline functional tests | `tests/scientific_regression/test_baseline.R` | 23 assertions passed locally | Does not represent the manuscript's 198 assertions. |
| Edge-case tests | `tests/scientific_regression/test_edge_cases.R` | 49 assertions passed locally | Not exhaustive across all supported input combinations. |
| Full-output scientific regression | `tests/scientific_regression/compare_full_outputs.R compare` | Four frozen scenarios passed; all compared fields and rows matched | Small synthetic cases; not a performance benchmark. |
| Reviewer-fixture verification | `example-data/verify_fixtures.R` | Reference and external fixtures matched the baseline; four scenario counts verified | Not an experimental detectability validation. |
| Reproducible R environment | `renv.lock` | Lockfile parsed; dependencies restored and tests exercised in an isolated R library | This does not establish cross-platform installer reproducibility. |
| Linux GitHub Actions CI | `.github/workflows/scientific-validation.yml` | Successful execution reported for commit `519f5a6` | Does not automatically certify later commits or a merged `main`. |

The four frozen scenarios contain **39 candidate instances** and **468 candidate-rule records**:

| Scenario | Candidate instances | Rule-trace records |
| --- | ---: | ---: |
| `reference_trypsin_m1` | 5 | 60 |
| `external_trypsinp_m2_allow` | 19 | 228 |
| `external_aspn_m0_strict` | 7 | 84 |
| `external_trypsin_m0_custom` | 8 | 96 |
| **Total** | **39** | **468** |

For each scenario, the full-output comparison checks candidate records, rule-trace rows, target summaries, run configuration, and all seven pre-export workbook tables. Only the declared runtime-dependent `R version` and `Run date/time` fields in `Run_summary` are normalized. The frozen snapshot must not be recreated just to make a failed comparison pass.

## Candidate accounting identities

The application implements `validate_internal_identities()` to check:

- `candidate_count = retained_count + blocked_count`.
- `Rule_trace` contains `candidate_count × 12` rows.
- Each candidate instance has 12 rule rows.
- `peptide_score = 12 + sum(rule_score)`.

These invariants are useful internal checks, but are not independent evidence of proteome-scale performance or experimental peptide observation.

## Run the available local checks

Run from the repository root with an appropriate R environment:

```bash
Rscript -e 'invisible(parse(file="app/app.R")); cat("PASS syntax\n")'
Rscript tests/scientific_regression/test_baseline.R
Rscript tests/scientific_regression/test_edge_cases.R
Rscript tests/scientific_regression/compare_full_outputs.R compare
Rscript example-data/verify_fixtures.R
sha256sum tests/scientific_regression/v0.2.5_full_outputs.rds
```

The frozen snapshot SHA-256 is:

```text
689c7b71785f0a42782ec5801f29898799dfac66ccce76b406e1f60faf44c83b
```

Do **not** run `compare_full_outputs.R capture` as a routine validation action. For environment versions and the original baseline source provenance, see [REPRODUCIBILITY.md](REPRODUCIBILITY.md).

## Evidence still required for manuscript or release claims

| Requirement | Current status / next evidence needed |
| --- | --- |
| Manuscript's **198 assertions** | **Not independently reproduced.** Locate the original test harness and logs, or revise the manuscript to cite the currently reproducible 23 + 49 assertions and four distinct full-output scenarios. Do not add the scenario count to the assertion total. |
| Proteome-scale benchmarks and comparative metrics | **Not independently reproduced.** Archive the reference FASTA provenance, dataset versions, filters, PeptideRanger version/settings if compared, benchmark scripts, raw logs, plots, and outputs. |
| End-to-end Shiny acceptance | **Pending distinct evidence.** Execute and record the reviewer walkthrough through the actual GUI and capture representative outputs. |
| Excel large-workbook behavior | **Known documented limitation; remediation deferred.** The current code checks cell-character limits but does not explicitly preflight the 1,048,576-row worksheet limit. Do not claim lossless unlimited-scale XLSX export. |
| Platform distributions | **Evidence pending in repository.** Preserve build logs, clean-machine acceptance results, checksums, and distributable archives for platforms claimed to be supported. |
| Final CI and release | **Pending for final commit.** Confirm a successful workflow on the exact release candidate/merged branch; record its URL and Git SHA. |
| Licensing, authorship and citation | **Recorded for the v0.2.5 release.** The institutional decision to use `GPL-3.0-or-later` is reflected in `LICENSE`. Software authorship and citation metadata are documented in `AUTHORS.md` and `CITATION.cff`. Copyright attribution and third-party licensing remain subject to final distribution-artifact review. |

The Excel improvement is intentionally deferred from the current documentation-only work; its limitation must remain visible in the manuscript and the software documentation.

## Verification record template

| Field | Record for each acceptance run |
| --- | --- |
| Git commit / branch | Exact tested SHA and branch |
| Software / algorithm versions | `0.2.5` / `2026-09-enzyme-aware-missed-cleavages-p1prime-1` |
| Input SHA-256 and snapshot SHA-256 | Record separately |
| R / operating system / lockfile | Versions, platform and `renv.lock` hash |
| Executed commands | Commands above or identified CI workflow |
| Actual assertions / regression scenarios | Record counts separately |
| Failures / skips | Explicit values |
| CI run URL and outcome | Link to the run for the exact commit |
| Maintainer review | Name/date after approval |

## Release acceptance principle

Preserve candidate instances, coordinates, applicability, scores, retention/blocking decisions, trace order, and metadata for identical input data, settings, and algorithm identifiers. Any approved behavioral change must be reviewed, tested, and explicitly versioned. Functional checks are not a substitute for manuscript reproduction or independent experimental validation.
