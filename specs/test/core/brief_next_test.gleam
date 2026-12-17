import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import support/files.{files, files_not_on_main}
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

pub fn tests() {
  describe(
    "The next step of a brief",
    feature("brief", [
      it(
        "says that the Product Owner completes Part 1, with the line \"skill   emrys-brief\" and no path, for a draft",
        fn() {
          cli.run(["brief", "next", "x"], files(brief("draft")))
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "brief   docs/briefs/x.md\nstatus  draft\nnext    The Product Owner completes Part 1 and decides \"proposed\". Then: emrys brief advance x --by <Product Owner>\nskill   emrys-brief\nwho     Product Owner",
          )
          |> or_fail_with("the Product Owner should have the step")
        },
      ),
      it(
        "says to write the specifications as stubs and to STOP, with the line \"skill   emrys-specify\" and no path, for an accepted brief",
        fn() {
          cli.run(["brief", "next", "x"], files(brief("accepted")))
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "brief   docs/briefs/x.md\nstatus  accepted\nnext    Write the specifications as stubs in each stack that Part 2 names. Give the output of\n        \"emrys spec list <feature> --pending\" to the Product Owner. STOP.\n        The Product Owner decides \"specified\". Then: emrys brief advance x --by <Product Owner>\nskill   emrys-specify\nwho     developer, then Product Owner",
          )
          |> or_fail_with("the step should be the stubs")
        },
      ),
      it(
        "says to write code, with the line \"skill   emrys-implement, then emrys-close\" and no path, for a specified brief on the main branch",
        fn() {
          cli.run(["brief", "next", "x"], files(brief("specified")))
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "brief   docs/briefs/x.md\nstatus  specified\nnext    Write code until the specifications pass. Then close the brief with the skill emrys-close, and\n        land it: emrys brief advance x --by <the architect or the lead developer>\nskill   emrys-implement, then emrys-close\nwho     developer. The architect or the lead developer approves the implementation pull request.",
          )
          |> or_fail_with("the step should be the code")
        },
      ),
      it(
        "says to open the planning pull request for a specified brief that is not on the main branch, in a repository with PULL_REQUESTS=yes",
        fn() {
          cli.run(
            ["brief", "next", "x"],
            files_not_on_main([
              #("tools/settings.env", "PULL_REQUESTS=yes\n"),
              ..brief("specified")
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "brief   docs/briefs/x.md\nstatus  specified\nnext    Open the planning pull request for this branch. After a person merges it: emrys brief advance x --by <that person>\nwho     a person approves the merge",
          )
          |> or_fail_with("the step should be the pull request")
        },
      ),
      it("says that the status \"odd\" is not valid, with exit code 1", fn() {
        cli.run(["brief", "next", "x"], files(brief("odd")))
        |> should
        |> have_exit_code(1)
        |> be_a_report()
        |> be_equal(
          "brief   docs/briefs/x.md\nstatus  odd\nnext    The status is not valid. Use one of: draft proposed accepted specified.",
        )
        |> or_fail_with("the person should see the statuses")
      }),
    ]),
  )
}

fn brief(status: String) {
  [#("docs/briefs/x.md", "Status: " <> status <> "\nFeature: none\n")]
}
