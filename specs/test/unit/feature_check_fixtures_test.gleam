import dream_test/unit.{describe}
import support/script
import support/spec.{feature}

pub fn tests() {
  describe(
    "The cases of feature check",
    feature("feature", script.cases("feature-check")),
  )
}
