import dream_test/matchers.{be_equal, contain_string, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/files.{Files}
import gleam/list
import gleam/result
import gleam/string
import support/files.{files, files_and_git, files_to_write} as _
import support/init.{Runs, in_new_folder}
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/spec.{feature}

/// The folder of the documents, in a repository that has an order of its own.
const docs = "30-specifications/33-emrys"

const only_docs = "[paths]\ndocs = \"30-specifications/33-emrys\"\n"

/// The three folders of emrys, each at a place of the repository.
const moved =
  "[paths]\ndocs = \"30-specifications/33-emrys\"\ntemplates = \"60-engineering/templates\"\ntools = \"60-engineering/tools\"\n"

const two_stacks =
  "\n[[stacks]]\nname = \"engine\"\n\n[[stacks]]\nname = \"client\"\n"

/// A map with the feature a, in this folder of the documents.
fn map(folder: String) -> #(String, String) {
  #(
    folder <> "/feature-map.yml",
    "features:\n  - id: a\n    name: A\n    horizon: next\n",
  )
}

const brief_template =
  "# Brief\n\nStatus: draft\nFeature: <id>\nOpened: <date>\n"

/// The accepted brief x of the feature a, in the moved folder of the
/// documents, with this answer to "Architecture".
fn accepted_brief(architecture: String) -> #(String, String) {
  #(
    docs <> "/briefs/x.md",
    "# Brief: t\n\nStatus: accepted\nFeature: a\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: "
      <> architecture
      <> "\n- Breaking: no\n",
  )
}

/// emrys brief advance x --by "Ana Ruiz" on the branch of the planning, with
/// only the folder of the documents moved. git answers only for the words
/// that name the moved folder, so a path at the root stops the test. The
/// planning adds this record of the engine, or none for "".
fn to_specified(architecture: String, record: String) -> cli.Outcome {
  let records = case record {
    "" -> []
    path -> [
      #(
        path,
        "Status: proposed\n\n## Decision or non-goal\nx\n\n## Reason\ny\n",
      ),
    ]
  }
  cli.run(
    ["brief", "advance", "x", "--by", "Ana Ruiz"],
    Files(
      ..files_and_git(
        [
          #("emrys.toml", only_docs <> two_stacks),
          map(docs),
          accepted_brief(architecture),
          ..records
        ],
        [
          #("rev-parse --is-inside-work-tree", Ok("true\n")),
          #("rev-parse --verify -q main", Ok("abc\n")),
          #("rev-parse --abbrev-ref HEAD", Ok("plan/x\n")),
          #("rev-parse --verify -q plan/x", Ok("abc\n")),
          #(
            "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- "
              <> docs
              <> "/records/areas",
            Ok(""),
          ),
          #(
            "-c core.quotepath=off ls-files --others --exclude-standard -- "
              <> docs
              <> "/records/areas",
            Ok(""),
          ),
          #(
            "-c core.quotepath=off diff --name-only --relative --diff-filter=A main...HEAD -- "
              <> docs
              <> "/records/engine "
              <> docs
              <> "/records/client",
            Ok(""),
          ),
          #(
            "-c core.quotepath=off ls-files --others --exclude-standard -- "
              <> docs
              <> "/records/engine "
              <> docs
              <> "/records/client",
            Ok(case record {
              "" -> ""
              path -> path <> "\n"
            }),
          ),
          #("rev-parse --verify -q impl/x", Error("")),
          #("cat-file -e main:./" <> docs <> "/briefs/x.md", Error("")),
          #("show main:./30-specifications/33-emrys/feature-map.yml", Error("")),
          #(
            "ls-tree --name-only main ./30-specifications/33-emrys/briefs/",
            Ok(""),
          ),
          #("rev-list --count HEAD..main", Ok("0\n")),
          #("branch --merged main --format=%(refname:short)", Ok("")),
          #("worktree list --porcelain", Ok("")),
          #("checkout -q main", Ok("")),
          #(
            "merge -q --no-ff plan/x -m Merge the planning of x (specified by Ana Ruiz)\n\nEmrys-Event: a/x planning-merged\nEmrys-Decided-By: Ana Ruiz\nEmrys-Format: 1",
            Ok(""),
          ),
          #("checkout -q -b impl/x main", Ok("")),
          #("add -A -- .", Ok("")),
          #(
            "commit -q -m Brief x: specified (decided by Ana Ruiz)\n\nEmrys-Event: a/x specified\nEmrys-Decided-By: Ana Ruiz\nEmrys-Format: 1",
            Ok(""),
          ),
          #(
            "show --name-only --format= HEAD",
            Ok(docs <> "/briefs/x.md\n20-applications/app/specs/x_test.gleam\n"),
          ),
        ],
      ),
      write: fn(_, _) { Ok(Nil) },
      run: fn(_, _) { Ok("## Core: x\n\n- a stub\n") },
    ),
  )
}

pub fn tests() {
  describe(
    "The folders of emrys, moved by the settings",
    feature("base-folder", [
      it(
        "map check, with docs = \"30-specifications/33-emrys\", templates = \"60-engineering/templates\" and tools = \"60-engineering/tools\" in the table [paths] of emrys.toml: answers \"ok    30-specifications/33-emrys/feature-map.yml (1 features, 0 now)\"",
        fn() {
          cli.run(["map", "check"], files([#("emrys.toml", moved), map(docs)]))
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "ok    30-specifications/33-emrys/feature-map.yml (1 features, 0 now)",
          )
          |> or_fail_with("the map should be read in the moved folder")
        },
      ),
      it(
        "brief new x a, with docs = \"30-specifications/33-emrys\", templates = \"60-engineering/templates\" and tools = \"60-engineering/tools\" in the table [paths] of emrys.toml: creates 30-specifications/33-emrys/briefs/x.md from the template 60-engineering/templates/brief.md",
        fn() {
          cli.run(
            ["brief", "new", "x", "a"],
            files_to_write(
              [
                #("emrys.toml", moved),
                map(docs),
                #("60-engineering/templates/brief.md", brief_template),
              ],
              "30-specifications/33-emrys/briefs/x.md",
              "# Brief\n\nStatus: draft\nFeature: a\nOpened: 2026-12-02\n",
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "ok    created 30-specifications/33-emrys/briefs/x.md\n",
          )
          |> or_fail_with("the brief should be in the moved folder")
        },
      ),
      it(
        "stack new api bobcat, with docs = \"30-specifications/33-emrys\", templates = \"60-engineering/templates\" and tools = \"60-engineering/tools\" in the table [paths] of emrys.toml: writes the adapter 60-engineering/tools/adapters/api.cs, and the table of the stack names that path",
        fn() {
          let Runs(files:, ..) =
            in_new_folder([#("emrys.toml", moved <> two_stacks), map(docs)], [
              ["stack", "new", "api", "bobcat"],
            ])
          let toml = list.key_find(files, "emrys.toml") |> result.unwrap("")
          #(
            list.key_find(files, "60-engineering/tools/adapters/api.cs")
              |> result.is_ok,
            list.filter(files, fn(file) { string.starts_with(file.0, "tools/") }),
            string.contains(
              toml,
              "adapter = 'dotnet run 60-engineering/tools/adapters/api.cs --'\n",
            ),
          )
          |> should
          |> be_equal(#(True, [], True))
          |> or_fail_with("the adapter should be in the moved folder")
        },
      ),
      it(
        "context x, with docs = \"30-specifications/33-emrys\", templates = \"60-engineering/templates\" and tools = \"60-engineering/tools\" in the table [paths] of emrys.toml: AGENTS.md and each specification file are paths from the root, and the brief, the map and each record start with 30-specifications/33-emrys/",
        fn() {
          cli.run(
            ["context", "x"],
            files([
              #(
                "emrys.toml",
                moved
                  <> "\n[[stacks]]\nname = \"engine\"\nfolder = \"20-applications/app/specs\"\nspec_files = \"*_test.gleam\"\nfeature_id = 'feature(\"{id}\"'\n",
              ),
              map(docs),
              accepted_brief("no"),
              #(docs <> "/records/product/1.md", "Status: accepted\n"),
              #(docs <> "/records/engine/1.md", "Status: accepted\n"),
              #(docs <> "/records/features/a/1.md", "Status: accepted\n"),
              #("20-applications/app/specs/a_test.gleam", "feature(\"a\", [])"),
            ]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "# Read these files for 30-specifications/33-emrys/briefs/x.md. Do not read other records or deleted briefs.\nAGENTS.md\n30-specifications/33-emrys/briefs/x.md\n30-specifications/33-emrys/feature-map.yml\n30-specifications/33-emrys/records/product/1.md\n30-specifications/33-emrys/records/engine/1.md\n30-specifications/33-emrys/records/features/a/1.md\n# Specifications that carry the feature id \"a\":\n20-applications/app/specs/a_test.gleam",
          )
          |> or_fail_with("each line should be a path from the root")
        },
      ),
      it(
        "record new engine a-reason, with docs = \"30-specifications/33-emrys\", templates = \"60-engineering/templates\" and tools = \"60-engineering/tools\" in the table [paths] of emrys.toml: creates 30-specifications/33-emrys/records/engine/0001-a-reason.md from the template 60-engineering/templates/record.md",
        fn() {
          cli.run(
            ["record", "new", "engine", "a-reason"],
            files_to_write(
              [
                #("emrys.toml", moved <> two_stacks),
                map(docs),
                #(
                  "60-engineering/templates/record.md",
                  "# 0000. <title>\n\nStatus: proposed\nDate: <YYYY-MM-DD>\nLevel: <level>\nFeature: <id>\nSuperseded by:\n",
                ),
              ],
              "30-specifications/33-emrys/records/engine/0001-a-reason.md",
              "# 0001. <title>\n\nStatus: proposed\nDate: 2026-12-02\nLevel: engine\nSuperseded by:\n",
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "ok    created 30-specifications/33-emrys/records/engine/0001-a-reason.md\n",
          )
          |> or_fail_with("the record should be in the moved folder")
        },
      ),
      it(
        "brief advance x --by \"Ana Ruiz\", for an accepted brief x with docs = \"30-specifications/33-emrys\" in the table [paths] of emrys.toml and the changed stub 20-applications/app/specs/x_test.gleam: the commit of specified holds the brief and the stub, \"(2 file(s))\"",
        fn() {
          to_specified("no", "")
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "ok    30-specifications/33-emrys/briefs/x.md: accepted -> specified\nok    committed on plan/x: \"Brief x: specified (decided by Ana Ruiz)\" (2 file(s))\n",
          )
          |> or_fail_with("the commit should hold the brief and the stub")
        },
      ),
      it(
        "brief advance x --by \"Ana Ruiz\", for an accepted brief x with \"Architecture: yes\", with docs = \"30-specifications/33-emrys\" in the table [paths] of emrys.toml and the new proposed record 30-specifications/33-emrys/records/engine/0002-another.md: stops before specified, and names that record and the architect",
        fn() {
          to_specified(
            "yes",
            "30-specifications/33-emrys/records/engine/0002-another.md",
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> contain_string(
            "30-specifications/33-emrys/records/engine/0002-another.md has the status proposed. The architect accepts it before \"specified\": the code is built on it.",
          )
          |> or_fail_with("the record should wait for the architect")
        },
      ),
      it(
        "brief new x a, with only docs = \"30-specifications/33-emrys\" in the table [paths]: creates 30-specifications/33-emrys/briefs/x.md from the template templates/brief.md at the root",
        fn() {
          cli.run(
            ["brief", "new", "x", "a"],
            files_to_write(
              [
                #("emrys.toml", only_docs),
                map(docs),
                #("templates/brief.md", brief_template),
              ],
              "30-specifications/33-emrys/briefs/x.md",
              "# Brief\n\nStatus: draft\nFeature: a\nOpened: 2026-12-02\n",
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> contain_string(
            "ok    created 30-specifications/33-emrys/briefs/x.md\n",
          )
          |> or_fail_with("the template should be read at the root")
        },
      ),
      it(
        "map check, with an emrys.toml that has no table [paths]: answers \"ok    docs/feature-map.yml (1 features, 0 now)\", as before",
        fn() {
          cli.run(
            ["map", "check"],
            files([#("emrys.toml", "now_limit = 3\n"), map("docs")]),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal("ok    docs/feature-map.yml (1 features, 0 now)")
          |> or_fail_with("the folders should be at the root")
        },
      ),
      it(
        "check, with docs = \"../other\" in the table [paths]: gives the fault \"emrys.toml: paths.docs is \"../other\". Write a folder of this repository, as a path from the root.\", with exit code 1",
        fn() {
          checked("[paths]\ndocs = \"../other\"\n")
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> contain_string(
            "FAIL  emrys.toml: paths.docs is \"../other\". Write a folder of this repository, as a path from the root.\n",
          )
          |> or_fail_with("the check should name the wrong folder")
        },
      ),
      it(
        "check, with doc = \"a\" in the table [paths]: gives the fault \"emrys.toml: \"paths.doc\" is not a setting of emrys.\", with exit code 1",
        fn() {
          checked("[paths]\ndoc = \"a\"\n")
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> contain_string(
            "FAIL  emrys.toml: \"paths.doc\" is not a setting of emrys.\n",
          )
          |> or_fail_with("the check should name the unknown setting")
        },
      ),
      it(
        "ready, with docs = \"30-specifications/33-emrys\" in the table [paths] of emrys.toml, when that folder has no map: the todo line names 30-specifications/33-emrys/feature-map.yml",
        fn() {
          cli.run(
            ["ready"],
            Files(
              ..files([
                #("/home/person/.config/emrys/role", "product-owner\n"),
                #("emrys.toml", only_docs),
                #("templates/brief.md", "t"),
                #("templates/discovery.md", "t"),
              ]),
              git: fn(_) { Ok("") },
            ),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> contain_string(
            "todo  This folder has no 30-specifications/33-emrys/feature-map.yml, so it is not the root of a repository of emrys.",
          )
          |> or_fail_with("ready should name the map of the moved folder")
        },
      ),
    ]),
  )
}

/// emrys check, on a repository with this emrys.toml and a map at the root,
/// where git answers nothing.
fn checked(toml: String) -> cli.Outcome {
  cli.run(
    ["check"],
    Files(..files([#("emrys.toml", toml), map("docs")]), git: fn(_) { Ok("") }),
  )
}
