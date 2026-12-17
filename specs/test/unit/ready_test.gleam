import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Answer, Refusal, Report}
import emrys/files.{Files}
import emrys/settings as emrys_settings
import gleam/list
import gleam/string
import support/files.{files} as _
import support/ready.{complete, content, good, settings, with_programs}

pub fn tests() {
  describe("ready", [
    it("a word too many", fn() {
      cli.run(["ready", "x"], files([]))
      |> should
      |> be_equal(Refusal("Use: emrys ready"))
      |> or_fail_with("a word too many")
    }),
    it("no gate", fn() {
      cli.run(
        ["ready"],
        with_programs(
          content(
            good,
            "[[stacks]]\nname = 'engine'\nadapter = 'e'\n\n[[stacks]]\nname = 'client'\nadapter = 'c'\n",
          ),
          [
            #("e results none", Ok("")),
            #("c results none", Ok("")),
          ],
        ),
      )
      |> should
      |> be_equal(Report(
        "The repository\nok    git is installed\nok    git repository\nok    branch main exists\nThe specifications\nok    1 specification file(s) in specs/test/core and specs/test/command\nThe adapters\nok    the engine adapter runs\nok    the client adapter runs\nThe records\nok    1 record(s) in docs/records/engine\nok    a record in docs/records/engine gives the form of a feature id and of a pending specification\nok    1 record(s) in docs/records/client\nok    a record in docs/records/client gives the form of a feature id and of a pending specification\nThe architecture model\nok    1 file(s) in docs/architecture\nThe gate\ntodo  emrys.toml has no gate.\n\n1 item(s) to do.",
      ))
      |> or_fail_with("no gate")
    }),
    it("an adapter that ends with a fault", fn() {
      cli.run(
        ["ready"],
        with_programs(content(good, settings), [
          #("e results none", Error(Nil)),
          #("c results none", Ok("")),
        ]),
      )
      |> should
      |> be_equal(Report(
        "The repository\nok    git is installed\nok    git repository\nok    branch main exists\nThe specifications\nok    1 specification file(s) in specs/test/core and specs/test/command\nThe adapters\ntodo  e results none did not run.\n      engine names no install command. Set install for the stack engine in emrys.toml.\nok    the client adapter runs\nThe records\nok    1 record(s) in docs/records/engine\nok    a record in docs/records/engine gives the form of a feature id and of a pending specification\nok    1 record(s) in docs/records/client\nok    a record in docs/records/client gives the form of a feature id and of a pending specification\nThe architecture model\nok    1 file(s) in docs/architecture\nThe gate\n      The gate is not run until the items above are complete.\n\n1 item(s) to do.",
      ))
      |> or_fail_with("an adapter that ends with a fault")
    }),
    it("two adapters that end with a fault", fn() {
      cli.run(
        ["ready"],
        with_programs(content(good, settings), [
          #("e results none", Error(Nil)),
          #("c results none", Error(Nil)),
        ]),
      )
      |> should
      |> be_equal(Report(
        "The repository\nok    git is installed\nok    git repository\nok    branch main exists\nThe specifications\nok    1 specification file(s) in specs/test/core and specs/test/command\nThe adapters\ntodo  e results none did not run.\n      engine names no install command. Set install for the stack engine in emrys.toml.\ntodo  c results none did not run.\n      client names no install command. Set install for the stack client in emrys.toml.\nThe records\nok    1 record(s) in docs/records/engine\nok    a record in docs/records/engine gives the form of a feature id and of a pending specification\nok    1 record(s) in docs/records/client\nok    a record in docs/records/client gives the form of a feature id and of a pending specification\nThe architecture model\nok    1 file(s) in docs/architecture\nThe gate\n      The gate is not run until the items above are complete.\n\n2 item(s) to do.",
      ))
      |> or_fail_with("two adapters that end with a fault")
    }),
    it("no git program", fn() {
      cli.run(
        ["ready"],
        Files(..complete(content(good, settings), Ok("")), git: fn(_) {
          Error("not found")
        }),
      )
      |> should
      |> be_equal(Report(
        "The repository\ntodo  git is not on the PATH.\ntodo  This folder is not a git repository. Run: git init -b main\ntodo  No commit on a branch named main.\nThe specifications\nok    1 specification file(s) in specs/test/core and specs/test/command\nThe adapters\nok    the engine adapter runs\nok    the client adapter runs\nThe records\nok    1 record(s) in docs/records/engine\nok    a record in docs/records/engine gives the form of a feature id and of a pending specification\nok    1 record(s) in docs/records/client\nok    a record in docs/records/client gives the form of a feature id and of a pending specification\nThe architecture model\nok    1 file(s) in docs/architecture\nThe gate\n      The gate is not run until the items above are complete.\n\n3 item(s) to do.",
      ))
      |> or_fail_with("no git program")
    }),
    it("git with no main", fn() {
      cli.run(
        ["ready"],
        Files(..complete(content(good, settings), Ok("")), git: fn(words) {
          case words {
            ["rev-parse", "--verify", ..] -> Error("")
            _ -> Ok("")
          }
        }),
      )
      |> should
      |> be_equal(Report(
        "The repository\nok    git is installed\nok    git repository\ntodo  No commit on a branch named main.\nThe specifications\nok    1 specification file(s) in specs/test/core and specs/test/command\nThe adapters\nok    the engine adapter runs\nok    the client adapter runs\nThe records\nok    1 record(s) in docs/records/engine\nok    a record in docs/records/engine gives the form of a feature id and of a pending specification\nok    1 record(s) in docs/records/client\nok    a record in docs/records/client gives the form of a feature id and of a pending specification\nThe architecture model\nok    1 file(s) in docs/architecture\nThe gate\n      The gate is not run until the items above are complete.\n\n1 item(s) to do.",
      ))
      |> or_fail_with("git with no main")
    }),
    it("a record that does not say \"pending\"", fn() {
      cli.run(["ready"], complete(content("A feature id.", settings), Ok("")))
      |> should
      |> be_equal(Report(
        "The repository\nok    git is installed\nok    git repository\nok    branch main exists\nThe specifications\nok    1 specification file(s) in specs/test/core and specs/test/command\nThe adapters\nok    the engine adapter runs\nok    the client adapter runs\nThe records\nok    1 record(s) in docs/records/engine\ntodo  No record in docs/records/engine says how to write a feature id and a pending specification. The skill emrys-specify needs it.\nok    1 record(s) in docs/records/client\nok    a record in docs/records/client gives the form of a feature id and of a pending specification\nThe architecture model\nok    1 file(s) in docs/architecture\nThe gate\n      The gate is not run until the items above are complete.\n\n1 item(s) to do.",
      ))
      |> or_fail_with("a record that does not say \"pending\"")
    }),
    it("two records that say it together", fn() {
      cli.run(
        ["ready"],
        complete(
          [
            #("docs/records/engine/2.md", "a feature id"),
            ..content("a stub is pending", settings)
          ],
          Ok(""),
        ),
      )
      |> should
      |> be_equal(Answer(
        "The repository\nok    git is installed\nok    git repository\nok    branch main exists\nThe specifications\nok    1 specification file(s) in specs/test/core and specs/test/command\nThe adapters\nok    the engine adapter runs\nok    the client adapter runs\nThe records\nok    2 record(s) in docs/records/engine\nok    a record in docs/records/engine gives the form of a feature id and of a pending specification\nok    1 record(s) in docs/records/client\nok    a record in docs/records/client gives the form of a feature id and of a pending specification\nThe architecture model\nok    1 file(s) in docs/architecture\nThe gate\nok    g all passes\n\nThe repository is ready. What can start now: emrys map next",
      ))
      |> or_fail_with("two records that say it together")
    }),
    it("no specification file", fn() {
      cli.run(
        ["ready"],
        complete(list.drop(content(good, settings), 1), Ok("")),
      )
      |> should
      |> be_equal(Report(
        "The repository\nok    git is installed\nok    git repository\nok    branch main exists\nThe specifications\ntodo  No specification file in specs/test/core or specs/test/command.\nThe adapters\nok    the engine adapter runs\nok    the client adapter runs\nThe records\nok    1 record(s) in docs/records/engine\nok    a record in docs/records/engine gives the form of a feature id and of a pending specification\nok    1 record(s) in docs/records/client\nok    a record in docs/records/client gives the form of a feature id and of a pending specification\nThe architecture model\nok    1 file(s) in docs/architecture\nThe gate\n      The gate is not run until the items above are complete.\n\n1 item(s) to do.",
      ))
      |> or_fail_with("no specification file")
    }),
    it("the settings with other folders", fn() {
      cli.run(
        ["ready"],
        complete(
          [
            #("e/a_test.gleam", "f"),
            #("docs/records/engine/1.md", good),
            #("docs/records/client/1.md", good),
            #(
              "emrys.toml",
              settings
                |> string.replace(
                  "name = 'engine'\n",
                  "name = 'engine'\nfolder = 'e'\n",
                )
                |> string.replace(
                  "name = 'client'\n",
                  "name = 'client'\nfolder = 'c'\n",
                ),
            ),
            #("docs/architecture/model.c4", "model {}"),
          ],
          Ok(""),
        ),
      )
      |> should
      |> be_equal(Answer(
        "The repository\nok    git is installed\nok    git repository\nok    branch main exists\nThe specifications\nok    1 specification file(s) in e and c\nThe adapters\nok    the engine adapter runs\nok    the client adapter runs\nThe records\nok    1 record(s) in docs/records/engine\nok    a record in docs/records/engine gives the form of a feature id and of a pending specification\nok    1 record(s) in docs/records/client\nok    a record in docs/records/client gives the form of a feature id and of a pending specification\nThe architecture model\nok    1 file(s) in docs/architecture\nThe gate\nok    g all passes\n\nThe repository is ready. What can start now: emrys map next",
      ))
      |> or_fail_with("the settings with other folders")
    }),
    it("Windows line endings", fn() {
      cli.run(
        ["ready"],
        complete(
          list.map(content(good, settings), fn(file) {
            #(file.0, string.replace(file.1, "\n", "\r\n"))
          }),
          Ok(""),
        ),
      )
      |> should
      |> be_equal(Answer(
        "The repository\nok    git is installed\nok    git repository\nok    branch main exists\nThe specifications\nok    1 specification file(s) in specs/test/core and specs/test/command\nThe adapters\nok    the engine adapter runs\nok    the client adapter runs\nThe records\nok    1 record(s) in docs/records/engine\nok    a record in docs/records/engine gives the form of a feature id and of a pending specification\nok    1 record(s) in docs/records/client\nok    a record in docs/records/client gives the form of a feature id and of a pending specification\nThe architecture model\nok    1 file(s) in docs/architecture\nThe gate\nok    g all passes\n\nThe repository is ready. What can start now: emrys map next",
      ))
      |> or_fail_with("Windows line endings")
    }),
    it("a command in the settings with no value", fn() {
      emrys_settings.gate(emrys_settings.parse(""))
      |> should
      |> be_equal([])
      |> or_fail_with("a command in the settings with no value")
    }),
    it("a command in the settings, with quotes", fn() {
      emrys_settings.gate(emrys_settings.parse("gate = 'a  b'\n"))
      |> should
      |> be_equal(["a", "b"])
      |> or_fail_with("a command in the settings, with quotes")
    }),
  ])
}
