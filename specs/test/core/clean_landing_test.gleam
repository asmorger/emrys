import dream_test/matchers.{be_equal, contain_string, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{type Outcome, Answer, Report}
import emrys/files.{Files}
import gleam/int
import gleam/list
import gleam/string
import support/brief_text
import support/files.{files_and_git} as _
import support/spec.{feature}

pub fn tests() {
  describe(
    "A planning that lands only when it joins with main",
    feature("parallel-planning", [
      it(
        "brief advance y --by P, for the accepted brief y on plan/y, when main has 1 commit that plan/y does not have and both changed the same lines of specs/all.txt: commits specified, then is refused with \"plan/y collides with main in: specs/all.txt. Nothing was merged, and main did not change. In this folder: git merge main, correct each file, and commit. Then run this command again.\", and git gets no merge",
        fn() {
          // git has no answer for a merge: a merge stops this test.
          advance("accepted", "", [], [
            behind(1),
            differs("docs/briefs/y.md\n"),
            #(
              "merge-tree --write-tree --name-only main plan/y",
              Error(
                "a3bf953956cde299a6fe46bf14514df2df27dc0b\nspecs/all.txt\n\nAuto-merging specs/all.txt\nCONFLICT (content): Merge conflict in specs/all.txt\n",
              ),
            ),
            ..specified()
          ])
          |> should
          |> be_equal(Report(
            "ok    docs/briefs/y.md: accepted -> specified\nok    committed on plan/y: \"Brief y: specified (decided by P)\" (1 file(s))\nFAIL  plan/y collides with main in: specs/all.txt. Nothing was merged, and main did not change. In this folder: git merge main, correct each file, and commit. Then run this command again.",
          ))
          |> or_fail_with("a collision stops the landing")
        },
      ),
      it(
        "brief advance y --by P, for the accepted brief y on plan/y, when main has 1 commit that plan/y does not have and the two do not collide: \"ok    merged main into plan/y\", then merges plan/y into main and creates impl/y",
        fn() {
          let assert Answer(text) =
            advance("accepted", "", [], [
              behind(1),
              no_collision(),
              join(),
              differs("docs/briefs/y.md\n"),
              #("worktree list --porcelain", Ok("")),
              #("checkout -q main", Ok("")),
              #(
                "merge -q --no-ff plan/y -m Merge the planning of y (specified by P)\n\nEmrys-Event: none/y planning-merged\nEmrys-Decided-By: P\nEmrys-Format: 1",
                Ok(""),
              ),
              #("checkout -q -b impl/y main", Ok("")),
              ..specified()
            ])
          text
          |> should
          |> contain_string(
            "ok    committed on plan/y: \"Brief y: specified (decided by P)\" (1 file(s))\nok    merged main into plan/y\nok    merged plan/y into main (specified by P)\nok    created the branch impl/y from main\n",
          )
          |> or_fail_with("the join comes before the landing")
        },
      ),
      it(
        "brief advance y --by P, for the accepted brief y on plan/y, when the commit of main took the area billing out of the map and plan/y has the record 0001-one-rule.md of that area: \"ok    merged main into plan/y\", the fault \"The folder \"billing\" is not an area id in docs/feature-map.yml.\", and \"FAIL  With the commits of main, the checks fail. The planning was not merged, and main did not change. Correct the faults on this branch, and commit. Then run this command again.\"",
        fn() {
          // git has no answer for a merge into main: it stops this test.
          advance(
            "accepted",
            "",
            [
              #(
                "docs/records/areas/billing/0001-one-rule.md",
                "# 0001. One rule\n\nStatus: accepted\nDate: 2026-12-01\nLevel: area\nArea: billing\n\n## Decision or non-goal\nx\n\n## Reason\nx\n\n## Consequences\nx\n",
              ),
            ],
            [
              behind(1),
              no_collision(),
              join(),
              differs(
                "docs/briefs/y.md\ndocs/records/areas/billing/0001-one-rule.md\n",
              ),
              ..specified()
            ],
          )
          |> should
          |> be_equal(Report(
            "ok    docs/briefs/y.md: accepted -> specified\nok    committed on plan/y: \"Brief y: specified (decided by P)\" (1 file(s))\nok    merged main into plan/y\nFAIL  docs/records/areas/billing/0001-one-rule.md: The folder \"billing\" is not an area id in docs/feature-map.yml.\nFAIL  With the commits of main, the checks fail. The planning was not merged, and main did not change. Correct the faults on this branch, and commit. Then run this command again.",
          ))
          |> or_fail_with("the checks of the joined files stop the landing")
        },
      ),
      it(
        "brief advance y --by P, for the specified brief y on plan/y that has each commit of main and two records of the engine with the number 0001: runs the checks, gives the fault of the number, and git gets no merge into main",
        fn() {
          // git has no answer for a merge into main: it stops this test.
          advance("specified", "", two_records(), [
            behind(0),
            differs(
              "docs/briefs/y.md\ndocs/records/engine/0001-other-thing.md\n",
            ),
            ..to_land()
          ])
          |> should
          |> be_equal(Report(
            "FAIL  docs/records/engine/0001-other-thing.md: The number 0001 is also used by docs/records/engine/0001-one-thing.md. Give one of them the next number of the folder, 0002, and change each link to it.\nFAIL  The checks fail. The planning was not merged, and main did not change. Correct the faults on this branch, and commit. Then run this command again.",
          ))
          |> or_fail_with("the landing of a specified brief runs the checks")
        },
      ),
      it(
        "brief advance y --by P, for the specified brief y on plan/y that has each commit of main, when the checks pass: \"ok    merged plan/y into main (specified by P)\" and \"ok    created the branch impl/y from main\"",
        fn() {
          let assert Answer(text) =
            advance("specified", "", [], [
              behind(0),
              differs("docs/briefs/y.md\n"),
              #("worktree list --porcelain", Ok("")),
              #("checkout -q main", Ok("")),
              #(
                "merge -q --no-ff plan/y -m Merge the planning of y (specified by P)\n\nEmrys-Event: none/y planning-merged\nEmrys-Decided-By: P\nEmrys-Format: 1",
                Ok(""),
              ),
              #("checkout -q -b impl/y main", Ok("")),
              ..to_land()
            ])
          text
          |> should
          |> contain_string(
            "ok    merged plan/y into main (specified by P)\nok    created the branch impl/y from main\n",
          )
          |> or_fail_with("a corrected planning lands")
        },
      ),
      it(
        "brief advance y --by P, for the accepted brief y on plan/y that has each commit of main: has no line \"merged main into plan/y\", and merges plan/y into main, as today",
        fn() {
          // git has no answer for a collision and none for a join: each of
          // them stops this test.
          let assert Answer(text) =
            advance("accepted", "", [], [
              behind(0),
              #("worktree list --porcelain", Ok("")),
              #("checkout -q main", Ok("")),
              #(
                "merge -q --no-ff plan/y -m Merge the planning of y (specified by P)\n\nEmrys-Event: none/y planning-merged\nEmrys-Decided-By: P\nEmrys-Format: 1",
                Ok(""),
              ),
              #("checkout -q -b impl/y main", Ok("")),
              ..specified()
            ])
          #(
            string.contains(text, "merged main into plan/y"),
            string.contains(
              text,
              "ok    merged plan/y into main (specified by P)\n",
            ),
          )
          |> should
          |> be_equal(#(False, True))
          |> or_fail_with("no join for a planning that has each commit of main")
        },
      ),
      it(
        "brief advance y --by P, with pull_requests = true, for the accepted brief y on plan/y: names the planning pull request and asks git for no join, as today",
        fn() {
          // git has no answer for the count of the commits of main: the
          // question stops this test.
          let assert Answer(text) =
            advance("accepted", "pull_requests = true\n", [], specified())
          text
          |> should
          |> contain_string(
            "next    Open the planning pull request for this branch.",
          )
          |> or_fail_with("no join with pull requests")
        },
      ),
    ]),
  )
}

/// `emrys brief advance y --by P` for the brief y at this status, on plan/y,
/// with these settings, these other files and these answers of git. A
/// question to git with no answer stops the test.
fn advance(
  status: String,
  settings: String,
  content: List(#(String, String)),
  git: List(#(String, Result(String, String))),
) -> Outcome {
  cli.run(
    ["brief", "advance", "y", "--by", "P"],
    Files(
      ..files_and_git(
        [
          #("docs/feature-map.yml", "features: []\n"),
          #("emrys.toml", settings),
          #(
            "docs/briefs/y.md",
            brief_text.written() |> brief_text.at(status) |> brief_text.text,
          ),
          ..content
        ],
        list.append(git, [
          #("rev-parse --is-inside-work-tree", Ok("true\n")),
          #("rev-parse --verify -q main", Ok("abc\n")),
          #("rev-parse --abbrev-ref HEAD", Ok("plan/y\n")),
          #("rev-parse --verify -q plan/y", Ok("abc\n")),
          #("rev-parse --verify -q impl/y", Error("")),
          #("cat-file -e main:./docs/briefs/y.md", Error("")),
          #("show main:./docs/feature-map.yml", Error("")),
          #("ls-tree --name-only main ./docs/briefs/", Ok("")),
        ]),
      ),
      write: fn(_, _) { Ok(Nil) },
      on_main: fn(_) { False },
      // Before the commit, git shows only the brief as changed. The files
      // of this test do not change at the join: a record that main brings
      // is here from the start, and is not a changed file before the join.
      changed: fn() { Ok(["docs/briefs/y.md"]) },
    ),
  )
}

/// The answers for the step to "specified": no new record of a stack, and
/// the commit works.
fn specified() -> List(#(String, Result(String, String))) {
  [
    #(
      "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
      Ok(""),
    ),
    #(
      "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
      Ok(""),
    ),
    #("add -A -- .", Ok("")),
    #(
      "commit -q -m Brief y: specified (decided by P)\n\nEmrys-Event: none/y specified\nEmrys-Decided-By: P\nEmrys-Format: 1",
      Ok(""),
    ),
    #("show --name-only --format= HEAD", Ok("docs/briefs/y.md\n")),
  ]
}

/// The answers for a specified brief: the folder has no change.
fn to_land() -> List(#(String, Result(String, String))) {
  [#("status --porcelain -- .", Ok(""))]
}

/// The number of commits of main that the planning does not have.
fn behind(count: Int) -> #(String, Result(String, String)) {
  #("rev-list --count HEAD..main", Ok(int.to_string(count) <> "\n"))
}

fn no_collision() -> #(String, Result(String, String)) {
  #(
    "merge-tree --write-tree --name-only main plan/y",
    Ok("a0b749de7172106ce9828d8c97e99dea6350d38a\n"),
  )
}

fn join() -> #(String, Result(String, String)) {
  #("merge -q --no-ff main -m Merge main into plan/y", Ok(""))
}

/// The files of the planning: those that differ from main.
fn differs(paths: String) -> #(String, Result(String, String)) {
  #("-c core.quotepath=off diff --name-only --relative main", Ok(paths))
}

/// Two records of the engine with the number 0001: main brought the first,
/// and the planning has the second.
fn two_records() -> List(#(String, String)) {
  let text = "Status: accepted\n\n## Decision or non-goal\nx\n\n## Reason\ny\n"
  [
    #("docs/records/engine/0001-one-thing.md", text),
    #("docs/records/engine/0001-other-thing.md", text),
  ]
}
