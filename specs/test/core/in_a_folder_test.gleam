import dream_test/matchers.{
  be_equal, contain_string, or_fail_with, should, start_with,
}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/files.{type Files, Files}
import gleam/list
import gleam/string
import support/files.{files_and_git} as _
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

pub fn tests() {
  describe(
    "emrys in a folder of a repository",
    feature("in-a-folder", [
      it(
        "emrys brief advance, with the root at the top of the repository and notes.txt changed: the commit of a draft holds docs/briefs/x.md and notes.txt, as today",
        fn() {
          propose("", ["docs/briefs/x.md", "notes.txt"])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "ok    committed on plan/x: \"Brief x: proposed (decided by A Person)\" (2 file(s))",
          )
          |> or_fail_with("the commit should hold the two files")
        },
      ),
      it(
        "emrys brief advance, with the root in samples/demo and outer.txt changed at the top: the commit \"Brief x: proposed (decided by A Person)\" holds only samples/demo/docs/briefs/x.md, the answer says \"(1 file(s))\", and outer.txt is not committed",
        fn() {
          propose("samples/demo/", [
            "samples/demo/docs/briefs/x.md",
            "outer.txt",
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "ok    committed on plan/x: \"Brief x: proposed (decided by A Person)\" (1 file(s))",
          )
          |> or_fail_with("the commit should hold only the brief")
        },
      ),
      it(
        "emrys brief advance, with the root in samples/demo and a new file samples/other/y.txt of a second root: the commit does not hold samples/other/y.txt",
        fn() {
          propose("samples/demo/", [
            "samples/demo/docs/briefs/x.md",
            "samples/other/y.txt",
          ])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "ok    committed on plan/x: \"Brief x: proposed (decided by A Person)\" (1 file(s))",
          )
          |> or_fail_with("the commit should not hold the second root")
        },
      ),
      it(
        "emrys brief advance, run in samples/demo/docs with the root in samples/demo and outer.txt changed: the commit holds only samples/demo/docs/briefs/x.md",
        fn() {
          cli.run(
            ["brief", "advance", "x", "--by", "A Person"],
            Files(
              ..draft("samples/demo/", [
                "samples/demo/docs/briefs/x.md",
                "outer.txt",
              ]),
              here: fn() { "/home/person/repository/samples/demo/docs" },
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "ok    committed on plan/x: \"Brief x: proposed (decided by A Person)\" (1 file(s))",
          )
          |> or_fail_with("the commit should hold only the brief")
        },
      ),
      it(
        "emrys brief advance, with the root in samples/demo, outer.txt changed and a specified brief on main: creates the branch impl/x, and is not refused for outer.txt",
        fn() {
          start_implementation(["outer.txt"])
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> start_with("ok    created the branch impl/x from main")
          |> or_fail_with("the branch should be created")
        },
      ),
      it(
        "emrys brief advance, with the root in samples/demo, samples/demo/src/a.txt changed and a specified brief on main: refused with \"Some changes are not committed. Commit them, then run this command again.\", as today",
        fn() {
          start_implementation(["samples/demo/src/a.txt"])
          |> should
          |> be_a_report()
          |> be_equal(
            "FAIL  Some changes are not committed. Commit them, then run this command again.",
          )
          |> or_fail_with("a change in the root should refuse the step")
        },
      ),
      it(
        "emrys brief advance, with the root in samples/demo, outer.txt changed and a closed brief on impl/x: merges impl/x into main, and is not refused for outer.txt",
        fn() {
          cli.run(
            ["brief", "advance", "x", "--by", "A Person"],
            repository("samples/demo/", ["outer.txt"], [map()], [
              #("rev-parse --is-inside-work-tree", Ok("true\n")),
              #("rev-parse --verify -q main", Ok("abc\n")),
              #("rev-parse --abbrev-ref HEAD", Ok("impl/x\n")),
              #("show main:./docs/feature-map.yml", Error("")),
              #("ls-tree --name-only main ./docs/briefs/", Ok("")),
              #("rev-list --count HEAD..main", Ok("0\n")),
              #("branch --merged main --format=%(refname:short)", Ok("")),
              #("worktree list --porcelain", Ok("")),
              #("checkout -q main", Ok("")),
              #("show main:./docs/briefs/x.md", Error("")),
              #(
                "merge -q --no-ff impl/x -m Merge the implementation of x (approved by A Person)\n\nEmrys-Event: none/x implementation-merged\nEmrys-Decided-By: A Person\nEmrys-Format: 1",
                Ok(""),
              ),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> start_with("ok    merged impl/x into main (approved by A Person)")
          |> or_fail_with("the implementation should be merged")
        },
      ),
    ]),
  )
}

/// Take a draft to proposed, in a repository with these changes.
fn propose(root: String, changed: List(String)) {
  cli.run(["brief", "advance", "x", "--by", "A Person"], draft(root, changed))
}

fn draft(root: String, changed: List(String)) -> Files {
  Files(
    ..repository(root, changed, [map(), brief("draft")], [
      #("rev-parse --is-inside-work-tree", Ok("true\n")),
      #("rev-parse --verify -q main", Ok("abc\n")),
      #("rev-parse --abbrev-ref HEAD", Ok("main\n")),
      #("rev-parse --verify -q plan/x", Error("")),
      #("checkout -q -b plan/x", Ok("")),
      #(
        "commit -q -m Brief x: proposed (decided by A Person)\n\nEmrys-Event: none/x proposed\nEmrys-Decided-By: A Person\nEmrys-Format: 1",
        Ok(""),
      ),
    ]),
    write: fn(_, _) { Ok(Nil) },
  )
}

/// Create the branch of the implementation of a specified brief on main, in a
/// root in samples/demo, with these changes.
fn start_implementation(changed: List(String)) {
  cli.run(
    ["brief", "advance", "x", "--by", "A Person"],
    repository("samples/demo/", changed, [map(), brief("specified")], [
      #("rev-parse --is-inside-work-tree", Ok("true\n")),
      #("rev-parse --verify -q main", Ok("abc\n")),
      #("rev-parse --abbrev-ref HEAD", Ok("main\n")),
      #("rev-parse --verify -q impl/x", Error("")),
      #("cat-file -e main:./docs/briefs/x.md", Ok("")),
      #("checkout -q -b impl/x main", Ok("")),
    ]),
  )
}

/// A repository with a root of emrys at this prefix of its paths, and these
/// changed paths of the whole repository. git starts in the root, so the path
/// "." is the root: git stages and shows only the changes under the prefix.
/// Staging or asking the whole repository is not right.
fn repository(
  root: String,
  changed: List(String),
  content: List(#(String, String)),
  answers: List(#(String, Result(String, String))),
) -> Files {
  let inside = list.filter(changed, string.starts_with(_, root))
  files_and_git(
    content,
    list.append(answers, [
      #(
        "status --porcelain -- .",
        Ok(string.concat(list.map(inside, fn(path) { " M " <> path <> "\n" }))),
      ),
      #("add -A -- .", Ok("")),
      #(
        "show --name-only --format= HEAD",
        Ok(string.concat(list.map(inside, fn(path) { path <> "\n" }))),
      ),
    ]),
  )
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
