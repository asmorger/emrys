import dream_test/unit.{describe}
import support/script
import support/spec.{feature}

pub fn tests() {
  describe(
    "The cases of brief close",
    feature("advance", script.cases("brief-close")),
  )
}
