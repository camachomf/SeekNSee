# SeekNSee 0.2.5 — Windows and Ubuntu installers

## User-facing installation (after a signed-off build)

### Windows 10/11 x64

Download `SeekNSee-0.2.5-Windows-x64-Setup.exe` from the **official, verified GitHub Release**. Verify its SHA-256 checksum against the published checksum file. Double-click the installer; choose **Install**. Open **SeekNSee** from the Start menu. The application launches a local browser session; keep its launcher window open. The installer includes **R 4.5.0 and the required locked R packages**; do not install R separately. Uninstall from Windows Settings → Apps.

**Unsigned installer warning:** Until an approved code-signing certificate is used, Windows SmartScreen may warn that the publisher is unknown. This is a release-signing gate, not evidence that the installer is malicious. Do not ask users to bypass security warnings for files that have not been independently verified.

### Ubuntu 24.04 LTS x86_64

Download `SeekNSee-0.2.5-Ubuntu24.04-amd64.deb` from the **official, verified GitHub Release**. Verify SHA-256 and install via the graphical software installer, which may ask for your administrator password and internet access to fetch **system libraries**. Find **SeekNSee** in the Applications menu and open it. The package includes **R 4.5.0 and the required locked R packages**; the application does not fetch R packages at startup. Uninstall through the system software manager.

If the Ubuntu graphical installer does not resolve system dependencies correctly, a technical administrator can run `sudo apt install ./SeekNSee-0.2.5-Ubuntu24.04-amd64.deb` in the directory containing the downloaded file.

**Scope:** build targets are Ubuntu 24.04 x86_64 and Windows 10/11 x64. Neither build is claimed validated on other OS versions. macOS is not part of these two deliverables.

## Maintainer-only building — Windows

Build on clean Windows x64 with a **complete R 4.5.0 installation** and an R package library fully matching `renv.lock` (including transitive packages). Install the current Inno Setup compiler (ISCC.exe). In a PowerShell terminal at the repository root, after the source changes have been reviewed and committed:

```powershell
$RHome = & Rscript.exe -e 'cat(R.home())'
$ISCC = 'C:\Program Files (x86)\Inno Setup 6\ISCC.exe' # adjust if version 7
& .\packaging\installers\windows\build_installer.ps1 -SourceRoot . -RHome $RHome -ISCC $ISCC
```

If packages in the currently visible R library do not match the lockfile, restore the validated environment **on that Windows machine** first. The builder intentionally **fails** rather than install the latest CRAN packages or silently change package versions. Output: `dist/windows/release/SeekNSee-0.2.5-Windows-x64-Setup.exe` and `SHA256SUMS.txt`. The Windows builder checks R package versions and runs all three scientific test commands using the **staged runtime** before compiling the installer. It bundles the local R runtime; it never changes the user's global R installation.

## Maintainer-only building — Ubuntu

Build specifically on **Ubuntu 24.04 LTS x86_64** with a complete **R 4.5.0** system installation and packages fully restored from `renv.lock`. From the repository root:

```bash
bash packaging/installers/ubuntu/build_deb.sh
```

Output: `dist/ubuntu/SeekNSee-0.2.5-Ubuntu24.04-amd64.deb` and `SHA256SUMS.txt`. The builder stages a private R runtime, copies each exact locked package, then uses that **bundled runtime** to run the scientific regression suite before creating the `.deb`. The .deb installs under `/opt/seeknsee`, creates a menu entry and wraps the bundled Rscript in `/usr/bin/seeknsee`. System dynamic libraries are resolved through the Ubuntu package manager; they are not all statically bundled.

### GitHub Actions: build without a local Windows machine

Once `.github/workflows/build-installers.yml` is merged, an authorized maintainer opens **Actions → Build SeekNSee installer candidates → Run workflow**. The job attempts both native builds and uploads their files as **private workflow artifacts**. It does **not** open the repository or publish a release. Inspect full build logs and artifact SHA-256 checksums. A passing build job means the packages *compiled*; it does not prove clean-machine installation and GUI usability.

## Release gates: required before publishing or recommending either installer

1. Commit SHA, source version `0.2.5`, and algorithm identifier match the publication baseline. Run all three scientific tests and confirm snapshot integrity.
2. Verify that all versions in `renv.lock` match the bundled runtime libraries **on each platform**; no packages downloaded or modified on first run.
3. On a **fresh Windows 10/11 x64** installation: install, launch, FASTA import, reference and external examples, expected counts, full 7-sheet XLSX export, close/restart, uninstall, and check no writes to global R libraries.
4. Repeat on a **fresh Ubuntu 24.04 x86_64** system, including `apt install ./...`, dependency resolution, double-click menu launch, XLSX, close/restart, uninstall. Run `ldd` on compiled `.so` libraries and bundled R binaries and resolve any `not found` results.
5. Review licenses of **R itself and all bundled R packages and native libraries**, and supply corresponding source and notices as required by their individual licenses; SeekNSee's GPL-3.0-or-later license does not relicense dependencies.
6. Check default installer privileges, executable signatures / publisher identity, virus scanning, artifact SHA-256, and removal behavior. Verify the launcher binds only to `127.0.0.1`.
7. Create a clear release record (builder OS, commit, input R checksum/version, lockfile hash, installer checksum, test logs, person/date). Only then attach reviewed artifacts to the GitHub Release.

**Scientific limitation:** Excel has 1,048,576 rows per worksheet; version 0.2.5 does not explicitly preflight the worksheet row bound. This remains a documented limitation, not a guarantee of lossless export at proteome scale.

**Do not** distribute the human reference proteome or benchmark raw data inside installers without permission and provenance. Synthetic `example-data/` is the reviewer example.

See [PACKAGING.md](PACKAGING.md), [ENVIRONMENT.md](ENVIRONMENT.md), [VALIDATION.md](VALIDATION.md), and the archived commit hash for other gates.

## Dependency and licensing inventory

Each builder also writes `THIRD_PARTY_PACKAGE_INVENTORY.tsv` into the packaged application, derived from the frozen `renv.lock`. This inventory lists declared package licenses and versions. It is **not a complete audit** of dependencies, system libraries, proprietary components, or source distribution obligations. Use [`packaging/installers/RELEASE_ACCEPTANCE_RECORD.md`](../packaging/installers/RELEASE_ACCEPTANCE_RECORD.md) for final maintainer approval.
