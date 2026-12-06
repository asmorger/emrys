import dream_test/unit.{describe}
import support/script

pub fn tests() {
  describe("The cases of finding new", script.cases("finding-new"))
}
