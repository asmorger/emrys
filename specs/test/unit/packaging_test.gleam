//// The release file and the script that builds it, tools/bundle (client
//// record 0002), and install.sh of the programs (client record 0007).

import dream_test/matchers.{be_equal, contain_string, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import gleam/list
import gleam/option.{Some}
import gleam/string
import shellout
import simplifile
import support/install_script.{
  NoPrograms, NotOnThePath, Programs, install_runs, install_sh,
}
import support/spec.{feature}
import support/terminal.{version_of_app}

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
      it(
        "tools/bundle writes install.sh and install.ps1 with the version of app/gleam.toml, and with no version 0.0.0-source",
        fn() {
          ["install.sh", "install.ps1"]
          |> list.map(fn(script) {
            let assert Ok(text) = simplifile.read("../build/release/" <> script)
            #(
              string.contains(text, "0.0.0-source"),
              string.contains(text, version_of_app()),
            )
          })
          |> should
          |> be_equal([#(False, True), #(False, True)])
          |> or_fail_with("each script should carry the version of the release")
        },
      ),
      it(
        "install.sh with fish: writes ~/.config/fish/conf.d/emrys.fish, which puts ~/.local/bin on the path, and no other start file",
        fn() {
          let installed = install_sh("fish", NotOnThePath, 1, [])
          installed.start_files
          |> should
          |> be_equal([
            #(
              ".config/fish/conf.d/emrys.fish",
              "\n# emrys (install.sh)\nfish_add_path --path \"$HOME/.local/bin\"\n",
            ),
          ])
          |> or_fail_with("fish should get one file of its own")
        },
      ),
      it(
        "install.sh when the download fails: exit code 1, a line FAIL that names the download, and the emrys of the run before stays",
        fn() {
          let installed =
            install_runs("zsh", NotOnThePath, [Programs, NoPrograms], [
              "--version",
            ])
          let assert [_, failed] = installed.runs
          #(
            failed.exit_code,
            string.contains(failed.output, "FAIL  could not download file://"),
            installed.new_shell
              |> option.map(fn(run) { run.output }),
          )
          |> should
          |> be_equal(#(1, True, Some("emrys " <> version_of_app() <> "\n")))
          |> or_fail_with(
            "a failed download should keep the emrys that was there",
          )
        },
      ),
    ]),
  )
}
