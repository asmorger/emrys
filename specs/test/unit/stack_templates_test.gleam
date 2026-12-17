import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/files
import emrys/paths
import emrys/settings
import emrys/stack_add.{
  Add, BadName, FileExists, NeverRead, NoTemplate, NotInTheRepository,
  QuoteInFolder, StackExists,
}
import emrys/stack_install
import emrys/stack_templates.{Bobcat, DreamTest, New, SerenityJs}
import emrys/stacks
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string
import simplifile
import support/files.{files_and_runs} as _
import support/init
import support/ready.{good, with_programs}
import support/spec.{feature}

/// The files of a template in this repository, by their path from its folder,
/// for the stack api-x on 2026-12-02.
fn template_files(template: String) -> List(#(String, String)) {
  let for_api_x = fn(text) {
    text
    |> string.replace("@@STACK@@", "API_X")
    |> string.replace("@@module@@", "api_x")
    |> string.replace("@@stack@@", "api-x")
    |> string.replace("@@date@@", "2026-12-02")
  }
  let folder = "../templates/stacks/" <> template
  simplifile.get_files(folder)
  |> result.unwrap([])
  |> list.map(fn(path) {
    let assert Ok(text) = simplifile.read(path)
    #(
      for_api_x(string.drop_start(path, string.length(folder) + 1)),
      for_api_x(string.replace(text, "\r\n", "\n")),
    )
  })
  |> list.sort(fn(one, other) { string.compare(one.0, other.0) })
}

/// The plan of the stack web-app in this folder.
fn plan_in(
  text: String,
  folder: Option(String),
  word: String,
) -> stack_add.Plan {
  stack_add.plan(text, nothing_exists, "web-app", word, folder, "2026-12-02")
}

/// Whether check says that a specification with this text carries no feature
/// id, with this map, and the exit code.
fn check_of(map: Option(String), text: String) -> #(Bool, Int) {
  let outcome =
    cli.run(
      ["check"],
      files_and_runs(
        case map {
          Some(map) -> [
            #("docs/feature-map.yml", map),
            #("specs/test/core/a_test.gleam", text),
          ]
          None -> [#("specs/test/core/a_test.gleam", text)]
        },
        [],
      ),
    )
  #(
    string.contains(
      outcome.text,
      "FAIL  specs/test/core/a_test.gleam carries no feature id of",
    ),
    cli.exit_code(outcome),
  )
}

/// A new stack in the folder that it has with no option.
fn at_default(stack: String) -> stack_templates.New {
  New(stack, stack_templates.default_folder(stack))
}

fn nothing_exists(_: String) -> Bool {
  False
}

fn plan(text: String, name: String, word: String) -> stack_add.Plan {
  stack_add.plan(text, nothing_exists, name, word, None, "2026-12-02")
}

pub fn tests() {
  describe(
    "stack new and stack install",
    feature("stack-templates", [
      it(
        "the module of the templates: the same files as templates/stacks/bobcat, serenity-js and dream_test (run node tools/stack-templates after a change)",
        fn() {
          list.map(stack_templates.all, fn(template) {
            let word = stack_templates.word(template)
            let texts =
              stack_templates.files(
                template,
                at_default("api-x"),
                paths.at_root(),
                "2026-12-02",
              )
              |> list.append([
                #(
                  "settings.toml",
                  stack_templates.settings(
                    template,
                    at_default("api-x"),
                    paths.at_root(),
                  ),
                ),
              ])
              |> list.sort(fn(one, other) { string.compare(one.0, other.0) })
            #(word, texts == template_files(word))
          })
          |> should
          |> be_equal([
            #("bobcat", True),
            #("serenity-js", True),
            #("dream_test", True),
          ])
          |> or_fail_with(
            "app/src/emrys/template_texts.gleam should have the files of templates/stacks: run node tools/stack-templates",
          )
        },
      ),
      it("each template word gives its template, and another word none", fn() {
        #(
          list.map(
            ["bobcat", "serenity-js", "dream_test"],
            stack_templates.parse,
          ),
          stack_templates.parse("Bobcat"),
        )
        |> should
        |> be_equal(#([Ok(Bobcat), Ok(SerenityJs), Ok(DreamTest)], Error(Nil)))
        |> or_fail_with("the words of the templates")
      }),
      it(
        "a stack web-app from dream_test: its module name has an underscore, its table has the name web-app, and it starts in specs/web-app",
        fn() {
          let paths =
            stack_templates.files(
              DreamTest,
              at_default("web-app"),
              paths.at_root(),
              "2026-12-02",
            )
            |> list.map(fn(file) { file.0 })
          let env =
            settings.parse(stack_templates.settings(
              DreamTest,
              at_default("web-app"),
              paths.at_root(),
            ))
          #(
            list.contains(paths, "specs/web-app/test/web_app_specs_test.gleam"),
            settings.of_stack(env, "web-app", settings.Root),
          )
          |> should
          |> be_equal(#(True, Ok("specs/web-app")))
          |> or_fail_with("the names of a stack with a hyphen")
        },
      ),
      it(
        "a name with a capital, a first digit, a slash, a space, or the name of another level of a record: refused, before the stacks are read",
        fn() {
          ["Api", "1api", "../api", "a pi", "", "product", "area", "feature"]
          |> list.map(plan("", _, "bobcat"))
          |> should
          |> be_equal([
            BadName("Api"),
            BadName("1api"),
            BadName("../api"),
            BadName("a pi"),
            BadName(""),
            BadName("product"),
            BadName("area"),
            BadName("feature"),
          ])
          |> or_fail_with("the names that a stack cannot have")
        },
      ),
      it(
        "a stack whose name the settings have: it exists. With no table, the name engine is free. An unknown template is refused before the name",
        fn() {
          #(
            plan("[[stacks]]\nname = 'engine'\n", "engine", "bobcat"),
            case plan("", "engine", "bobcat") {
              Add(..) -> True
              _ -> False
            },
            plan("", "Bad", "jest"),
          )
          |> should
          |> be_equal(#(StackExists("engine"), True, NoTemplate("jest")))
          |> or_fail_with("the stacks that exist, and the order of the checks")
        },
      ),
      it(
        "the first file of the template that exists is named, and nothing else is planned",
        fn() {
          stack_add.plan(
            "",
            fn(path) { path == "specs/api/ExampleSpecs.cs" },
            "api",
            "bobcat",
            None,
            "2026-12-02",
          )
          |> should
          |> be_equal(FileExists("specs/api/ExampleSpecs.cs"))
          |> or_fail_with("a file of the team")
        },
      ),
      it(
        "each template with another folder: no path and no text keeps specs/web-app, also with the folders of emrys in another place",
        fn() {
          ["", "[paths]\ndocs = \"k/d\"\ntools = \"e/o\"\n"]
          |> list.flat_map(fn(text) {
            list.map(["bobcat", "serenity-js", "dream_test"], fn(word) {
              let assert Add(files: written, settings: new, ..) =
                plan_in(text, Some("a/tools/adapters/B.Specs"), word)
              let old =
                list.filter([#("emrys.toml", new), ..written], fn(file) {
                  string.contains(file.0 <> file.1, "specs/web-app")
                })
              #(old, string.contains(new, "'a/tools/adapters/B.Specs"))
            })
          })
          |> list.unique
          |> should
          |> be_equal([#([], True)])
          |> or_fail_with("the folder of the person in each place")
        },
      ),
      it(
        "dream_test with another folder: its adapter starts in that folder",
        fn() {
          let assert Add(settings: new, ..) =
            plan_in("", Some("backend/core"), "dream_test")
          let env = settings.parse(new)
          #(
            settings.of_stack(env, "web-app", settings.Root),
            settings.of_stack(env, "web-app", settings.Folder),
          )
          |> should
          |> be_equal(#(
            Ok("backend/core"),
            Ok("backend/core/test/specifications"),
          ))
          |> or_fail_with("root and folder of dream_test")
        },
      ),
      it(
        "a folder with a slash at its end or a backslash is read as a path; an absolute path, an empty one, a quote and a folder that emrys does not read are refused",
        fn() {
          let place = fn(folder) {
            case plan_in("", Some(folder), "bobcat") {
              Add(files: [_, #(path, _), ..], ..) -> Ok(path)
              other -> Error(other)
            }
          }
          list.map(
            ["b/Specs/", "b\\Specs", "/b", "", ".", "it's", "b/node_modules/s"],
            place,
          )
          |> list.map(
            result.map_error(_, fn(refused) {
              case refused {
                NotInTheRepository(_) -> "outside"
                QuoteInFolder(_) -> "quote"
                NeverRead(_, name) -> name
                _ -> "another"
              }
            }),
          )
          |> should
          |> be_equal([
            Ok("b/Specs/ExampleSpecs.cs"),
            Ok("b/Specs/ExampleSpecs.cs"),
            Error("outside"),
            Error("outside"),
            Error("outside"),
            Error("quote"),
            Error("node_modules"),
          ])
          |> or_fail_with("the folders that a project can have")
        },
      ),
      it(
        "check, with no feature in the map: a specification with another id than \"example\" is a fault",
        fn() {
          check_of(Some("features: []\n"), "feature(\"login\", [])")
          |> should
          |> be_equal(#(True, 1))
          |> or_fail_with("only the example waits")
        },
      ),
      it("check, with no map: the example is a fault", fn() {
        check_of(None, "feature(\"example\", [])")
        |> should
        |> be_equal(#(True, 1))
        |> or_fail_with("no map is not an empty map")
      }),
      it("stack new with --folder before the name: the same as after it", fn() {
        let run = fn(words) {
          let init.Runs(files:, ..) = init.in_new_folder([], [words])
          files
        }
        run(["stack", "new", "--folder", "b/s", "api", "bobcat"])
        |> should
        |> be_equal(run(["stack", "new", "api", "bobcat", "--folder", "b/s"]))
        |> or_fail_with("an option can have any place")
      }),
      it(
        "no settings file: the settings are the table of the new stack, with its notes above it",
        fn() {
          let assert Add(settings: text, ..) = plan("", "web", "serenity-js")
          #(
            string.starts_with(text, "# The stack web:"),
            stacks.names(settings.parse(text)),
            settings.faults(settings.parse(text)),
          )
          |> should
          |> be_equal(#(True, ["web"], []))
          |> or_fail_with("only the new stack")
        },
      ),
      it(
        "the record of the template has the date of today, the level of the stack, and the status proposed",
        fn() {
          let assert Add(files: written, ..) = plan("", "api", "bobcat")
          let assert Ok(record) =
            list.key_find(
              written,
              "docs/records/api/0001-bobcat-specifications.md",
            )
          #(
            string.contains(record, "Date: 2026-12-02\n"),
            string.contains(record, "Level: api\n"),
            string.contains(record, "Status: proposed\n"),
          )
          |> should
          |> be_equal(#(True, True, True))
          |> or_fail_with("the fields of the record")
        },
      ),
      it(
        "stack install of a stack that does not exist: a fault that names the stacks, exit code 1",
        fn() {
          cli.run(
            ["stack", "install", "web"],
            files_and_runs([#("emrys.toml", "[[stacks]]\nname = 'api'\n")], []),
          )
          |> should
          |> be_equal(cli.Report(
            "FAIL  The stack web does not exist. The stacks are: api.",
          ))
          |> or_fail_with("a stack that does not exist")
        },
      ),
      it(
        "stack install of a stack with no install command: a fault that names the setting, exit code 1",
        fn() {
          cli.run(
            ["stack", "install", "api"],
            files_and_runs([#("emrys.toml", "[[stacks]]\nname = 'api'\n")], []),
          )
          |> should
          |> be_equal(cli.Report(
            "FAIL  api names no install command. Set install for the stack api in emrys.toml.",
          ))
          |> or_fail_with("a stack with no install command")
        },
      ),
      it(
        "stack install that ends with a fault: names the command, and how to run it again",
        fn() {
          cli.run(
            ["stack", "install", "api"],
            files_and_runs(
              [#("emrys.toml", "[[stacks]]\nname = 'api'\ninstall = 'i all'\n")],
              [#("i all", Error(files.Failed))],
            ),
          )
          |> should
          |> be_equal(cli.Report(
            "FAIL  i all ended with a fault. Read its errors above, correct the fault, and run: emrys stack install api",
          ))
          |> or_fail_with("an install that fails")
        },
      ),
      it(
        "stack install of a stack with a folder: the command starts there, and what it prints comes before the ok line",
        fn() {
          cli.run(
            ["stack", "install", "core"],
            files_and_runs(
              [
                #(
                  "emrys.toml",
                  "[[stacks]]\nname = 'core'\ninstall = 'gleam deps download'\nroot = 'specs/core'\n",
                ),
              ],
              [#("(specs/core) gleam deps download", Ok("Downloaded\r\n"))],
            ),
          )
          |> should
          |> be_equal(cli.Answer(
            "Downloaded\nok    installed the tools of core: gleam deps download",
          ))
          |> or_fail_with("an install in the folder of the stack")
        },
      ),
      it(
        "ready, with a stack whose folder is specs/core: its adapter starts there",
        fn() {
          let content = [
            #("specs/core/test/a_test.gleam", "feature"),
            #("docs/records/core/1.md", good),
            #(
              "emrys.toml",
              "gate = 'g all'\n\n[[stacks]]\nname = 'core'\nfolder = 'specs/core/test'\nadapter = 'gleam run'\nroot = 'specs/core'\n",
            ),
            #("docs/architecture/model.c4", "model {}"),
          ]
          cli.run(
            ["ready"],
            with_programs(content, [
              #("(specs/core) gleam run results none", Ok("")),
              #("g all", Ok("")),
            ]),
          )
          |> cli.exit_code
          |> should
          |> be_equal(0)
          |> or_fail_with("the adapter of core in its folder")
        },
      ),
      it(
        "ready, when the gate fails: a line for each stack that names an install command, and none for a stack with no command",
        fn() {
          let content = [
            #("specs/test/core/a_test.gleam", "feature"),
            #("docs/records/engine/1.md", good),
            #("docs/records/client/1.md", good),
            #(
              "emrys.toml",
              "gate = 'g all'\n\n[[stacks]]\nname = 'engine'\nadapter = 'e'\n\n[[stacks]]\nname = 'client'\nadapter = 'c'\ninstall = 'npm ci'\n",
            ),
            #("docs/architecture/model.c4", "model {}"),
          ]
          let outcome =
            cli.run(
              ["ready"],
              with_programs(content, [
                #("e results none", Ok("")),
                #("c results none", Ok("")),
                #("g all", Error(Nil)),
              ]),
            )
          string.split(outcome.text, "\n")
          |> list.drop_while(fn(line) { line != "The gate" })
          |> should
          |> be_equal([
            "The gate",
            "todo  g all fails. Run it and correct the faults.",
            "      To install the tools of client, run: emrys stack install client (npm ci)",
            "",
            "1 item(s) to do.",
          ])
          |> or_fail_with("the install lines below the gate")
        },
      ),
      it(
        "the stacks of the settings with an install command and a folder: they are read from install and root of its table",
        fn() {
          stacks.all(settings.parse(
            "[[stacks]]\nname = 'web'\ninstall = 'npm ci'\nroot = 'specs/web'\n",
          ))
          |> list.map(fn(stack) { #(stack.install, stack.root) })
          |> should
          |> be_equal([#(["npm", "ci"], "specs/web")])
          |> or_fail_with("the install and the folder of a stack")
        },
      ),
      it("the line of a stack's install, with and with no command", fn() {
        let env =
          settings.parse(
            "[[stacks]]\nname = 'a'\ninstall = 'x y'\n\n[[stacks]]\nname = 'b'\n",
          )
        stacks.all(env)
        |> list.map(stack_install.line)
        |> should
        |> be_equal([
          "To install the tools of a, run: emrys stack install a (x y)",
          "b names no install command. Set install for the stack b in emrys.toml.",
        ])
        |> or_fail_with("the lines of the installs")
      }),
    ]),
  )
}
