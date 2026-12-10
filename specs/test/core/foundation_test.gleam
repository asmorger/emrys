import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/foundation.{Item, NoEnding}
import emrys/starting_files
import gleam/list
import gleam/string
import support/files.{files, files_to_write}
import support/outcome.{be_a_refusal, be_a_report, be_an_answer, have_exit_code}
import support/ready.{complete, content, good, settings}
import support/spec.{feature}

const project_template =
  "# Foundation: the layers of the project\n\n## Items\n\n| Item | Ending |\n|---|---|\n| Expected load | |\n"

const stack_template =
  "# Foundation: the standards of the stack <stack>\n\n## Items\n\n| Item | Ending |\n|---|---|\n| Build and deployment | |\n"

const proposed = "Status: proposed\n\nA Feature ID. A stub is PENDING.\n"

/// A checklist of a level, with these items and endings.
fn checklist(
  level: String,
  items: List(#(String, String)),
) -> #(String, String) {
  #(
    "docs/foundation/" <> level <> ".md",
    "# Foundation\n\n## Items\n\n| Item | Ending |\n|---|---|\n"
      <> string.concat(
      list.map(items, fn(item) { "| " <> item.0 <> " | " <> item.1 <> " |\n" }),
    ),
  )
}

/// emrys ready in a repository where each condition of today is complete,
/// with these files more.
fn ready(more: List(#(String, String))) -> cli.Outcome {
  cli.run(
    ["ready"],
    complete(list.append(content(good, settings), more), Ok("")),
  )
}

fn text(outcome: cli.Outcome) -> String {
  case outcome {
    cli.Answer(text:) | cli.Report(text:) | cli.Refusal(text:) -> text
  }
}

/// The text after the section of the architecture model.
fn after_model(outcome: cli.Outcome) -> String {
  case
    string.split_once(text(outcome), "ok    1 file(s) in docs/architecture\n")
  {
    Ok(#(_, after)) -> after
    Error(Nil) -> text(outcome)
  }
}

/// The lines of the section of the checklists.
fn foundation_lines(outcome: cli.Outcome) -> List(String) {
  after_model(outcome)
  |> string.split("\n")
  |> list.drop(1)
  |> list.take_while(fn(line) { line != "The gate" })
}

pub fn tests() {
  describe(
    "The foundation checklist",
    feature("foundation", [
      it(
        "foundation new project: creates docs/foundation/project.md with the text of templates/foundation-project.md, and says \"ok    created docs/foundation/project.md\" and below it \"Give each item an ending, or delete an item that this project does not have.\", with exit code 0",
        fn() {
          cli.run(
            ["foundation", "new", "project"],
            files_to_write(
              [#("templates/foundation-project.md", project_template)],
              "docs/foundation/project.md",
              project_template,
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    created docs/foundation/project.md\n      Give each item an ending, or delete an item that this project does not have.",
          )
          |> or_fail_with("the checklist of the project should be created")
        },
      ),
      it(
        "foundation new engine: creates docs/foundation/engine.md with the text of templates/foundation-stack.md and the title \"Foundation: the standards of the stack engine\", with exit code 0",
        fn() {
          cli.run(
            ["foundation", "new", "engine"],
            files_to_write(
              [#("templates/foundation-stack.md", stack_template)],
              "docs/foundation/engine.md",
              "# Foundation: the standards of the stack engine\n\n## Items\n\n| Item | Ending |\n|---|---|\n| Build and deployment | |\n",
            ),
          )
          |> should
          |> have_exit_code(0)
          |> or_fail_with("the checklist of the stack should be created")
        },
      ),
      it(
        "foundation new go, with the stacks engine and client: refused on the error stream with \"\"go\" is not a level of the foundation here. The levels are project, engine and client.\", with exit code 2, and no file",
        fn() {
          cli.run(
            ["foundation", "new", "go"],
            files([#("templates/foundation-stack.md", stack_template)]),
          )
          |> should
          |> have_exit_code(2)
          |> be_a_refusal()
          |> be_equal(
            "\"go\" is not a level of the foundation here. The levels are project, engine and client.",
          )
          |> or_fail_with("a level that is not a stack should be refused")
        },
      ),
      it(
        "foundation list: under the title \"The standards of the stack engine\" gives \"ok    Authentication: record engine 0004\", \"ok    Offline use: not needed: the client asks for none\" and \"todo  Performance budget\" for an item with no ending, and under the title \"The layers of the project\" gives \"warn  Backup and recovery: later: after the first release\", with exit code 0",
        fn() {
          cli.run(
            ["foundation", "list"],
            files([
              checklist("engine", [
                #("Authentication", "record engine 0004"),
                #("Offline use", "not needed: the client asks for none"),
                #("Performance budget", ""),
              ]),
              checklist("project", [
                #("Backup and recovery", "later: after the first release"),
              ]),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "The standards of the stack engine\nok    Authentication: record engine 0004\nok    Offline use: not needed: the client asks for none\ntodo  Performance budget\nThe layers of the project\nwarn  Backup and recovery: later: after the first release",
          )
          |> or_fail_with("each item should have its line under its level")
        },
      ),
      it(
        "ready, in a repository with no folder docs/foundation: gives the sections and the lines of today, with no line about the foundation, and says that the repository is ready",
        fn() {
          let today =
            cli.run(["ready"], complete(content(good, settings), Ok("")))
          today
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "The repository\nok    git is installed\nok    git repository\nok    branch main exists\nThe specifications\nok    1 specification file(s) in specs/test/core and specs/test/command\nThe adapters\nok    the engine adapter runs\nok    the client adapter runs\nThe records\nok    1 record(s) in docs/records/engine\nok    a record in docs/records/engine gives the form of a feature id and of a pending specification\nok    1 record(s) in docs/records/client\nok    a record in docs/records/client gives the form of a feature id and of a pending specification\nThe architecture model\nok    1 file(s) in docs/architecture\nThe gate\nok    g all passes\n\nThe repository is ready. What can start now: emrys map next",
          )
          |> or_fail_with(
            "a repository with no checklist should be ready as today",
          )
        },
      ),
      it(
        "ready, with a checklist of engine whose 3 items each have an ending and a checklist of the project with 2 of 5 items with no ending: after \"The architecture model\" gives the section \"The foundation checklist\" with \"ok    docs/foundation/engine.md: 3 item(s), each with an ending\" and \"todo  docs/foundation/project.md: 2 of 5 item(s) have no ending. See them with: emrys foundation list\", does not run the gate, and says \"1 item(s) to do.\", with exit code 1",
        fn() {
          let outcome =
            ready([
              checklist("engine", [
                #("A", "done: the module auth"),
                #("B", "not needed: no data"),
                #("C", "done: the gate"),
              ]),
              checklist("project", [
                #("D", "done: x"),
                #("E", ""),
                #("F", "done: y"),
                #("G", ""),
                #("H", "done: z"),
              ]),
            ])
          #(cli.exit_code(outcome), after_model(outcome))
          |> should
          |> be_equal(#(
            1,
            "The foundation checklist\nok    docs/foundation/engine.md: 3 item(s), each with an ending\ntodo  docs/foundation/project.md: 2 of 5 item(s) have no ending. See them with: emrys foundation list\nThe gate\n      The gate is not run until the items above are complete.\n\n1 item(s) to do.",
          ))
          |> or_fail_with("an item with no ending should be to do")
        },
      ),
      it(
        "ready, with a checklist of the project whose one open item has the ending \"later: after the first release\": says \"warn  docs/foundation/project.md: 1 of 5 item(s) wait for later.\", runs the gate, and the repository is ready",
        fn() {
          let outcome =
            ready([
              checklist("project", [
                #("D", "done: x"),
                #("E", "later: after the first release"),
                #("F", "done: y"),
                #("G", "not needed: none"),
                #("H", "done: z"),
              ]),
            ])
          #(cli.exit_code(outcome), after_model(outcome))
          |> should
          |> be_equal(#(
            0,
            "The foundation checklist\nwarn  docs/foundation/project.md: 1 of 5 item(s) wait for later.\nThe gate\nok    g all passes\n\nThe repository is ready. What can start now: emrys map next",
          ))
          |> or_fail_with("an item for later should be a warning")
        },
      ),
      it(
        "ready, with the item \"Authentication\" that has the ending \"record engine 0009\" and no engine record 0009: says \"todo  docs/foundation/engine.md: \"Authentication\" names the engine record 0009, which does not exist.\", with exit code 1",
        fn() {
          let outcome =
            ready([
              checklist("engine", [#("Authentication", "record engine 0009")]),
            ])
          #(cli.exit_code(outcome), foundation_lines(outcome))
          |> should
          |> be_equal(
            #(1, [
              "todo  docs/foundation/engine.md: \"Authentication\" names the engine record 0009, which does not exist.",
            ]),
          )
          |> or_fail_with("a record that does not exist should be to do")
        },
      ),
      it(
        "ready, with the item \"Authentication\" that has the ending \"record engine 0004\" and a proposed engine record 0004: says \"warn  docs/foundation/engine.md: \"Authentication\" names the engine record 0004, which is proposed. The architect accepts it.\", and the repository is ready",
        fn() {
          let outcome =
            ready([
              checklist("engine", [#("Authentication", "record engine 0004")]),
              #("docs/records/engine/0004-authentication.md", proposed),
            ])
          #(cli.exit_code(outcome), foundation_lines(outcome))
          |> should
          |> be_equal(
            #(0, [
              "warn  docs/foundation/engine.md: \"Authentication\" names the engine record 0004, which is proposed. The architect accepts it.",
              "ok    docs/foundation/engine.md: 1 item(s), each with an ending",
            ]),
          )
          |> or_fail_with("a proposed record should be a warning")
        },
      ),
      it(
        "ready, with the item \"Authentication\" that has the ending \"yes\": says \"todo  docs/foundation/engine.md: \"Authentication\" has the ending \"yes\". An ending is \"record <level> <number>\", \"done: <where>\", \"not needed: <reason>\" or \"later: <reason>\".\", with exit code 1",
        fn() {
          let outcome =
            ready([checklist("engine", [#("Authentication", "yes")])])
          #(cli.exit_code(outcome), foundation_lines(outcome))
          |> should
          |> be_equal(
            #(1, [
              "todo  docs/foundation/engine.md: \"Authentication\" has the ending \"yes\". An ending is \"record <level> <number>\", \"done: <where>\", \"not needed: <reason>\" or \"later: <reason>\".",
            ]),
          )
          |> or_fail_with("an ending of another form should be to do")
        },
      ),
      it(
        "the template of a stack that emrys carries has seven items, each with no ending: \"Authentication and authorization\", \"Secrets and configuration\", \"Input validation and error handling\", \"Logging, metrics and tracing\", \"Performance budget\", \"Dependencies: pinned and scanned\" and \"Build and deployment\"",
        fn() {
          foundation.parse(
            "templates/foundation-stack.md",
            starting_files.foundation_stack,
          )
          |> foundation.items
          |> should
          |> be_equal(
            list.map(
              [
                "Authentication and authorization", "Secrets and configuration",
                "Input validation and error handling",
                "Logging, metrics and tracing", "Performance budget",
                "Dependencies: pinned and scanned", "Build and deployment",
              ],
              fn(name) { Item(name, NoEnding) },
            ),
          )
          |> or_fail_with("the template of a stack should have its seven items")
        },
      ),
      it(
        "the template of the project that emrys carries has eight items, each with no ending: \"Personal and regulated data\", \"Compliance and legal requirements\", \"People and their roles\", \"Environments, and who deploys to each\", \"Availability, backup and recovery\", \"Expected load\", \"Systems outside the project\" and \"Accessibility and supported devices\"",
        fn() {
          foundation.parse(
            "templates/foundation-project.md",
            starting_files.foundation_project,
          )
          |> foundation.items
          |> should
          |> be_equal(
            list.map(
              [
                "Personal and regulated data",
                "Compliance and legal requirements", "People and their roles",
                "Environments, and who deploys to each",
                "Availability, backup and recovery", "Expected load",
                "Systems outside the project",
                "Accessibility and supported devices",
              ],
              fn(name) { Item(name, NoEnding) },
            ),
          )
          |> or_fail_with(
            "the template of the project should have its eight items",
          )
        },
      ),
    ]),
  )
}
