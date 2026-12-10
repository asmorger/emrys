import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/discovery.{
  Candidate, Dropped, EnteredAs, Expired, Inbox, NotAnEnding, Open, Waits,
}
import simplifile
import support/files.{files, files_changed}
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

const header =
  "## Candidates\n\n| Candidate | Outcome | Source | Open questions | Ending |\n|---|---|---|---|---|\n"

fn with_rows(rows: String) -> String {
  "# Discovery: x\n\n" <> header <> rows
}

pub fn tests() {
  describe(
    "The discovery notes, their edges",
    feature("discovery", [
      it(
        "endings: feature <id>, dropped: <reason>, empty, and each other text as it is",
        fn() {
          discovery.parse(
            "docs/discovery/x.md",
            with_rows(
              "| A | o | s | q | feature invoices |\n| B | o | s | q | dropped:  no cards |\n| C | o | s | q |  |\n| D | o | s | q | feature |\n| E | o | s | q | feature a b |\n| F | o | s | q | dropped: |\n| G | o | s | q | Feature invoices |\n",
            ),
          )
          |> discovery.candidates
          |> should
          |> be_equal([
            Candidate("A", EnteredAs("invoices")),
            Candidate("B", Dropped("no cards")),
            Candidate("C", Waits),
            Candidate("D", NotAnEnding("feature")),
            Candidate("E", NotAnEnding("feature a b")),
            Candidate("F", NotAnEnding("dropped:")),
            Candidate("G", NotAnEnding("Feature invoices")),
          ])
          |> or_fail_with("each ending should be read")
        },
      ),
      it(
        "a row with no name, or a name of the template that starts with <: not a candidate",
        fn() {
          discovery.parse(
            "docs/discovery/x.md",
            with_rows("|  | o | s | q | |\n| <name> | <o> | <s> | <q> | |\n"),
          )
          |> discovery.state
          |> should
          |> be_equal(Inbox)
          |> or_fail_with("a note with only such rows should be an inbox item")
        },
      ),
      it(
        "the states: a table with no row is inbox, a row that waits is open, each row with an ending is expired",
        fn() {
          [
            with_rows(""),
            with_rows("| A | o | s | q | |\n"),
            with_rows("| A | o | s | q | dropped: no |\n"),
          ]
          |> list_states
          |> should
          |> be_equal([Inbox, Open, Expired])
          |> or_fail_with("the state should follow the endings")
        },
      ),
      it("the template of this repository: a new note is an inbox item", fn() {
        let assert Ok(text) = simplifile.read("../templates/discovery.md")
        discovery.parse("docs/discovery/x.md", text)
        |> discovery.state
        |> should
        |> be_equal(Inbox)
        |> or_fail_with("the template should give an inbox item")
      }),
      it(
        "discovery new Bad: the form of a slug, with exit code 1, and no file",
        fn() {
          cli.run(
            ["discovery", "new", "Bad"],
            files([#("templates/discovery.md", "Opened: x\n")]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  Use: emrys discovery new <slug>. The slug is lower case words with hyphens, for example: client-kickoff",
          )
          |> or_fail_with("the person should see the form of a slug")
        },
      ),
      it(
        "discovery new with no template: says where the template comes from, with exit code 1, and no file",
        fn() {
          cli.run(["discovery", "new", "client-kickoff"], files([]))
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  templates/discovery.md does not exist. emrys init writes it in a new root: copy it from there.",
          )
          |> or_fail_with("no note should be created with no template")
        },
      ),
      it(
        "check --changed, a wrong ending in a note that is not changed: a warning, with exit code 0",
        fn() {
          cli.run(
            ["check", "--changed"],
            files_changed(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #(
                  "docs/discovery/a.md",
                  with_rows("| A | o | s | q | soon |\n"),
                ),
              ],
              [],
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    checked 0 records\nok    docs/feature-map.yml (0 features, 0 now)\nwarn  docs/discovery/a.md: the candidate \"A\" has the ending \"soon\". An ending is \"feature <id>\" or \"dropped: <reason>\".\nok    checked 1 discovery notes",
          )
          |> or_fail_with("a fault of a note that is not changed should warn")
        },
      ),
      it("check, with no note: no line of the notes", fn() {
        cli.run(["check"], files([#("docs/feature-map.yml", "features: []\n")]))
        |> should
        |> have_exit_code(0)
        |> be_an_answer()
        |> be_equal(
          "ok    checked 0 records\nok    docs/feature-map.yml (0 features, 0 now)",
        )
        |> or_fail_with("no note should give no line")
      }),
      it(
        "discovery list: the .gitkeep and a file in a lower folder are not notes",
        fn() {
          cli.run(
            ["discovery", "list"],
            files([
              #("docs/discovery/.gitkeep", ""),
              #("docs/discovery/old/a.md", "x"),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "No discovery notes yet. Start one with: emrys discovery new <slug>",
          )
          |> or_fail_with("only the notes of the folder should count")
        },
      ),
    ]),
  )
}

fn list_states(texts: List(String)) -> List(discovery.State) {
  case texts {
    [] -> []
    [text, ..rest] -> [
      discovery.state(discovery.parse("docs/discovery/x.md", text)),
      ..list_states(rest)
    ]
  }
}
