import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{type Outcome, Answer}
import gleam/list
import support/files.{files_and_git}
import support/spec.{feature}

const map =
  "features:\n  - id: a\n    name: A\n    horizon: now\n    queue: [y, z]\n"

const specified = "Status: specified\nFeature: a\n"

const step_of_z =
  "brief   docs/briefs/z.md\nstatus  specified\nnext    Write code until the specifications pass. Then close the brief with the skill emrys-close, and\n        land it: emrys brief advance z --by <the architect or the lead developer>\nskill   emrys-implement, then emrys-close\nwho     developer. The architect or the lead developer approves the implementation pull request."

const waits =
  "note  z waits in the queue of the feature \"a\", after y. When y is closed and merged: emrys brief advance z --by <developer>\n\n"

pub fn tests() {
  describe(
    "A brief that starts on the brief before it",
    feature("stacked-changes", [
      it(
        "brief advance z --by D, with pull_requests = true, on impl/y where the brief y of the queue y, z is closed and main still has it: \"note  y is closed on impl/y, and main does not have it yet. z builds on impl/y.\", \"ok    created the branch impl/z from impl/y\", then the step of z with \"next    Write code until the specifications pass.\"",
        fn() {
          start("true", [], [
            closed_on_its_branch("y"),
            #("checkout -q -b impl/z impl/y", Ok("")),
          ])
          |> should
          |> be_equal(Answer(
            "note  y is closed on impl/y, and main does not have it yet. z builds on impl/y.\nok    created the branch impl/z from impl/y\n\n"
            <> step_of_z,
          ))
          |> or_fail_with("the next brief starts on the closed one")
        },
      ),
      it(
        "brief advance z --by D, with pull_requests = true, when impl/y still has the brief y: \"note  z waits in the queue of the feature \"a\", after y. When y is closed and merged: emrys brief advance z --by <developer>\", and creates no branch, as today",
        fn() {
          // git has no answer for a new branch: a try stops this test.
          start("true", [#("docs/briefs/y.md", specified)], [
            #("cat-file -e impl/y:./docs/briefs/y.md", Ok("")),
          ])
          |> should
          |> be_equal(Answer(
            waits
            <> "brief   docs/briefs/z.md\nstatus  specified\nnext    Wait for the brief y: it comes before z in the queue of the feature \"a\". Then: emrys brief advance z --by <developer>\nwho     the developer of y",
          ))
          |> or_fail_with("a brief in work is no base")
        },
      ),
      it(
        "brief advance z --by D, with pull_requests = false, on impl/y where the brief y is closed: the note \"z waits in the queue of the feature \"a\", after y.\", and creates no branch",
        fn() {
          // git has no answer for a file of impl/y, or for a new branch.
          start("false", [], [])
          |> should
          |> be_equal(Answer(waits <> step_of_z))
          |> or_fail_with("without pull requests, nothing waits for a merge")
        },
      ),
      it(
        "brief advance z --by A, with pull_requests = true, on impl/z where the brief z is closed, when main still has the brief y: \"next    Open the implementation pull request for the branch impl/z, with the base impl/y: main does not have impl/y yet. The architect or the lead developer approves it.\"",
        fn() {
          approve("docs/briefs/y.md\ndocs/briefs/z.md\n", [
            #("show main:./docs/briefs/y.md", Ok(specified)),
            #("rev-parse --verify -q impl/y", Ok("abc\n")),
            closed_on_its_branch("y"),
          ])
          |> should
          |> be_equal(Answer(
            "next    Open the implementation pull request for the branch impl/z, with the base impl/y: main does not have impl/y yet. The architect or the lead developer approves it.",
          ))
          |> or_fail_with("the pull request names its base")
        },
      ),
      it(
        "brief advance z --by A, with pull_requests = true, on impl/z where the brief z is closed, when main does not have the brief y: \"next    Open the implementation pull request for the branch impl/z. The architect or the lead developer approves it.\", as today",
        fn() {
          approve("docs/briefs/z.md\n", [])
          |> should
          |> be_equal(Answer(
            "next    Open the implementation pull request for the branch impl/z. The architect or the lead developer approves it.",
          ))
          |> or_fail_with("after the merge below, the base is main")
        },
      ),
      it(
        "brief next z, with pull_requests = true, on main, when impl/y has the brief y closed: the step with \"next    Write code until the specifications pass.\", and no line \"Wait for the brief y\"",
        fn() {
          cli.run(
            ["brief", "next", "z"],
            files_and_git(
              [
                #("docs/feature-map.yml", map),
                #("emrys.toml", "pull_requests = true\n"),
                #("docs/briefs/y.md", specified),
                #("docs/briefs/z.md", specified),
              ],
              [
                #("rev-parse --verify -q impl/z", Error("")),
                #("rev-parse --verify -q impl/y", Ok("abc\n")),
                closed_on_its_branch("y"),
                #("worktree list --porcelain", Ok("")),
              ],
            ),
          )
          |> should
          |> be_equal(Answer(step_of_z))
          |> or_fail_with("a brief that can start does not wait")
        },
      ),
    ]),
  )
}

/// `emrys brief advance z --by D` on impl/y, with this answer of the setting
/// pull_requests. The folder has the brief z, and these other briefs. Main
/// has the briefs y and z of the queue y, z. git answers these words first.
fn start(
  pull_requests: String,
  briefs: List(#(String, String)),
  answers: List(#(String, Result(String, String))),
) -> Outcome {
  cli.run(
    ["brief", "advance", "z", "--by", "D"],
    files_and_git(
      [
        #("docs/feature-map.yml", map),
        #("emrys.toml", "pull_requests = " <> pull_requests <> "\n"),
        #("docs/briefs/z.md", specified),
        ..briefs
      ],
      list.append(answers, [
        #("rev-parse --is-inside-work-tree", Ok("true\n")),
        #("rev-parse --verify -q main", Ok("abc\n")),
        #("rev-parse --abbrev-ref HEAD", Ok("impl/y\n")),
        #("rev-parse --verify -q impl/z", Error("")),
        #("rev-parse --verify -q impl/y", Ok("abc\n")),
        #("cat-file -e main:./docs/briefs/z.md", Ok("")),
        #("status --porcelain -- .", Ok("")),
        ..on_main("docs/briefs/y.md\ndocs/briefs/z.md\n")
      ]),
    ),
  )
}

/// `emrys brief advance z --by A` on impl/z, with pull_requests = true, where
/// the brief z is closed. Main has these briefs.
fn approve(
  briefs_of_main: String,
  answers: List(#(String, Result(String, String))),
) -> Outcome {
  cli.run(
    ["brief", "advance", "z", "--by", "A"],
    files_and_git(
      [
        #("docs/feature-map.yml", map),
        #("emrys.toml", "pull_requests = true\n"),
      ],
      list.append(answers, [
        #("rev-parse --is-inside-work-tree", Ok("true\n")),
        #("rev-parse --verify -q main", Ok("abc\n")),
        #("rev-parse --abbrev-ref HEAD", Ok("impl/z\n")),
        // The approval is recorded already.
        #(
          "log -1 --format=%B",
          Ok("Emrys-Event: a/z implementation-approved\n"),
        ),
        #("status --porcelain -- .", Ok("")),
        ..on_main(briefs_of_main)
      ]),
    ),
  )
}

/// The map and the briefs of main.
fn on_main(briefs: String) -> List(#(String, Result(String, String))) {
  [
    #("show main:./docs/feature-map.yml", Ok(map)),
    #("ls-tree --name-only main ./docs/briefs/", Ok(briefs)),
    #("show main:./docs/briefs/y.md", Ok(specified)),
    #("show main:./docs/briefs/z.md", Ok(specified)),
  ]
}

/// The implementation branch of a brief does not have the brief.
fn closed_on_its_branch(name: String) -> #(String, Result(String, String)) {
  #(
    "cat-file -e impl/" <> name <> ":./docs/briefs/" <> name <> ".md",
    Error(""),
  )
}
