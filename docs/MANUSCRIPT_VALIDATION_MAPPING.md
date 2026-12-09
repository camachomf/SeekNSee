# SeekNSee v0.2.5 — Manuscript-to-validation evidence map

**Status:** Working audit; not a claim that all manuscript results have been reproduced.  
**Scope:** Evidence currently available for scientific and technical review of SeekNSee v0.2.5.  
**Source of this mapping:** Repository search output supplied during the audit; locally reported regression and reviewer-fixture execution logs; prior CI pass reported for commit `519f5a6`. This document does **not** independently inspect the manuscript, benchmark data, complete Git history, or current GitHub branch state.

## 1. Verified within the current repository workflow

| Evidence or claim | Evidence location | Observation | Status / interpretation |
| --- | --- | --- | --- |
| Software version `0.2.5` and algorithm identifier `2026-09-enzyme-aware-missed-cleavages-p1prime-1` | `VERSION`, `app/app.R`, `tests/scientific_regression/compare_full_outputs.R`, frozen snapshot | Software and algorithm versions passed the comparison in the supplied execution log. | **Locally reproduced** |
| Baseline functional checks (23 assertions) | `tests/scientific_regression/test_baseline.R` | Earlier local execution and CI reported PASS. | **Reported as executed**, not equivalent to 198 manuscript assertions |
| Edge-case checks (49 assertions) | `tests/scientific_regression/test_edge_cases.R` | Earlier local execution and CI reported PASS. | **Reported as executed** |
| Frozen full-output regression | `tests/scientific_regression/compare_full_outputs.R`, `tests/scientific_regression/v0.2.5_full_outputs.rds` | Four scenarios passed in the latest supplied terminal log. Every captured candidate table, rule trace, target summary, configuration, and seven pre-export workbook tables matched. | **Locally reproduced** |
| Scenario counts | Frozen regression script and snapshot | `reference_trypsin_m1` = 5 candidates / 60 rule rows; `external_trypsinp_m2_allow` = 19 / 228; `external_aspn_m0_strict` = 7 / 84; `external_trypsin_m0_custom` = 8 / 96. Total = **39 candidate instances / 468 rule-evaluation rows**. | **Locally reproduced; synthetic scenarios** |
| Example datasets | `example-data/README.md`, `example-data/verify_fixtures.R`, `example-data/reference.fasta`, `example-data/external_targets.fasta` | Fixture verification reported PASS for both reference and external examples. | **Locally reproduced**; confirm both FASTA files are Git-tracked before reviewer release |
| Dependency reproducibility | `renv.lock`, `docs/ENVIRONMENT.md` | Isolated library restore and version checks were previously reported as successful. | **Previously validated**; repeat from clean clone for final release |
| Automated CI | `.github/workflows/scientific-validation.yml` | GitHub Actions was previously reported green for commit `519f5a6` on `chore/publication-prep`. | **Previously passed for that commit**; verify CI again on the eventual release commit and `main` |

**Important:** 23 + 49 = **72 functional/edge-case assertions**. The four frozen regression scenarios provide separate table-level equivalence checks; they should not be called “four more assertions” or counted as reproduction of the manuscript's 198 assertions.

## 2. Manuscript claims not yet reconciled

| Manuscript-related claim | Minimum evidence required | Current limitation | Decision before submission |
| --- | --- | --- | --- |
| **198 automated assertions** | Original test suite or archived test execution log, exact version/commit, number and definitions of assertions, runnable instructions. | The available 23 + 49 checks do not establish the claimed total; relevant repository documents explicitly say 198 were not independently reproduced. | **Recover evidence or revise the manuscript** to state only verified tests. |
| **Proteome-scale performance/benchmarks** | Input FASTA provenance/version/hash, target selection, parameters, hardware, R and package versions, exact scripts, raw output, timing and memory summaries. | No matching benchmark artifact was identified by the preliminary filename search; this does not prove it does not exist elsewhere. | **Locate and reproduce, or qualify/remove numerical claims**. |
| **Comparisons with PeptideRanger or other software** | Versions, parameters, peptide matching rules, labeled evaluation datasets, metric definitions, analysis scripts, tables/figures and provenance. | The search output mentions missing benchmarking evidence; no original comparative experiment was supplied in this audit. | **Recover exact analysis or limit claims accordingly.** |
| **Measured peptide detectability / DIA or DDA performance** | Experimental datasets, identifiers, labels, statistical evaluation protocol, exclusions and results. | Sequence-based ranking and synthetic regressions do not establish experimental detectability. | **Avoid predictive-performance claims without experimental evidence.** |
| **Windows and Ubuntu bundled releases** | Exact archive for each OS, build recipe, checksum, runtime/library manifests, manual acceptance log and release association. | Local validation documentation distinguishes previously reported bundled releases from reproducible evidence accessible in the repository. | **Attach and audit release artifacts, or phrase platform support conservatively.** |
| **End-to-end user workflow** | Clean-clone walkthrough with synthetic FASTA inputs, screenshots/logs of Shiny run, generated workbook checked against expected outputs. | Fixture equality and noninteractive regressions do not constitute complete Shiny GUI acceptance. | **Perform documented manual reviewer walkthrough.** |
| **Excel worksheet scale** | An explicit scope statement on the 1,048,576-row per-sheet limit and evidence of handling for workloads exceeding it. | A pre-export row-limit safeguard is not yet independently established; implementation has been explicitly deferred. | **Document the limit; do not claim unlimited or complete large-scale XLSX export.** |
| **GPL, copyright, maintainers and citation** | Approved GPL variant, verified rightsholders/permission, `LICENSE`, authors/ORCIDs, `CITATION.cff`, notices, release ownership. | The project has chosen GNU GPL as a direction, but authorization and citation are pending. | **Formal approval required before representing a public license as granted.** |

## 3. Documentation reconciliation needed

The repository search output reveals statements that were written **before** the actual local and GitHub Actions validation:

1. `docs/VALIDATION.md` describes itself as a draft rather than a test-execution report and states that `test_baseline.R` was not executed in its preparation environment. Preserve the historical context if needed, but add a dated **Verified execution status** section documenting subsequent local results and the limits of those results.
2. `docs/REPRODUCIBILITY.md` states that CI is merely proposed and has not run on GitHub. This conflicts with the later reported green CI run on commit `519f5a6`; update the statement to identify the **specific commit and branch tested**, and require a repeat on the release commit.
3. `docs/ARCHITECTURE.md` cites only 23 starter checks as a publication gap. Clarify that 49 edge-case checks and four full-table regression scenarios have since been added, while the **198** claim remains unreconciled.
4. `docs/INSTALL_WINDOWS.md` still calls the source installation instructions a draft without hands-on Windows verification; **keep that warning** until actual Windows evidence exists.
5. `docs/ALGORITHM.md` appropriately distinguishes algorithm specification from proteome-scale/experimental evidence; **retain this qualification**.

**Suggested status paragraph to adapt in `docs/VALIDATION.md`:**

> Subsequent verification of the frozen SeekNSee v0.2.5 baseline has been reported on a local Linux environment and through GitHub Actions. The repository contains 23 baseline assertions, 49 edge-case assertions, and four frozen full-output regression scenarios encompassing 39 candidate instances and 468 rule-evaluation records. The captured tables match the frozen baseline in the supplied local execution log. These checks verify implementation consistency for the tested configurations; they do not independently reproduce the manuscript's 198-assertion total, proteome-scale benchmarks, or experimental peptide detectability. CI results must be reconfirmed for the final release commit.

**Suggested status paragraph to adapt in `docs/REPRODUCIBILITY.md`:**

> The scientific-validation workflow was reported successful on GitHub Actions for commit `519f5a6` of `chore/publication-prep`. Local regression tests were subsequently rerun after adding reviewer documentation and example data, with full-output equality reported. This is not evidence of CI success on an unmerged or later release commit, and it does not replace end-to-end GUI, platform or experimental benchmarking validation.

## 4. Final release audit checklist

- [ ] Check repository status and ensure both example FASTA files are tracked (`git ls-files example-data/`).
- [ ] Run all functional and edge-case suites and four full-output regressions from the intended release commit.
- [ ] Confirm clean installation (`renv::restore()`) from a clean clone.
- [ ] Confirm GitHub Actions succeeds on the intended release commit.
- [ ] Perform and document a reviewer walkthrough in Shiny, including workbook export and expected outputs.
- [ ] Replace stale documentation status statements with accurate, dated evidence statements.
- [ ] Audit each **numerical** manuscript claim against an immutable script, input, result and commit identifier.
- [ ] Recover supporting evidence for 198 assertions/benchmarks, or revise the corresponding manuscript statements.
- [ ] Document limits of export and the restrictions of validated platforms.
- [ ] Resolve institutional approvals and software citation before public licensing or release.

## 5. Provenance and scope of this audit

This map is a **triage artifact**, not a substitute for checking manuscript text, original performance data and GitHub release records. Future updates should add an evidence ID, input hash, run date, software commit, hardware specification and direct file link to each manuscript figure/table. Do not replace the frozen `v0.2.5_full_outputs.rds` snapshot to manufacture agreement.
