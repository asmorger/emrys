//// A Product Owner hands a brief to the developers: emrys pushes the
//// branches of a decision, and a developer finds the brief on the remote.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/files.{Files}
import emrys/skill_texts
import gleam/list
import gleam/string
import support/files.{files_and_git} as _
import support/outcome.{be_an_answer, have_exit_code}
import support/spec.{feature}

const proposed_next =
  "brief   docs/briefs/x.md\nstatus  proposed\nnext    A developer writes Part 2 with the review triggers. The Product Owner agrees. Then: emrys brief advance x --by <Product Owner>\nskill   emrys-plan\nwho     developer, then Product Owner"

const proposed_lines =
  "ok    created the branch plan/x\nok    docs/briefs/x.md: draft -> proposed\nok    committed on plan/x: \"Brief x: proposed (decided by P)\" (2 file(s))"

pub fn tests() {
  describe(
    "Hand a brief to the developers",
    feature("hand-off", [
      it(
        "brief advance x to proposed, with hand_off = true and the remote origin of main: commits on plan/x, then pushes plan/x to origin, and says \"ok    pushed plan/x to origin\", with exit code 0",
        fn() {
          propose("hand_off = true\n", [
            #("config --get branch.main.remote", Ok("origin\n")),
            #("worktree list --porcelain", Ok("")),
            #("push -q origin plan/x", Ok("")),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            proposed_lines
            <> "\nok    pushed plan/x to origin\n\n"
            <> proposed_next,
          )
          |> or_fail_with("plan/x should be pushed to origin")
        },
      ),
      it(
        "brief advance x to proposed, with no hand_off in the settings: commits on plan/x and pushes nothing, as today",
        fn() {
          // git answers no other words: a push or a question of a remote
          // would stop the test.
          propose("", [])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(proposed_lines <> "\n\n" <> proposed_next)
          |> or_fail_with("nothing should be pushed")
        },
      ),
      it(
        "brief advance x to proposed, with hand_off = true and no remote of main: makes the status and the commit, and warns that main has no remote, so the brief stays on this computer, with exit code 0",
        fn() {
          propose("hand_off = true\n", [
            #("config --get branch.main.remote", Error("")),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            proposed_lines
            <> "\nwarn  hand_off is true, but main has no remote: nothing was pushed, and the brief stays on this computer.\n\n"
            <> proposed_next,
          )
          |> or_fail_with("a repository with no remote should get a warning")
        },
      ),
      it(
        "brief advance x to proposed, with hand_off = true and a push that fails: keeps the status and the commit, and warns with the text of git and the command git push origin plan/x, with exit code 0",
        fn() {
          propose("hand_off = true\n", [
            #("config --get branch.main.remote", Ok("origin\n")),
            #("worktree list --porcelain", Ok("")),
            #(
              "push -q origin plan/x",
              Error(
                "fatal: unable to access the remote: Could not resolve host",
              ),
            ),
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            proposed_lines
            <> "\nwarn  Could not push plan/x to origin. The decision stays on this computer. Push it later: git push origin plan/x\n      fatal: unable to access the remote: Could not resolve host\n\n"
            <> proposed_next,
          )
          |> or_fail_with("a push that fails should be a warning")
        },
      ),
      it(
        "brief advance x --fast-forward to specified, with hand_off = true and pull_requests = false: pushes plan/x, then main after the merge, and does not push impl/x, which has no commit",
        fn() {
          cli.run(
            ["brief", "advance", "x", "--by", "P", "--fast-forward"],
            Files(
              ..files_and_git(
                [
                  map(),
                  brief("draft"),
                  #(
                    "emrys.toml",
                    "hand_off = true\n\n[[stacks]]\nname = 'engine'\nadapter = 'adapter'\n\n[[stacks]]\nname = 'client'\n",
                  ),
                ],
                list.flatten([
                  on_main(),
                  [
                    #("add -A -- .", Ok("")),
                    #(
                      "show --name-only --format= HEAD",
                      Ok("docs/briefs/x.md\nother.md\n"),
                    ),
                  ],
                  list.map(["proposed", "accepted", "specified"], fn(status) {
                    #(
                      "commit -q -m Brief x: "
                        <> status
                        <> " (decided by P, fast-forward)\n\nEmrys-Event: none/x "
                        <> status
                        <> " fast-forward\nEmrys-Decided-By: P\nEmrys-Format: 1",
                      Ok(""),
                    )
                  }),
                  [
                    #("rev-parse --verify -q impl/x", Error("")),
                    #("cat-file -e main:./docs/briefs/x.md", Error("")),
                    #("show main:./docs/feature-map.yml", Error("")),
                    #("ls-tree --name-only main ./docs/briefs/", Ok("")),
                    #("rev-list --count HEAD..main", Ok("0\n")),
                    #("branch --merged main --format=%(refname:short)", Ok("")),
                    #("worktree list --porcelain", Ok("")),
                    #("checkout -q main", Ok("")),
                    #(
                      "merge -q --no-ff plan/x -m Merge the planning of x (specified by P, fast-forward)\n\nEmrys-Event: none/x planning-merged fast-forward\nEmrys-Decided-By: P\nEmrys-Format: 1",
                      Ok(""),
                    ),
                    #("checkout -q -b impl/x main", Ok("")),
                    #("config --get branch.main.remote", Ok("origin\n")),
                    #("worktree list --porcelain", Ok("")),
                    #("push -q origin plan/x", Ok("")),
                    #("push -q origin main", Ok("")),
                  ],
                ]),
              ),
              write: fn(_, _) { Ok(Nil) },
              run: fn(_, words) {
                case words {
                  ["adapter", "render", "none", "pending"] ->
                    Ok("## Core: x\n\n- a stub\n")
                  _ -> panic as { "a run of " <> string.join(words, " ") }
                }
              },
              on_main: fn(_) { True },
            ),
          )
          |> answer_lines
          |> list.filter(fn(line) {
            string.starts_with(line, "ok    pushed")
            || string.starts_with(line, "ok    created the branch impl")
          })
          |> should
          |> be_equal([
            "ok    created the branch impl/x from main",
            "ok    pushed plan/x to origin",
            "ok    pushed main to origin",
          ])
          |> or_fail_with("plan/x and main should be pushed, and impl/x not")
        },
      ),
      it(
        "brief advance x to specified, with hand_off = true and pull_requests = true: pushes plan/x, merges nothing, and names the pull request to open, as today",
        fn() {
          cli.run(
            ["brief", "advance", "x", "--by", "P"],
            Files(
              ..files_and_git(
                [
                  map(),
                  brief("accepted"),
                  #("emrys.toml", "hand_off = true\npull_requests = true\n"),
                ],
                [
                  #("rev-parse --is-inside-work-tree", Ok("true\n")),
                  #("rev-parse --verify -q main", Ok("abc\n")),
                  #("rev-parse --abbrev-ref HEAD", Ok("plan/x\n")),
                  #(
                    "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
                    Ok(""),
                  ),
                  #(
                    "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
                    Ok(""),
                  ),
                  #("rev-parse --verify -q plan/x", Ok("abc\n")),
                  #("rev-parse --verify -q impl/x", Error("")),
                  #("cat-file -e main:./docs/briefs/x.md", Error("")),
                  #("add -A -- .", Ok("")),
                  #(
                    "commit -q -m Brief x: specified (decided by P)\n\nEmrys-Event: none/x specified\nEmrys-Decided-By: P\nEmrys-Format: 1",
                    Ok(""),
                  ),
                  #("show --name-only --format= HEAD", Ok("docs/briefs/x.md\n")),
                  #("config --get branch.main.remote", Ok("origin\n")),
                  #("worktree list --porcelain", Ok("")),
                  #("push -q origin plan/x", Ok("")),
                ],
              ),
              write: fn(_, _) { Ok(Nil) },
              on_main: fn(_) { False },
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    docs/briefs/x.md: accepted -> specified\nok    committed on plan/x: \"Brief x: specified (decided by P)\" (1 file(s))\nok    pushed plan/x to origin\n\nbrief   docs/briefs/x.md\nstatus  specified\nnext    Open the planning pull request for this branch. After a person merges it: emrys brief advance x --by <that person>\nwho     a person approves the merge",
          )
          |> or_fail_with("plan/x should be pushed, and the pull request named")
        },
      ),
      it(
        "brief advance x after the close, with hand_off = true and pull_requests = false: merges impl/x into main, then pushes main",
        fn() {
          cli.run(
            ["brief", "advance", "x", "--by", "P"],
            files_and_git([map(), #("emrys.toml", "hand_off = true\n")], [
              #("rev-parse --is-inside-work-tree", Ok("true\n")),
              #("rev-parse --verify -q main", Ok("abc\n")),
              #("rev-parse --abbrev-ref HEAD", Ok("impl/x\n")),
              #(
                "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
                Ok(""),
              ),
              #(
                "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
                Ok(""),
              ),
              #("status --porcelain -- .", Ok("")),
              #("show main:./docs/feature-map.yml", Error("")),
              #("ls-tree --name-only main ./docs/briefs/", Ok("")),
              #("rev-list --count HEAD..main", Ok("0\n")),
              #("branch --merged main --format=%(refname:short)", Ok("")),
              #("worktree list --porcelain", Ok("")),
              #("checkout -q main", Ok("")),
              #("show main:./docs/briefs/x.md", Error("")),
              #(
                "merge -q --no-ff impl/x -m Merge the implementation of x (approved by P)\n\nEmrys-Event: none/x implementation-merged\nEmrys-Decided-By: P\nEmrys-Format: 1",
                Ok(""),
              ),
              #("config --get branch.main.remote", Ok("origin\n")),
              #("worktree list --porcelain", Ok("")),
              #("push -q origin main", Ok("")),
            ]),
          )
          |> answer_lines
          |> list.take(2)
          |> should
          |> be_equal([
            "ok    merged impl/x into main (approved by P)",
            "ok    pushed main to origin",
          ])
          |> or_fail_with("main should be pushed after the merge")
        },
      ),
      it(
        "brief next x, on main with no docs/briefs/x.md, when origin has plan/x with x proposed: fetches origin, says that the brief is on plan/x of origin, gives the next step of a proposed brief and the command git switch plan/x, and changes no branch",
        fn() {
          // git answers no other words: a switch of the branch would stop
          // the test.
          cli.run(
            ["brief", "next", "x"],
            files_and_git([map()], [
              #("config --get branch.main.remote", Ok("origin\n")),
              #("worktree list --porcelain", Ok("")),
              #("fetch -q origin", Ok("")),
              #(
                "show origin/plan/x:./docs/briefs/x.md",
                Ok(brief("proposed").1),
              ),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "note  The brief is on plan/x of origin, not on this branch. Get it: git switch plan/x.\n"
            <> proposed_next,
          )
          |> or_fail_with("the developer should find the brief on origin")
        },
      ),
      it(
        "brief next y, when no branch of origin has docs/briefs/y.md: fetches origin, then gives the fault of today, \"docs/briefs/y.md does not exist\", with exit code 1",
        fn() {
          cli.run(
            ["brief", "next", "y"],
            files_and_git([map()], [
              #("config --get branch.main.remote", Ok("origin\n")),
              #("worktree list --porcelain", Ok("")),
              #("fetch -q origin", Ok("")),
              #("show origin/plan/y:./docs/briefs/y.md", Error("fatal")),
              #("show origin/main:./docs/briefs/y.md", Error("fatal")),
            ]),
          )
          |> should
          |> be_equal(cli.Report(
            "FAIL  Use: emrys brief next <name>. docs/briefs/y.md does not exist.",
          ))
          |> or_fail_with(
            "a brief that is nowhere should be the fault of today",
          )
        },
      ),
      it(
        "emrys-brief and emrys-fast-forward: say that the developers can see the brief only after emrys pushed it, and otherwise that it is saved on this computer",
        fn() {
          [
            #(
              "emrys-brief",
              "When the command pushed the brief, say:\n   \"The brief is proposed, and the developers can see it.\"\n   When it did not push, say:\n   \"The brief is proposed and saved on this computer.",
            ),
            #(
              "emrys-fast-forward",
              "When the command pushed the brief, say:\n\"The brief is specified, and the developers can see it.\"\nWhen it did not push, say:\n\"The brief is specified and saved on this computer.",
            ),
          ]
          |> list.map(fn(pair) {
            let text = case list.key_find(skill_texts.all, pair.0) {
              Ok(text) -> text
              Error(Nil) -> ""
            }
            #(pair.0, string.contains(text, pair.1))
          })
          |> should
          |> be_equal([#("emrys-brief", True), #("emrys-fast-forward", True)])
          |> or_fail_with(
            "each skill should say what the agent says with and with no push",
          )
        },
      ),
    ]),
  )
}

/// The lines of an answer with exit code 0, or one line that says it is not.
fn answer_lines(outcome: cli.Outcome) -> List(String) {
  case outcome {
    cli.Answer(text) -> string.split(text, "\n")
    _ -> ["not an answer"]
  }
}

/// Propose the draft x, by P, on main, with these settings and these more
/// answers of git.
fn propose(
  settings: String,
  more: List(#(String, Result(String, String))),
) -> cli.Outcome {
  cli.run(
    ["brief", "advance", "x", "--by", "P"],
    Files(
      ..files_and_git(
        [map(), brief("draft"), #("emrys.toml", settings)],
        list.flatten([
          on_main(),
          [
            #("add -A -- .", Ok("")),
            #(
              "commit -q -m Brief x: proposed (decided by P)\n\nEmrys-Event: none/x proposed\nEmrys-Decided-By: P\nEmrys-Format: 1",
              Ok(""),
            ),
            #(
              "show --name-only --format= HEAD",
              Ok("docs/briefs/x.md\nother.md\n"),
            ),
          ],
          more,
        ]),
      ),
      write: fn(_, _) { Ok(Nil) },
      on_main: fn(_) { False },
    ),
  )
}

fn on_main() -> List(#(String, Result(String, String))) {
  [
    #("rev-parse --is-inside-work-tree", Ok("true\n")),
    #("rev-parse --verify -q main", Ok("abc\n")),
    #("rev-parse --abbrev-ref HEAD", Ok("main\n")),
    #(
      "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
      Ok(""),
    ),
    #(
      "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
      Ok(""),
    ),
    #("rev-parse --verify -q plan/x", Error("")),
    #("checkout -q -b plan/x", Ok("")),
  ]
}

fn map() -> #(String, String) {
  #("docs/feature-map.yml", "features: []\n")
}

fn brief(status: String) -> #(String, String) {
  #(
    "docs/briefs/x.md",
    "# Brief: t\n\nStatus: "
      <> status
      <> "\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
  )
}
