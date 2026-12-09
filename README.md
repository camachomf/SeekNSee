<img src="app/www/logo.png" alt="SeekNSee logo" align="left" width="150" />

# SeekNSee

**Transparent, traceable peptide candidate prioritization for targeted proteomics.**

[![Version](https://img.shields.io/badge/version-0.2.5-235789)](CHANGELOG.md)
[![R](https://img.shields.io/badge/R-4.5.0%20tested-276DC3?logo=r&logoColor=white)](docs/ENVIRONMENT.md)
[![Interface](https://img.shields.io/badge/interface-R%2FShiny-347AB7)](docs/INSTALL_UBUNTU.md)
[![Scientific CI](https://github.com/camachomf/SeekNSee/actions/workflows/scientific-validation.yml/badge.svg?branch=chore%2Fpublication-prep)](https://github.com/camachomf/SeekNSee/actions/workflows/scientific-validation.yml)
![License review](https://img.shields.io/badge/license-GNU%20GPLv3%20proposed%20%E2%80%93%20approval%20pending-808080)

SeekNSee is a local **R/Shiny application** for *in silico* peptide candidate selection from protein sequences. It integrates enzyme-aware digestion, 12 configurable evaluation rules, reference-proteome specificity assessment, interpretable scoring, and a rule-by-rule audit trail. Results can be inspected in the browser and exported as a seven-sheet Excel workbook.

<br clear="all" />

> **Scientific scope:** SeekNSee applies transparent, sequence-based prioritization rules. Candidate scores do **not** demonstrate experimental peptide detectability, identification, or quantifiability.

## At a glance

| Capability | SeekNSee v0.2.5 |
| :--- | :--- |
| Inputs | Protein FASTA/FAA; reference proteome and selected target proteins |
| Digestion | Nine enzymes; up to two missed cleavages |
| Prioritization | Twelve configurable rules (`ignore`, `apply`, `block`) |
| Traceability | Candidate scores, blocking decisions, per-rule evaluations |
| Interface | Local interactive Shiny application |
| Outputs | Excel workbook with seven sheets, including ranked and blocked peptides |

## Four operational categories

```mermaid
flowchart LR
    D["1 · Data<br/>FASTA and sequence normalization<br/>Protein identifiers and references"]
    S["2 · Scientific core<br/>Enzymatic digestion<br/>Specificity, 12 rules and scoring"]
    P["3 · Presentation<br/>Shiny controls and inspection<br/>Ranked and blocked candidates"]
    V["4 · Distribution & verification<br/>XLSX reporting<br/>Tests, CI and reproducibility"]

    D --> S --> P
    S --> V
    P -.-> V
```

These categories describe the **operational responsibilities** of v0.2.5, not four separately implemented software layers. Modularization into a four-layer code architecture is planned for the future beta series; it is **not part of the v0.2.5 publication baseline**.

## Quick start

**Tested scientific-validation environment:** Ubuntu 24.04 LTS x86_64 and R 4.5.0. Repository access is currently restricted to authorized collaborators.

```bash
git clone git@github.com:camachomf/SeekNSee.git
cd SeekNSee
Rscript -e 'install.packages(c("shiny", "dplyr", "stringr", "writexl"), repos = "https://cloud.r-project.org")'
Rscript -e 'shiny::runApp("app", launch.browser = TRUE)'
```

This quick installation uses available CRAN packages and is **not version-locked**. For restoration of the validated dependency versions from [`renv.lock`](renv.lock), follow [Environment and reproducibility](docs/ENVIRONMENT.md). See also [Ubuntu setup](docs/INSTALL_UBUNTU.md), [Windows setup](docs/INSTALL_WINDOWS.md), and [Troubleshooting](docs/TROUBLESHOOTING.md).

## Run the reviewer example

The [`example-data/`](example-data/README.md) directory provides synthetic FASTA files, a step-by-step Shiny walkthrough, documented parameters, and expected candidate counts matching the frozen regression scenarios. No patient data or experimental spectra are included.

```bash
# Confirm that the example FASTA files match the frozen scientific fixtures
Rscript example-data/verify_fixtures.R

# Launch the graphical application
Rscript -e 'shiny::runApp("app", launch.browser = TRUE)'
```

Two walkthroughs are documented: a **reference-proteome target** (Trypsin, one missed cleavage; five candidate instances) and **external targets** (Trypsin/P, two missed cleavages; 19 candidate instances). Counts include both ranked and blocked candidates. See [Run the reviewer example](example-data/README.md) for the exact interface settings.

## Export and scientific verification

The Excel report contains `Run_summary`, `Rule_configuration`, `Target_proteins`, `Ranked_peptides`, `Rule_trace`, `Blocked_peptides`, and `Rule_definitions`.

The frozen v0.2.5 baseline has **23 functional assertions, 49 edge-case checks, and four full-output regression scenarios**. Tests passed locally, including with dependencies restored into an isolated R library, and through the GitHub Actions scientific-validation workflow.

```bash
Rscript tests/scientific_regression/test_baseline.R
Rscript tests/scientific_regression/test_edge_cases.R
Rscript tests/scientific_regression/compare_full_outputs.R compare
```

**Never run `compare_full_outputs.R capture` during independent verification**: that mode regenerates the scientific snapshot. See [Validation](docs/VALIDATION.md) and [Reproducibility](docs/REPRODUCIBILITY.md) for scope and provenance.

## Documentation

| Guide | Contents |
| :--- | :--- |
| [Algorithm](docs/ALGORITHM.md) and [Rules](docs/RULES.md) | Digestion, specificity, scoring and rule applicability |
| [Architecture](docs/ARCHITECTURE.md) and [Function contracts](docs/FUNCTION_CONTRACTS.md) | Current implementation and function-level behavior |
| [Ubuntu](docs/INSTALL_UBUNTU.md), [Windows](docs/INSTALL_WINDOWS.md), [Environment](docs/ENVIRONMENT.md) | Installation and dependency management |
| [Validation](docs/VALIDATION.md) and [Reproducibility](docs/REPRODUCIBILITY.md) | Scientific tests, frozen outputs and limitations |
| [Packaging](docs/PACKAGING.md) and [Troubleshooting](docs/TROUBLESHOOTING.md) | Distribution status and common issues |
| [Changelog](CHANGELOG.md), [Contributing](CONTRIBUTING.md), [Security](SECURITY.md) | Project maintenance and contribution guidance |

## Current limitations and release status

- Sequence matches against a reference proteome support specificity assessment but do not measure peptide detectability or experimental uniqueness.
- Excel supports at most **1,048,576 rows per worksheet, including the header**. v0.2.5 does not yet implement an explicit row-limit preflight; very long reference-ID lists may be abbreviated in exported cells, with omission counts reported.
- Evidence of full-proteome performance, platform-specific release bundles, and end-to-end manual GUI acceptance requires separate review. The research reference proteome is not bundled with this repository.
- The source repository remains **private** while institutional governance and distribution requirements are finalized. Preparing or merging technical documentation does not authorize public access.

## Authorship, license and distribution

**Authorship and citation:** Individual software authors, contribution roles, copyright holders, maintainer responsibilities, and formal citation metadata are under review. The approved citation will be added as `CITATION.cff`.

**License:** **GNU GPLv3 is the selected licensing direction, pending institutional authorization and confirmation of copyright ownership and third-party obligations.** The final choice between `GPL-3.0-only` and `GPL-3.0-or-later` will be recorded in the approved `LICENSE` file. **No public software license has been granted by this repository at present.**

**Distribution:** Open distribution through **MASteam** and institutionally authorized channels is planned, but not yet enabled. The project will retain its current access restrictions until approval and release review are complete.

For questions and issues, use the repository's [Issues](https://github.com/camachomf/SeekNSee/issues) area if your account has access. Maintainer contact information will be published after approval.
