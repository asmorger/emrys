import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief_advance
import emrys/cli.{Report}
import support/files.{files_and_git} as _
import support/spec.{feature}

pub fn tests() {
  describe(
    "a decision that emrys cannot read",
    feature("advance", [
      it(
        "brief close, when git does not give the records that the change adds: the fault with the words of git, and the brief stays",
        fn() {
          // git has no answer for a deletion: it stops this test.
          cli.run(
            ["brief", "close", "x"],
            files_and_git(
              [
                #(
                  "docs/briefs/x.md",
                  "# Brief: x\n\nStatus: specified\nFeature: none\n\n## Review triggers\n- Architecture: yes\n",
                ),
              ],
              [
                #("rev-parse --verify -q main", Ok("abc\n")),
                #(
                  "-c core.quotepath=off diff --name-only --relative --diff-filter=A main -- docs/records/engine docs/records/client",
                  Error("fatal: bad object main"),
                ),
                #(
                  "-c core.quotepath=off diff --name-only --relative main -- docs/architecture",
                  Ok(""),
                ),
                #(
                  "-c core.quotepath=off ls-files --others --exclude-standard -- docs/architecture",
                  Ok(""),
                ),
              ],
            ),
          )
          |> should
          |> be_equal(Report(
            "FAIL  git did not give the records that this change adds.\n      fatal: bad object main\nThe brief stays. Correct the lines above and run the command again.",
          ))
          |> or_fail_with("the close stops")
        },
      ),
      it(
        "a fast-forward with \"Architecture: yes\", when git does not give the new records: the fault of git, and not the fault of no record",
        fn() {
          brief_advance.forward_faults([], "a", Ok(True), True, fn() {
            Error("fatal: bad")
          })
          |> should
          |> be_equal([
            "git did not give the records that this change adds.\n      fatal: bad",
          ])
          |> or_fail_with("an unknown list is not an empty list")
        },
      ),
    ]),
  )
}
