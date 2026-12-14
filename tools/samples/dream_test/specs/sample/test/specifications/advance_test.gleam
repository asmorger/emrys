//// The sample of the template dream_test: one specification of each result that emrys shows.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it, pending}
import emrys/spec.{feature}

pub fn tests() {
  describe(
    "Advance a brief",
    feature("advance", [
      it("1 and 2 make 3", fn() {
        1 + 2 |> should |> be_equal(3) |> or_fail_with("1 + 2 is 3")
      }),
      it("a failing specification", fn() {
        1 |> should |> be_equal(5) |> or_fail_with("1 is not 5")
      }),
      pending("a pending specification"),
    ]),
  )
}
