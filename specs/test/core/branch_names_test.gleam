import dream_test/matchers.{
  be_equal, contain_string, or_fail_with, should, start_with,
}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/files.{type Files, Files}
import support/files.{files_and_git} as _
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

pub fn tests() {
  describe(
    "The names of the branches of a brief",
    feature("branch-names", [
      it(
        "emrys brief advance, with no branch_prefix: a draft on main creates the branch plan/x, as today",
        fn() {
          propose(None, "plan/x")
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> start_with("ok    created the branch plan/x\n")
          |> or_fail_with("the branch should be plan/x")
        },
      ),
      it(
        "emrys brief advance, with branch_prefix = \"samples/demo\": a draft on main creates the branch samples/demo/plan/x, and commits \"Brief x: proposed (decided by A Person)\" on it",
        fn() {
          propose(
            Prefix("branch_prefix = 'samples/demo'\n"),
            "samples/demo/plan/x",
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> start_with(
            "ok    created the branch samples/demo/plan/x\nok    docs/briefs/x.md: draft -> proposed\nok    committed on samples/demo/plan/x: \"Brief x: proposed (decided by A Person)\" (1 file(s))\n",
          )
          |> or_fail_with("the branch should be in the folder of the prefix")
        },
      ),
      it(
        "emrys brief advance, with branch_prefix = \"samples/demo/\" and a \"/\" at the end: a draft on main creates the same branch samples/demo/plan/x",
        fn() {
          propose(
            Prefix("branch_prefix = 'samples/demo/'\n"),
            "samples/demo/plan/x",
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> start_with("ok    created the branch samples/demo/plan/x\n")
          |> or_fail_with("the \"/\" at the end should not be doubled")
        },
      ),
      it(
        "emrys brief advance, with branch_prefix = \"samples/demo\" and pull_requests = false: an accepted brief on samples/demo/plan/x is merged into main with \"merged samples/demo/plan/x into main\", and then \"created the branch samples/demo/impl/x from main\"",
        fn() {
          cli.run(
            ["brief", "advance", "x", "--by", "A Person"],
            Files(
              ..files_and_git(
                [
                  settings(
                    "branch_prefix = 'samples/demo'\npull_requests = false\n",
                  ),
                  map(),
                  brief("accepted"),
                ],
                [
                  #("rev-parse --is-inside-work-tree", Ok("true\n")),
                  #("rev-parse --verify -q main", Ok("abc\n")),
                  #("rev-parse --abbrev-ref HEAD", Ok("samples/demo/plan/x\n")),
                  #(
                    "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- docs/records/engine docs/records/client",
                    Ok(""),
                  ),
                  #(
                    "-c core.quotepath=off ls-files --others --exclude-standard -- docs/records/engine docs/records/client",
                    Ok(""),
                  ),
                  #("rev-parse --verify -q samples/demo/plan/x", Ok("abc\n")),
                  #("rev-parse --verify -q samples/demo/impl/x", Error("")),
                  #("cat-file -e main:./docs/briefs/x.md", Error("")),
                  #("status --porcelain -- .", Ok(" M docs/briefs/x.md\n")),
                  #("add -A -- .", Ok("")),
                  #(
                    "commit -q -m Brief x: specified (decided by A Person)\n\nEmrys-Event: none/x specified\nEmrys-Decided-By: A Person\nEmrys-Format: 1",
                    Ok(""),
                  ),
                  #("show --name-only --format= HEAD", Ok("docs/briefs/x.md\n")),
                  #("show main:./docs/feature-map.yml", Error("")),
                  #("ls-tree --name-only main ./docs/briefs/", Ok("")),
                  #("rev-list --count HEAD..main", Ok("0\n")),
                  #("branch --merged main --format=%(refname:short)", Ok("")),
                  #("worktree list --porcelain", Ok("")),
                  #("checkout -q main", Ok("")),
                  #(
                    "merge -q --no-ff samples/demo/plan/x -m Merge the planning of x (specified by A Person)\n\nEmrys-Event: none/x planning-merged\nEmrys-Decided-By: A Person\nEmrys-Format: 1",
                    Ok(""),
                  ),
                  #("checkout -q -b samples/demo/impl/x main", Ok("")),
                ],
              ),
              write: fn(_, _) { Ok(Nil) },
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "ok    merged samples/demo/plan/x into main (specified by A Person)\nok    created the branch samples/demo/impl/x from main\n",
          )
          |> or_fail_with("the branches should be in the folder of the prefix")
        },
      ),
      it(
        "emrys brief advance, with branch_prefix = \"samples/demo\": a proposed brief on the branch plan/x is refused with \"The planning of this brief belongs on the branch samples/demo/plan/x. You are on \"plan/x\".\", and nothing changes",
        fn() {
          cli.run(
            ["brief", "advance", "x", "--by", "A Person"],
            files_and_git(
              [
                settings("branch_prefix = 'samples/demo'\n"),
                map(),
                brief("proposed"),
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
                #("rev-parse --verify -q samples/demo/plan/x", Error("")),
              ],
            ),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  The planning of this brief belongs on the branch samples/demo/plan/x. You are on \"plan/x\".",
          )
          |> or_fail_with("a branch made before the setting should be refused")
        },
      ),
      it(
        "emrys brief advance, with branch_prefix = \"bad name\": a draft on main is refused with \"Could not create the branch bad name/plan/x.\" and what git said, and the status stays draft",
        fn() {
          cli.run(
            ["brief", "advance", "x", "--by", "A Person"],
            files_and_git(
              [settings("branch_prefix = 'bad name'\n"), map(), brief("draft")],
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
                #("rev-parse --verify -q bad name/plan/x", Error("")),
                #(
                  "checkout -q -b bad name/plan/x",
                  Error("fatal: 'bad name/plan/x' is not a valid branch name"),
                ),
              ],
            ),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  Could not create the branch bad name/plan/x.\n      fatal: 'bad name/plan/x' is not a valid branch name",
          )
          |> or_fail_with(
            "git should refuse the branch, and nothing is written",
          )
        },
      ),
    ]),
  )
}

/// A line of the settings, or none.
type Setting {
  None
  Prefix(line: String)
}

/// Take a draft on main to proposed, with this setting, on this new branch.
fn propose(setting: Setting, branch: String) {
  let content = case setting {
    None -> [map(), brief("draft")]
    Prefix(line) -> [settings(line <> "\n"), map(), brief("draft")]
  }
  cli.run(
    ["brief", "advance", "x", "--by", "A Person"],
    Files(
      ..files_and_git(content, [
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
        #("rev-parse --verify -q " <> branch, Error("")),
        #("checkout -q -b " <> branch, Ok("")),
        #("status --porcelain -- .", Ok(" M docs/briefs/x.md\n")),
        #("add -A -- .", Ok("")),
        #(
          "commit -q -m Brief x: proposed (decided by A Person)\n\nEmrys-Event: none/x proposed\nEmrys-Decided-By: A Person\nEmrys-Format: 1",
          Ok(""),
        ),
        #("show --name-only --format= HEAD", Ok("docs/briefs/x.md\n")),
      ]),
      write: fn(_, _) { Ok(Nil) },
    ),
  )
}

fn settings(text: String) -> #(String, String) {
  #("emrys.toml", text)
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
