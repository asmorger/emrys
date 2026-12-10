import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/foundation.{
  Done, InRecord, Item, Later, NoEnding, NotAnEnding, NotNeeded,
}
import gleam/list
import gleam/string
import support/files.{files}
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/ready.{complete, content, good, settings}
import support/spec.{feature}

fn table(rows: String) -> String {
  "# Foundation\n\n## Items\n\n| Item | Ending |\n|---|---|\n" <> rows
}

fn ready_lines(more: List(#(String, String))) -> List(String) {
  let outcome =
    cli.run(
      ["ready"],
      complete(list.append(content(good, settings), more), Ok("")),
    )
  let text = case outcome {
    cli.Answer(text:) | cli.Report(text:) | cli.Refusal(text:) -> text
  }
  string.split(text, "\n")
  |> list.drop_while(fn(line) { line != "The foundation checklist" })
  |> list.drop(1)
  |> list.take_while(fn(line) { line != "The gate" })
}

pub fn tests() {
  describe(
    "The foundation checklist, its edges",
    feature("foundation", [
      it(
        "endings: record <level> <number>, done, not needed, later, empty, and each other text as it is",
        fn() {
          foundation.parse(
            "docs/foundation/engine.md",
            table(
              "| A | record engine 4 |\n| B | done: the gate |\n| C | not needed:  none |\n| D | later: soon |\n| E | |\n| F | record engine |\n| G | record engine x |\n| H | done: |\n| I | Done: x |\n| <item> | |\n",
            ),
          )
          |> foundation.items
          |> should
          |> be_equal([
            Item("A", InRecord("engine", 4)),
            Item("B", Done("the gate")),
            Item("C", NotNeeded("none")),
            Item("D", Later("soon")),
            Item("E", NoEnding),
            Item("F", NotAnEnding("record engine")),
            Item("G", NotAnEnding("record engine x")),
            Item("H", NotAnEnding("done:")),
            Item("I", NotAnEnding("Done: x")),
          ])
          |> or_fail_with(
            "each ending should be read, and a row of the template is no item",
          )
        },
      ),
      it(
        "foundation new project, when docs/foundation/project.md exists: \"FAIL  docs/foundation/project.md exists already.\", exit code 1",
        fn() {
          cli.run(
            ["foundation", "new", "project"],
            files([
              #("templates/foundation-project.md", table("")),
              #("docs/foundation/project.md", "x"),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal("FAIL  docs/foundation/project.md exists already.")
          |> or_fail_with("a checklist that exists should stay")
        },
      ),
      it(
        "foundation new project with no template: says where the template comes from, exit code 1, and no file",
        fn() {
          cli.run(["foundation", "new", "project"], files([]))
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  templates/foundation-project.md does not exist. emrys init writes it in a new root: copy it from there.",
          )
          |> or_fail_with("no template should write nothing")
        },
      ),
      it(
        "foundation list, with no checklist: says how to start one, exit code 0",
        fn() {
          cli.run(["foundation", "list"], files([]))
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "No foundation checklist yet. Start one with: emrys foundation new <level>",
          )
          |> or_fail_with("the person should see how to start one")
        },
      ),
      it(
        "ready, with docs/foundation/go.md where go is not a stack: to do, with the levels of the repository",
        fn() {
          ready_lines([#("docs/foundation/go.md", table("| A | done: x |\n"))])
          |> should
          |> be_equal([
            "todo  docs/foundation/go.md is not the checklist of a level here. The levels are project, engine and client.",
          ])
          |> or_fail_with("a file of no level should be to do")
        },
      ),
      it(
        "ready, with an item that names a superseded record: to do, with the record that supersedes it",
        fn() {
          ready_lines([
            #(
              "docs/foundation/engine.md",
              table("| A | record engine 0004 |\n"),
            ),
            #(
              "docs/records/engine/0004-a.md",
              "Status: superseded\nSuperseded by: docs/records/engine/0005-b.md\n",
            ),
          ])
          |> should
          |> be_equal([
            "todo  docs/foundation/engine.md: \"A\" names the engine record 0004, which is superseded by docs/records/engine/0005-b.md. Name the record that holds the decision now.",
          ])
          |> or_fail_with("a superseded record should be to do")
        },
      ),
      it(
        "ready, with a product record that is proposed: the Product Owner accepts it",
        fn() {
          ready_lines([
            #("docs/foundation/project.md", table("| A | record product 2 |\n")),
            #("docs/records/product/0002-a.md", "Status: proposed\n"),
          ])
          |> should
          |> be_equal([
            "warn  docs/foundation/project.md: \"A\" names the product record 0002, which is proposed. The Product Owner accepts it.",
            "ok    docs/foundation/project.md: 1 item(s), each with an ending",
          ])
          |> or_fail_with(
            "a proposed product record should name the Product Owner",
          )
        },
      ),
      it(
        "ready, with items with no ending and items for later in one checklist: one todo line and one warn line",
        fn() {
          ready_lines([
            #(
              "docs/foundation/project.md",
              table("| A | |\n| B | later: soon |\n| C | done: x |\n"),
            ),
          ])
          |> should
          |> be_equal([
            "todo  docs/foundation/project.md: 1 of 3 item(s) have no ending. See them with: emrys foundation list",
            "warn  docs/foundation/project.md: 1 of 3 item(s) wait for later.",
          ])
          |> or_fail_with("both counts should show")
        },
      ),
      it(
        "ready, with a .gitkeep in docs/foundation and no checklist: no section of the foundation",
        fn() {
          ready_lines([#("docs/foundation/.gitkeep", "")])
          |> should
          |> be_equal([])
          |> or_fail_with("a folder with no checklist should change nothing")
        },
      ),
    ]),
  )
}
