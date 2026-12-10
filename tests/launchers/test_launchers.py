#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Offline source-launcher smoke checks (no R runtime or network needed).

Checks POSIX wrapper path handling with a fake Rscript and Ubuntu desktop registration.
These are not native Windows/macOS or actual Shiny runtime acceptance tests.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import tempfile
from pathlib import Path

SOURCE_ROOT = Path(__file__).resolve().parents[2]


def check(cond: bool, reason: str) -> None:
    if not cond:
        raise AssertionError(reason)
    print("PASS", reason)


def test() -> None:
    with tempfile.TemporaryDirectory(prefix="SeekNSee test ") as temp:
        workspace = Path(temp)
        repo = workspace / "project with spaces"
        launchers = repo / "launchers"
        shutil.copytree(SOURCE_ROOT / "launchers", launchers)
        (repo / "app" / "www").mkdir(parents=True)
        (repo / "app" / "app.R").write_text("# synthetic test placeholder\n")
        (repo / "app" / "www" / "logo.png").write_bytes(b"fake-image")
        fake_bin = workspace / "fake-bin"
        fake_bin.mkdir()
        fake_rscript = fake_bin / "Rscript"
        fake_rscript.write_text(
            '#!/bin/sh\n'
            'printf "RUNNER_CWD=%s\\n" "$PWD"\n'
            'printf "RUNNER_ARG=%s\\n" "$1"\n'
        )
        fake_rscript.chmod(0o755)
        env = os.environ.copy()
        env["PATH"] = f"{fake_bin}{os.pathsep}{env['PATH']}"
        env["HOME"] = str(workspace / "fake home")
        (workspace / "fake home").mkdir()

        for filename in ("SeekNSee-Ubuntu.sh", "SeekNSee-macOS.command"):
            script = launchers / filename
            p = subprocess.run(["bash", str(script)], cwd=workspace, env=env,
                               capture_output=True, text=True, check=False)
            check(p.returncode == 0, f"{filename}: exits successfully with stub Rscript")
            check(f"RUNNER_CWD={repo}" in p.stdout,
                  f"{filename}: resolves repository path containing spaces")
            check(f"RUNNER_ARG={launchers / 'start_seeknsee.R'}" in p.stdout,
                  f"{filename}: invokes shared R bootstrap")

        p = subprocess.run(["bash", str(launchers / "install-ubuntu-desktop.sh")],
                           cwd=workspace, env=env, capture_output=True, text=True)
        check(p.returncode == 0, "Ubuntu desktop registration exits successfully")
        desktop_file = Path(env["HOME"]) / ".local/share/applications/seeknsee.desktop"
        desktop = desktop_file.read_text()
        check('Name=SeekNSee' in desktop, "Ubuntu menu item has a visible name")
        check(str(launchers / "SeekNSee-Ubuntu.sh") in desktop,
              "Ubuntu desktop launcher targets the source checkout")
        check("Terminal=true" in desktop, "Ubuntu menu launch retains diagnostics")

        mac_source = (launchers / "SeekNSee-macOS.command").read_text()
        check('"$RSCRIPT" "$HERE/setup_dependencies.R" --install-missing-from-cran' in mac_source,
              "macOS dependency setup reuses discovered Rscript executable")

        win = (launchers / "SeekNSee-Windows.cmd").read_text()
        check("%~dp0.." in win and "Rscript.exe" in win,
              "Windows CMD includes relative repository root and Rscript lookup")
        check("IdentityAgent" not in win, "Windows launcher does not depend on SSH")


if __name__ == "__main__":
    test()
    print("PASS source-launcher static/mock tests; native OS tests still required")
