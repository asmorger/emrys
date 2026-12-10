import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/files.{Files} as _core_files
import emrys/skill_texts
import gleam/list
import gleam/string
import support/files.{files, files_to_write}
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

const template = "# Discovery: <the request>\n\nOpened: <YYYY-MM-DD>\n"

const map = #(
  "docs/feature-map.yml",
  "areas:\n  - id: billing-area\n    name: Billing\nfeatures:\n  - id: invoices\n    name: Invoices\n    outcome: A client gets an invoice.\n    horizon: later\n    area: billing-area\n    after: []\n",
)

const specification = #(
  "specs/test/core/x_test.gleam",
  "feature(\"invoices\", [])",
)

const note_a = #(
  "docs/discovery/a.md",
  "# Discovery: a\n\n## Candidates\n\n| Candidate | Outcome | Source | Open questions | Ending |\n|---|---|---|---|---|\n| Send an invoice | A client gets an invoice. | the client | none | feature invoices |\n| Pay an invoice by card | A client pays by card. | the client | none | dropped: the client has no cards |\n| Remind a client | A client hears of a late invoice. | the client | when? | |\n",
)

const note_b = #("docs/discovery/b.md", "# Discovery: b\n\nA request.\n")

const note_c = #(
  "docs/discovery/c.md",
  "# Discovery: c\n\n## Candidates\n\n| Candidate | Outcome | Source | Open questions | Ending |\n|---|---|---|---|---|\n| Send an invoice | A client gets an invoice. | the client | none | feature invoices |\n| Pay an invoice by card | A client pays by card. | the client | none | dropped: the client has no cards |\n",
)

/// A note with these candidates and endings.
fn note(slug: String, rows: List(#(String, String))) -> #(String, String) {
  #(
    "docs/discovery/" <> slug <> ".md",
    "# Discovery\n\n## Candidates\n\n| Candidate | Outcome | Source | Open questions | Ending |\n|---|---|---|---|---|\n"
      <> string.concat(
      list.map(rows, fn(row) {
        "| " <> row.0 <> " | an outcome | a source | none | " <> row.1 <> " |\n"
      }),
    ),
  )
}

/// For each text, whether the skill emrys-discover says it.
fn skill_says(texts: List(String)) -> List(Bool) {
  let assert Ok(skill) = list.key_find(skill_texts.all, "emrys-discover")
  list.map(texts, string.contains(skill, _))
}

pub fn tests() {
  describe(
    "A discovery note and its candidates",
    feature("discovery", [
      it(
        "discovery new client-kickoff, on 2026-12-10: creates docs/discovery/client-kickoff.md with the text of templates/discovery.md and \"Opened: 2026-12-10\", and says \"ok    created docs/discovery/client-kickoff.md\" and below it \"Write the request in the words of the person who asked. Then: the skill emrys-discover.\", with exit code 0",
        fn() {
          cli.run(
            ["discovery", "new", "client-kickoff"],
            Files(
              ..files_to_write(
                [#("templates/discovery.md", template)],
                "docs/discovery/client-kickoff.md",
                "# Discovery: <the request>\n\nOpened: 2026-12-10\n",
              ),
              today: fn() { "2026-12-10" },
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    created docs/discovery/client-kickoff.md\n      Write the request in the words of the person who asked. Then: the skill emrys-discover.",
          )
          |> or_fail_with("the note should be created")
        },
      ),
      it(
        "discovery new client-kickoff, when docs/discovery/client-kickoff.md exists: says \"FAIL  docs/discovery/client-kickoff.md exists already. Add to it, or use a different slug.\", with exit code 1, and the note does not change",
        fn() {
          cli.run(
            ["discovery", "new", "client-kickoff"],
            files([
              #("templates/discovery.md", template),
              #("docs/discovery/client-kickoff.md", "x"),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/discovery/client-kickoff.md exists already. Add to it, or use a different slug.",
          )
          |> or_fail_with("a note that exists should stay")
        },
      ),
      it(
        "discovery list, with three notes: gives \"open      1 of 3       docs/discovery/a.md\" for a note with three candidates of which one has no ending, \"inbox     -            docs/discovery/b.md\" for a note with no table \"Candidates\", and \"expired   0 of 2       docs/discovery/c.md\" for a note whose two candidates each have an ending, with exit code 0",
        fn() {
          cli.run(["discovery", "list"], files([note_a, note_b, note_c]))
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "open      1 of 3       docs/discovery/a.md\ninbox     -            docs/discovery/b.md\nexpired   0 of 2       docs/discovery/c.md",
          )
          |> or_fail_with("each note should have its state and its count")
        },
      ),
      it(
        "discovery list, with no note: says \"No discovery notes yet. Start one with: emrys discovery new <slug>\", with exit code 0",
        fn() {
          cli.run(["discovery", "list"], files([]))
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "No discovery notes yet. Start one with: emrys discovery new <slug>",
          )
          |> or_fail_with("the person should see how to start one")
        },
      ),
      it(
        "check, with a note that has a candidate with no ending and a note with no table \"Candidates\": says \"ok    checked 2 discovery notes\" after the line of the specification files, with exit code 0, because an inbox item and a candidate that waits are not faults",
        fn() {
          cli.run(["check"], files([map, specification, note_a, note_b]))
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    checked 0 records\nok    docs/feature-map.yml (1 features, 0 now)\nok    checked 1 specification files for a feature id\nok    checked 2 discovery notes",
          )
          |> or_fail_with(
            "an inbox item and a candidate that waits are not faults",
          )
        },
      ),
      it(
        "check, with the note c.md whose two candidates each have an ending: says \"warn  docs/discovery/c.md has expired: each candidate has an ending. Delete it: the map and the history of git keep what it decided.\", with exit code 0",
        fn() {
          cli.run(["check"], files([map, specification, note_c]))
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    checked 0 records\nok    docs/feature-map.yml (1 features, 0 now)\nok    checked 1 specification files for a feature id\nwarn  docs/discovery/c.md has expired: each candidate has an ending. Delete it: the map and the history of git keep what it decided.\nok    checked 1 discovery notes",
          )
          |> or_fail_with("an expired note should be a warning")
        },
      ),
      it(
        "check, with a candidate \"Pay an invoice by card\" that has the ending \"feature card-payment\" and a map with no feature \"card-payment\": says \"FAIL  docs/discovery/a.md: the candidate \"Pay an invoice by card\" has the ending \"feature card-payment\", and docs/feature-map.yml has no feature \"card-payment\".\", with exit code 1",
        fn() {
          cli.run(
            ["check"],
            files([
              map,
              specification,
              note("a", [#("Pay an invoice by card", "feature card-payment")]),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "ok    checked 0 records\nok    docs/feature-map.yml (1 features, 0 now)\nok    checked 1 specification files for a feature id\nFAIL  docs/discovery/a.md: the candidate \"Pay an invoice by card\" has the ending \"feature card-payment\", and docs/feature-map.yml has no feature \"card-payment\".\nok    checked 1 discovery notes\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with(
            "a feature that the map does not have should be a fault",
          )
        },
      ),
      it(
        "check, with a candidate \"Pay an invoice by card\" that has the ending \"maybe next year\": says \"FAIL  docs/discovery/a.md: the candidate \"Pay an invoice by card\" has the ending \"maybe next year\". An ending is \"feature <id>\" or \"dropped: <reason>\".\", with exit code 1",
        fn() {
          cli.run(
            ["check"],
            files([
              map,
              specification,
              note("a", [#("Pay an invoice by card", "maybe next year")]),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "ok    checked 0 records\nok    docs/feature-map.yml (1 features, 0 now)\nok    checked 1 specification files for a feature id\nFAIL  docs/discovery/a.md: the candidate \"Pay an invoice by card\" has the ending \"maybe next year\". An ending is \"feature <id>\" or \"dropped: <reason>\".\nok    checked 1 discovery notes\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("an ending of another form should be a fault")
        },
      ),
      it(
        "the skill emrys-discover stops when the note has its candidates, and asks the Product Owner one question: \"Which candidates enter the map?\" It says that an agent does not decide it, and that a candidate that waits keeps no ending",
        fn() {
          skill_says([
            "When the note has its candidates, stop, and ask the Product Owner one\nquestion: \"Which candidates enter the map?\"",
            "An agent does not decide it. A candidate that waits keeps no ending.",
          ])
          |> should
          |> be_equal([True, True])
          |> or_fail_with(
            "the skill should stop at the question of the Product Owner",
          )
        },
      ),
      it(
        "the skill emrys-discover, for a candidate that the Product Owner lets enter: the agent proposes the id and the area, and on the agreement of the Product Owner writes the feature in docs/feature-map.yml with the outcome of the candidate, the horizon \"later\" and no \"after\", writes the ending \"feature <id>\" in the note, runs emrys map check, and commits with the name of the Product Owner",
        fn() {
          skill_says([
            "Propose an id, lower case words with hyphens, and an area of the map.\n   Wait for the agreement of the Product Owner.",
            "write the feature in `docs/feature-map.yml`: the id, a\n   name, the outcome of the candidate, the area, the horizon `later`,\n   and no `after`.",
            "Write the ending `feature <id>` in the row of the candidate.",
            "Run `emrys map check`.",
            "Commit the map and the note, with the name of the Product Owner in\n   the message.",
          ])
          |> should
          |> be_equal([True, True, True, True, True])
          |> or_fail_with("the skill should write the feature and the ending")
        },
      ),
      it(
        "the skill emrys-discover, for a candidate that enters when the map has its feature already: the agent writes no second feature, and asks the Product Owner if it is that feature or a new one with another name; for the same feature the ending is \"feature <id>\" and the map does not change",
        fn() {
          skill_says([
            "If the map has a feature for this candidate already, write no second\n   feature. Ask the Product Owner: is this that feature, or a new\n   feature with another name? For the same feature, the ending is\n   `feature <id>` of that feature, and the map does not change.",
          ])
          |> should
          |> be_equal([True])
          |> or_fail_with("the skill should write no second feature")
        },
      ),
    ]),
  )
}
