import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/files.{Files}
import support/files.{files, files_and_git, files_and_programs, files_to_write} as _
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

/// The settings of the two trackers of the examples.
const two =
  "[[trackers]]\nname = 'ado'\ncommand = 'ado-adapter'\n\n[[trackers]]\nname = 'beads'\ncommand = 'bd-adapter'\n"

/// A brief of Part 1 with this status and these lines below "Feature".
fn brief(status: String, lines: String) -> String {
  "# Brief: x\n\nStatus: "
  <> status
  <> "\nFeature: none\n"
  <> lines
  <> "\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n"
}

/// A repository with these settings and this brief docs/briefs/x.md.
fn repository(env: String, text: String) -> List(#(String, String)) {
  [
    #("docs/feature-map.yml", "features: []\n"),
    #("emrys.toml", env),
    #("docs/briefs/x.md", text),
  ]
}

/// A specified brief whose each line has an ending, with the two links.
const specified =
  "# Brief: x\n\nStatus: specified\nFeature: none\nTracker ado: AB#123\nTracker beads: bd-a1b2\n\n## Goals\n- g (expires)\n\n## Non-goals\n- n (expires)\n\n## Decisions\n\n\n## Review triggers\n- Architecture: no\n"

const stays =
  "\nThe brief stays. Correct the lines above and run the command again."

pub fn tests() {
  describe(
    "The trackers of a brief",
    feature("trackers", [
      it(
        "emrys brief check, with no table [[trackers]] in the settings: passes a proposed brief that has no line \"Tracker\", as today",
        fn() {
          cli.run(
            ["brief", "check", "x"],
            files(repository("", brief("proposed", ""))),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    docs/briefs/x.md (proposed)\n      The Product Owner's load: 2 decision(s) to judge (1 example row(s), 1 non-goal(s), 0 open question(s)).",
          )
          |> or_fail_with("a brief with no tracker should pass")
        },
      ),
      it(
        "emrys brief new x trackers, with the trackers ado and beads: the new brief has the lines \"Tracker ado: <link>\" and \"Tracker beads: <link>\" below \"Feature\"",
        fn() {
          cli.run(
            ["brief", "new", "x", "trackers"],
            files_to_write(
              [
                #(
                  "docs/feature-map.yml",
                  "features:\n  - id: trackers\n    name: T\n    horizon: now\n",
                ),
                #("emrys.toml", two),
                #(
                  "templates/brief.md",
                  "# Brief\n\nStatus: draft\nFeature: <id>\nOpened: <date>\n",
                ),
              ],
              "docs/briefs/x.md",
              "# Brief\n\nStatus: draft\nFeature: trackers\nTracker ado: <link>\nTracker beads: <link>\nOpened: 2026-12-02\n",
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    created docs/briefs/x.md\n      Next: the Product Owner writes Part 1 with the skill emrys-brief.",
          )
          |> or_fail_with("the new brief should have a line for each tracker")
        },
      ),
      it(
        "emrys brief check, with the trackers ado and beads: passes a draft brief with \"Tracker ado: <link>\" and \"Tracker beads: <link>\", because a link is needed from \"proposed\"",
        fn() {
          cli.run(
            ["brief", "check", "x"],
            files(repository(
              two,
              brief("draft", "Tracker ado: <link>\nTracker beads: <link>\n"),
            )),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    docs/briefs/x.md (draft)\n      The Product Owner's load: 2 decision(s) to judge (1 example row(s), 1 non-goal(s), 0 open question(s)).",
          )
          |> or_fail_with("a draft needs no link")
        },
      ),
      it(
        "emrys brief check, with the trackers ado and beads: passes a proposed brief with \"Tracker ado: AB#123\" and \"Tracker beads: bd-a1b2\" when \"ado-adapter check AB#123\" and \"bd-adapter check bd-a1b2\" end with no fault",
        fn() {
          cli.run(
            ["brief", "check", "x"],
            files_and_programs(
              repository(
                two,
                brief(
                  "proposed",
                  "Tracker ado: AB#123\nTracker beads: bd-a1b2\n",
                ),
              ),
              [
                #("ado-adapter check AB#123", Ok("")),
                #("bd-adapter check bd-a1b2", Ok("")),
              ],
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    docs/briefs/x.md (proposed)\n      The Product Owner's load: 2 decision(s) to judge (1 example row(s), 1 non-goal(s), 0 open question(s)).",
          )
          |> or_fail_with("two links that the trackers accept should pass")
        },
      ),
      it(
        "emrys brief check, with the trackers ado and beads: a proposed brief with \"Tracker ado: AB#123\" and no line for beads has the fault \"The brief has no line \"Tracker beads: <link>\". Each tracker of [[trackers]] needs one link.\"",
        fn() {
          cli.run(
            ["brief", "check", "x"],
            files(repository(two, brief("proposed", "Tracker ado: AB#123\n"))),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/briefs/x.md: The brief has no line \"Tracker beads: <link>\". Each tracker of [[trackers]] needs one link.\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("a missing link should be a fault")
        },
      ),
      it(
        "emrys brief check, with the trackers ado and beads: a proposed brief with a line \"Tracker jira: PROJ-7\" has the fault \"\"Tracker jira\" names no tracker of [[trackers]] in emrys.toml.\"",
        fn() {
          cli.run(
            ["brief", "check", "x"],
            files(repository(
              two,
              brief(
                "proposed",
                "Tracker ado: AB#123\nTracker beads: bd-a1b2\nTracker jira: PROJ-7\n",
              ),
            )),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/briefs/x.md: \"Tracker jira\" names no tracker of [[trackers]] in emrys.toml.\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with(
            "a tracker that the settings do not name should be a fault",
          )
        },
      ),
      it(
        "emrys brief check, with the trackers ado and beads: when \"bd-adapter check bd-zzzz\" ends with a fault, a proposed brief with \"Tracker beads: bd-zzzz\" has the fault \"The tracker beads does not accept bd-zzzz: \"bd-adapter check bd-zzzz\" ended with a fault.\"",
        fn() {
          cli.run(
            ["brief", "check", "x"],
            files_and_programs(
              repository(
                two,
                brief(
                  "proposed",
                  "Tracker ado: AB#123\nTracker beads: bd-zzzz\n",
                ),
              ),
              [
                #("ado-adapter check AB#123", Ok("")),
                #("bd-adapter check bd-zzzz", Error(Nil)),
              ],
            ),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/briefs/x.md: The tracker beads does not accept bd-zzzz: \"bd-adapter check bd-zzzz\" ended with a fault.\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("a link that the tracker refuses should be a fault")
        },
      ),
      it(
        "emrys brief check, with the tracker ado, which has no command: a proposed brief with \"Tracker ado: AB#123\" has the fault \"No adapter for the tracker ado: emrys.toml has no command for the tracker ado.\"",
        fn() {
          cli.run(
            ["brief", "check", "x"],
            files(repository(
              "[[trackers]]\nname = 'ado'\n",
              brief("proposed", "Tracker ado: AB#123\n"),
            )),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  docs/briefs/x.md: No adapter for the tracker ado: emrys.toml has no command for the tracker ado.\n1 fault(s). Correct them and run the command again.",
          )
          |> or_fail_with("a tracker with no command should be a fault")
        },
      ),
      it(
        "emrys brief advance, with the trackers ado and beads: refuses a draft brief with \"Tracker ado: AB#123\" and \"Tracker beads: <link>\" with the fault of the missing link of beads, and the brief stays a draft with nothing written or committed",
        fn() {
          cli.run(
            ["brief", "advance", "x", "--by", "P"],
            files_and_git(
              repository(
                two,
                brief("draft", "Tracker ado: AB#123\nTracker beads: <link>\n"),
              ),
              [
                #("rev-parse --is-inside-work-tree", Ok("true\n")),
                #("rev-parse --verify -q main", Ok("abc\n")),
                #("rev-parse --abbrev-ref HEAD", Ok("main\n")),
                #("rev-parse --verify -q plan/x", Error("")),
                #("checkout -q -b plan/x", Ok("")),
              ],
            ),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "ok    created the branch plan/x\nFAIL  docs/briefs/x.md cannot become \"proposed\":\n      - The brief has no line \"Tracker beads: <link>\". Each tracker of [[trackers]] needs one link.",
          )
          |> or_fail_with(
            "a draft with no link of beads should not be proposed",
          )
        },
      ),
      it(
        "emrys brief close, with the trackers ado and beads: deletes a specified brief, as today, when \"ado-adapter done AB#123\" and \"bd-adapter done bd-a1b2\" end with no fault",
        fn() {
          cli.run(
            ["brief", "close", "x"],
            Files(
              ..files_and_programs(repository(two, specified), [
                #("ado-adapter done AB#123", Ok("")),
                #("bd-adapter done bd-a1b2", Ok("")),
              ]),
              remove: fn(_) { Ok(Nil) },
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    closed and deleted docs/briefs/x.md\n      Commit this deletion in the implementation pull request. The version history keeps the text.",
          )
          |> or_fail_with("the brief should close when each tracker is done")
        },
      ),
      it(
        "emrys brief close, with the trackers ado and beads: when \"bd-adapter done bd-a1b2\" ends with a fault, the brief stays with the fault \"The tracker beads says that bd-a1b2 is not done: \"bd-adapter done bd-a1b2\" ended with a fault.\"",
        fn() {
          cli.run(
            ["brief", "close", "x"],
            files_and_programs(repository(two, specified), [
              #("ado-adapter done AB#123", Ok("")),
              #("bd-adapter done bd-a1b2", Error(Nil)),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  The tracker beads says that bd-a1b2 is not done: \"bd-adapter done bd-a1b2\" ended with a fault."
            <> stays,
          )
          |> or_fail_with("the brief should stay while a tracker is not done")
        },
      ),
    ]),
  )
}
