import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Answer}
import emrys/feature_work.{
  DraftOfImplementation, DraftOfPlanning, NoPullRequestNow, PlanningIsReady,
}
import emrys/kind
import emrys/settings
import emrys/starting_files
import gleam/list
import gleam/option.{None}
import gleam/string
import support/files.{files, files_and_git}
import support/spec.{feature}

const map =
  "features:\n  - id: a\n    name: A\n    horizon: now\n    queue: [y, z]\n"

pub fn tests() {
  describe(
    "the moments of a draft pull request",
    feature("draft-pull-requests", [
      it(
        "the setting is yes only with pull_requests = true, and emrys init writes it with no value",
        fn() {
          #(
            [
              "pull_requests = true\ndraft_pull_requests = true\n",
              "pull_requests = false\ndraft_pull_requests = true\n",
              "draft_pull_requests = true\n", "pull_requests = true\n",
              "pull_requests = true\ndraft_pull_requests = false\n",
            ]
              |> list.map(fn(text) {
                settings.read(files([#("emrys.toml", text)]))
                |> settings.draft_pull_requests
              }),
            string.contains(
              starting_files.settings,
              "\n# draft_pull_requests =\n",
            ),
          )
          |> should
          |> be_equal(#([True, False, False, False, False], True))
          |> or_fail_with("a draft needs pull requests")
        },
      ),
      it(
        "a draft is named for a proposed planning that waits for a pull request and for a specified brief on main, \"ready\" for a specified planning that waits, and nothing at another status or for a brief that waits for another brief",
        fn() {
          [
            #("proposed", kind.WaitsForPullRequest),
            #("specified", kind.WaitsForPullRequest),
            #("specified", kind.OnMain),
            #("accepted", kind.WaitsForPullRequest),
            #("draft", kind.OnMain),
            #("proposed", kind.WaitsForMerge),
            #("specified", kind.WaitsForOrder("a")),
          ]
          |> list.map(fn(at) { feature_work.pull_request_moment(at.0, at.1) })
          |> should
          |> be_equal([
            DraftOfPlanning,
            PlanningIsReady,
            DraftOfImplementation,
            NoPullRequestNow,
            NoPullRequestNow,
            NoPullRequestNow,
            NoPullRequestNow,
          ])
          |> or_fail_with("one moment for each status and place")
        },
      ),
      it(
        "the line of a draft has no words for a ticket when the brief has none, and \"ready\" has no line of its own",
        fn() {
          #(
            feature_work.draft_pull_request(
              DraftOfImplementation,
              "impl/x",
              None,
            ),
            feature_work.draft_pull_request(PlanningIsReady, "plan/x", None),
          )
          |> should
          |> be_equal(#(
            option.Some(
              "After the first commit of the code, open a draft pull request for the branch impl/x.",
            ),
            None,
          ))
          |> or_fail_with("the line of a draft")
        },
      ),
      it(
        "the approval of a brief on a closed brief, with draft pull requests: the step keeps the base, \"Its base is impl/y: main does not have impl/y yet.\"",
        fn() {
          cli.run(
            ["brief", "advance", "z", "--by", "A"],
            files_and_git(
              [
                #("docs/feature-map.yml", map),
                #(
                  "emrys.toml",
                  "pull_requests = true\ndraft_pull_requests = true\n",
                ),
              ],
              [
                #("rev-parse --is-inside-work-tree", Ok("true\n")),
                #("rev-parse --verify -q main", Ok("abc\n")),
                #("rev-parse --abbrev-ref HEAD", Ok("impl/z\n")),
                // The approval is recorded already.
                #(
                  "log -1 --format=%B",
                  Ok("Emrys-Event: a/z implementation-approved\n"),
                ),
                #("status --porcelain -- .", Ok("")),
                #("show main:./docs/feature-map.yml", Ok(map)),
                #(
                  "ls-tree --name-only main ./docs/briefs/",
                  Ok("docs/briefs/y.md\ndocs/briefs/z.md\n"),
                ),
                #(
                  "show main:./docs/briefs/z.md",
                  Ok("Status: specified\nFeature: a\n"),
                ),
                #(
                  "show main:./docs/briefs/y.md",
                  Ok("Status: specified\nFeature: a\n"),
                ),
                #("rev-parse --verify -q impl/y", Ok("abc\n")),
                #("cat-file -e impl/y:./docs/briefs/y.md", Error("")),
              ],
            ),
          )
          |> should
          |> be_equal(Answer(
            "next    Mark the implementation pull request for the branch impl/z ready for review, or open it when none exists. Its base is impl/y: main does not have impl/y yet. The architect or the lead developer approves it.",
          ))
          |> or_fail_with("the base stays in the step")
        },
      ),
    ]),
  )
}
