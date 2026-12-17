import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/skill_texts
import gleam/list
import gleam/string
import support/spec.{feature}

pub fn tests() {
  describe(
    "the landing of an implementation after a join",
    feature("merge-gate", [
      it(
        "the skill emrys-close says what an agent does when the advance stops for a collision or for a gate that fails: correct, run the gate, commit, show the change, and ask again",
        fn() {
          let assert Ok(text) = list.key_find(skill_texts.all, "emrys-close")
          string.contains(
            text,
            "When the main branch has commits that this branch does not have, the\ncommand merges them into this branch and runs the gate, before the\nmerge into main. It can stop: for a collision, or for a gate that\nfails. Then the main branch did not change. Correct it on this branch,\nrun the gate, and commit. Show the person what you changed, and ask\nthe question again.",
          )
          |> should
          |> be_equal(True)
          |> or_fail_with("the skill says what to do after a stop")
        },
      ),
    ]),
  )
}
