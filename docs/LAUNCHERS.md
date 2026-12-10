# SeekNSee v0.2.5 — launchers for Ubuntu, Windows and macOS

The source launchers start the **same** `app/app.R` implementation. They do not alter digestion, rule evaluation, candidate scores, scientific regression snapshots or Excel output. The application runs locally and binds to `127.0.0.1` only. A browser opens automatically.

## Requirements (all platforms)

- A complete SeekNSee checkout or extracted release archive containing both `app/` and `launchers/`.
- R installed on the user's computer. R 4.5.0 is the documented scientific-validation environment; other versions must be tested before being described as validated.
- R packages `shiny`, `dplyr`, `stringr`, and `writexl` installed. For exact validated dependency versions, follow [`docs/ENVIRONMENT.md`](ENVIRONMENT.md) and use `renv.lock` rather than an unpinned CRAN installation.
- A graphical desktop session and a browser. R and package installation may need internet access and OS-specific system dependencies.

**The source launchers are not standalone installers and do not bundle R or packages.** Existing bundled Windows/Ubuntu distributions, if released, require their own build and acceptance evidence.

## Windows 10/11 x64

1. Install a compatible R release from https://cran.r-project.org/bin/windows/base/ if needed.
2. Install the four R packages one time, following the setup instructions below.
3. In File Explorer, open the SeekNSee folder, then `launchers/`, and double-click **`SeekNSee-Windows.cmd`**.
4. Keep the command window open while using SeekNSee in your browser. Closing it stops the server.

The launcher tries to find `Rscript.exe` in PATH, the normal R Windows registry location, and `%ProgramFiles%\\R\\R-*`. It does not change the Windows registry or require administrator privileges.

## macOS (Apple Silicon and Intel)

1. Install a compatible R release from https://cran.r-project.org/bin/macosx/ if needed.
2. Install the four R packages one time.
3. In Finder, open `launchers/` and double-click **`SeekNSee-macOS.command`**.
4. Keep the Terminal window open while the browser application is running.

If the file is not executable after downloading/unzipping, run this one-time command from the repository root:

```bash
chmod +x launchers/SeekNSee-macOS.command
```

macOS may require you to explicitly approve opening a downloaded command file. Only do so for a verified copy from the official repository. These scripts are not a signed or notarized `.app` bundle. **Native macOS validation remains pending** until tested on representative hardware.

## Ubuntu 24.04 LTS x86_64

1. Install a compatible R release (and the four R packages) if needed.
2. In the terminal, from the repository root, run the one-time desktop registration:

```bash
bash launchers/install-ubuntu-desktop.sh
```

3. Open the Ubuntu **Applications** menu, search for **SeekNSee**, and click the icon. This launches the application without typing commands each time.
4. Keep the Terminal window open while using the browser interface.

For troubleshooting or a one-off launch, run `bash launchers/SeekNSee-Ubuntu.sh` from the repository root. The desktop registration saves an absolute path; rerun the installer if the SeekNSee folder is moved.

## Missing R packages — one-time installation

If required R packages are missing, the launcher explains what is missing and **asks permission before installing them from CRAN**. Installation requires internet access and may require system development libraries. It never downloads packages without consent. To install missing dependencies manually, run from the repository root:

```bash
Rscript launchers/setup_dependencies.R --install-missing-from-cran
```

On Windows, open R or RStudio and run:

```r
install.packages(c("shiny", "dplyr", "stringr", "writexl"), repos = "https://cloud.r-project.org")
```

The CRAN helper installs currently available versions and is **not** the version-locked scientific validation environment. For publication reproduction, follow [`docs/ENVIRONMENT.md`](ENVIRONMENT.md).

## Support and manual acceptance checks

For each supported OS, verify on a fresh machine: R detection, missing-package message, browser launch, FASTA upload, Trypsin reference example (5 candidates), Trypsin/P external example (19 candidates), seven-sheet XLSX export, close/restart behavior, and error messages. Record R version, packages, OS, Git SHA, screenshots and test outcomes. These launchers are not yet cross-platform validated merely because their files are present.

See [`example-data/README.md`](../example-data/README.md) for the validated synthetic examples, and [`docs/TROUBLESHOOTING.md`](TROUBLESHOOTING.md) for further assistance.
