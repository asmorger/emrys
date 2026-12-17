//// The command line, as a person runs it: the Node build as a process
//// (client record 0001).
////
//// All of them are in this one file and one "describe", so that they run at
//// the same time: dream_test runs the groups one after the other, and each
//// specification starts processes. The name of each one starts with its
//// command.

import dream_test/matchers.{be_equal, contain_string, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/skill_texts
import emrys/starting_files
import gleam/list
import gleam/option.{Some}
import gleam/result
import gleam/string
import simplifile
import support/files.{two_stacks} as _
import support/install_script.{
  AfterNpm, NotOnThePath, OnThePath, install_sh, lines_in, system_name,
}
import support/spec.{feature}
import support/terminal.{
  Committed, NotCommitted, Terminal, emrys, emrys_after_git,
  emrys_after_two_commits, emrys_and_file, emrys_and_git,
  emrys_document_validated, emrys_error_stream, emrys_in_folder, emrys_in_git,
  emrys_in_git_and_file, emrys_in_roots_and_git, emrys_in_second_worktree,
  emrys_in_two_worktrees, emrys_on_branch, emrys_on_branch_and_each_git,
  emrys_on_branch_and_git, emrys_runs_after_git, emrys_runs_in_folder,
  emrys_runs_in_home, emrys_standard_output, emrys_with_files, files_of_package,
  have_exit_code, have_output, json_value, npm_package_installed,
  npx_and_release_file, release_file_alone, release_file_and_source_build, today,
  version_of_app,
}

const map_of_another_repository =
  "features:
  - id: alpha
    name: Alpha
    outcome: A person does a thing.
    horizon: now
"

const map_check_two_now =
  "features:
  - id: a
    name: A
    horizon: now
    after: []
  - id: b
    name: B
    horizon: now
    after: []
"

const record_check_record =
  "# 0001. T

Status: proposed

## Decision or non-goal
x

## Reason
y
"

const root_map =
  "features:
  - id: a
    name: A
    horizon: now
"

const root_no_features =
  "features: []
"

const root_record = #(
  "docs/records/engine/0001-x.md",
  "Status: accepted\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
)

pub fn tests() {
  describe(
    "The command line",
    list.flatten([
      feature("ready", [
        it(
          "emrys ready: shows what is not complete in a new repository, with exit code 1",
          fn() {
            emrys_with_files([], ["ready"])
            |> should
            |> be_equal(Terminal(
              "The repository\nok    git is installed\ntodo  This folder is not a git repository. Run: git init -b main\ntodo  No commit on a branch named main.\nThe stacks\ntodo  emrys.toml names no stack. Add one: emrys stack new <name> <template>\nThe architecture model\ntodo  docs/architecture has no file of the architecture model. Write the model, or set model_folder in emrys.toml.\nThe gate\n      The gate is not run until the items above are complete.\n\n4 item(s) to do.\n",
              1,
            ))
            |> or_fail_with("each condition should be to do")
          },
        ),
      ]),
      feature("advance", [
        it(
          "emrys brief advance: shows the branch, the status and the commit of a draft, and the commit is in git",
          fn() {
            emrys_and_git(
              "",
              [#("docs/feature-map.yml", "features: []\n")],
              [
                #(
                  "docs/briefs/x.md",
                  "# Brief: t\n\nStatus: draft\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                ),
              ],
              ["brief", "advance", "x", "--by", "A Person"],
              ["log", "-1", "--format=%s", "plan/x"],
            )
            |> should
            |> be_equal(#(
              Terminal(
                "ok    created the branch plan/x\nok    docs/briefs/x.md: draft -> proposed\nok    committed on plan/x: \"Brief x: proposed (decided by A Person)\" (1 file(s))\n\nbrief   docs/briefs/x.md\nstatus  proposed\nnext    A developer writes Part 2 with the review triggers. The Product Owner agrees. Then: emrys brief advance x --by <Product Owner>\nskill   emrys-plan\nwho     developer, then Product Owner\n",
                0,
              ),
              "Brief x: proposed (decided by A Person)\n",
            ))
            |> or_fail_with("the commit should name the person")
          },
        ),
        it(
          "emrys brief close: shows the close of a brief, and the deletion of its file is staged in git",
          fn() {
            emrys_and_git(
              "",
              [
                #("docs/feature-map.yml", "features: []\n"),
                #(
                  "docs/briefs/x.md",
                  "# Brief: t\n\nStatus: specified\nFeature: a\n\n## Non-goals\n- n (expires)\n\n## Decisions\n\n\n## Review triggers\n- Architecture: no\n",
                ),
              ],
              [],
              ["brief", "close", "x"],
              ["status", "--short"],
            )
            |> should
            |> be_equal(#(
              Terminal(
                "ok    closed and deleted docs/briefs/x.md\n      Commit this deletion in the implementation pull request. The version history keeps the text.\n",
                0,
              ),
              "D  docs/briefs/x.md\n",
            ))
            |> or_fail_with("the deletion should be staged")
          },
        ),
        it(
          "emrys brief advance: git log --format=%(trailers:only) reads \"Emrys-Event: a/x proposed\", \"Emrys-Decided-By: Ana Ruiz\" and \"Emrys-Format: 1\" from the commit of a draft x of the feature a, decided by Ana Ruiz",
          fn() {
            emrys_and_git(
              "",
              [
                #(
                  "docs/feature-map.yml",
                  "features:\n  - id: a\n    name: A\n    horizon: now\n",
                ),
              ],
              [
                #(
                  "docs/briefs/x.md",
                  "# Brief: t\n\nStatus: draft\nFeature: a\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n",
                ),
              ],
              ["brief", "advance", "x", "--by", "Ana Ruiz"],
              ["log", "-1", "--format=%(trailers:only)", "plan/x"],
            )
            |> should
            |> be_equal(#(
              Terminal(
                "ok    created the branch plan/x\nok    docs/briefs/x.md: draft -> proposed\nok    committed on plan/x: \"Brief x: proposed (decided by Ana Ruiz)\" (1 file(s))\n\nbrief   docs/briefs/x.md\nstatus  proposed\nnext    A developer writes Part 2 with the review triggers. The Product Owner agrees. Then: emrys brief advance x --by <Product Owner>\nskill   emrys-plan\nwho     developer, then Product Owner\n",
                0,
              ),
              "Emrys-Event: a/x proposed\nEmrys-Decided-By: Ana Ruiz\nEmrys-Format: 1\n\n",
            ))
            |> or_fail_with("git should read the three trailers")
          },
        ),
      ]),
      feature("check", [
        it(
          "emrys brief check: shows the fault of a brief with a feature that is not in the map, with exit code 1",
          fn() {
            emrys_with_files(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #(
                  "docs/briefs/t.md",
                  "# Brief: t\n\nStatus: draft\nFeature: zz\n",
                ),
              ],
              ["brief", "check"],
            )
            |> should
            |> have_exit_code(1)
            |> have_output()
            |> contain_string(
              "FAIL  docs/briefs/t.md: Feature \"zz\" is not in docs/feature-map.yml.",
            )
            |> or_fail_with("the person should see the brief and the fault")
          },
        ),
        it(
          "emrys check: shows a fault for a new record and a warning for a committed one, with --changed, in a git repository",
          fn() {
            emrys_in_git(
              "",
              [
                #("docs/feature-map.yml", "features: []\n"),
                #(
                  "docs/records/engine/1.md",
                  "Status: bad\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
                ),
              ],
              [
                #(
                  "docs/records/engine/2.md",
                  "Status: bad\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
                ),
              ],
              ["check", "--changed"],
            )
            |> should
            |> be_equal(Terminal(
              "warn  docs/records/engine/1.md: Status is \"bad\". Use proposed, accepted, or superseded.\nFAIL  docs/records/engine/2.md: Status is \"bad\". Use proposed, accepted, or superseded.\nok    checked 2 records\n1 fault(s). Correct them and run the command again.\n",
              1,
            ))
            |> or_fail_with("only the new record should be a fault")
          },
        ),
        it(
          "emrys check --changed: shows \"warn\" for docs/records/engine/0026-a.md, committed on main, and \"FAIL\" for 0026-b.md, which the branch adds, with exit code 1",
          fn() {
            emrys_in_git(
              "",
              [
                #("docs/feature-map.yml", "features: []\n"),
                #(
                  "docs/records/engine/0026-a.md",
                  "Status: accepted\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
                ),
              ],
              [
                #(
                  "docs/records/engine/0026-b.md",
                  "Status: accepted\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
                ),
              ],
              ["check", "--changed"],
            )
            |> should
            |> be_equal(Terminal(
              "warn  docs/records/engine/0026-a.md: The number 0026 is also used by docs/records/engine/0026-b.md. Give one of them the next number of the folder, 0027, and change each link to it.\nFAIL  docs/records/engine/0026-b.md: The number 0026 is also used by docs/records/engine/0026-a.md. Give one of them the next number of the folder, 0027, and change each link to it.\nok    checked 2 records\n1 fault(s). Correct them and run the command again.\n",
              1,
            ))
            |> or_fail_with("only the record of the branch should be a fault")
          },
        ),
        it(
          "emrys map check: shows \"ok\" for a correct map, with exit code 0",
          fn() {
            emrys_with_files([#("docs/feature-map.yml", map_check_two_now)], [
              "map",
              "check",
            ])
            |> should
            |> have_exit_code(0)
            |> have_output()
            |> contain_string("ok    docs/feature-map.yml (2 features, 2 now)")
            |> or_fail_with("the person should see that the map is correct")
          },
        ),
        it(
          "emrys map check: shows the limit of 1 from emrys.toml to a person with 2 features \"now\", with exit code 1",
          fn() {
            emrys_with_files(
              [
                #("docs/feature-map.yml", map_check_two_now),
                #("emrys.toml", "# The limit.\nnow_limit = 1\n"),
              ],
              ["map", "check"],
            )
            |> should
            |> have_exit_code(1)
            |> have_output()
            |> contain_string(
              "2 features have the horizon \"now\". The limit is 1",
            )
            |> or_fail_with("the person should see the limit of the settings")
          },
        ),
        it(
          "emrys map check: shows that docs/feature-map.yml does not exist when there is no map file, with exit code 1",
          fn() {
            emrys_with_files([], ["map", "check"])
            |> should
            |> have_exit_code(1)
            |> have_output()
            |> contain_string("FAIL  docs/feature-map.yml does not exist.")
            |> or_fail_with("the person should see that the map is absent")
          },
        ),
        it(
          "emrys map check: shows \"emrys map check\" in the list of commands",
          fn() {
            emrys([])
            |> should
            |> have_exit_code(0)
            |> have_output()
            |> contain_string("emrys map check")
            |> or_fail_with("the person should see the command")
          },
        ),
        it(
          "emrys record check: shows \"checked 1 records\" to a person with one correct record, with exit code 0",
          fn() {
            emrys_with_files(
              [#("docs/records/engine/0001-x.md", record_check_record)],
              [
                "record",
                "check",
              ],
            )
            |> should
            |> have_exit_code(0)
            |> have_output()
            |> contain_string("ok    checked 1 records")
            |> or_fail_with("the person should see the count")
          },
        ),
        it(
          "emrys record check: shows the fault of a record in the folder of a feature, with exit code 1",
          fn() {
            emrys_with_files(
              [#("docs/records/features/zz/0001-x.md", record_check_record)],
              [
                "record",
                "check",
              ],
            )
            |> should
            |> have_exit_code(1)
            |> have_output()
            |> contain_string(
              "FAIL  docs/records/features/zz/0001-x.md: The folder \"zz\" is not a feature id",
            )
            |> or_fail_with("the person should see the path and the fault")
          },
        ),
        it(
          "emrys record check: shows \"emrys record check\" in the list of commands",
          fn() {
            emrys([])
            |> should
            |> have_exit_code(0)
            |> have_output()
            |> contain_string("emrys record check")
            |> or_fail_with("the person should see the command")
          },
        ),
        it(
          "emrys in a lower folder of a repository: shows the same answer for the map as at the root",
          fn() {
            emrys_in_folder(
              "docs/records/engine",
              [#("docs/feature-map.yml", root_map), root_record],
              ["map", "check"],
            )
            |> should
            |> be_equal(Terminal(
              "ok    docs/feature-map.yml (1 features, 1 now)\n",
              0,
            ))
            |> or_fail_with("a lower folder should find the map")
          },
        ),
        it(
          "emrys in a lower folder of a repository: shows the same answer for the records as at the root",
          fn() {
            emrys_in_folder(
              "docs/records/engine",
              [#("docs/feature-map.yml", root_map), root_record],
              ["record", "check"],
            )
            |> should
            |> be_equal(Terminal("ok    checked 1 records\n", 0))
            |> or_fail_with("a lower folder should find the records")
          },
        ),
        it(
          "emrys in a lower folder of a repository: checks the nearest map to a person in a repository in a repository",
          fn() {
            emrys_in_folder(
              "inner/docs",
              [
                #("docs/feature-map.yml", root_map),
                #("inner/docs/feature-map.yml", root_no_features),
              ],
              ["map", "check"],
            )
            |> should
            |> be_equal(Terminal(
              "ok    docs/feature-map.yml (0 features, 0 now)\n",
              0,
            ))
            |> or_fail_with("the nearest map should count")
          },
        ),
        it(
          "emrys spec check: shows the file that carries no feature id, with exit code 1",
          fn() {
            emrys_with_files(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #("emrys.toml", two_stacks),
                #("specs/test/core/x_test.gleam", "nothing"),
              ],
              ["spec", "check"],
            )
            |> should
            |> have_exit_code(1)
            |> have_output()
            |> contain_string(
              "FAIL  specs/test/core/x_test.gleam carries no feature id",
            )
            |> or_fail_with("the person should see the file")
          },
        ),
      ]),
      feature("brief", [
        it(
          "emrys brief new: shows \"ok\" and the path of the new brief, and the file is there",
          fn() {
            emrys_and_file(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #(
                  "templates/brief.md",
                  "# x\nStatus: draft\nFeature: q\nOpened: z\n",
                ),
              ],
              ["brief", "new", "x"],
              "docs/briefs/x.md",
            )
            |> should
            |> be_equal(#(
              Terminal(
                "ok    created docs/briefs/x.md\n      Next: the Product Owner writes Part 1 with the skill emrys-brief.\n",
                0,
              ),
              Ok("# x\nStatus: draft\nFeature: q\nOpened: " <> today() <> "\n"),
            ))
            |> or_fail_with("the brief should be created")
          },
        ),
        it(
          "emrys brief next: shows the planning pull request for a specified brief on a branch, in a git repository with pull_requests = true where main does not have it",
          fn() {
            emrys_on_branch(
              "plan/x",
              "",
              [
                #("docs/feature-map.yml", "features: []\n"),
                #("emrys.toml", "pull_requests = true\n"),
              ],
              [
                #(
                  "docs/briefs/x.md",
                  "# Brief: t\n\nStatus: specified\nFeature: none\n",
                ),
              ],
              ["brief", "next", "x"],
            )
            |> should
            |> be_equal(Terminal(
              "brief   docs/briefs/x.md\nstatus  specified\nnext    Open the planning pull request for this branch. After a person merges it: emrys brief advance x --by <that person>\nwho     a person approves the merge\n",
              0,
            ))
            |> or_fail_with("the person should see the pull request")
          },
        ),
      ]),
      feature("context", [
        it(
          "emrys context: shows the files of a brief in the repository, with exit code 0",
          fn() {
            emrys_with_files(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #(
                  "docs/briefs/x.md",
                  "# Brief: t\n\nStatus: draft\nFeature: none\n",
                ),
                #("docs/records/product/1.md", "x"),
              ],
              ["context", "x"],
            )
            |> should
            |> be_equal(Terminal(
              "# Read these files for docs/briefs/x.md. Do not read other records or deleted briefs.\nAGENTS.md\ndocs/briefs/x.md\ndocs/feature-map.yml\ndocs/records/product/1.md\n",
              0,
            ))
            |> or_fail_with("the person should see the files")
          },
        ),
        it(
          "emrys spec search: shows the line \"Éclair\" of a specification file for the word \"éclair\"",
          fn() {
            emrys_with_files(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #("emrys.toml", two_stacks),
                #("specs/test/core/a_test.gleam", "x\nÉclair\n"),
              ],
              ["spec", "search", "éclair"],
            )
            |> should
            |> be_equal(Terminal("specs/test/core/a_test.gleam:2:Éclair\n", 0))
            |> or_fail_with("the person should see the line")
          },
        ),
        it(
          "emrys context: shows the records of the area \"Set up\" of a brief, in a repository, with exit code 0",
          fn() {
            emrys_with_files(
              [
                #(
                  "docs/feature-map.yml",
                  "areas:\n  - id: set-up\n    name: Set up\nfeatures:\n  - id: a\n    name: A\n    horizon: now\n    area: set-up\n",
                ),
                #(
                  "docs/briefs/x.md",
                  "# Brief: t\n\nStatus: draft\nFeature: a\n",
                ),
                #("docs/records/product/1.md", "x"),
                #("docs/records/areas/set-up/0001-one.md", "Status: accepted\n"),
              ],
              ["context", "x"],
            )
            |> should
            |> be_equal(Terminal(
              "# Read these files for docs/briefs/x.md. Do not read other records or deleted briefs.\nAGENTS.md\ndocs/briefs/x.md\ndocs/feature-map.yml\ndocs/records/product/1.md\n# The records of the area \"Set up\":\ndocs/records/areas/set-up/0001-one.md\n# Specifications that carry the feature id \"a\":\n",
              0,
            ))
            |> or_fail_with("the person should see the records of the area")
          },
        ),
      ]),
      feature("feature", [
        it(
          "emrys spec list --all: shows the tests of advance under \"Tests: brief close\", and its 52 recorded cases under \"Recorded cases: brief close\", each case one time",
          fn() {
            // The real adapter, with a report recorded from a run of the unit
            // tests: a run of the tests cannot start a second one.
            let assert Ok(adapter) =
              simplifile.read("../tools/adapters/emrys.mjs")
            let assert Ok(report) =
              simplifile.read("fixtures/adapter/unit-report.json")
            let page =
              emrys_with_files(
                [
                  #(
                    "docs/feature-map.yml",
                    "features:\n  - id: advance\n    name: Advance\n    horizon: now\n",
                  ),
                  #(
                    "emrys.toml",
                    "[[stacks]]\nname = 'engine'\nadapter = 'node tools/adapters/emrys.mjs --report report.json engine'\n\n[[stacks]]\nname = 'client'\n",
                  ),
                  #("tools/adapters/emrys.mjs", adapter),
                  #("report.json", report),
                ],
                ["spec", "list", "advance", "--all"],
              )
            let Terminal(output, code) = page
            let cases = case
              string.split_once(output, "## Recorded cases: brief close\n")
            {
              Ok(#(_, after)) ->
                string.split(after, "\n")
                |> list.take_while(fn(line) { !string.starts_with(line, "## ") })
                |> list.filter(string.starts_with(_, "- "))
              Error(_) -> []
            }
            #(
              code,
              string.contains(output, "## Tests: brief close\n"),
              list.length(cases),
              list.contains(cases, "- accents"),
              string.contains(output, "Windows line endings"),
            )
            |> should
            |> be_equal(#(0, True, 52, True, False))
            |> or_fail_with(output)
          },
        ),
        it(
          "emrys feature verify: shows the counts of the two adapters that emrys.toml names",
          fn() {
            emrys_in_folder(
              "docs",
              [
                #(
                  "docs/feature-map.yml",
                  "features:\n  - id: a\n    name: A\n    horizon: now\n",
                ),
                #(
                  "emrys.toml",
                  "[[stacks]]\nname = 'engine'\nadapter = 'node x.mjs engine'\n\n[[stacks]]\nname = 'client'\nadapter = 'node x.mjs client'\n",
                ),
                #(
                  "x.mjs",
                  "console.log('passed\\t' + process.argv.slice(2).join(' '))\n",
                ),
              ],
              ["feature", "verify", "a"],
            )
            |> should
            |> be_equal(Terminal(
              "      a (now): 2 passed, 0 failed, 0 pending, brief in work: no\nok    feature a\n",
              0,
            ))
            |> or_fail_with("the counts of both adapters should be there")
          },
        ),
        it(
          "emrys spec list --pending: shows the text of an adapter that emrys.toml names",
          fn() {
            emrys_in_folder(
              "docs",
              [
                #(
                  "docs/feature-map.yml",
                  "features:\n  - id: a\n    name: A\n    horizon: now\n",
                ),
                #(
                  "emrys.toml",
                  "[[stacks]]\nname = 'engine'\nadapter = 'node x.mjs engine'\n\n[[stacks]]\nname = 'client'\nadapter = 'node x.mjs client'\n",
                ),
                #("x.mjs", "console.log(process.argv.slice(2).join(' '))\n"),
              ],
              ["spec", "list", "a", "--pending"],
            )
            |> should
            |> be_equal(Terminal(
              "# Pending specifications of \"a\"\n\nThese specifications are written and the code is not. Read each sentence and each row.\nThe Product Owner changes Part 1 of the brief if one is wrong.\n\nengine render a pending\n\nclient render a pending\n\n",
              0,
            ))
            |> or_fail_with("the text of the adapters should be there")
          },
        ),
      ]),
      feature("cycle-report", [
        it(
          "emrys report cycle, in a repository of git with one commit and the template: shows \"ok    wrote docs/reports/cycle/<the date of today>.html\", and the file is one page of HTML that names the commit",
          fn() {
            let path = "docs/reports/cycle/" <> today() <> ".html"
            let #(Terminal(output:, exit_code:), id, page) =
              emrys_in_git_and_file(
                [
                  #("docs/feature-map.yml", "features: []\n"),
                  #("templates/report.html", starting_files.report),
                ],
                ["report", "cycle"],
                path,
              )
            let assert Ok(page) = page
            #(
              string.split(output, "\n") |> list.first,
              exit_code,
              string.starts_with(page, "<!DOCTYPE html>"),
              string.contains(
                page,
                "<meta name=\"emrys-commit\" content=\"" <> id <> "\" />",
              ),
              string.contains(page, "<!-- emrys:"),
            )
            |> should
            |> be_equal(#(Ok("ok    wrote " <> path), 0, True, True, False))
            |> or_fail_with(
              "the report should be one page that names the commit",
            )
          },
        ),
      ]),
      feature("foundation", [
        it(
          "emrys foundation new project: shows \"ok\" and the path of the new checklist, and the file is there with the items of the template",
          fn() {
            emrys_and_file(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #(
                  "templates/foundation-project.md",
                  starting_files.foundation_project,
                ),
              ],
              ["foundation", "new", "project"],
              "docs/foundation/project.md",
            )
            |> should
            |> be_equal(#(
              Terminal(
                "ok    created docs/foundation/project.md\n      Give each item an ending, or delete an item that this project does not have.\n",
                0,
              ),
              Ok(starting_files.foundation_project),
            ))
            |> or_fail_with("the checklist should be created")
          },
        ),
        it(
          "emrys ready, with a checklist of the project that has an item with no ending: shows the section \"The foundation checklist\" with a todo line for docs/foundation/project.md, and exit code 1",
          fn() {
            let Terminal(output:, exit_code:) =
              emrys_with_files(
                [
                  #("docs/feature-map.yml", "features: []\n"),
                  #(
                    "docs/foundation/project.md",
                    "## Items\n\n| Item | Ending |\n|---|---|\n| Expected load | |\n",
                  ),
                ],
                ["ready"],
              )
            #(
              string.split(output, "\n")
                |> list.drop_while(fn(line) {
                  line != "The foundation checklist"
                })
                |> list.take(2),
              exit_code,
            )
            |> should
            |> be_equal(#(
              [
                "The foundation checklist",
                "todo  docs/foundation/project.md: 1 of 1 item(s) have no ending. See them with: emrys foundation list",
              ],
              1,
            ))
            |> or_fail_with("the checklist should be a section of ready")
          },
        ),
      ]),
      feature("discovery", [
        it(
          "emrys discovery new: shows \"ok\" and the path of the new note, and the file is there with \"Opened:\" and the date of today",
          fn() {
            emrys_and_file(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #("templates/discovery.md", "# D\nOpened: <x>\n"),
              ],
              ["discovery", "new", "x"],
              "docs/discovery/x.md",
            )
            |> should
            |> be_equal(#(
              Terminal(
                "ok    created docs/discovery/x.md\n      Write the request in the words of the person who asked. Then: the skill emrys-discover.\n",
                0,
              ),
              Ok("# D\nOpened: " <> today() <> "\n"),
            ))
            |> or_fail_with("the note should be created")
          },
        ),
        it(
          "emrys discovery list: shows the line \"inbox     -            docs/discovery/a.md\" for a note with no candidates, with exit code 0",
          fn() {
            emrys_with_files(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #("docs/discovery/a.md", "# Discovery: a\n\nA request.\n"),
              ],
              ["discovery", "list"],
            )
            |> should
            |> be_equal(Terminal(
              "inbox     -            docs/discovery/a.md\n",
              0,
            ))
            |> or_fail_with("the person should see the note")
          },
        ),
        it(
          "emrys check, in this repository: says \"ok    checked <n> discovery notes\", with n the number of notes in docs/discovery, and exit code 0",
          fn() {
            let Terminal(output:, exit_code:) = emrys(["check"])
            let assert Ok(names) =
              simplifile.read_directory("../docs/discovery")
            let notes = list.count(names, string.ends_with(_, ".md"))
            #(
              string.split(output, "\n")
                |> list.filter(string.contains(_, "discovery")),
              exit_code,
            )
            |> should
            |> be_equal(#(
              ["ok    checked " <> string.inspect(notes) <> " discovery notes"],
              0,
            ))
            |> or_fail_with("no note of today should be a fault")
          },
        ),
      ]),
      feature("notes", [
        it(
          "emrys finding list: shows the line of a finding, with exit code 0",
          fn() {
            emrys_with_files(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #("docs/findings/a.md", "Status: open\nAbout: command\n"),
              ],
              ["finding", "list"],
            )
            |> should
            |> be_equal(Terminal(
              "open      command      docs/findings/a.md\n",
              0,
            ))
            |> or_fail_with("the person should see the finding")
          },
        ),
        it(
          "emrys finding new: shows \"ok\" and the path of the new file, and the file is there with the date of today",
          fn() {
            let path = "docs/findings/" <> today() <> "-x.md"
            emrys_and_file(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #("templates/finding.md", "# F\nDate: <x>\n"),
              ],
              ["finding", "new", "x"],
              path,
            )
            |> should
            |> be_equal(#(
              Terminal(
                "ok    created "
                  <> path
                  <> "\n      Write what happened, what you expected, and the change that you propose.\n",
                0,
              ),
              Ok("# F\nDate: " <> today() <> "\n"),
            ))
            |> or_fail_with("the finding should be created")
          },
        ),
        it(
          "emrys record new: shows \"ok\" and the path of the new record, and the file is there",
          fn() {
            emrys_and_file(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #("emrys.toml", two_stacks),
                #("templates/record.md", "# x\nDate: y\nLevel: z\nFeature: q\n"),
              ],
              ["record", "new", "engine", "one"],
              "docs/records/engine/0001-one.md",
            )
            |> should
            |> be_equal(#(
              Terminal(
                "ok    created docs/records/engine/0001-one.md\n      Write one decision or one non-goal, and its reason. Do not describe behavior.\n",
                0,
              ),
              Ok("# 0001. <title>\nDate: " <> today() <> "\nLevel: engine\n"),
            ))
            |> or_fail_with("the record should be created")
          },
        ),
      ]),
      feature("map", [
        it(
          "emrys map next: shows that docs/feature-map.yml does not exist when there is no map, with exit code 1",
          fn() {
            emrys_with_files([], ["map", "next"])
            |> should
            |> be_equal(Terminal(
              "FAIL  docs/feature-map.yml does not exist.\n",
              1,
            ))
            |> or_fail_with("the person should see that the map is absent")
          },
        ),
        it(
          "emrys map list: shows the table with one feature, with exit code 0",
          fn() {
            emrys_with_files(
              [
                #(
                  "docs/feature-map.yml",
                  "features:\n  - id: a\n    name: A\n    horizon: now\n",
                ),
              ],
              ["map", "list"],
            )
            |> should
            |> be_equal(Terminal(
              "| Feature | Id | Horizon | After | Brief | Records |\n| --- | --- | --- | --- | --- | --- |\n| A | a | now | none | none | 0 |\n",
              0,
            ))
            |> or_fail_with("the person should see the table")
          },
        ),
        it(
          "emrys map check: shows the limit of 1 of the area \"Set up\" to a person with 2 features \"now\" in it, with exit code 1",
          fn() {
            emrys_with_files(
              [
                #(
                  "docs/feature-map.yml",
                  "areas:\n  - id: set-up\n    name: Set up\n    limit: 1\nfeatures:\n  - id: a\n    name: A\n    horizon: now\n    area: set-up\n  - id: b\n    name: B\n    horizon: now\n    area: set-up\n",
                ),
              ],
              ["map", "check"],
            )
            |> should
            |> have_exit_code(1)
            |> have_output()
            |> contain_string(
              "2 features of the area \"Set up\" have the horizon \"now\". The limit of the area is 1.",
            )
            |> or_fail_with("the person should see the limit of the area")
          },
        ),
      ]),
      feature("fast-forward", [
        it(
          "emrys brief advance --fast-forward: shows the three statuses and the three commits of a draft, each marked \"fast-forward\", and the commits are in git",
          fn() {
            emrys_and_git(
              "",
              [
                #("docs/feature-map.yml", "features: []\n"),
                #(
                  "emrys.toml",
                  "[[stacks]]\nname = 'engine'\nadapter = 'node adapter.mjs'\n\n[[stacks]]\nname = 'client'\n",
                ),
                // The engine adapter shows one pending specification.
                #(
                  "adapter.mjs",
                  "if (process.argv.slice(2).join(' ') === 'render none pending') console.log('- a stub');\n",
                ),
              ],
              [
                #(
                  "docs/briefs/x.md",
                  "# Brief: t\n\nStatus: draft\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                ),
              ],
              ["brief", "advance", "x", "--by", "A Person", "--fast-forward"],
              ["log", "--format=%s", "plan/x"],
            )
            |> should
            |> be_equal(#(
              Terminal(
                "ok    created the branch plan/x\nok    docs/briefs/x.md: draft -> proposed\nok    committed on plan/x: \"Brief x: proposed (decided by A Person, fast-forward)\" (1 file(s))\nok    docs/briefs/x.md: proposed -> accepted\nok    committed on plan/x: \"Brief x: accepted (decided by A Person, fast-forward)\" (1 file(s))\nok    docs/briefs/x.md: accepted -> specified\nok    committed on plan/x: \"Brief x: specified (decided by A Person, fast-forward)\" (1 file(s))\nok    merged plan/x into main (specified by A Person, fast-forward)\nok    created the branch impl/x from main\n\nbrief   docs/briefs/x.md\nstatus  specified\nnext    Write code until the specifications pass. Then close the brief with the skill emrys-close, and\n        land it: emrys brief advance x --by <the architect or the lead developer>\nskill   emrys-implement, then emrys-close\nwho     developer. The architect or the lead developer approves the implementation pull request.\n",
                0,
              ),
              "Brief x: specified (decided by A Person, fast-forward)\nBrief x: accepted (decided by A Person, fast-forward)\nBrief x: proposed (decided by A Person, fast-forward)\nx\n",
            ))
            |> or_fail_with(
              "each commit should name the person and the fast-forward",
            )
          },
        ),
      ]),
      feature("usage", [
        it(
          "emrys: shows the commands to a person who runs emrys with no command",
          fn() {
            emrys([])
            |> should
            |> have_exit_code(0)
            |> have_output()
            |> contain_string("emrys help")
            |> contain_string("emrys version")
            |> or_fail_with("the person should see each command")
          },
        ),
        it(
          "emrys: shows the correction to a person who mistypes a command, and fails with exit code 2",
          fn() {
            emrys(["advnce"])
            |> should
            |> have_exit_code(2)
            |> have_output()
            |> contain_string("is not a command of emrys")
            |> contain_string("emrys help")
            |> or_fail_with("the person should see the correction")
          },
        ),
        it(
          "emrys --help: shows the list of commands on standard output, with exit code 0",
          fn() {
            emrys_standard_output(["--help"])
            |> should
            |> have_exit_code(0)
            |> have_output()
            |> contain_string("  emrys brief advance <name> --by <person>")
            |> contain_string("Exit codes:")
            |> or_fail_with("the list should be on standard output")
          },
        ),
        it(
          "emrys advnce: shows the refusal, with the nearest command \"emrys brief advance\", on the error stream, with exit code 2",
          fn() {
            emrys_error_stream(["advnce"])
            |> should
            |> have_exit_code(2)
            |> have_output()
            |> contain_string("Did you mean \"emrys brief advance\"?")
            |> or_fail_with("the refusal should be on the error stream")
          },
        ),
        it(
          "emrys help --json: prints a document that passes the schema.json of spectreconsole/open-cli, at commit 2118553",
          fn() {
            emrys_document_validated()
            |> should
            |> have_exit_code(0)
            |> have_output()
            |> be_equal("valid\n")
            |> or_fail_with("the document should pass the schema")
          },
        ),
        it(
          "emrys install: shows the refusal of a former name on the error stream, with the new name \"emrys skills install\", and fails with exit code 2",
          fn() {
            emrys_error_stream(["install"])
            |> should
            |> have_exit_code(2)
            |> have_output()
            |> be_equal(
              "\"emrys install\" has a new name: \"emrys skills install\". Run \"emrys help skills install\" to see its form.\n",
            )
            |> or_fail_with("the refusal should be on the error stream")
          },
        ),
      ]),
      feature("packaging", [
        it(
          "emrys-v<version>.mjs: a person runs the release file, alone in a new folder, with no arguments, and sees the same list of commands as from a source build (node app/bin/emrys.mjs), with exit code 0",
          fn() {
            release_file_alone([])
            |> should
            |> be_equal(emrys([]))
            |> have_exit_code(0)
            |> have_output()
            |> contain_string("emrys brief advance <name> --by <person>")
            |> or_fail_with(
              "the release file should give the list of the source build",
            )
          },
        ),
        it(
          "emrys-v<version>.mjs ready: a person runs emrys ready from the release file in their own repository, not the emrys repository, and gets the same result as a source build in that repository: it checks that repository's files and needs nothing from the emrys source",
          fn() {
            let #(release, source) =
              release_file_and_source_build(
                [#("docs/feature-map.yml", map_of_another_repository)],
                ["ready"],
              )
            release
            |> should
            |> be_equal(source)
            |> have_output()
            |> contain_string("todo  emrys.toml names no stack.")
            |> or_fail_with(
              "the release file should check the files of that repository, as the source build does",
            )
          },
        ),
        it(
          "npm install -g emrys-<version>.tgz: a person installs the package of the release, then runs emrys with no arguments, sees the same list of commands as from the release file, with exit code 0, and emrys --version gives the version that they installed",
          fn() {
            #(npm_package_installed([]), npm_package_installed(["--version"]))
            |> should
            |> be_equal(#(
              release_file_alone([]),
              Terminal("emrys " <> version_of_app() <> "\n", 0),
            ))
            |> or_fail_with(
              "the command emrys of the package should give the list of the release file, and the installed version",
            )
          },
        ),
        it(
          "npx emrys ready: a person with nothing installed runs the package of the release with npx in their own repository, and gets the same result as emrys ready from the release file in that repository: it checks the files of that repository",
          fn() {
            let #(npx, release) =
              npx_and_release_file(
                [#("docs/feature-map.yml", map_of_another_repository)],
                ["ready"],
              )
            npx
            |> should
            |> be_equal(release)
            |> have_output()
            |> contain_string("todo  emrys.toml names no stack.")
            |> or_fail_with(
              "npx should check the files of that repository, as the release file does",
            )
          },
        ),
        it(
          "install.sh with zsh: a person with no Node, and no folder of emrys on the path, runs the install script of the release, with the release file in place of the program of their system; it puts emrys in ~/.local/bin, adds one line to ~/.zshrc and names that file, asks no question and needs no sudo, with exit code 0, and emrys in a new zsh prints the same list of commands as the release file, with exit code 0",
          fn() {
            let installed = install_sh("zsh", NotOnThePath, 1, [])
            let assert [run] = installed.runs
            #(
              run,
              lines_in(installed, ".zshrc"),
              installed.installed,
              installed.sudo,
              installed.new_shell,
            )
            |> should
            |> be_equal(#(
              Terminal(
                output: "ok    installed emrys "
                  <> version_of_app()
                  <> " for "
                  <> system_name()
                  <> " in "
                  <> installed.home
                  <> "/.local/bin/emrys\nok    added "
                  <> installed.home
                  <> "/.local/bin to the path in "
                  <> installed.home
                  <> "/.zshrc\nOpen a new terminal window, then run: emrys\n",
                exit_code: 0,
              ),
              1,
              True,
              False,
              Some(release_file_alone([])),
            ))
            |> or_fail_with(
              "install.sh should put emrys in ~/.local/bin and one line in ~/.zshrc, and a new zsh should run emrys",
            )
          },
        ),
        it(
          "install.sh with bash: adds one line to ~/.bashrc, and on macOS also to ~/.bash_profile, which a new Terminal window reads, and names each file, with exit code 0",
          fn() {
            let installed = install_sh("bash", NotOnThePath, 1, [])
            let assert [run] = installed.runs
            let on_macos = string.contains(system_name(), "macOS")
            #(
              run.exit_code,
              lines_in(installed, ".bashrc"),
              lines_in(installed, ".bash_profile"),
              string.contains(
                run.output,
                "to the path in " <> installed.home <> "/.bashrc\n",
              ),
              string.contains(
                run.output,
                "to the path in " <> installed.home <> "/.bash_profile\n",
              ),
            )
            |> should
            |> be_equal(#(
              0,
              1,
              case on_macos {
                True -> 1
                False -> 0
              },
              True,
              on_macos,
            ))
            |> or_fail_with(
              "install.sh should add one line to ~/.bashrc, and to ~/.bash_profile on macOS, and name each file",
            )
          },
        ),
        it(
          "install.sh with a shell that is not zsh, bash or fish: puts emrys in ~/.local/bin, changes no start file of a shell, and prints the line to add to the start file of the shell, with exit code 0",
          fn() {
            let installed = install_sh("tcsh", NotOnThePath, 1, [])
            let assert [run] = installed.runs
            #(
              run.exit_code,
              installed.installed,
              installed.start_files,
              string.contains(
                run.output,
                "note  Your shell is tcsh. Add this line to its start file, and emrys runs in a new terminal window:\n      "
                  <> install_script.line
                  <> "\n",
              ),
            )
            |> should
            |> be_equal(#(0, True, [], True))
            |> or_fail_with(
              "install.sh should change no start file, and print the line to add",
            )
          },
        ),
        it(
          "install.sh when ~/.local/bin is on the path already: puts emrys there, changes no start file of the shell, and says that emrys is on the path, with exit code 0",
          fn() {
            let installed = install_sh("zsh", OnThePath, 1, [])
            let assert [run] = installed.runs
            #(
              run.exit_code,
              installed.installed,
              installed.start_files,
              string.contains(
                run.output,
                "ok    "
                  <> installed.home
                  <> "/.local/bin is on the path already\n",
              ),
            )
            |> should
            |> be_equal(#(0, True, [], True))
            |> or_fail_with(
              "install.sh should change no start file when emrys is on the path",
            )
          },
        ),
        it(
          "install.sh run two times: ~/.zshrc has the line of emrys one time, and each run ends with exit code 0",
          fn() {
            let installed = install_sh("zsh", NotOnThePath, 2, [])
            #(
              list.map(installed.runs, fn(run) { run.exit_code }),
              lines_in(installed, ".zshrc"),
            )
            |> should
            |> be_equal(#([0, 0], 1))
            |> or_fail_with("~/.zshrc should have the line one time")
          },
        ),
        it(
          "install.sh when an emrys of npm comes first on the path: keeps the npm package, says that another emrys comes first, names the two places and \"npm uninstall -g emrys\", with exit code 0; emrys --version in a new shell then gives the version of the emrys that comes first on the path",
          fn() {
            let installed = install_sh("zsh", AfterNpm, 1, ["--version"])
            let assert [run] = installed.runs
            let assert Some(new_shell) = installed.new_shell
            #(
              run.exit_code,
              string.contains(
                run.output,
                "warn  Another emrys comes first on the path: ",
              ),
              string.contains(
                run.output,
                "      This install is "
                  <> installed.home
                  <> "/.local/bin/emrys. The two are kept.\n",
              ),
              string.contains(run.output, "npm uninstall -g emrys"),
              installed.npm_kept,
              new_shell.output,
            )
            |> should
            |> be_equal(#(0, True, True, True, True, "emrys 0.6.0\n"))
            |> or_fail_with(
              "install.sh should keep the npm package, and name the two places and npm uninstall -g emrys",
            )
          },
        ),
        it(
          "install.sh, then emrys --version in a new shell: \"emrys <version>\", the version of the release whose script ran, with exit code 0",
          fn() {
            let installed = install_sh("zsh", NotOnThePath, 1, ["--version"])
            installed.new_shell
            |> should
            |> be_equal(
              Some(Terminal(
                output: "emrys " <> version_of_app() <> "\n",
                exit_code: 0,
              )),
            )
            |> or_fail_with(
              "emrys --version should give the version of the release whose script ran",
            )
          },
        ),
      ]),
      feature("product-owner-mode", [
        it(
          "emrys role product-owner, in a home of a test, then emrys ready in a new repository with a feature map and no adapter: shows the checks of a Product Owner, runs no gate and no adapter, and names each item to do, with exit code 1",
          fn() {
            case
              emrys_runs_in_home(
                [
                  #("docs/feature-map.yml", "features: []\n"),
                  #("emrys.toml", "gate = 'false'\n"),
                ],
                [["role", "product-owner"], ["ready"]],
              )
            {
              [role, ready] ->
                #(role, ready)
                |> should
                |> be_equal(#(
                  Terminal(
                    "ok    the role is Product Owner, in ~/.config/emrys/role\n",
                    0,
                  ),
                  Terminal(
                    [
                      "emrys checks this repository for a Product Owner, who needs git and emrys only.",
                      "The repository",
                      "ok    git is installed",
                      "todo  This folder is not a git repository. Run: git init -b main",
                      "todo  No commit on a branch named main.",
                      "The files of the process",
                      "ok    docs/feature-map.yml",
                      "todo  templates/brief.md does not exist. A developer writes it with: emrys init",
                      "todo  templates/discovery.md does not exist. A developer writes it with: emrys init",
                      "ok    emrys.toml",
                      "The skills of a Product Owner",
                      "warn  The skills of a Product Owner, emrys-brief, emrys-fast-forward, emrys-discover, are not found as files in ~/.agents/skills, ~/.claude/skills, .agents/skills or .claude/skills. If your harness has them as a plugin, nothing is missing. If not, install them with emrys skills install, or as the plugin of emrys.",
                      "The gate and the adapters",
                      "      They are checks of a developer, and were not run.",
                      "",
                      "4 item(s) to do.",
                      "",
                    ]
                      |> string.join("\n"),
                    1,
                  ),
                ))
                |> or_fail_with(
                  "ready should show the checks of a Product Owner",
                )
              _ -> panic as "two runs"
            }
          },
        ),
      ]),
      feature("skills", [
        it(
          "emrys-<version>.tgz as a plugin: the package carries skills/emrys-<name>/SKILL.md for each of the nine skills, emrys-brief, emrys-plan, emrys-specify, emrys-implement, emrys-close, emrys-fast-forward, emrys-discover, emrys-survey and emrys-recover, with the same text that emrys skills install writes, so that Claude Code, Codex and Pi list the nine skills of that version",
          fn() {
            #(
              list.map(skill_texts.all, fn(skill) { skill.0 }),
              skill_texts.all
                |> list.map(fn(skill) { "skills/" <> skill.0 <> "/SKILL.md" })
                |> files_of_package,
            )
            |> should
            |> be_equal(#(
              [
                "emrys-brief", "emrys-plan", "emrys-specify", "emrys-implement",
                "emrys-close", "emrys-fast-forward", "emrys-discover",
                "emrys-survey", "emrys-recover",
              ],
              list.map(skill_texts.all, fn(skill) { Ok(skill.1) }),
            ))
            |> or_fail_with(
              "the package should carry each skill, with the text of emrys skills install",
            )
          },
        ),
        it(
          "emrys-<version>.tgz as a plugin: the package carries .claude-plugin/plugin.json for Claude Code and plugin.json for Codex, each with the name emrys and the version of the package, and no hook, command or MCP server",
          fn() {
            let manifest =
              "[json.name, json.version, Object.keys(json).filter((key) => /hook|command|mcp|agent|skill/i.test(key))]"
            files_of_package([".claude-plugin/plugin.json", "plugin.json"])
            |> list.map(fn(text) {
              case text {
                Ok(text) -> json_value(text, manifest)
                Error(Nil) -> "no file"
              }
            })
            |> should
            |> be_equal(list.repeat(
              "[\"emrys\",\"" <> version_of_app() <> "\",[]]",
              2,
            ))
            |> or_fail_with(
              "each manifest should name emrys, with the version of the package, and nothing more to run",
            )
          },
        ),
        it(
          "marketplace.json: .claude-plugin/marketplace.json for Claude Code and .agents/plugins/marketplace.json for Codex, at the root of the repository, each list one plugin, emrys, whose source is the npm package emrys with no version, so that an install or an update takes the last release",
          fn() {
            let plugins =
              "json.plugins.map((plugin) => [plugin.name, plugin.version ?? null, plugin.source])"
            [
              ".claude-plugin/marketplace.json",
              ".agents/plugins/marketplace.json",
            ]
            |> list.map(fn(path) {
              case simplifile.read("../" <> path) {
                Ok(text) -> json_value(text, plugins)
                Error(_) -> "no file"
              }
            })
            |> should
            |> be_equal(list.repeat(
              "[[\"emrys\",null,{\"source\":\"npm\",\"package\":\"emrys\"}]]",
              2,
            ))
            |> or_fail_with(
              "each marketplace should list emrys, from the npm package emrys, with no version",
            )
          },
        ),
        it(
          "emrys skills install with no terminal (its input is a pipe): writes nothing, says that emrys skills install asks two questions and needs a terminal, with exit code 2",
          fn() {
            let #(terminal, written) =
              emrys_and_file(
                [],
                ["skills", "install"],
                ".agents/skills/emrys-brief/SKILL.md",
              )
            #(terminal, written)
            |> should
            |> be_equal(#(
              Terminal(
                "emrys skills install asks two questions, and needs a terminal to ask them. Run it in a terminal.\n",
                2,
              ),
              Error(Nil),
            ))
            |> or_fail_with(
              "with no terminal, emrys skills install should refuse",
            )
          },
        ),
        it(
          "emrys skills remove with no terminal (its input is a pipe): removes nothing, says that emrys skills remove asks two questions and needs a terminal, with exit code 2",
          fn() {
            let skill = ".agents/skills/emrys-brief/SKILL.md"
            let #(terminal, kept) =
              emrys_and_file(
                [#(skill, "a skill\n")],
                ["skills", "remove"],
                skill,
              )
            #(terminal, kept)
            |> should
            |> be_equal(#(
              Terminal(
                "emrys skills remove asks two questions, and needs a terminal to ask them. Run it in a terminal.\n",
                2,
              ),
              Ok("a skill\n"),
            ))
            |> or_fail_with(
              "with no terminal, emrys skills remove should refuse",
            )
          },
        ),
        it(
          "emrys skills sync with no terminal (its input is a pipe): the same result as in a terminal",
          fn() {
            // A home of the test: the skills of the person are not read.
            case emrys_runs_in_home([], [["skills", "sync"]]) {
              [Terminal(output:, exit_code:)] ->
                #(
                  string.starts_with(output, "ok    No skill of emrys is in "),
                  string.contains(output, "terminal"),
                  exit_code,
                )
                |> should
                |> be_equal(#(True, False, 0))
                |> or_fail_with(
                  "with no terminal, emrys skills sync should run, and not ask for one",
                )
              _ -> panic as "one run gives one result"
            }
          },
        ),
      ]),
      feature("source-survey", [
        it(
          "emrys-<version>.tgz as a plugin: the package carries skills/emrys-survey/SKILL.md, the eighth skill, with the text that emrys skills install writes",
          fn() {
            #(
              files_of_package(["skills/emrys-survey/SKILL.md"]),
              skill_texts.all
                |> list.take(8)
                |> list.last
                |> result.map(fn(skill) { skill.0 }),
            )
            |> should
            |> be_equal(#(
              [list.key_find(skill_texts.all, "emrys-survey")],
              Ok("emrys-survey"),
            ))
            |> or_fail_with(
              "the package should carry emrys-survey, the eighth skill, with the text of emrys skills install",
            )
          },
        ),
      ]),
      feature("trackers", [
        it(
          "emrys brief check, with the trackers ado and beads: a proposed brief whose link of beads the adapter does not accept shows the fault on the output stream, with exit code 1",
          fn() {
            emrys_with_files(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #(
                  "emrys.toml",
                  "[[trackers]]\nname = 'ado'\ncommand = 'node tracker.mjs'\n\n[[trackers]]\nname = 'beads'\ncommand = 'node tracker.mjs'\n",
                ),
                // The adapter accepts each link but bd-zzzz.
                #(
                  "tracker.mjs",
                  "if (process.argv[3] === 'bd-zzzz') { console.error('no bead bd-zzzz'); process.exit(1); }\n",
                ),
                #(
                  "docs/briefs/t.md",
                  "# Brief: t\n\nStatus: proposed\nFeature: none\nTracker ado: AB#123\nTracker beads: bd-zzzz\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n",
                ),
              ],
              ["brief", "check"],
            )
            |> should
            |> have_exit_code(1)
            |> have_output()
            |> contain_string(
              "FAIL  docs/briefs/t.md: The tracker beads does not accept bd-zzzz: \"node tracker.mjs check bd-zzzz\" ended with a fault.",
            )
            |> or_fail_with("the person should see the fault of the tracker")
          },
        ),
      ]),
      feature("base-folder", [
        it(
          "emrys map check: run in app/src of a repository with emrys.toml and docs/feature-map.yml at the top, shows \"ok    docs/feature-map.yml (1 features, 0 now)\"",
          fn() {
            emrys_in_folder(
              "app/src",
              [
                #("emrys.toml", "now_limit = 3\n"),
                #(
                  "docs/feature-map.yml",
                  "features:\n  - id: a\n    name: A\n    horizon: next\n",
                ),
                #("app/src/main.txt", "x\n"),
              ],
              ["map", "check"],
            )
            |> should
            |> be_equal(Terminal(
              "ok    docs/feature-map.yml (1 features, 0 now)\n",
              0,
            ))
            |> or_fail_with("emrys should find the root by emrys.toml")
          },
        ),
        it(
          "emrys map check: with now_limit = 1 in emrys.toml and 2 features at \"now\", shows the fault with \"The limit is 1 (emrys.toml)\", with exit code 1",
          fn() {
            emrys_with_files(
              [
                #("emrys.toml", "now_limit = 1\n"),
                #(
                  "docs/feature-map.yml",
                  "features:\n  - id: a\n    name: A\n    horizon: now\n  - id: b\n    name: B\n    horizon: now\n",
                ),
              ],
              ["map", "check"],
            )
            |> should
            |> have_exit_code(1)
            |> have_output()
            |> contain_string(
              "FAIL  docs/feature-map.yml: 2 features have the horizon \"now\". The limit is 1 (emrys.toml). Move a feature to \"next\".",
            )
            |> or_fail_with("the fault should name emrys.toml")
          },
        ),
        it(
          "emrys map list: with an emrys.toml that is not correct TOML, shows \"emrys.toml is not correct TOML. Correct the file, and run the command again.\" with exit code 1, and emrys help still shows the commands",
          fn() {
            let #(terminals, _) =
              emrys_runs_in_folder(
                "",
                [
                  #("emrys.toml", "now_limit =\n"),
                  #("docs/feature-map.yml", "features: []\n"),
                ],
                [["map", "list"], ["help"]],
              )
            list.map(terminals, fn(terminal) {
              #(
                terminal.exit_code,
                string.contains(
                  terminal.output,
                  "FAIL  emrys.toml is not correct TOML. Correct the file, and run the command again.",
                ),
                string.contains(terminal.output, "emrys map list"),
              )
            })
            |> should
            |> be_equal([#(1, True, False), #(0, False, True)])
            |> or_fail_with("only help should run with a broken file")
          },
        ),
        it(
          "emrys brief advance: with docs = \"30-specifications/33-emrys\" in the table [paths] of emrys.toml, git shows the brief 30-specifications/33-emrys/briefs/x.md and the stub 20-applications/app/specs/x_test.gleam in the commit of specified",
          fn() {
            let #(terminal, shown) =
              emrys_on_branch_and_git(
                "plan/x",
                [
                  #(
                    "emrys.toml",
                    "[paths]\ndocs = \"30-specifications/33-emrys\"\n\n"
                      <> two_stacks,
                  ),
                  #(
                    "30-specifications/33-emrys/feature-map.yml",
                    "features: []\n",
                  ),
                ],
                [
                  #(
                    "30-specifications/33-emrys/briefs/x.md",
                    "# Brief: t\n\nStatus: accepted\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                  ),
                  #("20-applications/app/specs/x_test.gleam", "pending\n"),
                ],
                ["brief", "advance", "x", "--by", "Ana Ruiz"],
                ["show", "--name-only", "--format=%s", "plan/x"],
              )
            #(
              terminal.exit_code,
              string.contains(
                terminal.output,
                "ok    30-specifications/33-emrys/briefs/x.md: accepted -> specified\nok    committed on plan/x: \"Brief x: specified (decided by Ana Ruiz)\" (2 file(s))\n",
              ),
              shown,
            )
            |> should
            |> be_equal(#(
              0,
              True,
              "Brief x: specified (decided by Ana Ruiz)\n\n20-applications/app/specs/x_test.gleam\n30-specifications/33-emrys/briefs/x.md\n",
            ))
            |> or_fail_with("git should hold the brief and the stub")
          },
        ),
        it(
          "emrys help --agent: with docs = \"30-specifications/33-emrys\" in the table [paths] of emrys.toml, shows the line \"The folder docs of emrys is 30-specifications/33-emrys.\", and with no moved folder it shows no such line",
          fn() {
            let line =
              "\nThe folder docs of emrys is 30-specifications/33-emrys.\n"
            let map = fn(folder) {
              #(folder <> "/feature-map.yml", "features: []\n")
            }
            #(
              emrys_with_files(
                [
                  #(
                    "emrys.toml",
                    "[paths]\ndocs = \"30-specifications/33-emrys\"\n",
                  ),
                  map("30-specifications/33-emrys"),
                ],
                ["help", "--agent"],
              ).output
                |> string.contains(line),
              emrys_with_files(
                [#("emrys.toml", "now_limit = 3\n"), map("docs")],
                ["help", "--agent"],
              ).output
                |> string.contains("The folder "),
            )
            |> should
            |> be_equal(#(True, False))
            |> or_fail_with("an agent should read where the folders are")
          },
        ),
        it(
          "emrys settings migrate: in a repository with NOW_LIMIT=1 in tools/settings.env and 2 features at \"now\", writes emrys.toml and deletes tools/settings.env on the disk, and then emrys map check shows \"The limit is 1 (emrys.toml)\"",
          fn() {
            let #(terminals, paths) =
              emrys_runs_in_folder(
                "",
                [
                  #("tools/settings.env", "NOW_LIMIT=1\n"),
                  #(
                    "docs/feature-map.yml",
                    "features:\n  - id: a\n    name: A\n    horizon: now\n  - id: b\n    name: B\n    horizon: now\n",
                  ),
                ],
                [["settings", "migrate"], ["map", "check"]],
              )
            #(
              list.map(terminals, fn(terminal) { terminal.exit_code }),
              list.map(terminals, fn(terminal) {
                string.contains(terminal.output, "The limit is 1 (emrys.toml)")
              }),
              list.contains(paths, "emrys.toml"),
              list.contains(paths, "tools/settings.env"),
            )
            |> should
            |> be_equal(#([0, 1], [False, True], True, False))
            |> or_fail_with("emrys should read the migrated file")
          },
        ),
      ]),
      feature("advance", [
        it(
          "emrys brief advance: in a second git worktree on plan/try, with main in the first worktree, takes an accepted brief try to specified with exit code 0, git shows the merge of the planning on main, and the second worktree is on impl/try",
          fn() {
            let #(terminal, shown, branch) =
              emrys_in_second_worktree(
                "plan/try",
                [
                  #("docs/feature-map.yml", "features: []\n"),
                  #("emrys.toml", two_stacks),
                ],
                [
                  #(
                    "docs/briefs/try.md",
                    "# Brief: t\n\nStatus: accepted\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                  ),
                ],
                ["brief", "advance", "try", "--by", "P"],
                ["log", "-1", "--format=%s", "main"],
              )
            #(terminal.exit_code, shown, branch)
            |> should
            |> be_equal(#(
              0,
              "Merge the planning of try (specified by P)\n",
              "impl/try",
            ))
            |> or_fail_with(terminal.output)
          },
        ),
      ]),
      feature("brief-queue", [
        it(
          "emrys map queue: in a repository with the feature a, \"emrys map queue a y z\" and then \"emrys map check\" each have exit code 0, and the map has the line \"queue: [y, z]\" in the feature a",
          fn() {
            let #(queued, file) =
              emrys_and_file(
                [
                  #(
                    "docs/feature-map.yml",
                    "features:\n  - id: a\n    name: A\n    horizon: now\n",
                  ),
                ],
                ["map", "queue", "a", "y", "z"],
                "docs/feature-map.yml",
              )
            let checked =
              emrys_with_files(
                [#("docs/feature-map.yml", result.unwrap(file, ""))],
                ["map", "check"],
              )
            #(queued.exit_code, checked.exit_code, file)
            |> should
            |> be_equal(#(
              0,
              0,
              Ok(
                "features:\n  - id: a\n    name: A\n    horizon: now\n    queue: [y, z]\n",
              ),
            ))
            |> or_fail_with(queued.output <> checked.output)
          },
        ),
        it(
          "emrys brief advance: on plan/z, when main has the specified brief y and \"queue: [y, z]\" for the feature a, takes the accepted brief z to specified with exit code 0, main has both briefs, and git has no branch impl/z",
          fn() {
            let #(terminal, shown) =
              emrys_on_branch_and_each_git(
                "plan/z",
                [
                  #(
                    "docs/feature-map.yml",
                    "features:\n  - id: a\n    name: A\n    horizon: now\n    queue: [y, z]\n",
                  ),
                  #("docs/briefs/y.md", "Status: specified\nFeature: a\n"),
                  #("emrys.toml", two_stacks),
                ],
                [
                  #(
                    "docs/briefs/z.md",
                    "# Brief: t\n\nStatus: accepted\nFeature: a\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                  ),
                ],
                ["brief", "advance", "z", "--by", "P"],
                [
                  ["ls-tree", "--name-only", "main", "docs/briefs/"],
                  ["for-each-ref", "--format=%(refname:short)", "refs/heads"],
                ],
              )
            #(terminal.exit_code, shown)
            |> should
            |> be_equal(
              #(0, [
                "docs/briefs/y.md\ndocs/briefs/z.md\n",
                "main\nplan/z\n",
              ]),
            )
            |> or_fail_with(terminal.output)
          },
        ),
      ]),
      feature("worktree-branches", [
        it(
          "emrys brief advance: in a second worktree on the new branch agent/one, takes the new draft brief x to specified with --fast-forward and exit code 0, main has the brief with \"Status: specified\", the worktree is on impl/x, and git has the branch agent/one",
          fn() {
            let #(terminal, shown, branch) =
              emrys_in_second_worktree(
                "agent/one",
                [
                  #("docs/feature-map.yml", "features: []\n"),
                  #(
                    "emrys.toml",
                    "[[stacks]]\nname = 'engine'\nadapter = 'node adapter.mjs'\n\n[[stacks]]\nname = 'client'\n",
                  ),
                  // The engine adapter shows one pending specification.
                  #(
                    "adapter.mjs",
                    "if (process.argv.slice(2).join(' ') === 'render none pending') console.log('- a stub');\n",
                  ),
                ],
                [
                  #(
                    "docs/briefs/x.md",
                    "# Brief: t\n\nStatus: draft\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                  ),
                ],
                ["brief", "advance", "x", "--by", "P", "--fast-forward"],
                // git stops with a fault for a branch that does not exist, so
                // this answer says that agent/one is there, with no brief.
                [
                  "grep", "-c", "^Status: specified$", "main", "agent/one", "--",
                  "docs/briefs/x.md",
                ],
              )
            #(terminal.exit_code, shown, branch)
            |> should
            |> be_equal(#(0, "main:docs/briefs/x.md:1\n", "impl/x"))
            |> or_fail_with(terminal.output)
          },
        ),
      ]),
      feature("parallel-planning", [
        it(
          "emrys brief advance: with two worktrees on plan/x and plan/y that each add a line at the end of specs/all.txt, after the advance lands x, the advance of y has exit code 1, git status in the folder of main shows no change, and main does not have the brief y",
          fn() {
            let plan = fn(name) {
              #(
                "plan/" <> name,
                [
                  #(
                    "docs/briefs/" <> name <> ".md",
                    "# Brief: t\n\nStatus: accepted\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                  ),
                  #("specs/all.txt", "one\ntwo\nthe stub of " <> name <> "\n"),
                ],
                ["brief", "advance", name, "--by", "P"],
              )
            }
            let #(terminal, shown) =
              emrys_in_two_worktrees(
                [
                  #("docs/feature-map.yml", "features: []\n"),
                  #("emrys.toml", two_stacks),
                  #("specs/all.txt", "one\ntwo\n"),
                ],
                NotCommitted,
                plan("x"),
                plan("y"),
                [
                  ["status", "--porcelain"],
                  ["ls-tree", "--name-only", "main", "docs/briefs/"],
                ],
              )
            #(terminal.exit_code, shown)
            |> should
            |> be_equal(#(1, ["", "docs/briefs/x.md\n"]))
            |> or_fail_with(terminal.output)
          },
        ),
      ]),
      feature("merge-gate", [
        it(
          "emrys brief advance: with two worktrees on impl/x and impl/y, where the gate fails only when the files one and two are there together, after the advance lands x with the file one, the advance of y with the file two has exit code 1, main does not have the file two, and git status in the folder of main shows no change",
          fn() {
            // The briefs are closed: no folder has them, and the advance on
            // an implementation branch lands it.
            let work = fn(name, file) {
              #("impl/" <> name, [#(file, "")], [
                "brief", "advance", name, "--by", "P",
              ])
            }
            let #(terminal, shown) =
              emrys_in_two_worktrees(
                [
                  #("docs/feature-map.yml", "features: []\n"),
                  #("emrys.toml", "gate = 'node gate.mjs'\n"),
                  #(
                    "gate.mjs",
                    "import { existsSync } from 'node:fs';\nprocess.exit(existsSync('one') && existsSync('two') ? 1 : 0);\n",
                  ),
                ],
                Committed,
                work("x", "one"),
                work("y", "two"),
                [
                  ["ls-tree", "--name-only", "main"],
                  ["status", "--porcelain"],
                ],
              )
            #(terminal.exit_code, shown)
            |> should
            |> be_equal(#(1, ["docs\nemrys.toml\ngate.mjs\none\n", ""]))
            |> or_fail_with(terminal.output)
          },
        ),
      ]),
      feature("plan-refresh", [
        it(
          "emrys context: in a git repository where the committed specified brief z names code.txt, after a commit that changes code.txt and other.txt, shows with exit code 0 the line of the plan with \"1 file that it names changed\" and the line \"code.txt\", and no line \"other.txt\"",
          fn() {
            let terminal =
              emrys_after_two_commits(
                [
                  #("docs/feature-map.yml", "features: []\n"),
                  #(
                    "docs/briefs/z.md",
                    "# Brief: z\n\nStatus: specified\nFeature: none\n\n## Verified facts\n| Fact | How |\n|---|---|\n| The code is one line | Read `code.txt` |\n",
                  ),
                  #("code.txt", "one\n"),
                  #("other.txt", "one\n"),
                ],
                [#("code.txt", "two\n"), #("other.txt", "two\n")],
                ["context", "z"],
              )
            let lines = string.split(terminal.output, "\n")
            #(
              terminal.exit_code,
              list.filter(lines, string.contains(
                _,
                "1 file that it names changed",
              ))
                |> list.length,
              list.filter(lines, fn(line) {
                line == "code.txt" || line == "other.txt"
              }),
              list.filter(lines, string.starts_with(_, "#   ")),
            )
            |> should
            |> be_equal(
              #(0, 1, ["code.txt"], ["#   the fact \"The code is one line\""]),
            )
            |> or_fail_with(terminal.output)
          },
        ),
      ]),
      feature("branch-cleanup", [
        it(
          "emrys brief advance: in the one folder of a git repository, after the advance lands the closed brief x from impl/x, has exit code 0, and git branch shows only main",
          fn() {
            // The brief is closed: no branch has it, and the advance on the
            // implementation branch lands it.
            let #(terminal, shown) =
              emrys_after_git(
                [#("docs/feature-map.yml", "features: []\n")],
                [
                  ["branch", "plan/x"],
                  ["checkout", "-q", "-b", "impl/x"],
                  ["commit", "-q", "--allow-empty", "-m", "the code"],
                ],
                ["brief", "advance", "x", "--by", "P"],
                ["branch", "--format=%(refname:short)"],
              )
            #(terminal.exit_code, shown)
            |> should
            |> be_equal(#(0, "main\n"))
            |> or_fail_with(terminal.output)
          },
        ),
        it(
          "emrys branch prune: in a git repository with the merged branches plan/a and impl/a of a closed brief, and a branch impl/c with a commit that main does not have, has exit code 0, and git branch then shows impl/c and main",
          fn() {
            let #(terminal, shown) =
              emrys_after_git(
                [#("docs/feature-map.yml", "features: []\n")],
                [
                  ["branch", "plan/a"],
                  ["branch", "impl/a"],
                  ["checkout", "-q", "-b", "impl/c"],
                  ["commit", "-q", "--allow-empty", "-m", "work"],
                  ["checkout", "-q", "main"],
                ],
                ["branch", "prune"],
                ["branch", "--format=%(refname:short)"],
              )
            #(terminal.exit_code, shown)
            |> should
            |> be_equal(#(0, "impl/c\nmain\n"))
            |> or_fail_with(terminal.output)
          },
        ),
      ]),
      feature("worktree-overview", [
        it(
          "emrys map next: in a git repository with the specified brief y of the feature a on main, and a second worktree on impl/y, shows in the first folder, with exit code 0, the line \"work\" of a that ends with the folder of the second worktree and \"on impl/y\"",
          fn() {
            // The second worktree is the folder "second" of the first one.
            let #(terminal, _) =
              emrys_after_git(
                [
                  #(
                    "docs/feature-map.yml",
                    "features:\n  - id: a\n    name: A\n    horizon: now\n",
                  ),
                  #("docs/briefs/y.md", "Status: specified\nFeature: a\n"),
                ],
                [
                  ["branch", "impl/y"],
                  ["worktree", "add", "-q", "second", "impl/y"],
                ],
                ["map", "next"],
                ["status", "--short"],
              )
            let lines = string.split(string.trim(terminal.output), "\n")
            #(
              terminal.exit_code,
              list.map(lines, fn(line) {
                string.starts_with(
                  line,
                  "work   a (A): docs/briefs/y.md is \"specified\". Run: emrys brief next y. In the folder /",
                )
                && string.ends_with(line, "/second, on impl/y")
              }),
            )
            |> should
            |> be_equal(#(0, [True]))
            |> or_fail_with(terminal.output)
          },
        ),
      ]),
      feature("parallel-features", [
        it(
          "emrys brief advance: in a second worktree on impl/y, for a feature with the queue y, z, both specified on main, and y closed in the worktree, has exit code 0 and no \"git worktree remove\" in its answer, the worktree is then on impl/z, and git branch shows impl/z and main",
          fn() {
            let specified = "Status: specified\nFeature: a\n"
            // The worktree is the folder "wa" of the first folder.
            let #(terminals, shown) =
              emrys_runs_after_git(
                [
                  #(
                    "docs/feature-map.yml",
                    "features:\n  - id: a\n    name: A\n    horizon: now\n    queue: [y, z]\n",
                  ),
                  #("docs/briefs/y.md", specified),
                  #("docs/briefs/z.md", specified),
                ],
                [
                  ["branch", "plan/y"],
                  ["worktree", "add", "-q", "-b", "impl/y", "wa"],
                  ["-C", "wa", "rm", "-q", "docs/briefs/y.md"],
                  ["-C", "wa", "commit", "-q", "-m", "close y"],
                ],
                [#("wa", ["brief", "advance", "y", "--by", "P"])],
                [
                  ["-C", "wa", "branch", "--show-current"],
                  ["branch", "--format=%(refname:short)"],
                ],
              )
            let assert [terminal] = terminals
            #(
              terminal.exit_code,
              string.contains(terminal.output, "git worktree remove"),
              shown,
            )
            |> should
            |> be_equal(#(0, False, ["impl/z\n", "impl/z\nmain\n"]))
            |> or_fail_with(terminal.output)
          },
        ),
        it(
          "emrys brief advance: with two features, each with a queue of two specified briefs and one worktree, after the advance lands the first brief of each feature, each has exit code 0, each worktree is on the branch of its second brief, and git branch shows main and those two branches",
          fn() {
            let brief = fn(feature) {
              "Status: specified\nFeature: " <> feature <> "\n"
            }
            // The worktrees are the folders "wa" and "wb" of the first one.
            let worktree = fn(folder, name) {
              [
                ["worktree", "add", "-q", "-b", "impl/" <> name, folder],
                ["-C", folder, "rm", "-q", "docs/briefs/" <> name <> ".md"],
                ["-C", folder, "commit", "-q", "-m", "close " <> name],
              ]
            }
            let #(terminals, shown) =
              emrys_runs_after_git(
                [
                  #(
                    "docs/feature-map.yml",
                    "features:\n  - id: a\n    name: A\n    horizon: now\n    queue: [y, z]\n  - id: b\n    name: B\n    horizon: now\n    queue: [p, q]\n",
                  ),
                  #("docs/briefs/y.md", brief("a")),
                  #("docs/briefs/z.md", brief("a")),
                  #("docs/briefs/p.md", brief("b")),
                  #("docs/briefs/q.md", brief("b")),
                ],
                list.append(worktree("wa", "y"), worktree("wb", "p")),
                [
                  #("wa", ["brief", "advance", "y", "--by", "P"]),
                  #("wb", ["brief", "advance", "p", "--by", "P"]),
                ],
                [
                  ["-C", "wa", "branch", "--show-current"],
                  ["-C", "wb", "branch", "--show-current"],
                  ["branch", "--format=%(refname:short)"],
                ],
              )
            #(list.map(terminals, fn(terminal) { terminal.exit_code }), shown)
            |> should
            |> be_equal(
              #([0, 0], ["impl/z\n", "impl/q\n", "impl/q\nimpl/z\nmain\n"]),
            )
            |> or_fail_with(
              list.map(terminals, fn(terminal) { terminal.output })
              |> string.join("\n----\n"),
            )
          },
        ),
      ]),
      feature("stacked-changes", [
        it(
          "emrys brief advance: in a git repository with pull_requests = true and the queue y, z, on impl/y after a commit that closes the brief y, the advance of z has exit code 0 and no \"z waits\" in its answer, the folder is then on impl/z, and the last commit of impl/z is the commit that closed y",
          fn() {
            let specified = "Status: specified\nFeature: a\n"
            let #(terminals, shown) =
              emrys_runs_after_git(
                [
                  #(
                    "docs/feature-map.yml",
                    "features:\n  - id: a\n    name: A\n    horizon: now\n    queue: [y, z]\n",
                  ),
                  #("emrys.toml", "pull_requests = true\n"),
                  #("docs/briefs/y.md", specified),
                  #("docs/briefs/z.md", specified),
                ],
                [
                  ["checkout", "-q", "-b", "impl/y"],
                  ["rm", "-q", "docs/briefs/y.md"],
                  ["commit", "-q", "-m", "close y"],
                ],
                [#(".", ["brief", "advance", "z", "--by", "D"])],
                [
                  ["branch", "--show-current"],
                  ["log", "-1", "--format=%s", "impl/z"],
                ],
              )
            let assert [terminal] = terminals
            #(
              terminal.exit_code,
              string.contains(terminal.output, "z waits"),
              shown,
            )
            |> should
            |> be_equal(#(0, False, ["impl/z\n", "close y\n"]))
            |> or_fail_with(terminal.output)
          },
        ),
      ]),
      feature("parallel-planning", [
        it(
          "emrys brief advance: with two worktrees on impl/x and impl/y, each with a new product record 0001 of another name, after the advance lands x, the advance of y has exit code 0, and main has 0001-one-rule.md and 0002-other-rule.md in docs/records/product",
          fn() {
            let specified = "Status: specified\nFeature: none\n"
            let record = fn(title) {
              "# 0001. "
              <> title
              <> "\n\nStatus: accepted\nDate: 2026-12-16\nLevel: product\n\n## Decision or non-goal\nx\n\n## Reason\ny\n\n## Consequences\nz\n"
            }
            // The worktrees are the folders "wx" and "wy" of the first one.
            // Each moves one committed text to its record, and closes its
            // brief.
            let worktree = fn(folder, name, text) {
              [
                ["worktree", "add", "-q", "-b", "impl/" <> name, folder],
                [
                  "-C",
                  folder,
                  "mv",
                  "-k",
                  "texts/" <> text <> ".md",
                  "docs/records/product/0001-" <> text <> "-rule.md",
                ],
                ["-C", folder, "rm", "-q", "docs/briefs/" <> name <> ".md"],
                ["-C", folder, "commit", "-q", "-m", "close " <> name],
              ]
            }
            let #(terminals, shown) =
              emrys_runs_after_git(
                [
                  #("docs/feature-map.yml", "features: []\n"),
                  #("docs/briefs/x.md", specified),
                  #("docs/briefs/y.md", specified),
                  #("docs/records/product/keep.txt", ""),
                  #("texts/one.md", record("One rule")),
                  #("texts/other.md", record("Other rule")),
                ],
                list.append(
                  worktree("wx", "x", "one"),
                  worktree("wy", "y", "other"),
                ),
                [
                  #("wx", ["brief", "advance", "x", "--by", "P"]),
                  #("wy", ["brief", "advance", "y", "--by", "P"]),
                ],
                [
                  ["ls-tree", "--name-only", "main", "docs/records/product/"],
                  ["show", "main:docs/records/product/0002-other-rule.md"],
                ],
              )
            let assert [_, terminal] = terminals
            let assert [files, text] = shown
            #(
              terminal.exit_code,
              files,
              string.starts_with(text, "# 0002. Other rule\n"),
            )
            |> should
            |> be_equal(#(
              0,
              "docs/records/product/0001-one-rule.md\ndocs/records/product/0002-other-rule.md\ndocs/records/product/keep.txt\n",
              True,
            ))
            |> or_fail_with(terminal.output)
          },
        ),
      ]),
      feature("parallel-planning", [
        it(
          "emrys brief advance: in a git repository with the drafts x and y that git does not have, the advance of x has exit code 0, the commit of plan/x holds docs/briefs/x.md and not docs/briefs/y.md, and git status --short shows \"?? docs/briefs/y.md\"",
          fn() {
            let draft =
              "# Brief: t\n\nStatus: draft\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n"
            let #(terminal, shown) =
              emrys_on_branch_and_each_git(
                "main",
                [#("docs/feature-map.yml", "features: []\n")],
                [#("docs/briefs/x.md", draft), #("docs/briefs/y.md", draft)],
                ["brief", "advance", "x", "--by", "P"],
                [
                  ["show", "--name-only", "--format=", "plan/x"],
                  ["status", "--short"],
                ],
              )
            #(terminal.exit_code, shown)
            |> should
            |> be_equal(#(0, ["docs/briefs/x.md\n", "?? docs/briefs/y.md\n"]))
            |> or_fail_with(terminal.output)
          },
        ),
      ]),
      feature("briefs-at-their-turn", [
        it(
          "emrys check: in a folder with brief_limit = 2, the specified briefs a and b and the draft c, has exit code 1 and \"FAIL  docs/briefs/c.md: The folder has 3 briefs. The limit is 2 (emrys.toml). Close a brief before this one starts.\"",
          fn() {
            let brief = fn(name, status) {
              #(
                "docs/briefs/" <> name <> ".md",
                "# Brief: t\n\nStatus: "
                  <> status
                  <> "\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
              )
            }
            let terminal =
              emrys_with_files(
                [
                  #("docs/feature-map.yml", "features: []\n"),
                  #("emrys.toml", "brief_limit = 2\n"),
                  brief("a", "specified"),
                  brief("b", "specified"),
                  brief("c", "draft"),
                ],
                ["check"],
              )
            #(
              terminal.exit_code,
              string.contains(
                terminal.output,
                "FAIL  docs/briefs/c.md: The folder has 3 briefs. The limit is 2 (emrys.toml). Close a brief before this one starts.\n",
              ),
            )
            |> should
            |> be_equal(#(1, True))
            |> or_fail_with(terminal.output)
          },
        ),
      ]),
      feature("ticket-in-pull-requests", [
        it(
          "emrys brief advance: in a git repository with pull_requests = true and planning_ticket_state = \"Active\", on plan/x for the accepted brief x with the line \"Ticket: AB#12\", has exit code 0 and \"Write \"Active AB#12\" in its description\" in its answer",
          fn() {
            let #(terminal, _) =
              emrys_on_branch_and_git(
                "plan/x",
                [
                  #("docs/feature-map.yml", "features: []\n"),
                  #(
                    "emrys.toml",
                    "pull_requests = true\nplanning_ticket_state = 'Active'\n\n"
                      <> two_stacks,
                  ),
                ],
                [
                  #(
                    "docs/briefs/x.md",
                    "# Brief: t\n\nStatus: accepted\nFeature: none\nTicket: AB#12\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                  ),
                ],
                ["brief", "advance", "x", "--by", "P"],
                ["status", "--short"],
              )
            #(
              terminal.exit_code,
              string.contains(
                terminal.output,
                "Write \"Active AB#12\" in its description",
              ),
            )
            |> should
            |> be_equal(#(0, True))
            |> or_fail_with(terminal.output)
          },
        ),
      ]),
      feature("ticket-in-commits", [
        it(
          "emrys brief advance: in a git repository, for the draft x with the line \"Ticket: AB#12\", the body of the last commit starts with \"AB#12\", and its trailers are Emrys-Event, Emrys-Decided-By and Emrys-Format, with no \"AB#12\"",
          fn() {
            let #(terminal, shown) =
              emrys_on_branch_and_each_git(
                "main",
                [#("docs/feature-map.yml", "features: []\n")],
                [
                  #(
                    "docs/briefs/x.md",
                    "# Brief: t\n\nStatus: draft\nFeature: none\nTicket: AB#12\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n",
                  ),
                ],
                ["brief", "advance", "x", "--by", "P"],
                [
                  ["log", "-1", "--format=%b", "plan/x"],
                  ["log", "-1", "--format=%(trailers)", "plan/x"],
                ],
              )
            let assert [body, trailers] = shown
            #(
              terminal.exit_code,
              string.starts_with(body, "AB#12\n\nEmrys-Event: "),
              trailers,
            )
            |> should
            |> be_equal(#(
              0,
              True,
              "Emrys-Event: none/x proposed\nEmrys-Decided-By: P\nEmrys-Format: 1\n\n",
            ))
            |> or_fail_with(terminal.output)
          },
        ),
      ]),
      feature("feature-tickets", [
        it(
          "emrys map list: for a map where the feature f has the line \"ticket: AB#34\", has exit code 0, the column \"Ticket\" in the first line of the table, and \"| AB#34 |\" at the end of the row of f",
          fn() {
            emrys_with_files(
              [
                #(
                  "docs/feature-map.yml",
                  "features:\n  - id: f\n    name: F\n    horizon: later\n    ticket: AB#34\n    after: []\n",
                ),
              ],
              ["map", "list"],
            )
            |> should
            |> have_exit_code(0)
            |> have_output()
            |> contain_string(
              "| Feature | Id | Horizon | After | Brief | Records | Ticket |\n| --- | --- | --- | --- | --- | --- | --- |\n| F | f | later | none | none | 0 | AB#34 |",
            )
            |> or_fail_with("the person should see the ticket of the feature")
          },
        ),
      ]),
      feature("ticket-forms", [
        it(
          "emrys brief advance: in a git repository with ticket_system = \"github-issues\", for the draft x with the line \"Ticket: #12\", the body of the last commit starts with \"Refs #12\", and its trailers are Emrys-Event, Emrys-Decided-By and Emrys-Format",
          fn() {
            let #(terminal, shown) =
              emrys_on_branch_and_each_git(
                "main",
                [
                  #("docs/feature-map.yml", "features: []\n"),
                  #("emrys.toml", "ticket_system = 'github-issues'\n"),
                ],
                [
                  #(
                    "docs/briefs/x.md",
                    "# Brief: t\n\nStatus: draft\nFeature: none\nTicket: #12\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n",
                  ),
                ],
                ["brief", "advance", "x", "--by", "P"],
                [
                  ["log", "-1", "--format=%b", "plan/x"],
                  ["log", "-1", "--format=%(trailers)", "plan/x"],
                ],
              )
            let assert [body, trailers] = shown
            #(
              terminal.exit_code,
              string.starts_with(body, "Refs #12\n\nEmrys-Event: "),
              trailers,
            )
            |> should
            |> be_equal(#(
              0,
              True,
              "Emrys-Event: none/x proposed\nEmrys-Decided-By: P\nEmrys-Format: 1\n\n",
            ))
            |> or_fail_with(terminal.output)
          },
        ),
      ]),
      feature("draft-pull-requests", [
        it(
          "emrys brief advance: in a git repository with pull_requests = true and draft_pull_requests = true, for the draft x, has exit code 0 and \"next    Open a draft pull request for the branch plan/x: the work is visible from its start.\"",
          fn() {
            let #(terminal, _) =
              emrys_on_branch_and_git(
                "main",
                [
                  #("docs/feature-map.yml", "features: []\n"),
                  #(
                    "emrys.toml",
                    "pull_requests = true\ndraft_pull_requests = true\n",
                  ),
                ],
                [
                  #(
                    "docs/briefs/x.md",
                    "# Brief: t\n\nStatus: draft\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n",
                  ),
                ],
                ["brief", "advance", "x", "--by", "P"],
                ["status", "--short"],
              )
            #(
              terminal.exit_code,
              string.contains(
                terminal.output,
                "next    Open a draft pull request for the branch plan/x: the work is visible from its start.\n",
              ),
            )
            |> should
            |> be_equal(#(0, True))
            |> or_fail_with(terminal.output)
          },
        ),
      ]),
      feature("ticket-create", [
        it(
          "emrys check: with create_tickets = true and no ticket_system, shows \"FAIL  emrys.toml: create_tickets is true, but emrys creates a ticket only with ticket_system = \"github-issues\".\", with exit code 1",
          fn() {
            emrys_with_files(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #("emrys.toml", "create_tickets = true\n"),
              ],
              ["check"],
            )
            |> should
            |> have_exit_code(1)
            |> have_output()
            |> contain_string(
              "FAIL  emrys.toml: create_tickets is true, but emrys creates a ticket only with ticket_system = \"github-issues\".",
            )
            |> or_fail_with(
              "the person should see the create that is not possible",
            )
          },
        ),
      ]),
      feature("ticket-status", [
        it(
          "emrys check: with first_ticket_status = \"In progress\" and no create_tickets, shows \"FAIL  emrys.toml: first_ticket_status has a value, but emrys sets a status only on a ticket that it creates. Set create_tickets = true.\", with exit code 1",
          fn() {
            emrys_with_files(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #(
                  "emrys.toml",
                  "ticket_system = 'github-issues'\nfirst_ticket_status = 'In progress'\n",
                ),
              ],
              ["check"],
            )
            |> should
            |> have_exit_code(1)
            |> have_output()
            |> contain_string(
              "FAIL  emrys.toml: first_ticket_status has a value, but emrys sets a status only on a ticket that it creates. Set create_tickets = true.",
            )
            |> or_fail_with("the person should see the status with no create")
          },
        ),
      ]),
      feature("in-a-folder", [
        it(
          "emrys brief advance, in samples/demo, a root of emrys in a larger repository, with outer.txt changed at the top: shows the commit of the draft with \"(1 file(s))\", and git status at the top still shows outer.txt as changed",
          fn() {
            emrys_and_git(
              "samples/demo",
              [
                #("samples/demo/docs/feature-map.yml", "features: []\n"),
                #("outer.txt", "one\n"),
              ],
              [
                #("outer.txt", "two\n"),
                #(
                  "samples/demo/docs/briefs/x.md",
                  "# Brief: t\n\nStatus: draft\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                ),
              ],
              ["brief", "advance", "x", "--by", "A Person"],
              ["status", "--short"],
            )
            |> should
            |> be_equal(#(
              Terminal(
                "ok    created the branch plan/x\nok    docs/briefs/x.md: draft -> proposed\nok    committed on plan/x: \"Brief x: proposed (decided by A Person)\" (1 file(s))\n\nbrief   docs/briefs/x.md\nstatus  proposed\nnext    A developer writes Part 2 with the review triggers. The Product Owner agrees. Then: emrys brief advance x --by <Product Owner>\nskill   emrys-plan\nwho     developer, then Product Owner\n",
                0,
              ),
              " M outer.txt\n",
            ))
            |> or_fail_with(
              "the change outside the root should stay out of the commit",
            )
          },
        ),
      ]),
      feature("branch-names", [
        it(
          "emrys brief advance, with branch_prefix = \"samples/demo\" in samples/demo, a root of emrys in a larger repository: shows \"created the branch samples/demo/plan/x\", and git has the branch samples/demo/plan/x with the commit of the draft",
          fn() {
            emrys_and_git(
              "samples/demo",
              [
                #("samples/demo/docs/feature-map.yml", "features: []\n"),
                #("samples/demo/emrys.toml", "branch_prefix = 'samples/demo'\n"),
              ],
              [
                #(
                  "samples/demo/docs/briefs/x.md",
                  "# Brief: t\n\nStatus: draft\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                ),
              ],
              ["brief", "advance", "x", "--by", "A Person"],
              ["log", "-1", "--format=%s", "samples/demo/plan/x"],
            )
            |> should
            |> be_equal(#(
              Terminal(
                "ok    created the branch samples/demo/plan/x\nok    docs/briefs/x.md: draft -> proposed\nok    committed on samples/demo/plan/x: \"Brief x: proposed (decided by A Person)\" (1 file(s))\n\nbrief   docs/briefs/x.md\nstatus  proposed\nnext    A developer writes Part 2 with the review triggers. The Product Owner agrees. Then: emrys brief advance x --by <Product Owner>\nskill   emrys-plan\nwho     developer, then Product Owner\n",
                0,
              ),
              "Brief x: proposed (decided by A Person)\n",
            ))
            |> or_fail_with("the branch should be in the folder of the prefix")
          },
        ),
        it(
          "emrys brief advance, in two roots samples/a and samples/b of one repository, each with its own branch_prefix and a draft brief x: git has the two branches samples/a/plan/x and samples/b/plan/x, each with the commit of its own brief",
          fn() {
            let #(terminals, output) =
              emrys_in_roots_and_git(
                [
                  #("samples/a/docs/feature-map.yml", "features: []\n"),
                  #("samples/a/emrys.toml", "branch_prefix = 'samples/a'\n"),
                  #("samples/b/docs/feature-map.yml", "features: []\n"),
                  #("samples/b/emrys.toml", "branch_prefix = 'samples/b'\n"),
                ],
                [
                  #(
                    "samples/a/docs/briefs/x.md",
                    "# Brief: t\n\nStatus: draft\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                  ),
                  #(
                    "samples/b/docs/briefs/x.md",
                    "# Brief: t\n\nStatus: draft\nFeature: none\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
                  ),
                ],
                [
                  #("samples/a", ["brief", "advance", "x", "--by", "A Person"]),
                  #("samples/b", ["brief", "advance", "x", "--by", "A Person"]),
                ],
                [
                  ["show", "--name-only", "--format=%s", "samples/a/plan/x"],
                  ["show", "--name-only", "--format=%s", "samples/b/plan/x"],
                ],
              )
            #(list.map(terminals, fn(terminal) { terminal.exit_code }), output)
            |> should
            |> be_equal(#(
              [0, 0],
              "Brief x: proposed (decided by A Person)\n\nsamples/a/docs/briefs/x.md\nBrief x: proposed (decided by A Person)\n\nsamples/b/docs/briefs/x.md\n",
            ))
            |> or_fail_with("each root should have its own branch and commit")
          },
        ),
      ]),
      feature("reports", [
        it(
          "emrys report tests usage: in this repository, each adapter names the report of dream_test for the feature, specs/build/reports/engine/usage.txt and specs/build/reports/client/usage.txt, which git ignores, so emrys says \"ok    engine: specs/build/reports/engine/usage.txt\" and \"ok    client: specs/build/reports/client/usage.txt\", with exit code 0",
          fn() {
            // The real adapter, with the reports already made: a run of the
            // tests cannot start a second one.
            let assert Ok(adapter) =
              simplifile.read("../tools/adapters/emrys.mjs")
            let assert Ok(ignored) = simplifile.read("../.gitignore")
            emrys_in_git(
              "",
              [
                #(
                  "docs/feature-map.yml",
                  "features:\n  - id: usage\n    name: Usage\n    horizon: now\n",
                ),
                #(
                  "emrys.toml",
                  "[[stacks]]\nname = 'engine'\nadapter = 'node tools/adapters/emrys.mjs --report report.json engine'\n\n[[stacks]]\nname = 'client'\nadapter = 'node tools/adapters/emrys.mjs --report report.json client'\n",
                ),
                #("tools/adapters/emrys.mjs", adapter),
                #(".gitignore", ignored),
              ],
              [
                #("specs/build/reports/engine/usage.txt", "core\n"),
                #("specs/build/reports/client/usage.txt", "command\n"),
              ],
              ["report", "tests", "usage"],
            )
            |> should
            |> be_equal(Terminal(
              "ok    engine: specs/build/reports/engine/usage.txt\nok    client: specs/build/reports/client/usage.txt\n",
              0,
            ))
            |> or_fail_with(
              "the person should see where the report of each stack is",
            )
          },
        ),
      ]),
      feature("stack-templates", [
        it(
          "emrys stack new web serenity-js, in a new root after emrys init: writes tools/adapters/web.ts, its prompt, the record of web and one stub on the disk, with one ok line for each file, and then emrys ready names the web adapter and \"emrys stack install web\", with exit code 1",
          fn() {
            let #(terminals, paths) =
              emrys_runs_in_folder("", [], [
                ["init"],
                ["stack", "new", "web", "serenity-js"],
                ["ready"],
              ])
            let assert [_, added, ready] = terminals
            let written = [
              "docs/records/web/0001-serenity-js-specifications.md",
              "specs/web/specifications/example.spec.ts",
              "tools/adapters/web.md",
              "tools/adapters/web.ts",
            ]
            #(
              added,
              list.filter(written, list.contains(paths, _)),
              string.contains(
                ready.output,
                "todo  node tools/adapters/web.ts results none did not run.\n      To install the tools of web, run: emrys stack install web (node tools/adapters/web.ts install)\n",
              ),
              ready.exit_code,
            )
            |> should
            |> be_equal(#(
              Terminal(
                "ok    wrote docs/records/web/0001-serenity-js-specifications.md\nok    wrote specs/web/specifications/example.spec.ts\nok    wrote tools/adapters/web.md\nok    wrote tools/adapters/web.ts\nok    added the stack web to emrys.toml\nNext: give tools/adapters/web.md to an agent, which creates the Serenity/JS specification project. Then run: emrys ready\n",
                0,
              ),
              written,
              True,
              1,
            ))
            |> or_fail_with(
              "stack new should write the files of web, and ready name its install",
            )
          },
        ),
        it(
          "emrys help: lists \"emrys stack new <name> <template> [--folder <folder>]\" and \"emrys stack install <name>\" with one line of help each, and emrys stack with no words is refused with the form of both, with exit code 2",
          fn() {
            let help = emrys(["help"])
            #(
              string.contains(
                help.output,
                "  emrys stack install <name>      Install the tools of a stack, with its install command.\n  emrys stack new <name> <template> [--folder <folder>]\n                                  Add a stack from the template of its test tool.\n",
              ),
              emrys(["stack"]),
            )
            |> should
            |> be_equal(#(
              True,
              Terminal(
                "Use: emrys stack install <name>\nUse: emrys stack new <name> <template> [--folder <folder>]\n",
                2,
              ),
            ))
            |> or_fail_with(
              "help should list both commands, and stack alone give their forms",
            )
          },
        ),
      ]),
      feature("init", [
        it(
          "emrys agents sync: a person in a repository with an AGENTS.md of the team sees that the section of emrys was added, and the file has their text and then the section, with exit code 0",
          fn() {
            let team = "# The instructions of the team\n"
            emrys_and_file(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #("AGENTS.md", team),
              ],
              ["agents", "sync"],
              "AGENTS.md",
            )
            |> should
            |> be_equal(#(
              Terminal("ok    added the section of emrys to AGENTS.md\n", 0),
              Ok(team <> "\n" <> starting_files.agents_section),
            ))
            |> or_fail_with("the section should be after the text of the team")
          },
        ),
        it(
          "emrys init: in an empty folder, shows an ok line for each starting file and \"Next: emrys ready\", with exit code 0, and then emrys brief new first-change creates the brief there",
          fn() {
            emrys_runs_in_folder("", [], [
              ["init"],
              ["brief", "new", "first-change"],
            ])
            |> should
            |> be_equal(
              #(
                [
                  Terminal(
                    "ok    wrote docs/feature-map.yml\nok    wrote templates/brief.md\nok    wrote templates/record.md\nok    wrote templates/finding.md\nok    wrote templates/discovery.md\nok    wrote templates/foundation-stack.md\nok    wrote templates/foundation-project.md\nok    wrote templates/report.html\nok    wrote emrys.toml\nok    wrote docs/briefs/.gitkeep\nok    wrote docs/findings/.gitkeep\nok    wrote docs/discovery/.gitkeep\nok    wrote AGENTS.md\nNext: emrys ready\n",
                    0,
                  ),
                  Terminal(
                    "ok    created docs/briefs/first-change.md\n      Next: the Product Owner writes Part 1 with the skill emrys-brief.\n",
                    0,
                  ),
                ],
                [
                  "AGENTS.md", "docs/briefs/.gitkeep",
                  "docs/briefs/first-change.md", "docs/discovery/.gitkeep",
                  "docs/feature-map.yml", "docs/findings/.gitkeep", "emrys.toml",
                  "templates/brief.md", "templates/discovery.md",
                  "templates/finding.md", "templates/foundation-project.md",
                  "templates/foundation-stack.md", "templates/record.md",
                  "templates/report.html",
                ],
              ),
            )
            |> or_fail_with("init should start a root where brief new works")
          },
        ),
        it(
          "emrys init: in samples/demo, below a root of emrys at the top of the repository, writes samples/demo/docs/feature-map.yml and not a file at the top, and then emrys map check in samples/demo reads that map",
          fn() {
            let #(terminals, paths) =
              emrys_runs_in_folder(
                "samples/demo",
                [#("docs/feature-map.yml", map_of_another_repository)],
                [["init"], ["map", "check"]],
              )
            #(
              list.drop(terminals, 1),
              list.filter(paths, fn(path) {
                !string.starts_with(path, "samples/demo/")
              }),
              list.contains(paths, "samples/demo/docs/feature-map.yml"),
            )
            |> should
            |> be_equal(#(
              [Terminal("ok    docs/feature-map.yml (0 features, 0 now)\n", 0)],
              ["docs/feature-map.yml"],
              True,
            ))
            |> or_fail_with(
              "init should start a root in samples/demo, and map check there should read its map",
            )
          },
        ),
      ]),
      feature("advance", [
        it(
          "emrys brief advance: in a git repository on impl/x, for the closed brief x, with pull_requests = \"true\" in emrys.toml, has exit code 1, and git log shows no new commit on main",
          fn() {
            let #(terminal, shown) =
              emrys_after_git(
                [
                  #("docs/feature-map.yml", "features: []\n"),
                  #("emrys.toml", "pull_requests = \"true\"\n"),
                ],
                [
                  ["checkout", "-q", "-b", "impl/x"],
                  ["commit", "-q", "--allow-empty", "-m", "the code"],
                ],
                ["brief", "advance", "x", "--by", "P"],
                ["log", "--format=%s", "main"],
              )
            #(terminal.exit_code, shown)
            |> should
            |> be_equal(#(1, "x\n"))
            |> or_fail_with(terminal.output)
          },
        ),
      ]),
    ]),
  )
}
