import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import gleam/list
import support/outcome.{be_a_report, be_an_answer, have_exit_code}
import support/ready.{complete, content, good, settings, with_programs}
import support/spec.{feature}

pub fn tests() {
  describe(
    "The conditions of a repository",
    feature("ready", [
      it(
        "gives \"ok\" for each condition and says that the repository is ready, when all conditions are complete and the gate passes",
        fn() {
          cli.run(["ready"], complete(content(good, settings), Ok("")))
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "The repository\nok    git is installed\nok    git repository\nok    branch main exists\nThe specifications\nok    1 specification file(s) in specs/test/core and specs/test/command\nThe adapters\nok    the engine adapter runs\nok    the client adapter runs\nThe records\nok    1 record(s) in docs/records/engine\nok    a record in docs/records/engine gives the form of a feature id and of a pending specification\nok    1 record(s) in docs/records/client\nok    a record in docs/records/client gives the form of a feature id and of a pending specification\nThe architecture model\nok    1 file(s) in docs/architecture\nThe gate\nok    g all passes\n\nThe repository is ready. What can start now: emrys map next",
          )
          |> or_fail_with("all should be complete")
        },
      ),
      it(
        "says that emrys.toml has no adapter for the stack engine, with the count of 1 item to do and exit code 1, and does not run the gate",
        fn() {
          cli.run(
            ["ready"],
            with_programs(
              content(
                good,
                "gate = 'g all'\n\n[[stacks]]\nname = 'engine'\n\n[[stacks]]\nname = 'client'\nadapter = 'c'\n",
              ),
              [
                #("c results none", Ok("")),
              ],
            ),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "The repository\nok    git is installed\nok    git repository\nok    branch main exists\nThe specifications\nok    1 specification file(s) in specs/test/core and specs/test/command\nThe adapters\ntodo  emrys.toml has no adapter for the stack engine.\nok    the client adapter runs\nThe records\nok    1 record(s) in docs/records/engine\nok    a record in docs/records/engine gives the form of a feature id and of a pending specification\nok    1 record(s) in docs/records/client\nok    a record in docs/records/client gives the form of a feature id and of a pending specification\nThe architecture model\nok    1 file(s) in docs/architecture\nThe gate\n      The gate is not run until the items above are complete.\n\n1 item(s) to do.",
          )
          |> or_fail_with("the adapter should be to do")
        },
      ),
      it(
        "warns that docs/records/engine/1.md has the status proposed, and the repository is ready",
        fn() {
          cli.run(
            ["ready"],
            complete(
              content(
                "Status: proposed\n\nA feature id. A stub is pending.\n",
                settings,
              ),
              Ok(""),
            ),
          )
          |> should
          |> have_exit_code(0)
          |> be_an_answer()
          |> be_equal(
            "The repository\nok    git is installed\nok    git repository\nok    branch main exists\nThe specifications\nok    1 specification file(s) in specs/test/core and specs/test/command\nThe adapters\nok    the engine adapter runs\nok    the client adapter runs\nThe records\nok    1 record(s) in docs/records/engine\nok    a record in docs/records/engine gives the form of a feature id and of a pending specification\nwarn  docs/records/engine/1.md has the status proposed. The architect accepts it.\nok    1 record(s) in docs/records/client\nok    a record in docs/records/client gives the form of a feature id and of a pending specification\nThe architecture model\nok    1 file(s) in docs/architecture\nThe gate\nok    g all passes\n\nThe repository is ready. What can start now: emrys map next",
          )
          |> or_fail_with("a proposed record should be a warning")
        },
      ),
      it("says that the gate fails, with its command and exit code 1", fn() {
        cli.run(["ready"], complete(content(good, settings), Error(Nil)))
        |> should
        |> have_exit_code(1)
        |> be_a_report()
        |> be_equal(
          "The repository\nok    git is installed\nok    git repository\nok    branch main exists\nThe specifications\nok    1 specification file(s) in specs/test/core and specs/test/command\nThe adapters\nok    the engine adapter runs\nok    the client adapter runs\nThe records\nok    1 record(s) in docs/records/engine\nok    a record in docs/records/engine gives the form of a feature id and of a pending specification\nok    1 record(s) in docs/records/client\nok    a record in docs/records/client gives the form of a feature id and of a pending specification\nThe architecture model\nok    1 file(s) in docs/architecture\nThe gate\ntodo  g all fails. Run it and correct the faults.\n\n1 item(s) to do.",
        )
        |> or_fail_with("the gate should be to do")
      }),
      it(
        "says that docs/architecture has no file of the architecture model, with the count of 1 item to do and exit code 1, and does not run the gate, for a repository with no folder docs/architecture",
        fn() {
          cli.run(
            ["ready"],
            with_programs(without_model(content(good, settings)), [
              #("e results none", Ok("")),
              #("c results none", Ok("")),
            ]),
          )
          |> should
          |> have_exit_code(1)
          |> be_a_report()
          |> be_equal(
            "The repository\nok    git is installed\nok    git repository\nok    branch main exists\nThe specifications\nok    1 specification file(s) in specs/test/core and specs/test/command\nThe adapters\nok    the engine adapter runs\nok    the client adapter runs\nThe records\nok    1 record(s) in docs/records/engine\nok    a record in docs/records/engine gives the form of a feature id and of a pending specification\nok    1 record(s) in docs/records/client\nok    a record in docs/records/client gives the form of a feature id and of a pending specification\nThe architecture model\ntodo  docs/architecture has no file of the architecture model. Write the model, or set model_folder in emrys.toml.\nThe gate\n      The gate is not run until the items above are complete.\n\n1 item(s) to do.",
          )
          |> or_fail_with("the model should be to do")
        },
      ),
    ]),
  )
}

fn without_model(content: List(#(String, String))) -> List(#(String, String)) {
  list.filter(content, fn(file) { file.0 != "docs/architecture/model.c4" })
}
