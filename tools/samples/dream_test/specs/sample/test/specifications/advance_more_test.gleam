//// A feature whose id starts with the id of the other: the adapter must not run it for
//// "advance".

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/spec.{feature}

pub fn tests() {
  describe(
    "Advance more",
    feature("advance-more", [
      it("another feature passes", fn() {
        True |> should |> be_equal(True) |> or_fail_with("true")
      }),
    ]),
  )
}
