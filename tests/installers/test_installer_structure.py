"""Non-native structural checks. These are NOT native installation acceptance tests."""
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[2]
PKG = ROOT / 'packaging' / 'installers'

class InstallerChecks(unittest.TestCase):
    def read(self, rel):
        p = ROOT / rel
        self.assertTrue(p.is_file(), str(p))
        return p.read_text(encoding='utf-8', errors='replace')

    def test_builder_files_present(self):
        for rel in ('windows/build_installer.ps1', 'windows/SeekNSee.iss',
                    'windows/SeekNSee.cmd', 'windows/png_to_ico.ps1',
                    'ubuntu/build_deb.sh', 'ubuntu/seeknsee.desktop',
                    'ubuntu/seeknsee-wrapper.sh', 'common/enumerate_locked_packages.R',
                    'common/verify_runtime.R', 'common/write_dependency_inventory.R'):
            with self.subTest(rel=rel):
                self.assertTrue((PKG / rel).is_file(), rel)

    def test_windows_portable_runtime_and_localhost(self):
        cmd = self.read('packaging/installers/windows/SeekNSee.cmd')
        self.assertIn('runtime\\R', cmd)
        self.assertIn('runtime\\library', cmd)
        self.assertNotIn('install.packages(', cmd)
        self.assertIn('launchers\\start_seeknsee.R', cmd)

    def test_ubuntu_private_runtime(self):
        sh = self.read('packaging/installers/ubuntu/seeknsee-wrapper.sh')
        self.assertIn('R_HOME="$APP/runtime/R"', sh)
        self.assertIn('R_LIBS="$APP/runtime/library"', sh)
        self.assertIn('launchers/start_seeknsee.R', sh)
        self.assertNotIn('sudo apt', sh)

    def test_no_automatic_release(self):
        ci = self.read('.github/workflows/build-installers.yml')
        self.assertIn('workflow_dispatch:', ci)
        self.assertIn('actions/upload-artifact@v4', ci)
        self.assertNotIn('gh release create', ci)
        self.assertNotIn('softprops/action-gh-release', ci)

    def test_scientific_regression_gates(self):
        for f in ('packaging/installers/ubuntu/build_deb.sh',
                  'packaging/installers/windows/build_installer.ps1'):
            txt = self.read(f)
            self.assertIn('compare_full_outputs.R', txt)
            self.assertIn('test_edge_cases.R', txt)
            self.assertIn('test_baseline.R', txt)
            self.assertIn('verify_runtime.R', txt)
            self.assertNotIn('compare_full_outputs.R capture', txt)

    def test_local_binding(self):
        r = self.read('launchers/start_seeknsee.R')
        self.assertIn('host = "127.0.0.1"', r)

if __name__ == '__main__':
    unittest.main()
