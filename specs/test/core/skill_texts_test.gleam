//// The texts of the skills of emrys, as an agent reads them.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/skill_texts
import gleam/list
import gleam/string
import support/spec.{feature}

const missing_command =
  "If the command `emrys` is not found, install it, then go on: on macOS or Linux, `curl -fsSL https://github.com/asmorger/emrys/releases/latest/download/install.sh | sh`; on Windows, in PowerShell, `irm https://github.com/asmorger/emrys/releases/latest/download/install.ps1 | iex`; with Node, `npm install -g emrys`. The script names where it put `emrys`: run it from there until a new terminal window opens."

pub fn tests() {
  describe(
    "The skills of emrys",
    feature("skills", [
      it(
        "the nine skills, emrys-brief, emrys-plan, emrys-specify, emrys-implement, emrys-close, emrys-fast-forward, emrys-discover, emrys-survey and emrys-recover: each says that when the command emrys is not found, the agent installs it with install.sh on macOS or Linux, with install.ps1 on Windows, or with npm install -g emrys with Node, and goes on",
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
            #("emrys-survey", True),
            #("emrys-recover", True),
          ])
          |> or_fail_with(
            "each skill should say to install emrys with npm when the command is not found",
          )
        },
      ),
    ]),
  )
}
