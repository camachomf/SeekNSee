# SeekNSee — packaging and release evidence (v0.2.5)

This document distinguishes source code, build recipes, binary artifacts, and acceptance evidence. Scientific regression equivalence does not by itself establish installer compatibility.

## Packaging targets

| Platform | Build recipe | Publication status |
| --- | --- | --- |
| Windows 10/11 x64 | `packaging/installers/windows/build_installer.ps1` with Inno Setup | **Buildable candidate**; requires native `.exe` build and clean-Windows acceptance |
| Ubuntu 24.04 LTS x86_64 | `packaging/installers/ubuntu/build_deb.sh` and `dpkg-deb` | **Buildable candidate**; requires native `.deb` build and clean-Ubuntu acceptance |
| macOS Apple Silicon | Source launcher only (separate effort) | Not part of this installer release |

Earlier project documentation reported accepted Windows and Ubuntu bundled distributions. Their original binary checksums and platform-acceptance logs have **not been independently inspected in this packaging contribution**. New build scripts and artifacts must not be represented as the same frozen binaries without evidence.

## Build strategy

Both new recipes package an application-private R 4.5.0 runtime, the exact packages in `renv.lock`, the unchanged Shiny application, reviewer examples, tests, licensing, and citation metadata. They require a verified, clean source checkout. Builds reject missing packages and version mismatches; they do not upgrade dependencies silently.

- Windows: Inno Setup per-user `.exe`, Start-menu shortcut, uninstall. Bundled R works independently of any system R installation; native validation is necessary.
- Ubuntu: `.deb` installs private R under `/opt/seeknsee` and adds menu entry and `/usr/bin/seeknsee`. The package uses system shared libraries declared as dependencies and must be checked on a fresh Ubuntu 24.04 environment.
- Both: launch the Shiny application on `127.0.0.1`; browser use does not require technical commands.

See [INSTALLERS.md](INSTALLERS.md) for user steps, build instructions, manual GitHub Actions builds, and distribution gates. Detailed cross-platform evidence belongs in [`packaging/installers/RELEASE_ACCEPTANCE_RECORD.md`](../packaging/installers/RELEASE_ACCEPTANCE_RECORD.md).

## Release approval requirements

1. Record source Git SHA and algorithm ID, dependency-lock checksum, input R version and platform.
2. Verify binary SHA-256 and attach full install/launch/FASTA/XLSX/uninstall acceptance logs on fresh Windows and Ubuntu systems.
3. Check native third-party libraries and source-code distribution/notice obligations, including those of bundled R and R packages.
4. Confirm that official binary releases and platform tags correspond to the validated source and the version used in the manuscript.
5. Ensure no unauthorized research reference FASTA or experimental raw data is packaged.
6. Obtain maintainer review and institutionally authorized distribution approval.

## Known scientific limitation

Excel has at most 1,048,576 rows per worksheet. SeekNSee v0.2.5 does not explicitly guard this limit; the application must not be described as supporting arbitrarily large `.xlsx` exports. Scientific regression tests do not demonstrate peptide detectability or complete proteome-scale benchmark reproduction.
