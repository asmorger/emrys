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
const dotnet_settings = "ENGINE_ADAPTER=e\nCLIENT_ADAPTER=c\nGATE='g all'\n"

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
      "tools/settings.env",
      "STACKS='web'\nWEB_DIR='specs/web/specifications'\nWEB_ADAPTER='node tools/adapters/web.ts'\nGATE='g all'\n"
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
        "stack new api bobcat, in a repository of .NET with the stacks engine and client: adds api to STACKS, writes API_DIR='specs/api', API_SPEC_FILES='*Specs.cs', API_FEATURE_ID='Trait(\"feature\", \"{id}\")', API_ADAPTER='dotnet run tools/adapters/api.cs --' and API_INSTALL='dotnet run tools/adapters/api.cs -- install' into the settings, writes tools/adapters/api.cs, the prompt tools/adapters/api.md, the record docs/records/api/0001-bobcat-specifications.md and the stub specs/api/ExampleSpecs.cs, with one ok line for each, then \"Next: give tools/adapters/api.md to an agent, which creates the Bobcat specification project. Then run: emrys ready\", with exit code 0",
        fn() {
          let Runs(outcomes:, files:) =
            in_new_folder(repository(), [["stack", "new", "api", "bobcat"]])
          let settings =
            list.key_find(files, "tools/settings.env") |> result.unwrap("")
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
            list.filter(string.split(settings, "\n"), fn(line) {
              string.starts_with(line, "STACKS=")
              || string.starts_with(line, "API_")
            }),
          )
          |> should
          |> be_equal(
            #(
              [
                #(
                  "ok    wrote docs/records/api/0001-bobcat-specifications.md
ok    wrote specs/api/ExampleSpecs.cs
ok    wrote tools/adapters/api.cs
ok    wrote tools/adapters/api.md
ok    added the stack api to tools/settings.env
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
              [
                "STACKS='engine client api'",
                "API_DIR='specs/api'",
                "API_SPEC_FILES='*Specs.cs'",
                "API_FEATURE_ID='Trait(\"feature\", \"{id}\")'",
                "API_ADAPTER='dotnet run tools/adapters/api.cs --'",
                "API_INSTALL='dotnet run tools/adapters/api.cs -- install'",
              ],
            ),
          )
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
        "stack new api bobcat, when STACKS already names api: refused with \"The stack api exists. Choose another name.\", writes no file and does not change the settings, with exit code 1",
        fn() {
          let before = [
            #("tools/settings.env", "STACKS='engine client api'\n"),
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
        "ready, when the adapter of the Serenity/JS stack web does not run and WEB_INSTALL='npm run setup': the todo line of the web adapter, then \"To install the tools of web, run: emrys stack install web (npm run setup)\", and it does not start npm, with exit code 1",
        fn() {
          // npm is not among the programs: a run of it fails the test.
          let outcome =
            cli.run(
              ["ready"],
              with_programs(web("WEB_INSTALL='npm run setup'\n"), [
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
        "ready, when the adapter of the Serenity/JS stack web does not run and the settings have no WEB_INSTALL: the todo line of the web adapter, then \"web names no install command. Set WEB_INSTALL in tools/settings.env.\", and it does not guess a command, with exit code 1",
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
                <> "      web names no install command. Set WEB_INSTALL in tools/settings.env.\n",
            ),
            cli.exit_code(outcome),
          )
          |> should
          |> be_equal(#(True, 1))
          |> or_fail_with("ready should name the setting of the install of web")
        },
      ),
      it(
        "stack install api, when API_INSTALL='dotnet tool restore' and dotnet is not on this computer: \"dotnet is not on this computer. The install command of api needs it: install it first.\", changes no file, with exit code 1",
        fn() {
          // A write fails the test.
          cli.run(
            ["stack", "install", "api"],
            files_and_runs(
              [
                #(
                  "tools/settings.env",
                  "STACKS='engine client api'\nAPI_INSTALL='dotnet tool restore'\n",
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
