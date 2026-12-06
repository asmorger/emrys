import dream_test/unit.{describe, group}
import support/script
import support/spec.{feature}

pub fn tests() {
  describe(
    "The cases of the pages of a feature",
    feature("feature", [
      group("pending", script.cases("feature-pending")),
      group("specs", script.cases("feature-specs")),
    ]),
  )
}
