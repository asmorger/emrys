import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/files
import gleam/list
import gleam/result
import gleam/string
import support/files.{files_and_runs} as _
import support/init.{Runs, in_new_folder}
import support/ready.{content, good, with_programs}
import support/spec.{feature}

/// The settings of a repository of .NET with the stacks engine and client.
const dotnet_settings =
  "gate = 'g all'\n\n[[stacks]]\nname = 'engine'\nadapter = 'e'\n\n[[stacks]]\nname = 'client'\nadapter = 'c'\n"

/// The files of a repository with the stacks engine and client, ready.
fn repository() -> List(#(String, String)) {
  content(good, dotnet_settings)
}

/// What a person sees, and the exit code.
fn result(outcome: cli.Outcome) -> #(String, Int) {
  #(outcome.text, cli.exit_code(outcome))
}

/// The settings of a stack web from the template serenity-js, with these
/// other lines, and a record of web.
fn web(other: String) -> List(#(String, String)) {
  [
    #("specs/web/specifications/a.spec.ts", "tag: '@a'"),
    #("docs/records/web/1.md", good),
    #(
      "emrys.toml",
      "gate = 'g all'\n\n[[stacks]]\nname = 'web'\nfolder = 'specs/web/specifications'\nadapter = 'node tools/adapters/web.ts'\n"
        <> other,
    ),
    #("docs/architecture/model.c4", "model {}"),
  ]
}

const web_does_not_run =
  "todo  node tools/adapters/web.ts results none did not run.\n"

pub fn tests() {
  describe(
    "The templates of a known stack",
    feature("stack-templates", [
      it(
        "stack new api bobcat, in a repository of .NET with the stacks engine and client: adds a table [[stacks]] for api to emrys.toml, with folder = 'specs/api', spec_files = '*Specs.cs', feature_id = 'Trait(\"feature\", \"{id}\")', adapter = 'dotnet run tools/adapters/api.cs --' and install = 'dotnet run tools/adapters/api.cs -- install', writes tools/adapters/api.cs, the prompt tools/adapters/api.md, the record docs/records/api/0001-bobcat-specifications.md and the stub specs/api/ExampleSpecs.cs, with one ok line for each, then \"Next: give tools/adapters/api.md to an agent, which creates the Bobcat specification project. Then run: emrys ready\", with exit code 0",
        fn() {
          let Runs(outcomes:, files:) =
            in_new_folder(repository(), [["stack", "new", "api", "bobcat"]])
          let settings = list.key_find(files, "emrys.toml") |> result.unwrap("")
          let new =
            list.filter_map(files, fn(file) {
              case list.key_find(repository(), file.0) {
                Ok(_) -> Error(Nil)
                Error(Nil) -> Ok(file.0)
              }
            })
          #(
            list.map(outcomes, result),
            new,
            string.split_once(settings, "[[stacks]]\nname = 'api'\n")
              |> result.map(fn(parts) { parts.1 }),
          )
          |> should
          |> be_equal(#(
            [
              #(
                "ok    wrote docs/records/api/0001-bobcat-specifications.md
ok    wrote specs/api/ExampleSpecs.cs
ok    wrote tools/adapters/api.cs
ok    wrote tools/adapters/api.md
ok    added the stack api to emrys.toml
Next: give tools/adapters/api.md to an agent, which creates the Bobcat specification project. Then run: emrys ready",
                0,
              ),
            ],
            [
              "docs/records/api/0001-bobcat-specifications.md",
              "specs/api/ExampleSpecs.cs",
              "tools/adapters/api.cs",
              "tools/adapters/api.md",
            ],
            Ok(
              "folder = 'specs/api'\nspec_files = '*Specs.cs'\nfeature_id = 'Trait(\"feature\", \"{id}\")'\nadapter = 'dotnet run tools/adapters/api.cs --'\ninstall = 'dotnet run tools/adapters/api.cs -- install'\n",
            ),
          ))
          |> or_fail_with(
            "stack new should write the files and the settings of api",
          )
        },
      ),
      it(
        "stack new api bobcat, then ready before the specification project exists: a todo line says that the api adapter did not run, and the next line names its install command, \"emrys stack install api\", with exit code 1",
        fn() {
          let Runs(files:, ..) =
            in_new_folder(repository(), [["stack", "new", "api", "bobcat"]])
          let outcome =
            cli.run(
              ["ready"],
              with_programs(files, [
                #("e results none", Ok("")),
                #("c results none", Ok("")),
                #(
                  "dotnet run tools/adapters/api.cs -- results none",
                  Error(Nil),
                ),
              ]),
            )
          #(
            string.contains(
              outcome.text,
              "todo  dotnet run tools/adapters/api.cs -- results none did not run.\n      To install the tools of api, run: emrys stack install api (dotnet run tools/adapters/api.cs -- install)\n",
            ),
            cli.exit_code(outcome),
          )
          |> should
          |> be_equal(#(True, 1))
          |> or_fail_with(
            "ready should name the install command below the api adapter",
          )
        },
      ),
      it(
        "stack new api bobcat, when emrys.toml already has the stack api: refused with \"The stack api exists. Choose another name.\", writes no file and does not change the settings, with exit code 1",
        fn() {
          let before = [
            #(
              "emrys.toml",
              "[[stacks]]\nname = 'engine'\n\n[[stacks]]\nname = 'client'\n\n[[stacks]]\nname = 'api'\n",
            ),
          ]
          let Runs(outcomes:, files:) =
            in_new_folder(before, [["stack", "new", "api", "bobcat"]])
          #(list.map(outcomes, result), files)
          |> should
          |> be_equal(#(
            [#("FAIL  The stack api exists. Choose another name.", 1)],
            before,
          ))
          |> or_fail_with("stack new should refuse a stack that exists")
        },
      ),
      it(
        "stack new api jest: refused with \"emrys has no template jest. The templates are bobcat, serenity-js and dream_test. A team can write the adapter of another tool: see the page Test adapters.\", writes no file, with exit code 2",
        fn() {
          let Runs(outcomes:, files:) =
            in_new_folder(repository(), [["stack", "new", "api", "jest"]])
          #(list.map(outcomes, result), files == list.sort(repository(), by))
          |> should
          |> be_equal(#(
            [
              #(
                "emrys has no template jest. The templates are bobcat, serenity-js and dream_test. A team can write the adapter of another tool: see the page Test adapters.",
                2,
              ),
            ],
            True,
          ))
          |> or_fail_with(
            "stack new should refuse a template that it does not know",
          )
        },
      ),
      it(
        "stack new api bobcat, when tools/adapters/api.cs of the team exists: refused with \"tools/adapters/api.cs exists. Move it, or choose another name.\", writes no file, does not change the settings, and the text of tools/adapters/api.cs does not change, with exit code 1",
        fn() {
          let before =
            [#("tools/adapters/api.cs", "// The adapter of the team.\n")]
            |> list.append(repository())
            |> list.sort(by)
          let Runs(outcomes:, files:) =
            in_new_folder(before, [["stack", "new", "api", "bobcat"]])
          #(list.map(outcomes, result), files == before)
          |> should
          |> be_equal(#(
            [
              #(
                "FAIL  tools/adapters/api.cs exists. Move it, or choose another name.",
                1,
              ),
            ],
            True,
          ))
          |> or_fail_with("stack new should never replace a file of the team")
        },
      ),
      it(
        "ready, when the adapter of the Serenity/JS stack web does not run and has install = 'npm run setup': the todo line of the web adapter, then \"To install the tools of web, run: emrys stack install web (npm run setup)\", and it does not start npm, with exit code 1",
        fn() {
          // npm is not among the programs: a run of it fails the test.
          let outcome =
            cli.run(
              ["ready"],
              with_programs(web("install = 'npm run setup'\n"), [
                #("node tools/adapters/web.ts results none", Error(Nil)),
              ]),
            )
          #(
            string.contains(
              outcome.text,
              web_does_not_run
                <> "      To install the tools of web, run: emrys stack install web (npm run setup)\n",
            ),
            cli.exit_code(outcome),
          )
          |> should
          |> be_equal(#(True, 1))
          |> or_fail_with("ready should name the install command of web")
        },
      ),
      it(
        "ready, when the adapter of the Serenity/JS stack web does not run and has no install: the todo line of the web adapter, then \"web names no install command. Set install for the stack web in emrys.toml.\", and it does not guess a command, with exit code 1",
        fn() {
          let outcome =
            cli.run(
              ["ready"],
              with_programs(web(""), [
                #("node tools/adapters/web.ts results none", Error(Nil)),
              ]),
            )
          #(
            string.contains(
              outcome.text,
              web_does_not_run
                <> "      web names no install command. Set install for the stack web in emrys.toml.\n",
            ),
            cli.exit_code(outcome),
          )
          |> should
          |> be_equal(#(True, 1))
          |> or_fail_with("ready should name the setting of the install of web")
        },
      ),
      it(
        "stack install api, when api has install = 'dotnet tool restore' and dotnet is not on this computer: \"dotnet is not on this computer. The install command of api needs it: install it first.\", changes no file, with exit code 1",
        fn() {
          // A write fails the test.
          cli.run(
            ["stack", "install", "api"],
            files_and_runs(
              [
                #(
                  "emrys.toml",
                  "[[stacks]]\nname = 'engine'\n\n[[stacks]]\nname = 'client'\n\n[[stacks]]\nname = 'api'\ninstall = 'dotnet tool restore'\n",
                ),
              ],
              [#("dotnet tool restore", Error(files.NotFound))],
            ),
          )
          |> result
          |> should
          |> be_equal(#(
            "FAIL  dotnet is not on this computer. The install command of api needs it: install it first.",
            1,
          ))
          |> or_fail_with("stack install should say that dotnet is not here")
        },
      ),
    ]),
  )
}

fn by(one: #(String, String), other: #(String, String)) {
  string.compare(one.0, other.0)
}
