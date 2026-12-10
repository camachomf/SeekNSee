# SeekNSee v0.2.5 — reviewer example

This directory contains **synthetic protein sequences**, not clinical data or an experimental detectability benchmark. The sequences are identical to those used in `tests/scientific_regression/compare_full_outputs.R` and the frozen v0.2.5 scientific regression snapshot.

## Contents

| File | Contents |
| --- | --- |
| [`reference.fasta`](reference.fasta) | Four synthetic FASTA entries, including a canonical/isoform-style pair. |
| [`external_targets.fasta`](external_targets.fasta) | Three synthetic external targets. |
| [`verify_fixtures.R`](verify_fixtures.R) | Checks exact fixture equivalence with the frozen scientific snapshot (does not run the Shiny UI). |

## 1. Launch SeekNSee

From the **repository root** (R 4.5.0; dependencies restored per [`docs/ENVIRONMENT.md`](../docs/ENVIRONMENT.md)):

```bash
Rscript -e 'shiny::runApp("app", launch.browser = TRUE)'
```

The application runs locally in a web browser. The following walkthrough uses unchanged v0.2.5 behavior and the original default rule settings.

## 2. Example A — target selected from the reference proteome

1. Under **Selection**, upload `example-data/reference.fasta` as **Reference proteome FASTA/FAA**.
2. Choose **Reference proteome** under **Target source**.
3. In **Search target protein**, search for `P00001` and choose the canonical synthetic entry (`SYNTH_A`, rather than the isoform entry).
4. Set **Enzyme** to `Trypsin` and **Maximum missed cleavages** to `1`.
5. Keep all rules at their defaults and click **Verify**.
6. Inspect the **Peptides** tab, then click **Download Excel**.

The corresponding **noninteractive regression scenario**, `reference_trypsin_m1`, evaluates **5 candidate instances**, each with **12 rule-trace evaluations** (60 total). This is a control for evaluating the run, **not** a claim that five peptides will appear in the ranked-only table: blocked candidates are reported separately. Date/time and local R-version metadata can vary.

## 3. Example B — all external targets

1. Upload `example-data/reference.fasta` as the **Reference proteome FASTA/FAA**.
2. Choose **External target FASTA** under **Target source**; upload `example-data/external_targets.fasta`.
3. Under **Process**, select **All uploaded targets**.
4. Choose **Allow sequence-identical reference entries** as the **Reference specificity policy**.
5. Set **Enzyme** to `Trypsin/P` and **Maximum missed cleavages** to `2`.
6. Keep default rules, click **Verify**, inspect results, and click **Download Excel**.

The corresponding `external_trypsinp_m2_allow` regression scenario evaluates **19 candidate instances** and **228 rule-trace evaluations**. Counts include retained *and* blocked candidates.

## 4. What to inspect in the exported XLSX

The workbook should contain all seven sheets: `Run_summary`, `Rule_configuration`, `Target_proteins`, `Ranked_peptides`, `Rule_trace`, `Blocked_peptides`, and `Rule_definitions`.

- `Run_summary`: reference/target source, enzyme, parameters and overall accounting.
- `Rule_configuration`: effective `ignore` / `apply` / `block` settings.
- `Ranked_peptides` and `Blocked_peptides`: distinct candidate statuses.
- `Rule_trace`: twelve evaluated rules per candidate, including nonapplicable and blocked cases.

**Important:** SeekNSee prioritizes peptide candidates using transparent sequence-based rules. Neither these examples nor the regression assertions establish experimental detectability. For full-proteome runs, Excel's worksheet limit of **1,048,576 rows including the header** remains a known limitation of v0.2.5.

## 5. Validate example fixtures and scientific outputs

From the repository root:

```bash
Rscript example-data/verify_fixtures.R
Rscript tests/scientific_regression/test_baseline.R
Rscript tests/scientific_regression/test_edge_cases.R
Rscript tests/scientific_regression/compare_full_outputs.R compare
```

`verify_fixtures.R` checks that the example data exactly match the frozen fixtures. The existing regression suite separately reproduces the scientific tables. **Never run `compare_full_outputs.R capture` during reviewer verification.**

## Troubleshooting

See [`docs/TROUBLESHOOTING.md`](../docs/TROUBLESHOOTING.md) or open a GitHub Issue when permitted. Bundled distribution, licensing and citation metadata are governed separately from this reviewer example.
