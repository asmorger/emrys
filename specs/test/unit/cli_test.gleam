import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Answer, Refusal, Report}
import support/files.{files}

pub fn tests() {
  describe("cli", [
    it("refuses x", fn() {
      cli.run(["x"], files([]))
      |> should
      |> be_equal(Refusal(
        "\"x\" is not a command of emrys. Run \"emrys help\" to see the commands.",
      ))
      |> or_fail_with("refuses x")
    }),
    it("map alone gives the help of the group map", fn() {
      cli.run(["map"], files([]))
      |> should
      |> be_equal(Answer(
        "emrys map: the Feature Map\n\n  emrys map check                 Check the Feature Map.\n  emrys map list                  Print the map as a table.\n  emrys map next [area]           Print which work can start now.\n  emrys map queue <feature> [name ...]\n                                  Write the order of the briefs of a feature in\n                                  the map: its line \"queue\".\n\nRun \"emrys help map <command>\" for the help of one command.",
      ))
      |> or_fail_with("map alone gives the help of the group map")
    }),
    it("refuses map x, and names the help of map", fn() {
      cli.run(["map", "x"], files([]))
      |> should
      |> be_equal(Refusal(
        "\"map x\" is not a command of emrys. Run \"emrys help map\" to see the commands of map.",
      ))
      |> or_fail_with("refuses map x")
    }),
    it("refuses map check more", fn() {
      cli.run(["map", "check", "more"], files([]))
      |> should
      |> be_equal(Refusal(
        "\"map check more\" is not a command of emrys. Run \"emrys help\" to see the commands.",
      ))
      |> or_fail_with("refuses map check more")
    }),
    it("record alone gives the help of the group record", fn() {
      cli.run(["record"], files([]))
      |> should
      |> be_equal(Answer(
        "emrys record: the records of reasons\n\n  emrys record check [file ...]   Check some records, or all records.\n  emrys record new <level> [id] <name>\n                                  Create a record from the template.\n\nRun \"emrys help record <command>\" for the help of one command.",
      ))
      |> or_fail_with("record alone gives the help of the group record")
    }),
    it("refuses record x, and names the help of record", fn() {
      cli.run(["record", "x"], files([]))
      |> should
      |> be_equal(Refusal(
        "\"record x\" is not a command of emrys. Run \"emrys help record\" to see the commands of record.",
      ))
      |> or_fail_with("refuses record x")
    }),
    it("help more refuses the word more", fn() {
      cli.run(["help", "more"], files([]))
      |> should
      |> be_equal(Refusal(
        "\"more\" is not a command of emrys. Run \"emrys help\" to see the commands.",
      ))
      |> or_fail_with("refuses help more")
    }),
    it("refuses version more", fn() {
      cli.run(["version", "more"], files([]))
      |> should
      |> be_equal(Refusal(
        "\"version more\" is not a command of emrys. Run \"emrys help\" to see the commands.",
      ))
      |> or_fail_with("refuses version more")
    }),
    it("refuses HELP", fn() {
      cli.run(["HELP"], files([]))
      |> should
      |> be_equal(Refusal(
        "\"HELP\" is not a command of emrys. Run \"emrys help\" to see the commands.",
      ))
      |> or_fail_with("refuses HELP")
    }),
    it("an answer has the exit code 0", fn() {
      cli.exit_code(Answer("x"))
      |> should
      |> be_equal(0)
      |> or_fail_with("an answer has the exit code 0")
    }),
    it("a report has the exit code 1", fn() {
      cli.exit_code(Report("x"))
      |> should
      |> be_equal(1)
      |> or_fail_with("a report has the exit code 1")
    }),
    it("a refusal has the exit code 2", fn() {
      cli.exit_code(Refusal("x"))
      |> should
      |> be_equal(2)
      |> or_fail_with("a refusal has the exit code 2")
    }),
    it("the map that is not there", fn() {
      cli.run(["map", "check"], files([]))
      |> should
      |> be_equal(Report(
        "FAIL  docs/feature-map.yml does not exist.\n1 fault(s). Correct them and run the command again.",
      ))
      |> or_fail_with("the map that is not there")
    }),
    it("a named record is the only one checked", fn() {
      cli.run(
        ["record", "check", "docs/records/engine/1.md"],
        files([
          #(
            "docs/records/engine/1.md",
            "Status: accepted\n## Decision or non-goal\nx\n## Reason\ny\n",
          ),
          #("docs/records/engine/2.md", ""),
        ]),
      )
      |> should
      |> be_equal(Answer("ok    checked 1 records"))
      |> or_fail_with("a named record is the only one checked")
    }),
    it("two named records", fn() {
      cli.run(
        ["record", "check", "docs/records/engine/1.md", "b.md"],
        files([
          #(
            "docs/records/engine/1.md",
            "Status: accepted\n## Decision or non-goal\nx\n## Reason\ny\n",
          ),
          #(
            "b.md",
            "Status: accepted\n## Decision or non-goal\nx\n## Reason\ny\n",
          ),
        ]),
      )
      |> should
      |> be_equal(Answer("ok    checked 2 records"))
      |> or_fail_with("two named records")
    }),
    it("a record named two times is checked two times", fn() {
      cli.run(
        [
          "record",
          "check",
          "docs/records/engine/1.md",
          "docs/records/engine/1.md",
        ],
        files([
          #(
            "docs/records/engine/1.md",
            "Status: accepted\n## Decision or non-goal\nx\n## Reason\ny\n",
          ),
        ]),
      )
      |> should
      |> be_equal(Answer("ok    checked 2 records"))
      |> or_fail_with("a record named two times is checked two times")
    }),
    it("an absent named record is a fault and is not counted", fn() {
      cli.run(
        ["record", "check", "gone.md", "docs/records/engine/1.md"],
        files([
          #(
            "docs/records/engine/1.md",
            "Status: accepted\n## Decision or non-goal\nx\n## Reason\ny\n",
          ),
        ]),
      )
      |> should
      |> be_equal(Report(
        "FAIL  gone.md does not exist.\nok    checked 1 records\n1 fault(s). Correct them and run the command again.",
      ))
      |> or_fail_with("an absent named record is a fault and is not counted")
    }),
    it(
      "record check, with a map that is not YAML: only the fault of the map",
      fn() {
        cli.run(
          ["record", "check"],
          files([
            #("docs/feature-map.yml", "a: [b"),
            #(
              "docs/records/features/a/1.md",
              "Status: accepted\n## Decision or non-goal\nx\n## Reason\ny\n",
            ),
          ]),
        )
        |> should
        |> be_equal(Report(
          "FAIL  docs/feature-map.yml: yaml parse error at line 1, column 1: unterminated flow sequence: expected ']'\n1 fault(s). Correct them and run the command again.",
        ))
        |> or_fail_with(
          "record check, with a map that is not YAML: only the fault of the map",
        )
      },
    ),
  ])
}
