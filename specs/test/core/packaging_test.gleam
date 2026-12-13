//// The rules of the core that the brief install-without-node adds to the
//// feature packaging: a person who installs emrys with no Node installs git
//// on their own.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import support/files.{files}
import support/outcome.{be_a_report, have_exit_code}
import support/spec.{feature}

pub fn tests() {
  describe(
    "Install emrys",
    feature("packaging", [
      it(
        "brief advance with no git: refuses with exit code 1, changes no file, and says \"git is not installed: it is not on the PATH. Install git, then run this command again.\", and not \"This folder is not a git repository.\"",
        fn() {
          // Each word of git fails, as when the program is not found, and a
          // write fails the test.
          cli.run(
            ["brief", "advance", "x", "--by", "P"],
            files([
              #("docs/feature-map.yml", "features: []\n"),
              #(
                "docs/briefs/x.md",
                "# Brief: t\n\nStatus: draft\nFeature: none\n\n## Why\nx\n",
              ),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  git is not installed: it is not on the PATH. Install git, then run this command again.",
          )
          |> or_fail_with(
            "with no git, advance should say that git is not installed",
          )
        },
      ),
    ]),
  )
}
