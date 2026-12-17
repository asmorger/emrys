import dream_test/matchers.{be_equal, contain_string, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/files.{Files}
import gleam/list
import gleam/result
import gleam/string
import support/files.{files, files_and_git, files_and_programs} as _
import support/init.{Runs, in_new_folder}
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/ready.{good, with_programs}
import support/spec.{feature}

/// A map with these features at "now".
fn map(ids: List(String)) -> #(String, String) {
  #(
    "docs/feature-map.yml",
    "features:\n"
      <> string.concat(
      list.map(ids, fn(id) {
        "  - id: " <> id <> "\n    name: " <> id <> "\n    horizon: now\n"
      }),
    ),
  )
}

/// A repository with this text of emrys.toml, these features at "now", and
/// no tools/settings.env.
fn repository(toml: String, ids: List(String)) -> List(#(String, String)) {
  [#("emrys.toml", toml), map(ids)]
}

fn one_fault(text: String) -> String {
  "FAIL  " <> text <> "\n1 fault(s). Correct them and run the command again."
}

/// A brief x of the feature a, with this status and these lines below
/// "Feature".
fn brief(status: String, lines: String) -> #(String, String) {
  #(
    "docs/briefs/x.md",
    "# Brief: x\n\nStatus: "
      <> status
      <> "\nFeature: a\n"
      <> lines
      <> "\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: no\n- Breaking: no\n",
  )
}

const two_stacks =
  "[[stacks]]\nname = \"engine\"\n\n[[stacks]]\nname = \"client\"\n"

pub fn tests() {
  describe(
    "The settings in emrys.toml",
    feature("base-folder", [
      it(
        "map check, with now_limit = 1 in emrys.toml and 2 features at \"now\": gives the fault \"2 features have the horizon \"now\". The limit is 1 (emrys.toml). Move a feature to \"next\".\", with exit code 1",
        fn() {
          cli.run(
            ["map", "check"],
            files(repository("now_limit = 1\n", ["a", "b"])),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(one_fault(
            "docs/feature-map.yml: 2 features have the horizon \"now\". The limit is 1 (emrys.toml). Move a feature to \"next\".",
          ))
          |> or_fail_with("the fault should name emrys.toml")
        },
      ),
      it(
        "context a, with a table [[stacks]] in emrys.toml that has name = \"api\", folder = \"src/api/specs\", spec_files = \"*.feature\" and feature_id = \"@{id}\": lists src/api/specs/a.feature, which carries @a",
        fn() {
          let assert cli.Answer(text) =
            cli.run(
              ["context", "a"],
              files([
                #("src/api/specs/a.feature", "@a\nFeature: A\n"),
                #("src/api/specs/b.feature", "@b\nFeature: B\n"),
                ..repository(
                  "[[stacks]]\nname = \"api\"\nfolder = \"src/api/specs\"\nspec_files = \"*.feature\"\nfeature_id = \"@{id}\"\n",
                  ["a"],
                )
              ]),
            )
          string.split_once(
            text,
            "# Specifications that carry the feature id \"a\":\n",
          )
          |> result.map(fn(parts) { parts.1 })
          |> should
          |> be_equal(Ok("src/api/specs/a.feature"))
          |> or_fail_with("context should list the file of the stack api")
        },
      ),
      it(
        "context a, with model_folder = \"docs/architecture\" and a table [[stacks]] with name = \"model\" and folder = \"specs/model\": lists the files of docs/architecture as the model, and the specification file of specs/model",
        fn() {
          cli.run(
            ["context", "a"],
            files([
              #("docs/architecture/emrys.c4", "model {}"),
              #("specs/model/a_test.gleam", "feature(\"a\", [])"),
              ..repository(
                "model_folder = \"docs/architecture\"\n\n[[stacks]]\nname = \"model\"\nfolder = \"specs/model\"\nspec_files = \"*_test.gleam\"\n",
                ["a"],
              )
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "# The architecture model: a change of this feature may change the architecture.\ndocs/architecture/emrys.c4\n# Specifications that carry the feature id \"a\":\nspecs/model/a_test.gleam",
          )
          |> or_fail_with("the model and the stack model should not meet")
        },
      ),
      it(
        "brief check x, with a table [[trackers]] that has name = \"beads\" and command = \"node tracker.mjs\", for a proposed brief x with \"Tracker beads: bd-1\": runs \"node tracker.mjs check bd-1\"",
        fn() {
          cli.run(
            ["brief", "check", "x"],
            files_and_programs(
              [
                brief("proposed", "Tracker beads: bd-1\n"),
                ..repository(
                  "[[trackers]]\nname = \"beads\"\ncommand = \"node tracker.mjs\"\n",
                  ["a"],
                )
              ],
              [#("node tracker.mjs check bd-1", Error(Nil))],
            ),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> contain_string(
            "The tracker beads does not accept bd-1: \"node tracker.mjs check bd-1\" ended with a fault.",
          )
          |> or_fail_with("emrys should run the command of the table")
        },
      ),
      it(
        "brief advance x --by \"Ana Ruiz\", for an accepted brief x with pull_requests = true in emrys.toml: does not merge, and names the planning pull request to open",
        fn() {
          cli.run(
            ["brief", "advance", "x", "--by", "Ana Ruiz"],
            Files(
              ..files_and_git(
                [
                  brief("accepted", ""),
                  ..repository("pull_requests = true\n", ["a"])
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
                  #("add -A -- .", Ok("")),
                  #("show --name-only --format= HEAD", Ok("docs/briefs/x.md\n")),
                  #(
                    "commit -q -m Brief x: specified (decided by Ana Ruiz)\n\nEmrys-Event: a/x specified\nEmrys-Decided-By: Ana Ruiz\nEmrys-Format: 1",
                    Ok(""),
                  ),
                  #("rev-parse --verify -q impl/x", Error("")),
                  #("cat-file -e main:./docs/briefs/x.md", Error("")),
                ],
              ),
              on_main: fn(_) { False },
              write: fn(_, _) { Ok(Nil) },
              run: fn(_, _) { Ok("## Core: x\n\n- a stub\n") },
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string("Open the planning pull request")
          |> or_fail_with("emrys should name the pull request, with no merge")
        },
      ),
      it(
        "map check, with NOW_LIMIT=1 in tools/settings.env, no emrys.toml and 2 features at \"now\": gives the fault of before, with \"(tools/settings.env)\"",
        fn() {
          cli.run(
            ["map", "check"],
            files([#("tools/settings.env", "NOW_LIMIT=1\n"), map(["a", "b"])]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(one_fault(
            "docs/feature-map.yml: 2 features have the horizon \"now\". The limit is 1 (tools/settings.env). Move a feature to \"next\".",
          ))
          |> or_fail_with("the fault should stay as before")
        },
      ),
      it(
        "check, with emrys.toml and tools/settings.env: gives the fault \"emrys.toml and tools/settings.env are two settings files. emrys reads emrys.toml. Delete tools/settings.env.\", with exit code 1",
        fn() {
          cli.run(
            ["check"],
            files([
              #("tools/settings.env", "NOW_LIMIT=1\n"),
              ..repository("now_limit = 3\n", ["a"])
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> contain_string(
            "FAIL  emrys.toml and tools/settings.env are two settings files. emrys reads emrys.toml. Delete tools/settings.env.\n",
          )
          |> or_fail_with("the check should name the two files")
        },
      ),
      it(
        "map list, with the line \"now_limit =\" and no value in emrys.toml: refused with \"emrys.toml is not correct TOML. Correct the file, and run the command again.\", with exit code 1",
        fn() {
          cli.run(["map", "list"], files(repository("now_limit =\n", ["a"])))
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "FAIL  emrys.toml is not correct TOML. Correct the file, and run the command again.",
          )
          |> or_fail_with("a command should not run with a broken file")
        },
      ),
      it(
        "check, with now_limit = \"three\" in emrys.toml: gives the fault \"emrys.toml: now_limit is not a number.\", with exit code 1",
        fn() {
          cli.run(
            ["check"],
            files(repository("now_limit = \"three\"\n", ["a"])),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> contain_string("FAIL  emrys.toml: now_limit is not a number.\n")
          |> or_fail_with("the check should name the setting")
        },
      ),
      it(
        "check, with now_limt = 3 in emrys.toml: gives the fault \"emrys.toml: \"now_limt\" is not a setting of emrys.\", with exit code 1",
        fn() {
          cli.run(["check"], files(repository("now_limt = 3\n", ["a"])))
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> contain_string(
            "FAIL  emrys.toml: \"now_limt\" is not a setting of emrys.\n",
          )
          |> or_fail_with("the check should name the unknown setting")
        },
      ),
      it(
        "ready, with a table [[stacks]] that has name = \"engine\" and no adapter: gives the todo line \"emrys.toml has no adapter for the stack engine.\"",
        fn() {
          cli.run(
            ["ready"],
            with_programs(
              [
                #("specs/test/core/a_test.gleam", "feature"),
                #("docs/records/engine/1.md", good),
                #("docs/architecture/model.c4", "model {}"),
                ..repository(
                  "gate = \"g all\"\n\n[[stacks]]\nname = \"engine\"\n",
                  ["a"],
                )
              ],
              [],
            ),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> contain_string(
            "todo  emrys.toml has no adapter for the stack engine.\n",
          )
          |> or_fail_with("ready should name the setting of emrys.toml")
        },
      ),
      it(
        "stack new api bobcat, when emrys.toml has the stacks engine and client: adds a table [[stacks]] with name = \"api\" and the settings of the template at the end of emrys.toml, and writes no tools/settings.env",
        fn() {
          let Runs(outcomes:, files:) =
            in_new_folder(repository(two_stacks, ["a"]), [
              ["stack", "new", "api", "bobcat"],
            ])
          let toml = list.key_find(files, "emrys.toml") |> result.unwrap("")
          #(
            list.map(outcomes, fn(outcome) {
              string.contains(
                outcome.text,
                "ok    added the stack api to emrys.toml\n",
              )
            }),
            string.split_once(toml, "[[stacks]]\nname = 'api'\n")
              |> result.map(fn(parts) {
                #(parts.0 == two_stacks <> "\n", parts.1)
              }),
            list.key_find(files, "tools/settings.env"),
          )
          |> should
          |> be_equal(#(
            [True],
            Ok(#(
              False,
              "folder = 'specs/api'\nspec_files = '*Specs.cs'\nfeature_id = 'Trait(\"feature\", \"{id}\")'\nadapter = 'dotnet run tools/adapters/api.cs --'\ninstall = 'dotnet run tools/adapters/api.cs -- install'\n",
            )),
            Error(Nil),
          ))
          |> or_fail_with("stack new should add the table to emrys.toml")
        },
      ),
    ]),
  )
}
