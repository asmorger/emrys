import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/feature_work.{No, NotWritten, Other, Template, Yes}

pub fn tests() {
  describe("the answer of a line of Part 2", [
    it("yes, no, no line, the template, and a different word", fn() {
      [
        feature_work.answer("- Architecture: yes, a record", "Architecture"),
        feature_work.answer("- Architecture: No.", "Architecture"),
        feature_work.answer("Status: draft", "Architecture"),
        feature_work.answer(
          "- Architecture: <yes or no. Yes when>",
          "Architecture",
        ),
        feature_work.answer("- Architecture: maybe", "Architecture"),
      ]
      |> should
      |> be_equal([Yes, No, NotWritten, Template, Other("maybe")])
      |> or_fail_with("the answers")
    }),
    it("the architecture may change until Part 2 says no", fn() {
      [
        feature_work.may_change_architecture("- Architecture: yes"),
        feature_work.may_change_architecture(""),
        feature_work.may_change_architecture("- Architecture: <yes or no>"),
        feature_work.may_change_architecture("- Architecture: no"),
        feature_work.may_change_architecture("- Architecture: maybe"),
      ]
      |> should
      |> be_equal([True, True, True, False, False])
      |> or_fail_with("may change the architecture")
    }),
  ])
}
