import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{type Outcome, Answer, Report}
import emrys/files.{Files}
import gleam/list
import gleam/string
import support/brief_text
import support/files.{files, files_and_git, files_changed} as _
import support/spec.{feature}

const above =
  "docs/briefs/c.md: The folder has 3 briefs. The limit is 2 (tools/settings.env). Close a brief before this one starts."

pub fn tests() {
  describe(
    "A limit for the briefs of the folder",
    feature("briefs-at-their-turn", [
      it(
        "check, with BRIEF_LIMIT=2, when the folder has the specified briefs a and b and the draft c: \"FAIL  docs/briefs/c.md: The folder has 3 briefs. The limit is 2 (tools/settings.env). Close a brief before this one starts.\"",
        fn() {
          cli.run(["check"], files(folder("BRIEF_LIMIT=2\n", "draft")))
          |> lines_about_the_limit
          |> should
          |> be_equal(#(1, ["FAIL  " <> above]))
          |> or_fail_with("a brief that is not specified cannot start")
        },
      ),
      it(
        "check --changed, with BRIEF_LIMIT=2, when the folder has the specified briefs a and b and the draft c, and git shows no brief as changed: \"warn  docs/briefs/c.md: The folder has 3 briefs. The limit is 2 (tools/settings.env). Close a brief before this one starts.\", and no fault",
        fn() {
          cli.run(
            ["check", "--changed"],
            files_changed(folder("BRIEF_LIMIT=2\n", "draft"), []),
          )
          |> lines_about_the_limit
          |> should
          |> be_equal(#(0, ["warn  " <> above]))
          |> or_fail_with("a brief that is not changed gives a warning")
        },
      ),
      it(
        "brief advance c --by P, with BRIEF_LIMIT=2, for the draft c when the folder has the specified briefs a and b: the fault \"docs/briefs/c.md: The folder has 3 briefs. The limit is 2 (tools/settings.env). Close a brief before this one starts.\", then \"FAIL  The checks fail, so nothing was committed and the status is \"draft\" again. Correct the faults, then run this command again.\"",
        fn() {
          // The files take no write, and git has no answer for a commit:
          // each of them stops this test.
          let assert Report(shown) =
            cli.run(
              ["brief", "advance", "c", "--by", "P"],
              Files(
                ..files_and_git(folder("BRIEF_LIMIT=2\n", "draft"), [
                  #("rev-parse --is-inside-work-tree", Ok("true\n")),
                  #("rev-parse --verify -q main", Ok("abc\n")),
                  #("rev-parse --abbrev-ref HEAD", Ok("main\n")),
                  #("rev-parse --verify -q plan/c", Error("")),
                  #("checkout -q -b plan/c", Ok("")),
                ]),
                on_main: fn(_) { False },
                changed: fn() { Ok(["docs/briefs/c.md"]) },
              ),
            )
          string.split(shown, "\n")
          |> list.filter(string.starts_with(_, "FAIL"))
          |> should
          |> be_equal([
            "FAIL  " <> above,
            "FAIL  The checks fail, so nothing was committed and the status is \"draft\" again. Correct the faults, then run this command again.",
          ])
          |> or_fail_with("the limit stops the status")
        },
      ),
      it(
        "check, with BRIEF_LIMIT=2, when the folder has the specified briefs a, b and c: \"warn  docs/briefs: The folder has 3 briefs. The limit is 2 (tools/settings.env).\", and no fault",
        fn() {
          cli.run(["check"], files(folder("BRIEF_LIMIT=2\n", "specified")))
          |> lines_about_the_limit
          |> should
          |> be_equal(
            #(0, [
              "warn  docs/briefs: The folder has 3 briefs. The limit is 2 (tools/settings.env).",
            ]),
          )
          |> or_fail_with("no brief starts, so nothing stops")
        },
      ),
      it(
        "check, when the folder has the specified briefs a and b and the draft c: has no line about a limit with BRIEF_LIMIT=3, and none with no BRIEF_LIMIT in the settings, as today",
        fn() {
          [
            cli.run(["check"], files(folder("BRIEF_LIMIT=3\n", "draft"))),
            cli.run(["check"], files(folder("", "draft"))),
          ]
          |> list.map(lines_about_the_limit)
          |> should
          |> be_equal([#(0, []), #(0, [])])
          |> or_fail_with("at the limit, and with no limit, nothing is said")
        },
      ),
      it(
        "brief new z f, when the feature f has the horizon \"later\": \"ok    created docs/briefs/z.md\", then \"note  The feature \"f\" has the horizon \"later\", and not \"now\". The Product Owner decides when its work starts.\"",
        fn() {
          new_brief("later")
          |> should
          |> be_equal(Answer(
            "ok    created docs/briefs/z.md\n      Next: the Product Owner writes Part 1 with the skill emrys-brief.\nnote  The feature \"f\" has the horizon \"later\", and not \"now\". The Product Owner decides when its work starts.",
          ))
          |> or_fail_with("a feature that does not start now is named")
        },
      ),
      it(
        "brief new z f, when the feature f has the horizon \"now\" or \"shipped\": has no line about a horizon, as today",
        fn() {
          let today =
            Answer(
              "ok    created docs/briefs/z.md\n      Next: the Product Owner writes Part 1 with the skill emrys-brief.",
            )
          [new_brief("now"), new_brief("shipped")]
          |> should
          |> be_equal([today, today])
          |> or_fail_with("work at its turn gets no line")
        },
      ),
    ]),
  )
}

/// A folder with these settings, the specified briefs a and b, and the
/// brief c at this status.
fn folder(settings: String, status_of_c: String) -> List(#(String, String)) {
  let brief = fn(name, status) {
    #(
      "docs/briefs/" <> name <> ".md",
      brief_text.written() |> brief_text.at(status) |> brief_text.text,
    )
  }
  [
    #("docs/feature-map.yml", "features: []\n"),
    #("tools/settings.env", settings),
    brief("a", "specified"),
    brief("b", "specified"),
    brief("c", status_of_c),
  ]
}

/// The exit code, and the lines that say "The folder has".
fn lines_about_the_limit(outcome: Outcome) -> #(Int, List(String)) {
  let text = case outcome {
    Answer(text) | Report(text) -> text
    _ -> ""
  }
  #(
    cli.exit_code(outcome),
    string.split(text, "\n")
      |> list.filter(string.contains(_, "The folder has")),
  )
}

/// `emrys brief new z f`, when the feature f has this horizon.
fn new_brief(horizon: String) -> Outcome {
  cli.run(
    ["brief", "new", "z", "f"],
    Files(
      ..files([
        #(
          "docs/feature-map.yml",
          "features:\n  - id: f\n    name: F\n    horizon: " <> horizon <> "\n",
        ),
        #("templates/brief.md", "# Brief\n\nStatus: draft\nFeature: <id>\n"),
      ]),
      write: fn(_, _) { Ok(Nil) },
    ),
  )
}
