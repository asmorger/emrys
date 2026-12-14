//// An example of a pending specification of the stack @@stack@@, from the template dream_test
//// of emrys. It carries the feature id "example". Give it the id of a feature of
//// docs/feature-map.yml, or delete this file when the stack has its first specification.

import dream_test/unit.{describe, pending}
import emrys/spec.{feature}

pub fn tests() {
  describe(
    "An example",
    feature("example", [
      pending("the Product Owner reads this sentence before the code exists"),
    ]),
  )
}
