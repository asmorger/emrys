import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Refusal}
import emrys/commands
import support/files.{files}
import support/spec.{feature}

fn unknown(id: commands.Id, words: List(String)) -> Result(String, Nil) {
  commands.unknown_option(commands.find(id), words)
}

pub fn tests() {
  describe(
    "an option that a command does not have",
    feature("usage", [
      it("no word that starts with --: no unknown option", fn() {
        unknown(commands.MapNext, ["set-up"])
        |> should
        |> be_equal(Error(Nil))
        |> or_fail_with("an area is not an option")
      }),
      it("an option of the command: no unknown option", fn() {
        unknown(commands.FeatureSpecs, ["usage", "--all"])
        |> should
        |> be_equal(Error(Nil))
        |> or_fail_with("--all is an option of feature specs")
      }),
      it("two unknown options: the first one is named", fn() {
        unknown(commands.MapRender, ["--json", "--yaml"])
        |> should
        |> be_equal(Ok("--json"))
        |> or_fail_with("the first unknown option is named")
      }),
      it("the word after --by is its value, also when it starts with --", fn() {
        unknown(commands.BriefAdvance, ["x", "--by", "--a-person"])
        |> should
        |> be_equal(Error(Nil))
        |> or_fail_with("the value of --by is not an option")
      }),
      it("--by=<person> is the option --by with its value", fn() {
        unknown(commands.BriefAdvance, ["x", "--by=A Person", "--force"])
        |> should
        |> be_equal(Ok("--force"))
        |> or_fail_with("--by=... is known, and --force is not")
      }),
      it("an option that takes no value, written with =: unknown", fn() {
        unknown(commands.Check, ["--changed=yes", "--other"])
        |> should
        |> be_equal(Ok("--other"))
        |> or_fail_with("the word after --changed=yes is still read")
      }),
      it("a command with an argument of free text: no unknown option", fn() {
        unknown(commands.SpecSearch, ["--json"])
        |> should
        |> be_equal(Error(Nil))
        |> or_fail_with("the word of a search is free text")
      }),
      it(
        "emrys brief advance x --by A --force: the refusal names --by <person> and --fast-forward",
        fn() {
          cli.run(["brief", "advance", "x", "--by", "A", "--force"], files([]))
          |> should
          |> be_equal(Refusal(
            "\"--force\" is not an option of \"emrys brief advance\". Its options: --by <person>, --fast-forward. Run \"emrys help brief advance\" to see its form.",
          ))
          |> or_fail_with("the refusal should name the options with a value")
        },
      ),
      it("emrys context --json: refused, and no brief is read", fn() {
        cli.run(["context", "--json"], files([]))
        |> should
        |> be_equal(Refusal(
          "\"--json\" is not an option of \"emrys context\". It has no options. Run \"emrys help context\" to see its form.",
        ))
        |> or_fail_with("--json is not the name of a brief")
      }),
      it("emrys help --nope: the refusal names --json and --agent", fn() {
        cli.run(["help", "--nope"], files([]))
        |> should
        |> be_equal(Refusal(
          "\"--nope\" is not an option of \"emrys help\". Its options: --json, --agent. Run \"emrys help help\" to see its form.",
        ))
        |> or_fail_with("the refusal should name the options of help")
      }),
      it("emrys help brief --agent: refused, as --json with words is", fn() {
        cli.run(["help", "brief", "--agent"], files([]))
        |> should
        |> be_equal(Refusal(
          "\"brief --agent\" is not a command of emrys. Run \"emrys help brief\" to see the commands of brief.",
        ))
        |> or_fail_with("--agent is only for the list")
      }),
    ]),
  )
}
