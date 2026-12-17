import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief
import emrys/cli
import emrys/feature_work
import emrys/kind
import emrys/new_brief
import emrys/settings
import emrys/specification
import emrys/stacks
import gleam/list
import gleam/result
import gleam/string
import support/brief_text
import support/files.{files, two_stacks}
import support/init
import support/spec.{feature}

pub fn tests() {
  describe(
    "the form of a feature id",
    feature("stacks", [
      it(
        "the form spec.Feature(t, \"{id}\" and a file with spec.Feature(t, \"greet\"): the file carries greet",
        fn() {
          specification.carries(
            "spec.Feature(t, \"greet\")",
            "spec.Feature(t, \"{id}\"",
            "greet",
          )
          |> should
          |> be_equal(True)
          |> or_fail_with("the id in the place of the mark")
        },
      ),
      it(
        "the form spec.Feature(t, \"{id}\" and a file with spec.Feature(t, \"greet\"): the file does not carry gre, because the quote after the mark ends the id",
        fn() {
          specification.carries(
            "spec.Feature(t, \"greet\")",
            "spec.Feature(t, \"{id}\"",
            "gre",
          )
          |> should
          |> be_equal(False)
          |> or_fail_with("the quote after the mark ends the id")
        },
      ),
      it(
        "a form with no mark, Feature: and a space, and a file with Feature: greet: the file carries greet",
        fn() {
          specification.carries("// Feature: greet\n", "Feature: ", "greet")
          |> should
          |> be_equal(True)
          |> or_fail_with("Feature: greet")
        },
      ),
      it(
        "a form with two marks: the first mark is the id, and the second is text",
        fn() {
          specification.carries("a {id} b", "a {id} {id}", "{id} b")
          |> should
          |> be_equal(False)
          |> or_fail_with("only the first mark is the id")
        },
      ),
      it(
        "a form for each stack in the settings: a file has the form of its place, and a file of no place has the form of this repository",
        fn() {
          let places =
            specification.places(settings.parse(
              "[[stacks]]\nname = 'engine'\nfolder = 'e'\nfeature_id = 'E({id}'\n\n[[stacks]]\nname = 'client'\nfolder = 'c'\nfeature_id = 'C({id}'\n",
            ))
          #(
            specification.form_of(places, "e/x_test.gleam"),
            specification.form_of(places, "c/x_test.gleam"),
            specification.form_of(places, "other/x_test.gleam"),
          )
          |> should
          |> be_equal(#("E({id}", "C({id}", specification.default_form))
          |> or_fail_with("each place has its form")
        },
      ),
      it(
        "no form in the settings: each stack has the form of this repository, the word feature, a parenthesis, and the id in quotes",
        fn() {
          specification.places(settings.parse(two_stacks))
          |> list.map(fn(place) { place.form })
          |> should
          |> be_equal(["feature(\"{id}\"", "feature(\"{id}\""])
          |> or_fail_with("the form of this repository")
        },
      ),
      it("no table [[stacks]]: the repository has no stack", fn() {
        stacks.names(settings.parse(""))
        |> should
        |> be_equal([])
        |> or_fail_with("no stack that the settings do not name")
      }),
      it(
        "no stack in the settings: foundation new, stack install, report tests, feature verify and the close of a brief say so, and none of them names engine",
        fn() {
          let content = [
            #(
              "docs/feature-map.yml",
              "features:\n  - id: a\n    name: A\n    horizon: now\n",
            ),
            #("emrys.toml", "now_limit = 3\n"),
            #(
              "docs/briefs/x.md",
              "# Brief: x\n\nStatus: specified\nFeature: a\n\n## Goals\n- g (test: a name)\n",
            ),
          ]
          [
            ["foundation", "new", "go"],
            ["stack", "install", "go"],
            ["report", "tests"],
            ["feature", "verify", "a"],
            ["brief", "close", "x"],
          ]
          |> list.map(fn(words) {
            let init.Runs(outcomes:, ..) = init.in_new_folder(content, [words])
            let assert [outcome] = outcomes
            #(
              string.contains(outcome.text, "emrys.toml names no stack"),
              string.contains(outcome.text, "engine"),
            )
          })
          |> list.unique
          |> should
          |> be_equal([#(True, False)])
          |> or_fail_with("each command should say that there is no stack")
        },
      ),
      it(
        "tables for engine and for client with only their names: each keeps its default folder, specs/test/core and specs/test/command",
        fn() {
          stacks.all(settings.parse(two_stacks))
          |> list.map(fn(stack) { #(stack.name, stack.folder) })
          |> should
          |> be_equal([
            #("engine", "specs/test/core"),
            #("client", "specs/test/command"),
          ])
          |> or_fail_with("the default folder of the two names")
        },
      ),
      it(
        "stack new api bobcat, with tables for engine and for client in the settings: the two tables stay, and api is the third",
        fn() {
          let init.Runs(files: written, ..) =
            init.in_new_folder(
              [
                #("docs/feature-map.yml", "features: []\n"),
                #("emrys.toml", two_stacks),
              ],
              [["stack", "new", "api", "bobcat"]],
            )
          list.key_find(written, "emrys.toml")
          |> result.map(fn(text) { stacks.names(settings.parse(text)) })
          |> should
          |> be_equal(Ok(["engine", "client", "api"]))
          |> or_fail_with("emrys should delete no table")
        },
      ),
      it(
        "settings migrate, with no STACKS line: a setting of engine gives a table for engine and for client, and no setting of them gives no stack",
        fn() {
          ["ENGINE_ADAPTER='node x.mjs'\n", "NOW_LIMIT=2\n"]
          |> list.map(fn(old) {
            settings.to_toml(old)
            |> result.map(fn(text) { stacks.names(settings.parse(text)) })
          })
          |> should
          |> be_equal([Ok(["engine", "client"]), Ok([])])
          |> or_fail_with("the stacks that the old file used")
        },
      ),
      it(
        "an accepted brief with no line Contract: no fault with no contract_compare, and one fault with contract_compare = true",
        fn() {
          let text =
            brief_text.written()
            |> brief_text.at("accepted")
            |> brief_text.text
            |> string.replace("- Contract: no\n", "")
          ["", "contract_compare = true\n\n"]
          |> list.map(fn(start) {
            feature_work.kind(["a"], settings.parse(start <> two_stacks))
            |> kind.faults(brief.parse("docs/briefs/x.md", text))
          })
          |> should
          |> be_equal([
            Ok([]),
            Ok([feature_work.NotYesOrNo("Contract", "Stacks")]),
          ])
          |> or_fail_with("the Contract line only when contracts are compared")
        },
      ),
      it(
        "a stack with no settings but its name: its folder is its name, its pattern is a star, and its form is the form of this repository",
        fn() {
          stacks.all(settings.parse("[[stacks]]\nname = 'go'\n"))
          |> should
          |> be_equal([
            stacks.Stack("go", "go", "*", stacks.default_form, [], [], "."),
          ])
          |> or_fail_with("the defaults of a named stack")
        },
      ),
      it(
        "no tests_stack: the page of the tests comes from the first stack, and from none with no stack",
        fn() {
          #(
            stacks.tests_stack(settings.parse("")),
            stacks.tests_stack(settings.parse(
              "[[stacks]]\nname = 'b'\n\n[[stacks]]\nname = 'a'\n",
            )),
          )
          |> should
          |> be_equal(#(Error(Nil), Ok("b")))
          |> or_fail_with("the first stack")
        },
      ),
      it("a wrong level and a wrong slug: the level is refused first", fn() {
        cli.run(["record", "new", "team", "Bad"], files([]))
        |> should
        |> be_equal(cli.Refusal(
          "\"team\" is not a level of a record here. The levels are product, engine, client, area and feature.",
        ))
        |> or_fail_with("the level first")
      }),
      it(
        "a Stacks line in lower case, - engine: yes: it is the line of engine",
        fn() {
          feature_work.stacks(
            "- engine: yes\n- Client: no\n",
            settings.parse(two_stacks),
          )
          |> should
          |> be_equal(["engine"])
          |> or_fail_with("the case of the name is ignored")
        },
      ),
      it(
        "a list of stacks and contract_compare = true: brief new writes the Contract line after the stacks",
        fn() {
          new_brief.new(
            files([
              #(
                "emrys.toml",
                "contract_compare = true\n\n[[stacks]]\nname = 'go'\n",
              ),
              #("templates/brief.md", "# Brief: x\n\n## Stacks\n- Engine: e\n"),
            ]),
            "x",
            "",
          )
          |> should
          |> be_equal(
            Ok(#(
              "docs/briefs/x.md",
              "# Brief: x\n\n## Stacks\n- go: <yes or no. Which specifications change.>\n- Contract: <yes or no. Which endpoints or types change.>\n",
            )),
          )
          |> or_fail_with("the Contract line when contracts are compared")
        },
      ),
    ]),
  )
}
