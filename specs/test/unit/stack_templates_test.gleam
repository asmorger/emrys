import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/files
import emrys/settings
import emrys/stack_add.{Add, BadName, FileExists, NoTemplate, StackExists}
import emrys/stack_install
import emrys/stack_templates.{Bobcat, DreamTest, SerenityJs}
import emrys/stacks
import gleam/list
import gleam/result
import gleam/string
import simplifile
import support/files.{files_and_runs} as _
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

fn nothing_exists(_: String) -> Bool {
  False
}

fn plan(text: String, name: String, word: String) -> stack_add.Plan {
  stack_add.plan(text, nothing_exists, name, word, "2026-12-02")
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
              stack_templates.files(template, "api-x", "2026-12-02")
              |> list.append([
                #("settings.env", stack_templates.settings(template, "api-x")),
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
        "a stack web-app from dream_test: its module name has an underscore, its settings are WEB_APP_, and it starts in specs/web-app",
        fn() {
          let paths =
            stack_templates.files(DreamTest, "web-app", "2026-12-02")
            |> list.map(fn(file) { file.0 })
          let env =
            settings.parse(stack_templates.settings(DreamTest, "web-app"))
          #(
            list.contains(paths, "specs/web-app/test/web_app_specs_test.gleam"),
            settings.value(env, "WEB_APP_ROOT"),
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
        "with no STACKS, engine is a stack: it exists. An unknown template is refused before the name",
        fn() {
          #(plan("", "engine", "bobcat"), plan("", "Bad", "jest"))
          |> should
          |> be_equal(#(StackExists("engine"), NoTemplate("jest")))
          |> or_fail_with("the default stacks, and the order of the checks")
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
            "2026-12-02",
          )
          |> should
          |> be_equal(FileExists("specs/api/ExampleSpecs.cs"))
          |> or_fail_with("a file of the team")
        },
      ),
      it(
        "settings with a line STACKS: the line gets the name in its place, and the block has no second line STACKS",
        fn() {
          let assert Add(settings: text, ..) =
            plan("A=1\nSTACKS='engine client'\nB=2\n", "api", "bobcat")
          let lines = string.split(text, "\n")
          #(
            list.take(lines, 4),
            list.count(lines, string.starts_with(_, "STACKS=")),
            list.contains(lines, "API_DIR='specs/api'"),
          )
          |> should
          |> be_equal(#(
            ["A=1", "STACKS='engine client api'", "B=2", ""],
            1,
            True,
          ))
          |> or_fail_with("STACKS in its place")
        },
      ),
      it(
        "no settings file: the settings are the block of the stack, with STACKS after its comments",
        fn() {
          let assert Add(settings: text, ..) = plan("", "web", "serenity-js")
          let lines = string.split(text, "\n")
          #(
            list.first(lines) |> result.map(string.starts_with(_, "# ")),
            list.filter(lines, fn(line) { !string.starts_with(line, "#") })
              |> list.take(2),
          )
          |> should
          |> be_equal(
            #(Ok(True), [
              "STACKS='engine client web'",
              "WEB_DIR='specs/web/specifications'",
            ]),
          )
          |> or_fail_with("the block alone")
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
            files_and_runs([#("tools/settings.env", "STACKS='api'\n")], []),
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
            files_and_runs([#("tools/settings.env", "STACKS='api'\n")], []),
          )
          |> should
          |> be_equal(cli.Report(
            "FAIL  api names no install command. Set API_INSTALL in tools/settings.env.",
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
              [#("tools/settings.env", "STACKS='api'\nAPI_INSTALL='i all'\n")],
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
                  "tools/settings.env",
                  "STACKS='core'\nCORE_ROOT='specs/core'\nCORE_INSTALL='gleam deps download'\n",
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
              "tools/settings.env",
              "STACKS='core'\nCORE_ROOT='specs/core'\nCORE_DIR='specs/core/test'\nCORE_ADAPTER='gleam run'\nGATE='g all'\n",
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
              "tools/settings.env",
              "ENGINE_ADAPTER=e\nCLIENT_ADAPTER=c\nCLIENT_INSTALL='npm ci'\nGATE='g all'\n",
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
        "the stacks of the settings with an install command and a folder: they are read from <NAME>_INSTALL and <NAME>_ROOT",
        fn() {
          stacks.all(settings.parse(
            "STACKS=web\nWEB_INSTALL='npm ci'\nWEB_ROOT=specs/web\n",
          ))
          |> list.map(fn(stack) { #(stack.install, stack.root) })
          |> should
          |> be_equal([#(["npm", "ci"], "specs/web")])
          |> or_fail_with("the install and the folder of a stack")
        },
      ),
      it("the line of a stack's install, with and with no command", fn() {
        let env = settings.parse("STACKS='a b'\nA_INSTALL='x y'\n")
        stacks.all(env)
        |> list.map(stack_install.line(env, _))
        |> should
        |> be_equal([
          "To install the tools of a, run: emrys stack install a (x y)",
          "b names no install command. Set B_INSTALL in tools/settings.env.",
        ])
        |> or_fail_with("the lines of the installs")
      }),
    ]),
  )
}
