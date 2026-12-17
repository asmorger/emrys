//// The places of the three folders of emrys, from the table "[paths]" of
//// emrys.toml (engine record 0046).

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/paths
import emrys/settings.{Docs, NotAText, NotInTheRepository, Templates, Tools}
import emrys/stack_add
import gleam/list
import gleam/option
import gleam/result
import gleam/string
import simplifile
import support/files.{files}
import support/spec.{feature}

fn of(toml: String) -> paths.Paths {
  paths.of(settings.parse(toml))
}

fn three(places: paths.Paths) -> List(String) {
  [
    paths.docs(places, "briefs"),
    paths.templates(places, "brief.md"),
    paths.tools(places, "adapters/a.mjs"),
  ]
}

pub fn tests() {
  describe(
    "the places of the folders of emrys",
    feature("base-folder", [
      it("with no table, and with the old file: the three at the root", fn() {
        [paths.at_root(), of("now_limit = 3\n"), paths.of(settings.parse(""))]
        |> list.map(three)
        |> list.unique
        |> should
        |> be_equal([
          ["docs/briefs", "templates/brief.md", "tools/adapters/a.mjs"],
        ])
        |> or_fail_with("the folders should be at the root")
      }),
      it("each folder moves alone, and the others stay", fn() {
        [
          of("[paths]\ndocs = \"a/b\"\n"),
          of("[paths]\ntemplates = \"t\"\n"),
          of("[paths]\ntools = \"x/y/z\"\n"),
        ]
        |> list.map(three)
        |> should
        |> be_equal([
          ["a/b/briefs", "templates/brief.md", "tools/adapters/a.mjs"],
          ["docs/briefs", "t/brief.md", "tools/adapters/a.mjs"],
          ["docs/briefs", "templates/brief.md", "x/y/z/adapters/a.mjs"],
        ])
        |> or_fail_with("only the named folder should move")
      }),
      it("a \"/\" at the end, spaces and backslashes: the same folder", fn() {
        [
          of("[paths]\ndocs = \"a/b/\"\n"),
          of("[paths]\ndocs = \" a/b \"\n"),
          of("[paths]\ndocs = 'a\\b'\n"),
        ]
        |> list.map(paths.docs(_, "feature-map.yml"))
        |> list.unique
        |> should
        |> be_equal(["a/b/feature-map.yml"])
        |> or_fail_with("the folder should be a/b")
      }),
      it(
        "a value that is not a folder of the repository: a fault, and the folder at the root",
        fn() {
          ["../other", "/etc", "a/../b", "./a", "", "C:/a", "a//b"]
          |> list.map(fn(value) {
            let env = settings.parse("[paths]\ndocs = '" <> value <> "'\n")
            #(
              settings.faults(env) == [NotInTheRepository("paths.docs", value)],
              settings.moved(env, Docs),
            )
          })
          |> list.unique
          |> should
          |> be_equal([#(True, Error(Nil))])
          |> or_fail_with("each value should be a fault")
        },
      ),
      it("a value that is not a text: a fault of the kind", fn() {
        settings.parse("[paths]\ntools = 3\n")
        |> fn(env) { #(settings.faults(env), settings.moved(env, Tools)) }
        |> should
        |> be_equal(#([NotAText("paths.tools")], Error(Nil)))
        |> or_fail_with("a number should not be a folder")
      }),
      it("paths that is not a table: one fault", fn() {
        settings.parse("paths = \"a\"\n")
        |> settings.faults
        |> list.length
        |> should
        |> be_equal(1)
        |> or_fail_with("paths should be a table")
      }),
      it("a name outside the table [paths] moves no folder", fn() {
        settings.parse("paths_docs = \"a\"\ndocs = \"a\"\n")
        |> settings.moved(Templates)
        |> should
        |> be_equal(Error(Nil))
        |> or_fail_with("only the table [paths] moves a folder")
      }),
      it("the parts of a path below the folder of the documents", fn() {
        let places = of("[paths]\ndocs = \"a/b\"\n")
        [
          paths.below_docs(places, "a/b/records/engine/1.md"),
          paths.below_docs(places, "docs/records/engine/1.md"),
          paths.below_docs(places, "a/bc/records/engine/1.md"),
          paths.below_docs(paths.at_root(), "docs/records/areas/x/1.md"),
        ]
        |> should
        |> be_equal([
          Ok(["records", "engine", "1.md"]),
          Error(Nil),
          Error(Nil),
          Ok(["records", "areas", "x", "1.md"]),
        ])
        |> or_fail_with("only a path of the folder has parts")
      }),
      it("only a moved folder is named, with its place", fn() {
        [
          paths.moved(paths.at_root()),
          paths.moved(of("[paths]\ndocs = \"docs\"\ntools = \"x/tools\"\n")),
        ]
        |> should
        |> be_equal([[], [#("tools", "x/tools")]])
        |> or_fail_with("a folder at the root should not be named")
      }),
      it("a text of a template gets the places of the repository", fn() {
        let text = "run tools/adapters/a.cs, see docs/records/a/1.md and docs/x"
        [
          paths.in_text(paths.at_root(), text),
          paths.in_text(
            of("[paths]\ndocs = \"k/docs\"\ntools = \"e/tools\"\n"),
            text,
          ),
        ]
        |> should
        |> be_equal([
          text,
          "run e/tools/adapters/a.cs, see k/docs/records/a/1.md and docs/x",
        ])
        |> or_fail_with("the paths of the template should move")
      }),
      it(
        "stack new, for each template, with the three folders moved: no file and no setting names a folder at the root",
        fn() {
          let toml =
            "[paths]\ndocs = \"k/d\"\ntemplates = \"e/t\"\ntools = \"e/o\"\n"
          let at_root = fn(text) {
            list.any(["tools/adapters", "docs/records"], fn(name) {
              string.replace(text, "e/o/adapters", "")
              |> string.replace("k/d/records", "")
              |> string.contains(name)
            })
          }
          ["bobcat", "serenity-js", "dream_test"]
          |> list.map(fn(word) {
            let assert stack_add.Add(files:, settings:, next:) =
              stack_add.plan(
                toml,
                fn(_) { False },
                "api",
                word,
                option.None,
                "2026-12-02",
              )
            #(
              list.filter(files, fn(file) { at_root(file.0) || at_root(file.1) })
                |> list.map(fn(file) { file.0 }),
              at_root(settings),
              at_root(next),
              string.contains(settings, "e/o/adapters/api."),
              list.any(files, fn(file) {
                string.starts_with(file.0, "e/o/adapters/api.")
              }),
            )
          })
          |> list.unique
          |> should
          |> be_equal([#([], False, False, True, True)])
          |> or_fail_with("each path of a template should move")
        },
      ),
      it(
        "a text that starts with docs/, templates/ or tools/ in a module of the core: only in paths, init, settings, stack_templates and template_texts",
        fn() {
          let folder = "../app/src/emrys"
          let assert Ok(names) = simplifile.read_directory(folder)
          names
          |> list.filter(fn(name) {
            // The texts of the skills are a copy of other files (engine
            // record 0024).
            string.ends_with(name, ".gleam") && name != "skill_texts.gleam"
          })
          |> list.filter(fn(name) {
            simplifile.read(folder <> "/" <> name)
            |> result.unwrap("")
            |> string.split("\n")
            |> list.filter(fn(line) {
              !string.starts_with(string.trim_start(line), "//")
            })
            |> list.any(fn(line) {
              list.any(["\"docs/", "\"templates/", "\"tools/"], string.contains(
                line,
                _,
              ))
            })
          })
          |> list.sort(string.compare)
          |> should
          |> be_equal([
            "init.gleam", "paths.gleam", "settings.gleam",
            "stack_templates.gleam", "template_texts.gleam",
          ])
          |> or_fail_with(
            "make a path of the three folders with paths.docs, paths.templates or paths.tools (engine record 0046)",
          )
        },
      ),
      it(
        "a wrong folder is a fault only of emrys check: map check reads the folder at the root",
        fn() {
          cli.run(
            ["map", "check"],
            files([
              #("emrys.toml", "[paths]\ndocs = \"../other\"\n"),
              #("docs/feature-map.yml", "features: []\n"),
            ]),
          ).text
          |> should
          |> be_equal("ok    docs/feature-map.yml (0 features, 0 now)")
          |> or_fail_with("the command should read the folder at the root")
        },
      ),
      it(
        "with docs moved and no model_folder, the model is in the folder of the documents",
        fn() {
          let content = fn(toml) {
            files([
              #("emrys.toml", toml),
              #(
                "k/feature-map.yml",
                "features:\n  - id: a\n    name: A\n    horizon: next\n",
              ),
              #("k/architecture/m.c4", "model {}"),
              #("arch/m.c4", "model {}"),
            ])
          }
          [
            cli.run(["context", "a"], content("[paths]\ndocs = \"k\"\n")).text,
            cli.run(
              ["context", "a"],
              content("model_folder = \"arch\"\n\n[paths]\ndocs = \"k\"\n"),
            ).text,
          ]
          |> should
          |> be_equal([
            "# Read these files for the feature \"a\". It has no brief by the name \"a\".\nAGENTS.md\nk/feature-map.yml\n# The architecture model: a change of this feature may change the architecture.\nk/architecture/m.c4\n# Specifications that carry the feature id \"a\":",
            "# Read these files for the feature \"a\". It has no brief by the name \"a\".\nAGENTS.md\nk/feature-map.yml\n# The architecture model: a change of this feature may change the architecture.\narch/m.c4\n# Specifications that carry the feature id \"a\":",
          ])
          |> or_fail_with("the model should follow the folder of the documents")
        },
      ),
    ]),
  )
}
