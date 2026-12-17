import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief_close
import emrys/cli.{Answer, Report}
import emrys/ending.{Expires, NoEnding, Spec, Test}
import emrys/files.{Files}
import support/files.{files, files_and_programs} as _
import support/spec.{feature}

const closed =
  "ok    closed and deleted docs/briefs/x.md\n      Commit this deletion in the implementation pull request. The version history keeps the text."

const stays =
  "\nThe brief stays. Correct the lines above and run the command again."

const no_ending =
  " has no ending. End it with (spec: <name of the specification that states it>), (test: <name of the test, as \"emrys spec list <feature> --all\" shows it>), (record: <path>), or (expires)."

pub fn tests() {
  describe(
    "brief close: the endings of goals and rows",
    feature("advance", [
      it("the ending of - g (test: a b) is the test \"a b\"", fn() {
        brief_close.ending("- g (test: a b)")
        |> should
        |> be_equal(Test("a b"))
        |> or_fail_with("a test")
      }),
      it(
        "the ending of a goal - g (spec: says (x) and (y)) is the specification \"says (x) and (y)\": the parentheses inside are in pairs",
        fn() {
          brief_close.paired_ending("- g (spec: says (x) and (y))")
          |> should
          |> be_equal(Spec("says (x) and (y)"))
          |> or_fail_with("pairs")
        },
      ),
      it("the ending of a goal - g (b) (expires) is (expires)", fn() {
        brief_close.paired_ending("- g (b) (expires)  ")
        |> should
        |> be_equal(Expires(""))
        |> or_fail_with("two groups")
      }),
      it(
        "the ending of a goal - g (spec: a)) has one \")\" too many: no ending",
        fn() {
          brief_close.paired_ending("- g (spec: a))")
          |> should
          |> be_equal(NoEnding)
          |> or_fail_with("one too many")
        },
      ),
      it("the ending of a goal - g (expires (x)) is (expires) with text", fn() {
        brief_close.paired_ending("- g (expires (x))")
        |> should
        |> be_equal(Expires("(x)"))
        |> or_fail_with("text in pairs")
      }),
      it(
        "a goal with (spec: <a sentence with parentheses>) that a specification has: the brief closes",
        fn() {
          close(
            "- g (spec: ends with (expires) and (x))",
            "| s | i | r (expires) |\n",
            [
              #(
                "specs/test/core/a_test.gleam",
                "feature(\"a\", [it(\"ends with (expires) and (x)\", fn() { Nil })])",
              ),
            ],
            "- n (expires)",
          )
          |> should
          |> be_equal(Answer(closed))
          |> or_fail_with("a sentence with parentheses")
        },
      ),
      it(
        "a non-goal with (test: <name>) and no adapter for the stack engine: the test cannot be checked, as for a goal",
        fn() {
          close(
            "- g (expires)",
            "| s | i | r (expires) |\n",
            [],
            "- n (test: t)",
          )
          |> should
          |> be_equal(Report(
            "FAIL  Non-goals: the test \"t\" cannot be checked: emrys.toml has no adapter for the stack engine, and the full page of the feature comes from it."
            <> stays,
          ))
          |> or_fail_with("a non-goal")
        },
      ),
      it(
        "a goal with (record: <path that does not exist>): the record does not exist, under Goals",
        fn() {
          close(
            "- g (record: p)",
            "| s | i | r (expires) |\n",
            [],
            "- n (expires)",
          )
          |> should
          |> be_equal(Report(
            "FAIL  Goals: the record \"p\" does not exist. Create it with \"emrys record new\"."
            <> stays,
          ))
          |> or_fail_with("a record")
        },
      ),
      it(
        "a goal with (spec: <a name that no specification has>): the fault of a missing specification, under Goals",
        fn() {
          close(
            "- g (spec: gone)",
            "| s | i | r (expires) |\n",
            [],
            "- n (expires)",
          )
          |> should
          |> be_equal(Report(
            "FAIL  Goals: no specification file has the name \"gone\". Give the exact name of the specification that states this line, or write that specification."
            <> stays,
          ))
          |> or_fail_with("a missing specification")
        },
      ),
      it("a row with (expires: x): write (expires) with no text", fn() {
        close(
          "- g (expires)",
          "| s | i | r (expires: x) |\n",
          [],
          "- n (expires)",
        )
        |> should
        |> be_equal(Report(
          "FAIL  Examples: \"r (expires: x)\": write (expires) with no text. If a specification states this line, end it with (spec: <name>)."
          <> stays,
        ))
        |> or_fail_with("expires with text")
      }),
      it(
        "a row with its ending in the input, not the expected result: has no ending",
        fn() {
          close(
            "- g (expires)",
            "| s | i (expires) | r |\n",
            [],
            "- n (expires)",
          )
          |> should
          |> be_equal(Report(
            "FAIL  Examples: the row \"| s | i (expires) | r |\""
            <> no_ending
            <> stays,
          ))
          |> or_fail_with("the ending in the input")
        },
      ),
      it(
        "a goal and a row as the template writes them, with \"<\": are not read, and the brief closes",
        fn() {
          close(
            "- <What this change does>",
            "| <source> | <input> | <result> |\n",
            [],
            "- n (expires)",
          )
          |> should
          |> be_equal(Answer(closed))
          |> or_fail_with("the template")
        },
      ),
      it(
        "a row with (test: <a recorded case>) that the page shows under \"Recorded cases\": the brief closes",
        fn() {
          close_with_page(
            "| s | i | r (test: record missing) |\n",
            Ok("## Recorded cases: brief close\n\n- record missing\n\n"),
          )
          |> should
          |> be_equal(Answer(closed))
          |> or_fail_with("a recorded case")
        },
      ),
      it(
        "a row with (test: two), and only a test \"two names\" on the page: no test has the name, because a part of a name is not the name",
        fn() {
          close_with_page(
            "| s | i | r (test: two) |\n",
            Ok("## Tests: a\n\n- two names\n\n"),
          )
          |> should
          |> be_equal(Report(
            "FAIL  Examples: no test has the name \"two\". Give the name as \"emrys spec list a --all\" shows it, or write that test."
            <> stays,
          ))
          |> or_fail_with("a part of a name")
        },
      ),
      it(
        "a row with (test: two names), and a heading \"## Tests: two names\": a heading is not a name",
        fn() {
          close_with_page(
            "| s | i | r (test: two names) |\n",
            Ok("## Tests: two names\n\n- one\n\n"),
          )
          |> should
          |> be_equal(Report(
            "FAIL  Examples: no test has the name \"two names\". Give the name as \"emrys spec list a --all\" shows it, or write that test."
            <> stays,
          ))
          |> or_fail_with("a heading")
        },
      ),
      it(
        "a row with (test: <a name with a quote>): the name is found as the page writes it",
        fn() {
          close_with_page(
            "| s | i | r (test: says \"x\") |\n",
            Ok("## Tests: a\n\n- says \"x\"\n\n"),
          )
          |> should
          |> be_equal(Answer(closed))
          |> or_fail_with("a quote")
        },
      ),
      it(
        "a row with (test: <name>), and an engine adapter that does not run: the test cannot be checked",
        fn() {
          close_with_page("| s | i | r (test: two names) |\n", Error(Nil))
          |> should
          |> be_equal(Report(
            "FAIL  Examples: the test \"two names\" cannot be checked: adapter engine render a tests did not run."
            <> stays,
          ))
          |> or_fail_with("no run")
        },
      ),
      it(
        "faults in each section: in the order of the brief, goals, non-goals, rows, then decisions",
        fn() {
          cli.run(
            ["brief", "close", "x"],
            files([
              #(
                "docs/briefs/x.md",
                "Status: specified\nFeature: a\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I | R |\n|---|---|---|\n| s | i | r |\n\n## Decisions\n- d\n",
              ),
            ]),
          )
          |> should
          |> be_equal(Report(
            "FAIL  Goals: \"- g\""
            <> no_ending
            <> "\nFAIL  Non-goals: \"- n\" has no ending. End it with (spec: <name of the specification that states it>), (test: <name of the test, as \"emrys spec list <feature> --all\" shows it>), (record: <path>), or (expires).\nFAIL  Examples: the row \"| s | i | r |\""
            <> no_ending
            <> "\nFAIL  Decisions: \"- d\" has no ending. End it with (spec: <name of the specification that states it>), (test: <name of the test, as \"emrys spec list <feature> --all\" shows it>), (record: <path>), or (expires)."
            <> stays,
          ))
          |> or_fail_with("the order")
        },
      ),
    ]),
  )
}

fn close(
  goal: String,
  rows: String,
  more: List(#(String, String)),
  non_goal: String,
) -> cli.Outcome {
  cli.run(
    ["brief", "close", "x"],
    Files(
      ..files([
        #(
          "docs/briefs/x.md",
          "Status: specified\nFeature: a\n\n## Goals\n"
            <> goal
            <> "\n\n## Non-goals\n"
            <> non_goal
            <> "\n\n## Examples from the domain\n| Source | Input | Expected result |\n|---|---|---|\n"
            <> rows
            <> "\n## Decisions\n\n\n## Review triggers\n- Architecture: no\n",
        ),
        ..more
      ]),
      remove: fn(_) { Ok(Nil) },
    ),
  )
}

/// A brief of the feature "a" with these rows, and the page of its tests that
/// the engine adapter gives.
fn close_with_page(rows: String, page: Result(String, Nil)) -> cli.Outcome {
  cli.run(
    ["brief", "close", "x"],
    Files(
      ..files_and_programs(
        [
          #(
            "docs/briefs/x.md",
            "Status: specified\nFeature: a\n\n## Goals\n- g (expires)\n\n## Non-goals\n- n (expires)\n\n## Examples from the domain\n| Source | Input | Expected result |\n|---|---|---|\n"
              <> rows
              <> "\n## Decisions\n\n\n## Review triggers\n- Architecture: no\n",
          ),
          #(
            "docs/feature-map.yml",
            "features:\n  - id: a\n    name: A\n    horizon: now\n",
          ),
          #(
            "emrys.toml",
            "[[stacks]]\nname = 'engine'\nadapter = 'adapter engine'\n\n[[stacks]]\nname = 'client'\n",
          ),
        ],
        [#("adapter engine render a tests", page)],
      ),
      remove: fn(_) { Ok(Nil) },
    ),
  )
}
