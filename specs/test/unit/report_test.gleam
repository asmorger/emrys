import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/report.{
  Done, Failed, Field, Kept, Noted, Skipped, Stopped, Text, ToDo, Warned,
}

pub fn tests() {
  describe("what a command says", [
    it("each mark is six characters wide, and a label eight", fn() {
      report.text([
        Done("a"),
        Failed("b"),
        Warned("c"),
        Stopped("d"),
        Noted("e"),
        Skipped("f"),
        ToDo("g"),
        Kept("h"),
        Field("next", "i"),
        Text("j"),
      ])
      |> should
      |> be_equal(
        "ok    a\nFAIL  b\nwarn  c\nstop  d\nnote  e\nskip  f\ntodo  g\nkept  h\nnext    i\nj",
      )
      |> or_fail_with("the marks")
    }),
  ])
}
