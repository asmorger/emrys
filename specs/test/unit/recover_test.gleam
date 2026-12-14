//// The skill emrys-recover: what its text says beside the rows of the brief.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/ready
import emrys/skill_texts
import gleam/list
import gleam/string
import support/spec.{feature}

fn says(text: String) -> Bool {
  let assert Ok(skill) = list.key_find(skill_texts.all, "emrys-recover")
  string.contains(skill, text)
}

pub fn tests() {
  describe(
    "The skill emrys-recover, its text",
    feature("code-archaeology", [
      it(
        "the skill emrys-recover, the specifications: a developer approves them before the commit, which names them",
        fn() {
          says(
            "5. Show the specifications to a developer. A developer approves them\n   before the commit, and you name them in the message.",
          )
          |> should
          |> be_equal(True)
          |> or_fail_with("a developer should approve the specifications")
        },
      ),
      it("the skill emrys-recover, a defect: the code does not change", fn() {
        #(
          says("- Do not change the code, also for a defect."),
          says(
            "If it fails, the sentence or the specification is wrong: do not change the code.",
          ),
        )
        |> should
        |> be_equal(#(True, True))
        |> or_fail_with("the skill should not change the code")
      }),
      it(
        "the skill emrys-recover, the end of a note: deleted in its own commit when each candidate has an ending and its specifications are committed",
        fn() {
          says(
            "When each candidate has an ending and its specifications are committed,\ndelete the note in its own commit.",
          )
          |> should
          |> be_equal(True)
          |> or_fail_with("the note should be deleted at its end")
        },
      ),
      it(
        "the skill emrys-recover, a part with more sentences than PO_LOAD_LIMIT: a smaller part is proposed",
        fn() {
          says(
            "7. If the note has more sentences than `PO_LOAD_LIMIT` in\n   `tools/settings.env`, propose a smaller part to the person.",
          )
          |> should
          |> be_equal(True)
          |> or_fail_with("a large part should be split")
        },
      ),
      it(
        "the skill emrys-recover, the horizon built: only for the code that existed before emrys",
        fn() {
          says(
            "- Do not give a feature the horizon `built` for new work. `built` is for\n  the code that existed before emrys.",
          )
          |> should
          |> be_equal(True)
          |> or_fail_with("built should be only for the code before emrys")
        },
      ),
      it(
        "emrys ready for a Product Owner: emrys-recover is not one of the skills that it asks for",
        fn() {
          list.contains(ready.skills_of_a_product_owner, "emrys-recover")
          |> should
          |> be_equal(False)
          |> or_fail_with(
            "emrys-recover should not be a skill of a Product Owner",
          )
        },
      ),
    ]),
  )
}
