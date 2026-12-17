//// The shell of `brief advance`: what it says when git, a write or a check
//// does not do what the decision asked, and the words of each route. The
//// decisions themselves are tested by value in advance_route_test.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief_advance.{Asked, NoPerson, NotAsked}
import emrys/cli.{type Outcome, Answer, Refusal, Report}
import emrys/files.{Files}
import gleam/list
import support/brief_text
import support/files.{files, files_and_git} as _
import support/spec.{feature}

pub fn tests() {
  describe(
    "brief advance",
    feature("advance", [
      it("no name, two names or an empty name: the words ask nothing", fn() {
        [[], ["--by", "P"], ["x", "y", "--by", "P"], ["", "--by", "P"]]
        |> list.map(brief_advance.asked)
        |> should
        |> be_equal([NotAsked, NotAsked, NotAsked, NotAsked])
        |> or_fail_with("no name, two names or an empty name")
      }),
      it("--by with no value or an empty value: the words name no person", fn() {
        [["x", "--by"], ["x", "--by", ""], ["x", "--by="]]
        |> list.map(brief_advance.asked)
        |> should
        |> be_equal([NoPerson("x"), NoPerson("x"), NoPerson("x")])
        |> or_fail_with("no person")
      }),
      it("the words with --by=", fn() {
        brief_advance.asked(["x", "--by=A B"])
        |> should
        |> be_equal(Asked("x", "A B", brief_advance.OneStatus))
        |> or_fail_with("the words with --by=")
      }),
      it("the words with --by first", fn() {
        brief_advance.asked(["--by", "A", "x"])
        |> should
        |> be_equal(Asked("x", "A", brief_advance.OneStatus))
        |> or_fail_with("the words with --by first")
      }),
      it("words that ask nothing: the use of the command", fn() {
        cli.run(["brief", "advance", "x", "y", "--by", "P"], files([]))
        |> should
        |> be_equal(Refusal(
          "Use: emrys brief advance <name> --by <person> [--fast-forward]",
        ))
        |> or_fail_with("the use of the command")
      }),
      it("git is installed, and the folder is not a repository", fn() {
        cli.run(
          ["brief", "advance", "x", "--by", "P"],
          files_and_git([map(), draft()], [
            #("rev-parse --is-inside-work-tree", Error("x")),
            #("--version", Ok("git version 2.50.1\n")),
          ]),
        )
        |> should
        |> be_equal(Report("FAIL  This folder is not a git repository."))
        |> or_fail_with("not a repository")
      }),
      it("no branch main", fn() {
        cli.run(
          ["brief", "advance", "x", "--by", "P"],
          files_and_git([map(), draft()], [
            #("rev-parse --is-inside-work-tree", Ok("true\n")),
            #("rev-parse --verify -q main", Error("")),
          ]),
        )
        |> should
        |> be_equal(Report("FAIL  No branch named main."))
        |> or_fail_with("no branch main")
      }),
      it("a status that is not valid", fn() {
        advance(
          "main",
          [brief_text.written() |> brief_text.at("odd") |> brief_text.file],
          [],
        )
        |> should
        |> be_equal(Report(
          "FAIL  The status \"odd\" is not valid. Use one of: draft proposed accepted specified.",
        ))
        |> or_fail_with("a status that is not valid")
      }),
      it("a draft on a different branch", fn() {
        advance("impl/other", [draft()], [plan_exists(False)])
        |> should
        |> be_equal(Report(
          "FAIL  The planning of this brief belongs on the branch plan/x. You are on \"impl/other\".",
        ))
        |> or_fail_with("a draft on a different branch")
      }),
      it("a planning branch that exists", fn() {
        advance("main", [draft()], [plan_exists(True)])
        |> should
        |> be_equal(Report(
          "FAIL  The planning branch plan/x exists already. Run: git checkout plan/x",
        ))
        |> or_fail_with("a planning branch that exists")
      }),
      it("a branch that git does not create", fn() {
        advance("main", [draft()], [
          plan_exists(False),
          #("checkout -q -b plan/x", Error("fatal: bad")),
        ])
        |> should
        |> be_equal(Report(
          "FAIL  Could not create the branch plan/x.\n      fatal: bad",
        ))
        |> or_fail_with("a branch that git does not create")
      }),
      it("a write that fails", fn() {
        cli.run(
          ["brief", "advance", "x", "--by", "P"],
          Files(
            ..files_and_git([map(), draft()], [
              plan_exists(True),
              ..on("plan/x")
            ]),
            write: fn(_, _) { Error(Nil) },
          ),
        )
        |> should
        |> be_equal(Report("FAIL  docs/briefs/x.md could not be written."))
        |> or_fail_with("a write that fails")
      }),
      it("faults of the brief", fn() {
        advance(
          "plan/x",
          [
            #(
              "docs/briefs/x.md",
              "# Brief: t\n\nStatus: draft\nFeature: none\n\n## Why\nx\n",
            ),
          ],
          [plan_exists(True)],
        )
        |> should
        |> be_equal(Report(
          "FAIL  docs/briefs/x.md cannot become \"proposed\":\n      - \"## Done when\" is empty. Write one sentence that a person can check.\n      - \"## Goals\" has no item.\n      - \"## Non-goals\" has no item. Write one thing that this change does not do.\n      - \"## Examples from the domain\" has no row with a source. Add one row of real input and expected output.",
        ))
        |> or_fail_with("faults of the brief")
      }),
      it(
        "a check that fails: nothing is written, and nothing is committed",
        fn() {
          advance(
            "plan/x",
            [
              #(
                "docs/records/engine/1.md",
                "Status: bad\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
              ),
              draft(),
            ],
            [plan_exists(True)],
          )
          |> should
          |> be_equal(Report(
            "ok    docs/briefs/x.md: draft -> proposed\nFAIL  docs/records/engine/1.md: Status is \"bad\". Use proposed, accepted, or superseded.\nFAIL  The checks fail, so nothing was committed and the status is \"draft\" again. Correct the faults, then run this command again.",
          ))
          |> or_fail_with("a check that fails")
        },
      ),
      it("Architecture: yes and no record", fn() {
        advance(
          "plan/x",
          [
            brief_text.written()
            |> brief_text.at("accepted")
            |> brief_text.with_architecture
            |> brief_text.file,
          ],
          [
            plan_exists(True),
            #(
              "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
              Ok(""),
            ),
            #(
              "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
              Ok(""),
            ),
          ],
        )
        |> should
        |> be_equal(Report(
          "FAIL  \"Architecture\" is yes, but the planning adds no engine or client record. Write it now (emrys record new <engine|client> <name>), so the architect decides the shape before the code.",
        ))
        |> or_fail_with("Architecture: yes and no record")
      }),
      it("specified, with a branch of the implementation", fn() {
        advance("main", [specified()], [
          clean(),
          #("rev-parse --verify -q impl/x", Ok("abc\n")),
          #("cat-file -e main:./docs/briefs/x.md", Ok("")),
          #("checkout -q impl/x", Ok("")),
        ])
        |> should
        |> be_equal(Answer(
          "ok    switched to the branch impl/x\n\nbrief   docs/briefs/x.md\nstatus  specified\nnext    Write code until the specifications pass. Then close the brief with the skill emrys-close, and\n        land it: emrys brief advance x --by <the architect or the lead developer>\nskill   emrys-implement, then emrys-close\nwho     developer. The architect or the lead developer approves the implementation pull request.",
        ))
        |> or_fail_with("specified, with a branch of the implementation")
      }),
      it("specified, and not clean", fn() {
        advance("main", [specified()], [
          #("status --porcelain -- .", Ok("?? d.txt\n")),
        ])
        |> should
        |> be_equal(Report(
          "FAIL  Some changes are not committed. Commit them, then run this command again.",
        ))
        |> or_fail_with("specified, and not clean")
      }),
      it(
        "accepted to specified, and the merge of plan/x into main has a conflict: the status is specified and committed on plan/x; the person resolves the conflict by hand and runs the command again, exit code 1",
        fn() {
          advance(
            "plan/x",
            [
              brief_text.written()
              |> brief_text.at("accepted")
              |> brief_text.file,
            ],
            [
              plan_exists(True),
              #("rev-parse --verify -q impl/x", Error("")),
              #("cat-file -e main:./docs/briefs/x.md", Error("")),
              #("show main:./docs/feature-map.yml", Error("")),
              #("ls-tree --name-only main ./docs/briefs/", Ok("")),
              #("rev-list --count HEAD..main", Ok("0\n")),
              #("branch --merged main --format=%(refname:short)", Ok("")),
              #("worktree list --porcelain", Ok("")),
              #("checkout -q main", Ok("")),
              #(
                "merge -q --no-ff plan/x -m Merge the planning of x (specified by P)\n\nEmrys-Event: none/x planning-merged\nEmrys-Decided-By: P\nEmrys-Format: 1",
                Error("CONFLICT\r\nfix it"),
              ),
              #(
                "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
                Ok(""),
              ),
              #(
                "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
                Ok(""),
              ),
              ..committed("specified")
            ],
          )
          |> should
          |> be_equal(Report(
            "ok    docs/briefs/x.md: accepted -> specified\nok    committed on plan/x: \"Brief x: specified (decided by P)\" (2 file(s))\nFAIL  The merge of plan/x into main failed. Resolve it by hand, then run this command again.\n      CONFLICT\n      fix it",
          ))
          |> or_fail_with("a merge with a conflict")
        },
      ),
      it(
        "the end, and the merge of impl/x into main has a conflict: the person resolves it by hand, exit code 1",
        fn() {
          advance("impl/x", [], [
            clean(),
            #("show main:./docs/feature-map.yml", Error("")),
            #("ls-tree --name-only main ./docs/briefs/", Ok("")),
            #("rev-list --count HEAD..main", Ok("0\n")),
            #("branch --merged main --format=%(refname:short)", Ok("")),
            #("worktree list --porcelain", Ok("")),
            #("checkout -q main", Ok("")),
            #("show main:./docs/briefs/x.md", Error("")),
            #(
              "merge -q --no-ff impl/x -m Merge the implementation of x (approved by P)\n\nEmrys-Event: none/x implementation-merged\nEmrys-Decided-By: P\nEmrys-Format: 1",
              Error(""),
            ),
          ])
          |> should
          |> be_equal(Report(
            "FAIL  The merge of impl/x into main failed. Resolve it by hand.",
          ))
          |> or_fail_with("the end, with a conflict")
        },
      ),
      it(
        "the end, with pull requests, when main does not have the brief: records no approval",
        fn() {
          advance("impl/x", [#("tools/settings.env", "PULL_REQUESTS=yes")], [
            clean(),
            // Main does not have the brief: it has no feature, and no queue.
            #("show main:./docs/briefs/x.md", Error("")),
          ])
          |> should
          |> be_equal(Answer(
            "next    Open the implementation pull request for the branch impl/x. The architect or the lead developer approves it.",
          ))
          |> or_fail_with("the end, with pull requests")
        },
      ),
      it("the end, not clean", fn() {
        advance("impl/x", [], [#("status --porcelain -- .", Ok("D  x"))])
        |> should
        |> be_equal(Report(
          "FAIL  The brief is closed, but some changes are not committed. Commit them, then run this command again.",
        ))
        |> or_fail_with("the end, not clean")
      }),
      it("a brief that does not exist", fn() {
        advance("main", [], [])
        |> should
        |> be_equal(Report(
          "FAIL  docs/briefs/x.md does not exist on the branch \"main\". For a new change: emrys brief new x <feature>",
        ))
        |> or_fail_with("a brief that does not exist")
      }),
      it("a path with backslashes", fn() {
        run(["docs\\briefs\\x.md"], "main", [draft()], [
          plan_exists(False),
          #("checkout -q -b plan/x", Ok("")),
          ..committed("proposed")
        ])
        |> should
        |> be_equal(Answer(
          "ok    created the branch plan/x\nok    docs/briefs/x.md: draft -> proposed\nok    committed on plan/x: \"Brief x: proposed (decided by P)\" (2 file(s))\n\nbrief   docs/briefs/x.md\nstatus  proposed\nnext    A developer writes Part 2 with the review triggers. The Product Owner agrees. Then: emrys brief advance x --by <Product Owner>\nskill   emrys-plan\nwho     developer, then Product Owner",
        ))
        |> or_fail_with("a path with backslashes")
      }),
    ]),
  )
}

/// `emrys brief advance x --by P` in a git repository with a branch main, on
/// this branch: with an empty map, these files, and these other answers of
/// git. Each write works.
fn advance(
  branch: String,
  content: List(#(String, String)),
  git: List(#(String, Result(String, String))),
) -> Outcome {
  run(["x"], branch, content, git)
}

fn run(
  name: List(String),
  branch: String,
  content: List(#(String, String)),
  git: List(#(String, Result(String, String))),
) -> Outcome {
  cli.run(
    list.flatten([["brief", "advance"], name, ["--by", "P"]]),
    Files(
      ..files_and_git([map(), ..content], list.append(on(branch), git)),
      write: fn(_, _) { Ok(Nil) },
    ),
  )
}

/// A git repository with a branch main, on this branch.
fn on(branch: String) -> List(#(String, Result(String, String))) {
  [
    #("rev-parse --is-inside-work-tree", Ok("true\n")),
    #("rev-parse --verify -q main", Ok("abc\n")),
    #("rev-parse --abbrev-ref HEAD", Ok(branch <> "\n")),
  ]
}

fn plan_exists(exists: Bool) -> #(String, Result(String, String)) {
  #("rev-parse --verify -q plan/x", case exists {
    True -> Ok("abc\n")
    False -> Error("")
  })
}

fn clean() -> #(String, Result(String, String)) {
  #("status --porcelain -- .", Ok(""))
}

/// The commit of the new status works, with two files.
fn committed(status: String) -> List(#(String, Result(String, String))) {
  [
    #("add -A -- .", Ok("")),
    #(
      "commit -q -m Brief x: "
        <> status
        <> " (decided by P)\n\nEmrys-Event: none/x "
        <> status
        <> "\nEmrys-Decided-By: P\nEmrys-Format: 1",
      Ok(""),
    ),
    #("show --name-only --format= HEAD", Ok("docs/briefs/x.md\nother.md\n")),
  ]
}

fn map() -> #(String, String) {
  #("docs/feature-map.yml", "features: []\n")
}

fn draft() -> #(String, String) {
  brief_text.written() |> brief_text.file
}

fn specified() -> #(String, String) {
  brief_text.written() |> brief_text.at("specified") |> brief_text.file
}
