import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Refusal}
import emrys/commands
import emrys/opencli
import gleam/list
import gleam/string
import support/files.{no_files}

/// The former names of the commands (engine record 0042).
pub fn tests() {
  describe("former names", [
    it("no former name: its words name no command", fn() {
      commands.formers()
      |> list.filter(fn(former) { commands.named(former.words) != Error(Nil) })
      |> should
      |> be_equal([])
      |> or_fail_with("a former name should not be a command")
    }),
    it("no former name: it is in the list of the help", fn() {
      commands.formers()
      |> list.filter(fn(former) {
        string.contains(
          commands.list_text(),
          "  emrys " <> string.join(former.words, " ") <> " ",
        )
      })
      |> should
      |> be_equal([])
      |> or_fail_with("the list should have no former name")
    }),
    it("no former name: it is in the OpenCLI document", fn() {
      let document = opencli.document("0.0.0")
      ["\"name\":\"status\"", "\"name\":\"render\"", "\"name\":\"uninstall\""]
      |> list.filter(string.contains(document, _))
      |> should
      |> be_equal([])
      |> or_fail_with("the document should have no former name")
    }),
    it(
      "a mistyped former name: the nearest command is a command of today",
      fn() {
        cli.run(["instal"], no_files())
        |> should
        |> be_equal(Refusal(
          "\"instal\" is not a command of emrys. Did you mean \"emrys skills install\"? Run \"emrys help\" to see the commands.",
        ))
        |> or_fail_with("the nearest command should be skills install")
      },
    ),
    it("emrys help install: the refusal of the former name", fn() {
      cli.run(["help", "install"], no_files())
      |> should
      |> be_equal(cli.run(["install"], no_files()))
      |> or_fail_with("help of a former name should name the new one")
    }),
    it("emrys cycle report --help: the refusal of the former name", fn() {
      cli.run(["cycle", "report", "--help"], no_files())
      |> should
      |> be_equal(Refusal(
        "\"emrys cycle report\" has a new name: \"emrys report cycle\". Run \"emrys help report cycle\" to see its form.",
      ))
      |> or_fail_with("--help of a former name should name the new one")
    }),
    it(
      "emrys spec search install: the word of a search is not a former name",
      fn() {
        cli.run(["spec", "search", "install"], no_files())
        |> should
        |> be_equal(cli.run(["spec", "search", "zzinstall"], no_files()))
        |> or_fail_with("a former name after other words should not refuse")
      },
    ),
    it("emrys feature, alone: the help of the group, with no former name", fn() {
      string.contains(cli.run(["feature"], no_files()).text, "check")
      |> should
      |> be_equal(False)
      |> or_fail_with("the group feature should not list feature check")
    }),
  ])
}
