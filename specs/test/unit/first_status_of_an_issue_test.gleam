//// The call of gh that sets the status of an issue (feature ticket-status).

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/files
import emrys/gh
import emrys/settings
import gleam/list
import gleam/option.{None, Some}
import support/files.{files, files_and_runs} as _
import support/spec.{feature}

pub fn tests() {
  describe(
    "the first status of an issue",
    feature("ticket-status", [
      it(
        "the status of the ticket \"#35\": gh gets the number 35 with no \"#\", and the status as it is written",
        fn() {
          gh.set_status(
            files_and_runs([], [
              #(
                "gh api -X PATCH repos/{owner}/{repo}/issues/35 -f status=In review",
                Ok("{}"),
              ),
            ]),
            "#35",
            "In review",
          )
          |> should
          |> be_equal(Ok(Nil))
          |> or_fail_with("one call, with the number and the status")
        },
      ),
      it(
        "gh is not on the computer, or ends with a fault, at the status: a fault, and no stop",
        fn() {
          let asked =
            "gh api -X PATCH repos/{owner}/{repo}/issues/35 -f status=Todo"
          [
            gh.set_status(
              files_and_runs([], [#(asked, Error(files.NotFound))]),
              "#35",
              "Todo",
            ),
            gh.set_status(
              files_and_runs([], [#(asked, Error(files.Failed))]),
              "#35",
              "Todo",
            ),
          ]
          |> should
          |> be_equal([Error(gh.NotInstalled), Error(gh.NoIssue)])
          |> or_fail_with("each fault of the run is a fault of the status")
        },
      ),
      it(
        "the setting FIRST_TICKET_STATUS: the text in quotes as the team wrote it, and none with no line or with no value",
        fn() {
          [
            "FIRST_TICKET_STATUS='In progress'\n",
            "FIRST_TICKET_STATUS=Todo\n",
            "FIRST_TICKET_STATUS=\n",
            "",
          ]
          |> list.map(fn(text) {
            settings.first_ticket_status(
              settings.read(files([#("tools/settings.env", text)])),
            )
          })
          |> should
          |> be_equal([Some("In progress"), Some("Todo"), None, None])
          |> or_fail_with("the name of the status, or none")
        },
      ),
    ]),
  )
}
