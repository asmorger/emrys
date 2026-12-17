import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Answer}
import emrys/files.{Files}
import gleam/list
import gleam/string
import support/files.{files_and_git} as _
import support/spec.{feature}

const proposed =
  "ok    created the branch plan/x\nok    docs/briefs/x.md: draft -> proposed\nok    committed on plan/x: \"Brief x: proposed (decided by P)\" (1 file(s))\n"

const y_stays =
  "note  docs/briefs/y.md is the brief of another change. It stays in this folder, and is not in the commit.\n"

pub fn tests() {
  describe(
    "The commit of a decision without the brief of another change",
    feature("parallel-planning", [
      it(
        "brief advance x --by P, for the draft x on main, when the folder has the new brief docs/briefs/y.md: git adds and commits with \":(exclude)docs/briefs/y.md\", and after the line of the commit the answer has \"note  docs/briefs/y.md is the brief of another change. It stays in this folder, and is not in the commit.\"",
        fn() {
          // git has no answer for "add -A -- .": an add of each file stops
          // this test.
          decide(
            [],
            ["docs/briefs/x.md", "docs/briefs/y.md"],
            commit("", " -- . :(exclude)docs/briefs/y.md", ["proposed"]),
          )
          |> before("\n\n")
          |> should
          |> be_equal(proposed <> y_stays)
          |> or_fail_with("the brief of another change stays out")
        },
      ),
      it(
        "brief advance x --by P, for the draft x on main, when the brief y of git is changed and the folder has the new brief docs/briefs/z.md: git adds and commits with the two briefs excluded, and the answer has one line for docs/briefs/y.md, then one line for docs/briefs/z.md",
        fn() {
          decide(
            [],
            ["docs/briefs/z.md", "docs/briefs/y.md", "docs/briefs/x.md"],
            commit(
              "",
              " -- . :(exclude)docs/briefs/y.md :(exclude)docs/briefs/z.md",
              ["proposed"],
            ),
          )
          |> before("\n\n")
          |> should
          |> be_equal(
            proposed
            <> y_stays
            <> "note  docs/briefs/z.md is the brief of another change. It stays in this folder, and is not in the commit.\n",
          )
          |> or_fail_with("each brief of another change stays out")
        },
      ),
      it(
        "brief advance x --by P, for the draft x on main, when the folder has the new file notes.txt and no other brief: git adds with \"add -A -- .\", and the answer has no line \"is the brief of another change\", as today",
        fn() {
          // git has no answer for an add with an excluded path.
          decide(
            [],
            ["docs/briefs/x.md", "notes.txt"],
            commit("", "", [
              "proposed",
            ]),
          )
          |> before("\n\n")
          |> should
          |> be_equal(proposed)
          |> or_fail_with("a file that is not a brief is in the commit")
        },
      ),
      it(
        "brief advance x --by P --fast-forward, for the draft x on main, when the folder has the new brief docs/briefs/y.md: each of the three commits excludes docs/briefs/y.md, and the answer has the line \"docs/briefs/y.md is the brief of another change.\" one time",
        fn() {
          // git has an answer only for the three commits with the excluded
          // brief: a commit with other words stops this test.
          let shown =
            decide(
              ["--fast-forward"],
              ["docs/briefs/x.md", "docs/briefs/y.md"],
              commit(", fast-forward", " -- . :(exclude)docs/briefs/y.md", [
                "proposed", "accepted", "specified",
              ]),
            )
          #(
            list.length(string.split(shown, y_stays)) - 1,
            string.contains(shown, "accepted -> specified"),
          )
          |> should
          |> be_equal(#(1, True))
          |> or_fail_with("a fast-forward says it one time")
        },
      ),
    ]),
  )
}

/// What `emrys brief advance x --by P` answers on main for the draft x,
/// with these more arguments. pull_requests = true: nothing merges. The folder
/// shows these paths as changed, and git has these answers for the commits.
fn decide(
  more: List(String),
  changed: List(String),
  commits: List(#(String, Result(String, String))),
) -> String {
  let brief =
    "# Brief: t\n\nStatus: draft\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n"
  let assert Answer(shown) =
    cli.run(
      ["brief", "advance", "x", "--by", "P", ..more],
      Files(
        ..files_and_git(
          [
            #("docs/feature-map.yml", "features: []\n"),
            #(
              "emrys.toml",
              "pull_requests = true\n\n[[stacks]]\nname = 'engine'\nadapter = 'adapter'\n\n[[stacks]]\nname = 'client'\n",
            ),
            #("docs/briefs/x.md", brief),
            #("docs/briefs/y.md", brief),
            #("docs/briefs/z.md", brief),
            #("notes.txt", "n\n"),
          ],
          list.append(commits, [
            #("rev-parse --is-inside-work-tree", Ok("true\n")),
            #("rev-parse --verify -q main", Ok("abc\n")),
            #("rev-parse --abbrev-ref HEAD", Ok("main\n")),
            #("rev-parse --verify -q plan/x", Error("")),
            #("checkout -q -b plan/x", Ok("")),
            #("rev-parse --verify -q impl/x", Error("")),
            #("cat-file -e main:./docs/briefs/x.md", Error("")),
            #("show --name-only --format= HEAD", Ok("docs/briefs/x.md\n")),
            #(
              "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
              Ok(""),
            ),
            #(
              "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
              Ok(""),
            ),
          ]),
        ),
        write: fn(path, _) {
          case path {
            "docs/briefs/x.md" -> Ok(Nil)
            _ -> panic as { "a write of " <> path }
          }
        },
        run: fn(_, words) {
          case words {
            ["adapter", "render", "none", "pending"] ->
              Ok("## Core: x\n\n- a stub\n")
            _ -> panic as { "a run of " <> string.join(words, " ") }
          }
        },
        on_main: fn(_) { False },
        changed: fn() { Ok(changed) },
      ),
    )
  shown
}

/// The answers of git for an add and for the commit of each status, with
/// this mark of a fast-forward and these last words.
fn commit(
  mark: String,
  paths: String,
  statuses: List(String),
) -> List(#(String, Result(String, String))) {
  let event = case mark {
    "" -> ""
    _ -> " fast-forward"
  }
  [
    #("add -A -- ." <> string.drop_start(paths, 5), Ok("")),
    ..list.map(statuses, fn(status) {
      #(
        "commit -q -m Brief x: "
          <> status
          <> " (decided by P"
          <> mark
          <> ")\n\nEmrys-Event: none/x "
          <> status
          <> event
          <> "\nEmrys-Decided-By: P\nEmrys-Format: 1"
          <> paths,
        Ok(""),
      )
    })
  ]
}

/// The text before the first of these texts, with the "\n" of its last line.
fn before(text: String, end: String) -> String {
  case string.split_once(text, end) {
    Ok(#(found, _)) -> found <> "\n"
    Error(Nil) -> text
  }
}
