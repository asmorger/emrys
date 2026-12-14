import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/feature_work
import emrys/new_brief
import emrys/settings
import emrys/specification
import emrys/stacks
import gleam/list
import support/files.{files}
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
              "ENGINE_DIR=e\nCLIENT_DIR=c\nENGINE_FEATURE_ID='E({id}'\nCLIENT_FEATURE_ID='C({id}'\n",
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
          specification.places(settings.parse(""))
          |> list.map(fn(place) { place.form })
          |> should
          |> be_equal(["feature(\"{id}\"", "feature(\"{id}\""])
          |> or_fail_with("the form of this repository")
        },
      ),
      it(
        "no list of stacks: the stacks are engine and client, and the settings do not list them",
        fn() {
          #(
            stacks.names(settings.parse("")),
            stacks.listed(settings.parse("")),
            stacks.listed(settings.parse("STACKS=\n")),
          )
          |> should
          |> be_equal(#(["engine", "client"], False, False))
          |> or_fail_with("the stacks of today")
        },
      ),
      it(
        "a stack with a hyphen, web-app: its settings are WEB_APP_ADAPTER and the others in capitals with an underscore",
        fn() {
          stacks.setting("web-app", "ADAPTER")
          |> should
          |> be_equal("WEB_APP_ADAPTER")
          |> or_fail_with("capitals and an underscore")
        },
      ),
      it(
        "a stack with no settings but its name: its folder is its name, its pattern is a star, and its form is the form of this repository",
        fn() {
          stacks.all(settings.parse("STACKS=go\n"))
          |> should
          |> be_equal([
            stacks.Stack("go", "go", "*", stacks.default_form, [], [], "."),
          ])
          |> or_fail_with("the defaults of a named stack")
        },
      ),
      it(
        "no TESTS_STACK: the page of the tests comes from the first stack, engine here",
        fn() {
          #(
            stacks.tests_stack(settings.parse("")),
            stacks.tests_stack(settings.parse("STACKS='b a'\n")),
          )
          |> should
          |> be_equal(#("engine", "b"))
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
            settings.parse(""),
          )
          |> should
          |> be_equal(["engine"])
          |> or_fail_with("the case of the name is ignored")
        },
      ),
      it(
        "a list of stacks and CONTRACT_COMPARE=yes: brief new writes the Contract line after the stacks",
        fn() {
          new_brief.new(
            files([
              #("tools/settings.env", "STACKS=go\nCONTRACT_COMPARE=yes\n"),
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
