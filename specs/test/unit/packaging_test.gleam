//// The release file and the script that builds it, tools/bundle (client
//// record 0002).

import dream_test/matchers.{be_equal, contain_string, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import gleam/string
import shellout
import simplifile
import support/spec.{feature}

pub fn tests() {
  describe(
    "The release file",
    feature("packaging", [
      it(
        "the version of emrys --version and the version of app/gleam.toml: they are the same, so the name of the release file and emrys --version agree",
        fn() {
          let assert Ok(toml) = simplifile.read("../app/gleam.toml")
          string.contains(toml, "\nversion = \"" <> cli.version <> "\"\n")
          |> should
          |> be_equal(True)
          |> or_fail_with(
            "app/gleam.toml should have the version " <> cli.version,
          )
        },
      ),
      it(
        "tools/bundle v0.0.0, a tag that is not the version of app/gleam.toml: it refuses with exit code 1, and says that the tag and the version differ, with both values",
        fn() {
          let assert Error(#(1, output)) =
            shellout.command(
              run: "sh",
              with: ["-c", "node tools/bundle v0.0.0 2>&1"],
              in: "..",
              opt: [],
            )
          output
          |> should
          |> contain_string(
            "bundle: the tag v0.0.0 and the version "
            <> cli.version
            <> " in app/gleam.toml differ.",
          )
          |> or_fail_with("the refusal should name the tag and the version")
        },
      ),
    ]),
  )
}
