"""Exercise the build tool runner without relying on game installations."""

import sys
import unittest
from subprocess import CalledProcessError

from hamcrest import assert_that, calling, equal_to, raises
from tools.process import run_tool


class ToolRunnerTests(unittest.TestCase):
    """Check argument boundaries and propagation of tool failures."""

    def test_literal_arguments(self) -> None:
        """Preserve spaces and shell characters in a single argument."""
        value = "Data Files/$HOME & (test)"
        result = run_tool([sys.executable, "-c", "import sys; sys.stdout.write(sys.argv[1])", value])
        assert_that(result.stdout, equal_to(value))

    def test_reject_unknown_program(self) -> None:
        """Reject unrecognized commands before resolving an executable."""
        assert_that(calling(run_tool).with_args(["other-program"]), raises(ValueError, "Unsupported tool"))

    def test_failure_policy(self) -> None:
        """Allow validators to collect diagnostics while builds fail on tool errors."""
        command = [sys.executable, "-c", "import sys; sys.stderr.write('bad data'); sys.exit(3)"]
        assert_that(calling(run_tool).with_args(command), raises(CalledProcessError))
        result = run_tool(command, check=False)
        assert_that(result.returncode, equal_to(3))
        assert_that(result.stderr, equal_to("bad data"))
