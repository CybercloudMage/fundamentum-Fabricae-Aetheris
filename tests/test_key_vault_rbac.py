"""Exercise RBAC polling without Azure credentials or real delays."""
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

WAITER = Path(__file__).resolve().parents[1] / "scripts" / "wait-for-key-vault-rbac.sh"


class RbacReadinessTests(unittest.TestCase):
    def run_waiter(self, mode):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            az = root / "az"
            az.write_text("""#!/usr/bin/env bash
set -eu
[[ "$*" == "keyvault key list --vault-name kvtest --maxresults 1 --only-show-errors --output none" ]]
count=0
if [[ -f "$TEST_STATE" ]]; then read -r count < "$TEST_STATE"; fi
count=$((count + 1))
printf '%s\\n' "$count" > "$TEST_STATE"
case "$TEST_MODE" in
  ready) exit 0 ;;
  delayed) if (( count >= 3 )); then exit 0; fi ;;
  denied) printf 'ForbiddenByFirewall\\n' >&2; exit 1 ;;
  login) printf 'Please run az login\\n' >&2; exit 1 ;;
esac
printf 'ForbiddenByRbac\\n' >&2
exit 1
""")
            az.chmod(0o755)
            sleeper = root / "sleep"
            sleeper.write_text('#!/usr/bin/env bash\nprintf "sleep\\n" >> "$TEST_SLEEPS"\n')
            sleeper.chmod(0o755)
            environment = {
                **os.environ,
                "PATH": f"{root}{os.pathsep}{os.environ['PATH']}",
                "KEY_VAULT_NAME": "kvtest",
                "TEST_STATE": str(root / "attempts"),
                "TEST_SLEEPS": str(root / "sleeps"),
                "TEST_MODE": mode,
            }
            result = subprocess.run(
                ["bash", str(WAITER)], env=environment, capture_output=True, text=True,
                timeout=10,
            )
            attempts = int((root / "attempts").read_text())
            sleeps = (root / "sleeps").read_text().splitlines() if (root / "sleeps").exists() else []
            return result, attempts, len(sleeps)

    def test_ready_immediately(self):
        result, attempts, sleeps = self.run_waiter("ready")
        self.assertEqual((result.returncode, attempts, sleeps), (0, 1, 0))

    def test_retries_rbac_propagation(self):
        result, attempts, sleeps = self.run_waiter("delayed")
        self.assertEqual((result.returncode, attempts, sleeps), (0, 3, 2))

    def test_timeout_is_bounded(self):
        result, attempts, sleeps = self.run_waiter("never")
        self.assertEqual((result.returncode, attempts, sleeps), (1, 61, 60))
        self.assertIn("Timed out after 10 minutes", result.stderr)

    def test_firewall_error_fails_immediately(self):
        result, attempts, sleeps = self.run_waiter("denied")
        self.assertEqual((result.returncode, attempts, sleeps), (1, 1, 0))
        self.assertIn("ForbiddenByFirewall", result.stderr)

    def test_authentication_error_fails_immediately(self):
        result, attempts, sleeps = self.run_waiter("login")
        self.assertEqual((result.returncode, attempts, sleeps), (1, 1, 0))
        self.assertIn("az login", result.stderr)


if __name__ == "__main__":
    unittest.main()
