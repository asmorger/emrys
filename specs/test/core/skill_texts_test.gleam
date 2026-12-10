//// The texts of the skills of emrys, as an agent reads them.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/skill_texts
import gleam/list
import gleam/string
import support/spec.{feature}

const missing_command =
  "If the command `emrys` is not found, run `npm install -g emrys`, then go on."

pub fn tests() {
  describe(
    "The skills of emrys",
    feature("skills", [
      it(
        "the seven skills, emrys-brief, emrys-plan, emrys-specify, emrys-implement, emrys-close, emrys-fast-forward and emrys-discover: each says that when the command emrys is not found, the agent runs npm install -g emrys and goes on",
        fn() {
          skill_texts.all
          |> list.map(fn(skill) {
            #(skill.0, string.contains(skill.1, missing_command))
          })
          |> should
          |> be_equal([
            #("emrys-brief", True),
            #("emrys-plan", True),
            #("emrys-specify", True),
            #("emrys-implement", True),
            #("emrys-close", True),
            #("emrys-fast-forward", True),
            #("emrys-discover", True),
          ])
          |> or_fail_with(
            "each skill should say to install emrys with npm when the command is not found",
          )
        },
      ),
    ]),
  )
}
