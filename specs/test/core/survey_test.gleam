//// The skill emrys-survey, as an agent reads it, and its place in the list
//// of the skills.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/skill_texts
import gleam/list
import gleam/result
import gleam/string
import support/install.{install, uninstall}
import support/spec.{feature}

fn skill() -> String {
  let assert Ok(text) = list.key_find(skill_texts.all, "emrys-survey")
  text
}

/// For each text, whether the skill emrys-survey says it.
fn skill_says(texts: List(String)) -> List(Bool) {
  let text = skill()
  list.map(texts, string.contains(text, _))
}

/// The section "Stop" of the skill, to the next heading.
fn stop() -> String {
  let assert Ok(#(_, rest)) = string.split_once(skill(), "\n## Stop\n")
  string.split_once(rest, "\n## ")
  |> result.map(fn(parts) { parts.0 })
  |> result.unwrap(rest)
}

pub fn tests() {
  describe(
    "The survey of an upstream source",
    feature("source-survey", [
      it(
        "the skill emrys-survey, for a field with 20 different values or fewer, such as the mark of the MVP: the skill says that the survey names each value of the field, with its count",
        fn() {
          skill_says([
            "- A field with 20 different values or fewer is a closed set. Name each value of the field, with its count.",
          ])
          |> should
          |> be_equal([True])
          |> or_fail_with(
            "the skill should say to name each value of a closed set, with its count",
          )
        },
      ),
      it(
        "the skill emrys-survey, for a field of free text, such as the description of a requirement: the skill says that the survey gives the type of the field, its shortest and its longest length, and three samples. The samples are the shortest value, the longest value, and one of a common length",
        fn() {
          skill_says([
            "- For a field of free text, give its type, its shortest length and its longest length. Give three samples: the shortest value, the longest value, and one of a common length.",
          ])
          |> should
          |> be_equal([True])
          |> or_fail_with(
            "the skill should say to give the type, the lengths and three samples of a field of free text",
          )
        },
      ),
      it(
        "the skill emrys-survey, for an identifier field: the skill says that the survey gives the form of the identifier, with two samples. It says whether each value is unique, and names each field that refers to it",
        fn() {
          skill_says([
            "- For an identifier field, give the form of the identifier, with two samples. Say whether each value is unique. Name each field that refers to it.",
          ])
          |> should
          |> be_equal([True])
          |> or_fail_with(
            "the skill should say to give the form, the samples, the uniqueness and the references of an identifier",
          )
        },
      ),
      it(
        "the skill emrys-survey, for an object whose keys are data, such as the names of modules, and not names of fields: the skill says that the survey states that the keys are data, and gives their count. The survey treats the keys as one field, with the rules of the other rows",
        fn() {
          skill_says([
            "- When the keys of an object are data, such as the names of modules, and not names of fields, say so, and give their count. Treat the keys as one field, with the rules of this list.",
          ])
          |> should
          |> be_equal([True])
          |> or_fail_with(
            "the skill should say to say that the keys are data, count them, and treat them as one field",
          )
        },
      ),
      it(
        "the skill emrys-survey, for a source with no structure, such as a page of prose: the skill says that the agent writes no survey for it. The agent tells the person that the source has no structure to survey, and names the discovery note as the place for such a request",
        fn() {
          skill_says([
            "A source with no structure, such as a page of prose, gets no survey.",
            "Write no survey for it. Tell the person that the source has no structure to survey.",
            "A request in prose belongs in a discovery note: run `emrys discovery new <name>`, then use the skill emrys-discover.",
          ])
          |> should
          |> be_equal([True, True, True])
          |> or_fail_with(
            "the skill should say to refuse a source with no structure, and name the discovery note",
          )
        },
      ),
      it(
        "the skill emrys-survey, for a source too large for the agent to read whole: the skill says that the agent counts the whole source with a script, and does not estimate from a part of it. The survey says how each count was made, so that a person can run it again",
        fn() {
          skill_says([
            "A source can be too large for you to read whole.",
            "Count the whole source with a script. Do not estimate a count from a part of the source.",
            "Write in the survey how you made each count, so that a person can run it again.",
          ])
          |> should
          |> be_equal([True, True, True])
          |> or_fail_with(
            "the skill should say to count the whole source with a script, and say how",
          )
        },
      ),
      it(
        "the skill emrys-survey, when the survey is written: the skill says that the agent stops, and asks the person one question: \"Is this survey correct?\" The skill names no role for that person. The agent does not start the ledger or the adapter",
        fn() {
          let text = stop()
          #(
            string.contains(
              text,
              "When the survey is written, stop, and ask the person one question: \"Is this survey correct?\"",
            ),
            list.map(
              ["Product Owner", "architect", "developer"],
              string.contains(text, _),
            ),
            string.contains(
              text,
              "Do not start the ledger of the statements or the adapter of the source.",
            ),
          )
          |> should
          |> be_equal(#(True, [False, False, False], True))
          |> or_fail_with(
            "the skill should stop at the question of the person, name no role, and start no other work",
          )
        },
      ),
      it(
        "skills install, profile and .claude: writes emrys-survey as the eighth skill, to ~/.claude/skills/emrys-survey/SKILL.md, after emrys-discover, and skills remove removes it with the other eight",
        fn() {
          let installed =
            install([], "repository", [Ok("profile"), Ok(".claude")])
          let uninstalled =
            uninstall(installed.files, "repository", [
              Ok("profile"),
              Ok(".claude"),
            ])
          #(
            string.split(installed.text, "\n") |> list.drop(6) |> list.take(2),
            list.key_find(
              installed.files,
              "home/.claude/skills/emrys-survey/SKILL.md",
            )
              |> result.is_ok,
            string.split(uninstalled.text, "\n")
              |> list.filter(string.starts_with(_, "ok    removed"))
              |> list.length,
            string.contains(
              uninstalled.text,
              "ok    removed <root>/home/.claude/skills/emrys-survey",
            ),
            uninstalled.files,
          )
          |> should
          |> be_equal(
            #(
              [
                "ok    wrote <root>/home/.claude/skills/emrys-discover/SKILL.md",
                "ok    wrote <root>/home/.claude/skills/emrys-survey/SKILL.md",
              ],
              True,
              9,
              True,
              [],
            ),
          )
          |> or_fail_with(
            "emrys-survey should be the eighth skill, and uninstall should remove it",
          )
        },
      ),
    ]),
  )
}
