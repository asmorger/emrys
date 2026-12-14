//// The skill emrys-recover, as an agent reads it, and its place in the list
//// of the skills.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/skill_texts
import gleam/list
import gleam/result
import gleam/string
import support/install.{install, uninstall}
import support/spec.{feature}

/// For each text, whether the skill emrys-recover says it.
fn skill_says(texts: List(String)) -> List(Bool) {
  let assert Ok(text) = list.key_find(skill_texts.all, "emrys-recover")
  list.map(texts, string.contains(text, _))
}

pub fn tests() {
  describe(
    "The skill emrys-recover",
    feature("code-archaeology", [
      it(
        "the skill emrys-recover, when a person asks for a recovery and names no part: the skill says that the agent proposes the parts of the code, with their folders, and asks which one first. It writes no note before the answer",
        fn() {
          skill_says([
            "2. If the person names no part, propose the parts of the code, with\n   their folders. Ask which one first. Write no note before the answer.",
          ])
          |> should
          |> be_equal([True])
          |> or_fail_with(
            "with no part named, the agent should propose the parts and wait",
          )
        },
      ),
      it(
        "the skill emrys-recover, for the aggregate Invoice with its code and tests: the skill says that the agent writes one discovery note, recover-<part>, with a candidate for each feature of the part and its files as the source, and below the table the sentences of each candidate, each with its evidence: the test that checks it now, or \"no test\"",
        fn() {
          skill_says([
            "1. Run `emrys discovery new recover-<part>`.",
            "3. Write a candidate in the table \"## Candidates\" for each feature of the\n   part. The source of a candidate is its files.",
            "5. Below the table, write a section \"## Sentences\", with a heading for\n   each candidate.",
            "6. Give each sentence its evidence: the test that checks it now, or\n   \"no test\".",
          ])
          |> should
          |> be_equal([True, True, True, True])
          |> or_fail_with(
            "the note should have candidates with files and sentences with evidence",
          )
        },
      ),
      it(
        "the skill emrys-recover, for a candidate whose outcome a feature of the map has already: the skill says that its open questions name that feature, and that the agent writes no second feature",
        fn() {
          skill_says([
            "If one exists, name that feature in the open questions of\n   the candidate. Write no second feature.",
          ])
          |> should
          |> be_equal([True])
          |> or_fail_with(
            "a feature that exists should be named, and not written again",
          )
        },
      ),
      it(
        "the skill emrys-recover, when the note is written: the skill says that the agent stops, and asks the Product Owner one question: \"Which candidates enter the map, and is each sentence what the code must do?\"",
        fn() {
          skill_says([
            "When the note is written, stop. Ask the Product Owner one question:\n\"Which candidates enter the map, and is each sentence what the code must do?\"",
          ])
          |> should
          |> be_equal([True])
          |> or_fail_with(
            "the skill should stop at one question for the Product Owner",
          )
        },
      ),
      it(
        "the skill emrys-recover, when the Product Owner lets the candidate Send an invoice enter: the skill says that the agent writes the feature with the horizon built and the area that the Product Owner agrees, and the ending \"feature <id>\" in the note",
        fn() {
          skill_says([
            "2. Write the feature in `docs/feature-map.yml`: the id, a name, the\n   outcome of the candidate, the area, and the horizon `built`.",
            "1. Propose an id, lower case words with hyphens, and an area of the map.\n   Wait for the agreement of the Product Owner.",
            "3. Write the ending `feature <id>` in the row of the candidate.",
          ])
          |> should
          |> be_equal([True, True, True])
          |> or_fail_with(
            "a candidate that enters should be built, in an agreed area, with its ending",
          )
        },
      ),
      it(
        "the skill emrys-recover, for a sentence that the Product Owner says shows a defect: the skill says that it becomes no specification, that the note marks it \"defect: <reason>\", and that the agent tells the person to put it in the tracker of the team",
        fn() {
          skill_says([
            "For a sentence that the Product Owner says shows a defect: it becomes\nno specification. Mark it \"defect: <reason>\" in the note. Tell the\nperson to put it in the tracker of the team.",
          ])
          |> should
          |> be_equal([True])
          |> or_fail_with(
            "a defect should become no specification, and go to the tracker",
          )
        },
      ),
      it(
        "the skill emrys-recover, for the approved sentences of Send an invoice: the skill says that the agent writes specifications with the feature id that pass on the code as it is, and before the commit changes the expected value of each one, sees it fail, and puts it back",
        fn() {
          skill_says([
            "1. Write each sentence as a specification with the feature id, in the\n   form of the stack records. It must pass on the code as it is.",
            "3. Before the commit, change the expected value of each specification. See it fail, and put the value back.",
          ])
          |> should
          |> be_equal([True, True])
          |> or_fail_with(
            "each specification should pass on the code and fail once on purpose",
          )
        },
      ),
      it(
        "the skill emrys-recover, when each approved sentence of a built feature passes: the skill says that the agent asks the Product Owner whether the feature is shipped, and does not set the horizon",
        fn() {
          skill_says([
            "When each approved sentence of a built feature passes, ask the Product Owner whether the feature is shipped.\nDo not set the horizon: \"shipped\" is their decision.",
          ])
          |> should
          |> be_equal([True])
          |> or_fail_with("the agent should ask about shipped and not set it")
        },
      ),
      it(
        "skills install, profile and .claude: writes emrys-recover as the ninth skill, to ~/.claude/skills/emrys-recover/SKILL.md, after emrys-survey, and skills remove removes it with the other eight",
        fn() {
          let installed =
            install([], "repository", [Ok("profile"), Ok(".claude")])
          let uninstalled =
            uninstall(installed.files, "repository", [
              Ok("profile"),
              Ok(".claude"),
            ])
          #(
            string.split(installed.text, "\n") |> list.drop(7) |> list.take(2),
            list.key_find(
              installed.files,
              "home/.claude/skills/emrys-recover/SKILL.md",
            )
              |> result.is_ok,
            string.split(uninstalled.text, "\n")
              |> list.filter(string.starts_with(_, "ok    removed"))
              |> list.length,
            string.contains(
              uninstalled.text,
              "ok    removed <root>/home/.claude/skills/emrys-recover",
            ),
            uninstalled.files,
          )
          |> should
          |> be_equal(
            #(
              [
                "ok    wrote <root>/home/.claude/skills/emrys-survey/SKILL.md",
                "ok    wrote <root>/home/.claude/skills/emrys-recover/SKILL.md",
              ],
              True,
              9,
              True,
              [],
            ),
          )
          |> or_fail_with(
            "emrys-recover should be the ninth skill, and uninstall should remove it",
          )
        },
      ),
    ]),
  )
}
