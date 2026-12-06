import dream_test/unit.{describe}
import support/script

pub fn tests() {
  describe("The cases of the spec check", script.cases("spec"))
}
