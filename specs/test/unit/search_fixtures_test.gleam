import dream_test/unit.{describe}
import support/script

pub fn tests() {
  describe("The cases of spec search", script.cases("search"))
}
