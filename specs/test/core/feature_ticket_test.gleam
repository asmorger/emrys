import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{type Outcome, Answer, Refusal, Report}
import gleam/list
import gleam/string
import support/cycle.{
  branch, commit, cycle_report, deleted, file_at, head, page, plans, section,
}
import support/files.{files}
import support/spec.{feature}

/// The template of the tests: each mark in a tag of its name.
const frame = #(
  "templates/report.html",
  "<title><!-- emrys:title --></title><!-- emrys:commit --><shipped><!-- emrys:shipped --></shipped><next><!-- emrys:next --></next>",
)

const last_report = #(
  "docs/reports/cycle/2026-12-07.html",
  "<head><meta name=\"emrys-commit\" content=\"a1a1a1a\" /></head>",
)

pub fn tests() {
  describe(
    "The ticket of a feature of the map",
    feature("feature-tickets", [
      it(
        "map list, when the feature f has the line \"ticket: AB#34\" and the feature g has no ticket: the first line of the table is \"| Feature | Id | Horizon | After | Brief | Records | Ticket |\", the row of f ends with \"| AB#34 |\", and the row of g ends with \"| none |\"",
        fn() {
          said(["map", "list"], [
            map(f("later", "    ticket: AB#34\n") <> g()),
          ])
          |> should
          |> be_equal(
            "| Feature | Id | Horizon | After | Brief | Records | Ticket |\n| --- | --- | --- | --- | --- | --- | --- |\n| F | f | later | none | none | 0 | AB#34 |\n| G | g | later | none | none | 0 | none |",
          )
          |> or_fail_with("the list shows the ticket of each feature")
        },
      ),
      it(
        "map list, when no feature of the map has a ticket: the first line of the table is \"| Feature | Id | Horizon | After | Brief | Records |\", as today",
        fn() {
          said(["map", "list"], [map(f("later", "") <> g())])
          |> should
          |> be_equal(
            "| Feature | Id | Horizon | After | Brief | Records |\n| --- | --- | --- | --- | --- | --- |\n| F | f | later | none | none | 0 |\n| G | g | later | none | none | 0 |",
          )
          |> or_fail_with("no ticket in the map, no column")
        },
      ),
      it(
        "map check, when the feature f has the line \"ticket: AB#34\": \"ok    docs/feature-map.yml (1 features, 0 now)\", as today",
        fn() {
          said(["map", "check"], [map(f("later", "    ticket: AB#34\n"))])
          |> should
          |> be_equal("ok    docs/feature-map.yml (1 features, 0 now)")
          |> or_fail_with("a ticket of the form is no fault")
        },
      ),
      it(
        "map check, when the feature f has the line \"ticket: 34\": \"FAIL  docs/feature-map.yml: feature \"f\" has the ticket \"34\". Write it as AB#<number>.\"",
        fn() {
          said(["map", "check"], [map(f("later", "    ticket: 34\n"))])
          |> string.split("\n")
          |> list.first
          |> should
          |> be_equal(Ok(
            "FAIL  docs/feature-map.yml: feature \"f\" has the ticket \"34\". Write it as AB#<number>.",
          ))
          |> or_fail_with("a ticket of another form is a fault")
        },
      ),
      it(
        "report cycle, when the feature F with the outcome \"A person does a thing.\" and the line \"ticket: AB#34\" shipped in the cycle: the section \"Shipped\" has \"F (AB#34): A person does a thing.\"",
        fn() {
          shown("shipped", f("shipped", "    ticket: AB#34\n"), f("now", ""))
          |> should
          |> be_equal("<ul><li>F (AB#34): A person does a thing.</li></ul>")
          |> or_fail_with("Shipped names the ticket after the name")
        },
      ),
      it(
        "report cycle, when the feature F with the outcome \"A person does a thing.\" and the line \"ticket: AB#34\" has the horizon \"next\": the section \"Next\" has \"F (AB#34): A person does a thing.\"",
        fn() {
          let today = f("next", "    ticket: AB#34\n")
          shown("next", today, today)
          |> should
          |> be_equal("<ul><li>F (AB#34): A person does a thing.</li></ul>")
          |> or_fail_with("Next names the ticket after the name")
        },
      ),
      it(
        "report cycle, when the feature F with the horizon \"next\" has no ticket: the section \"Next\" has \"F: A person does a thing.\", as today",
        fn() {
          shown("next", f("next", ""), f("next", ""))
          |> should
          |> be_equal("<ul><li>F: A person does a thing.</li></ul>")
          |> or_fail_with("no ticket, no brackets")
        },
      ),
    ]),
  )
}

/// The feature f of the examples, with this horizon and these more lines.
fn f(horizon: String, more: String) -> String {
  "  - id: f\n    name: F\n    horizon: "
  <> horizon
  <> "\n    outcome: A person does a thing.\n    after: []\n"
  <> more
}

fn g() -> String {
  "  - id: g\n    name: G\n    horizon: later\n    after: []\n"
}

fn map(features: String) -> #(String, String) {
  #("docs/feature-map.yml", "features:\n" <> features)
}

/// What emrys says, as an answer or as a report.
fn said(words: List(String), content: List(#(String, String))) -> String {
  let outcome: Outcome = cli.run(words, files(content))
  case outcome {
    Answer(text) | Report(text) | Refusal(text) -> text
  }
}

/// A section of the cycle report, with no mark of bold text, for a map of
/// today and the map of the last report.
fn shown(name: String, today: String, then: String) -> String {
  let run =
    cycle_report([map(today), frame, last_report], [
      head("b2b2b2b"),
      branch("main"),
      commit("a1a1a1a", True),
      file_at("a1a1a1a", "docs/feature-map.yml", "features:\n" <> then),
      deleted("a1a1a1a..HEAD", []),
      deleted("HEAD", []),
      plans([]),
    ])
  section(page(run), name)
  |> string.replace("<strong>", "")
  |> string.replace("</strong>", "")
}
