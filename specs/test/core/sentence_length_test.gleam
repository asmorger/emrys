//// The skills of emrys write in ASD-STE100, and the check of a brief warns
//// about a sentence of Part 1 above its limit.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/skill_texts
import emrys/starting_files
import gleam/list
import gleam/string
import support/files.{files}
import support/outcome.{be_an_answer, have_exit_code}
import support/spec.{feature}

const map = #(
  "docs/feature-map.yml",
  "features:\n  - id: a\n    name: A\n    horizon: now\n",
)

const heading = "## Write in Simplified Technical English\n"

const rules = [
  "Write each text of the process in ASD-STE100, Simplified Technical English, Issue 9. This includes a brief, a record, a finding, a discovery note and an answer to the person.",
  "- Write at most 20 words in a sentence of a procedure, and at most 25 words in a description.",
  "- Write one instruction in a sentence.", "- Use the active voice.",
  "- Write one topic in a paragraph.",
  "- Give each word one meaning. A technical name that the project defines is allowed.",
]

const ok_line =
  "ok    docs/briefs/t.md (proposed)\n      The Product Owner's load: 2 decision(s) to judge (1 example row(s), 1 non-goal(s), 0 open question(s))."

pub fn tests() {
  describe(
    "Sentences in Simplified Technical English",
    feature("plain-skills", [
      it(
        "the eight skills: each has the same section \"Write in Simplified Technical English\", which names ASD-STE100 Issue 9, the limits of 20 words in a procedure and 25 in a description, one instruction in a sentence, the active voice, one topic in a paragraph and one meaning for each word, and covers a brief, a record, a finding, a discovery note and an answer",
        fn() {
          let sections =
            list.map(skill_texts.all, fn(skill) { section(skill.1) })
          #(
            list.length(sections),
            list.unique(sections) |> list.length,
            list.all(sections, fn(text) {
              list.all(rules, string.contains(text, _))
            }),
          )
          |> should
          |> be_equal(#(8, 1, True))
          |> or_fail_with(
            "each of the eight skills should have the same section on ASD-STE100, with its rules",
          )
        },
      ),
      it(
        "brief check, a sentence of 26 words in \"Why\": warns about docs/briefs/t.md that \"Why\" has a sentence of 26 words, above the 25 of ASD-STE100, and shows its first five words, with exit code 0",
        fn() {
          check(brief("proposed", sentence(26), "- g", "- n", "i", "r", ""))
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            ok_line
            <> "\nwarn  docs/briefs/t.md: \"Why\" has a sentence of 26 words, above the 25 of ASD-STE100: \"word word word word word ...\"",
          )
          |> or_fail_with("a sentence of 26 words should give a warning")
        },
      ),
      it(
        "brief check, a sentence of 25 words in \"Why\" and a goal of 22 words: no warning about a sentence, with exit code 0",
        fn() {
          check(brief(
            "proposed",
            sentence(25),
            "- " <> sentence(22),
            "- n",
            "i",
            "r",
            "",
          ))
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(ok_line)
          |> or_fail_with("25 words and 22 words are in the limit")
        },
      ),
      it(
        "brief check, a sentence of 24 words with the command `emrys brief advance t --by \"A\"` in backticks: the text in backticks is one word, and no warning",
        fn() {
          let why =
            string.repeat("word ", 23) <> "`emrys brief advance t --by \"A\"`."
          check(brief("proposed", why, "- g", "- n", "i", "r", ""))
          |> should
          |> be_an_answer()
          |> be_equal(ok_line)
          |> or_fail_with("a text in backticks should be one word")
        },
      ),
      it(
        "brief check, an expected result of one sentence of 30 words in row 2 of \"Examples from the domain\": warns that this section, row 2, has a sentence of 30 words, and the cell of the source is not counted",
        fn() {
          let rows =
            "| s | i | r |\n| "
            <> sentence(40)
            <> " | i | "
            <> sentence(30)
            <> " |\n"
          check(brief_with_rows("proposed", rows))
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    docs/briefs/t.md (proposed)\n      The Product Owner's load: 3 decision(s) to judge (2 example row(s), 1 non-goal(s), 0 open question(s)).\nwarn  docs/briefs/t.md: \"Examples from the domain\", row 2, has a sentence of 30 words, above the 25 of ASD-STE100: \"word word word word word ...\"",
          )
          |> or_fail_with(
            "the expected result of row 2 should be counted, and the source should not",
          )
        },
      ),
      it(
        "brief check, a sentence of 40 words in \"Decisions\" of Part 2: no warning about a sentence",
        fn() {
          check(brief(
            "proposed",
            "x",
            "- g",
            "- n",
            "i",
            "r",
            "\n## Decisions\n- " <> sentence(40) <> "\n",
          ))
          |> should
          |> be_an_answer()
          |> be_equal(ok_line)
          |> or_fail_with("Part 2 should not be counted")
        },
      ),
      it(
        "brief check, a brief with the status specified and a non-goal of 26 words: the same warning for \"Non-goals\", with exit code 0, and the status does not change",
        fn() {
          let text =
            brief("specified", "x", "- g", "- " <> sentence(26), "i", "r", "")
          let fake = files([map, #("docs/briefs/t.md", text)])
          let outcome = cli.run(["brief", "check"], fake)
          #(outcome, fake.read("docs/briefs/t.md"))
          |> should
          |> be_equal(#(
            cli.Answer(
              "ok    docs/briefs/t.md (specified)\n      The Product Owner's load: 2 decision(s) to judge (1 example row(s), 1 non-goal(s), 0 open question(s)).\nwarn  docs/briefs/t.md: \"Non-goals\" has a sentence of 26 words, above the 25 of ASD-STE100: \"word word word word word ...\"",
            ),
            Ok(text),
          ))
          |> or_fail_with(
            "a specified brief should get the warning, with exit code 0, and keep its status",
          )
        },
      ),
      it(
        "brief check, a goal of 10 words with the ending (spec: <a sentence of 40 words>): the ending is not counted, and no warning",
        fn() {
          let goal = "- " <> sentence(10) <> " (spec: " <> sentence(40) <> ")"
          check(brief("proposed", "x", goal, "- n", "i", "r", ""))
          |> should
          |> be_an_answer()
          |> be_equal(ok_line)
          |> or_fail_with("the ending should not be counted")
        },
      ),
      it(
        "brief check, a new brief from the template: no warning about a sentence",
        fn() {
          let text =
            starting_files.brief
            |> string.replace("<short name of the change>", "t")
            |> string.replace("<id from docs/feature-map.yml, or none>", "a")
          check(text)
          |> should
          |> be_an_answer()
          |> be_equal("ok    docs/briefs/t.md (draft)")
          |> or_fail_with("the text of the template should not be counted")
        },
      ),
    ]),
  )
}

fn check(brief: String) -> cli.Outcome {
  cli.run(["brief", "check"], files([map, #("docs/briefs/t.md", brief)]))
}

/// A sentence of this number of words, with a full stop.
fn sentence(words: Int) -> String {
  string.repeat("word ", words - 1) <> "end."
}

fn brief(
  status: String,
  why: String,
  goal: String,
  non_goal: String,
  input: String,
  result: String,
  part_two: String,
) -> String {
  "# Brief: t\n\nStatus: "
  <> status
  <> "\nFeature: a\n\n## Why\n"
  <> why
  <> "\n\n## Done when\nx\n\n## Goals\n"
  <> goal
  <> "\n\n## Non-goals\n"
  <> non_goal
  <> "\n\n## Examples from the domain\n| Source | Input | Expected result |\n|---|---|---|\n| s | "
  <> input
  <> " | "
  <> result
  <> " |\n\n<!-- PART 2: PLAN. -->\n\n## Verified facts\n| Fact | How |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n"
  <> part_two
}

fn brief_with_rows(status: String, rows: String) -> String {
  "# Brief: t\n\nStatus: "
  <> status
  <> "\nFeature: a\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| Source | Input | Expected result |\n|---|---|---|\n"
  <> rows
  <> "\n## Verified facts\n| Fact | How |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n"
}

/// The section on ASD-STE100 of a skill, up to the next heading, or "".
fn section(text: String) -> String {
  case string.split_once(text, heading) {
    Error(Nil) -> ""
    Ok(#(_, after)) ->
      case string.split_once(after, "\n## ") {
        Ok(#(body, _)) -> body
        Error(Nil) -> after
      }
  }
}
