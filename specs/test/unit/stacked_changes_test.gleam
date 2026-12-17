import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/queue
import emrys/skill_texts
import gleam/list
import gleam/option.{None, Some}
import gleam/string
import support/spec.{feature}

pub fn tests() {
  describe(
    "the base of a new implementation branch",
    feature("stacked-changes", [
      it(
        "the base is the nearest brief before this one in the queue that is closed and waits, and none when no such brief is before it",
        fn() {
          #(
            queue.base("z", ["x", "y", "z"], ["x", "y"]),
            queue.base("z", ["x", "y", "z"], ["x"]),
            queue.base("z", ["z", "y"], ["y"]),
            queue.base("z", ["y", "z"], []),
            queue.base("z", ["y"], ["y"]),
          )
          |> should
          |> be_equal(#(Some("y"), Some("x"), None, None, Some("y")))
          |> or_fail_with("only a brief before it in the queue is a base")
        },
      ),
      it(
        "the skill emrys-close says what a person does with a pull request that names a base: open it with that base, merge the stack from the lowest one with a merge commit, and merge a change of the branch below into this branch",
        fn() {
          let assert Ok(text) = list.key_find(skill_texts.all, "emrys-close")
          string.contains(
            text,
            "When the line of the pull request names a base, the branch builds on\nthe branch of the brief before it, which main does not have yet. Give\nthe person that line: they open the pull request with that base. The\npull requests of such a stack merge from the lowest one, each with a\nmerge commit. After a change of the branch below, merge it into this\nbranch.",
          )
          |> should
          |> be_equal(True)
          |> or_fail_with("the skill says how a stack merges")
        },
      ),
    ]),
  )
}
