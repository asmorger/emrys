//// The skills of emrys speak plainly: they ask emrys for its commands
//// first, and they show a Product Owner the brief formatted for reading.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/skill_texts
import gleam/list
import gleam/string
import support/spec.{feature}

const help_first =
  "Before your first command of emrys, run `emrys help --agent` and read it. Do not guess a command or an option: each one is in that list."

const heading = "## Talk to the Product Owner\n"

const formatted =
  "- Show each part of a brief or of a discovery note formatted for reading: the headings, the goals and the non-goals as lists, and the examples or the candidates as a table. Do not show the text of the file."

const plain_result =
  "- Run each command yourself. Say its result in one plain sentence: what changed, and what comes next."

const no_tools =
  "- Do not name a file path, a command, or a word of git (branch, commit, merge, push, pull request), unless the person asks for it."

const faults =
  "- When a command prints a fault or a warning, say what it means for the brief and what the person can decide. Do not show the output of the command."

const any_role =
  "These rules hold for each person who runs this skill, whatever their role."

const brief_decision =
  "\"The brief is proposed and saved on this computer. A developer writes the plan next.\""

const fast_forward_decision =
  "\"The brief is specified and saved on this computer. A developer writes the code next.\""

const words_of_git = [
  "branch", "commit", "merge", "push", "pull request", "emrys ", "docs/",
]

const of_the_product_owner = [
  "emrys-brief", "emrys-fast-forward", "emrys-discover",
]

const of_the_developer = [
  "emrys-plan", "emrys-specify", "emrys-implement", "emrys-close",
]

pub fn tests() {
  describe(
    "Skills that speak plainly",
    feature("plain-skills", [
      it(
        "the nine skills, emrys-brief, emrys-plan, emrys-specify, emrys-implement, emrys-close, emrys-fast-forward, emrys-discover, emrys-survey and emrys-recover: each says to run emrys help --agent before the first command of emrys, and not to guess a command or an option",
        fn() {
          skill_texts.all
          |> list.map(fn(skill) {
            #(skill.0, string.contains(skill.1, help_first))
          })
          |> should
          |> be_equal([
            #("emrys-brief", True),
            #("emrys-plan", True),
            #("emrys-specify", True),
            #("emrys-implement", True),
            #("emrys-close", True),
            #("emrys-fast-forward", True),
            #("emrys-discover", True),
            #("emrys-survey", True),
            #("emrys-recover", True),
          ])
          |> or_fail_with(
            "each skill should say to run emrys help --agent before its first command",
          )
        },
      ),
      it(
        "emrys-brief, emrys-fast-forward and emrys-discover: each has the same section \"Talk to the Product Owner\", which says to show each part of a brief or of a discovery note formatted for reading, with the goals and non-goals as lists and the examples or candidates as a table, and not the text of the file",
        fn() {
          let sections = list.map(of_the_product_owner, section)
          #(
            list.unique(sections) |> list.length,
            list.all(sections, string.contains(_, formatted)),
          )
          |> should
          |> be_equal(#(1, True))
          |> or_fail_with(
            "the three skills of the Product Owner should have one same section that asks for the brief formatted for reading",
          )
        },
      ),
      it(
        "the section \"Talk to the Product Owner\": says to run each command, to say its result in one plain sentence, and to name no file path, command or word of git (branch, commit, merge, push, pull request) unless the person asks for it",
        fn() {
          let text = section("emrys-brief")
          #(
            string.contains(text, plain_result),
            string.contains(text, no_tools),
          )
          |> should
          |> be_equal(#(True, True))
          |> or_fail_with(
            "the section should ask for a plain result and no tools in what the agent says",
          )
        },
      ),
      it(
        "the section \"Talk to the Product Owner\": says that for a fault or a warning of a command, the agent says what it means for the brief and what the person can decide, and does not show the output",
        fn() {
          section("emrys-brief")
          |> string.contains(faults)
          |> should
          |> be_equal(True)
          |> or_fail_with(
            "the section should say how to give a fault or a warning to the Product Owner",
          )
        },
      ),
      it(
        "the section \"Talk to the Product Owner\": says that it holds for each person who runs the skill, whatever their role",
        fn() {
          section("emrys-brief")
          |> string.contains(any_role)
          |> should
          |> be_equal(True)
          |> or_fail_with("the section should hold whatever the role")
        },
      ),
      it(
        "emrys-brief and emrys-fast-forward: the words that the agent says at the decision of the Product Owner name no branch and no commit, and emrys-plan, emrys-specify, emrys-implement and emrys-close have no section \"Talk to the Product Owner\"",
        fn() {
          let said = [
            #("emrys-brief", brief_decision),
            #("emrys-fast-forward", fast_forward_decision),
          ]
          #(
            list.map(said, fn(pair) {
              #(
                pair.0,
                string.contains(text(pair.0), pair.1),
                list.any(words_of_git, string.contains(pair.1, _)),
              )
            }),
            list.filter(of_the_developer, fn(name) {
              string.contains(text(name), heading)
            }),
          )
          |> should
          |> be_equal(
            #(
              [
                #("emrys-brief", True, False),
                #("emrys-fast-forward", True, False),
              ],
              [],
            ),
          )
          |> or_fail_with(
            "the words at the decision should name no git, and the skills of the developer should have no section for the Product Owner",
          )
        },
      ),
    ]),
  )
}

/// The text of a skill of emrys, by its name.
fn text(name: String) -> String {
  case list.key_find(skill_texts.all, name) {
    Ok(text) -> text
    Error(Nil) -> ""
  }
}

/// The section "Talk to the Product Owner" of a skill, up to the next
/// heading, or "" when the skill has none.
fn section(name: String) -> String {
  case string.split_once(text(name), heading) {
    Error(Nil) -> ""
    Ok(#(_, after)) ->
      case string.split_once(after, "\n## ") {
        Ok(#(body, _)) -> body
        Error(Nil) -> after
      }
  }
}
