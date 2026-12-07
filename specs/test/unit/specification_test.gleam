import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli
import emrys/settings
import emrys/specification
import support/files.{files}

pub fn tests() {
  describe("specification", [
    it("x_test.gleam and the pattern *_test.gleam", fn() {
      specification.matches("x_test.gleam", "*_test.gleam")
      |> should
      |> be_equal(True)
      |> or_fail_with("x_test.gleam and the pattern *_test.gleam")
    }),
    it("_test.gleam and the pattern *_test.gleam", fn() {
      specification.matches("_test.gleam", "*_test.gleam")
      |> should
      |> be_equal(True)
      |> or_fail_with("_test.gleam and the pattern *_test.gleam")
    }),
    it("x_test.gleam2 and the pattern *_test.gleam", fn() {
      specification.matches("x_test.gleam2", "*_test.gleam")
      |> should
      |> be_equal(False)
      |> or_fail_with("x_test.gleam2 and the pattern *_test.gleam")
    }),
    it("x.gleam and the pattern *_test.gleam", fn() {
      specification.matches("x.gleam", "*_test.gleam")
      |> should
      |> be_equal(False)
      |> or_fail_with("x.gleam and the pattern *_test.gleam")
    }),
    it("a and the pattern a", fn() {
      specification.matches("a", "a")
      |> should
      |> be_equal(True)
      |> or_fail_with("a and the pattern a")
    }),
    it("b and the pattern a", fn() {
      specification.matches("b", "a")
      |> should
      |> be_equal(False)
      |> or_fail_with("b and the pattern a")
    }),
    it("ab and the pattern a*", fn() {
      specification.matches("ab", "a*")
      |> should
      |> be_equal(True)
      |> or_fail_with("ab and the pattern a*")
    }),
    it("a and the pattern a*", fn() {
      specification.matches("a", "a*")
      |> should
      |> be_equal(True)
      |> or_fail_with("a and the pattern a*")
    }),
    it("ba and the pattern a*", fn() {
      specification.matches("ba", "a*")
      |> should
      |> be_equal(False)
      |> or_fail_with("ba and the pattern a*")
    }),
    it("abc and the pattern a*c", fn() {
      specification.matches("abc", "a*c")
      |> should
      |> be_equal(True)
      |> or_fail_with("abc and the pattern a*c")
    }),
    it("ac and the pattern a*c", fn() {
      specification.matches("ac", "a*c")
      |> should
      |> be_equal(True)
      |> or_fail_with("ac and the pattern a*c")
    }),
    it("a and the pattern a*a", fn() {
      specification.matches("a", "a*a")
      |> should
      |> be_equal(False)
      |> or_fail_with("a and the pattern a*a")
    }),
    it("anything and the pattern *", fn() {
      specification.matches("anything", "*")
      |> should
      |> be_equal(True)
      |> or_fail_with("anything and the pattern *")
    }),
    it(" and the pattern *", fn() {
      specification.matches("", "*")
      |> should
      |> be_equal(True)
      |> or_fail_with(" and the pattern *")
    }),
    it("xaybz and the pattern *a*b*", fn() {
      specification.matches("xaybz", "*a*b*")
      |> should
      |> be_equal(True)
      |> or_fail_with("xaybz and the pattern *a*b*")
    }),
    it("xbyaz and the pattern *a*b*", fn() {
      specification.matches("xbyaz", "*a*b*")
      |> should
      |> be_equal(False)
      |> or_fail_with("xbyaz and the pattern *a*b*")
    }),
    it("ab and the pattern **b", fn() {
      specification.matches("ab", "**b")
      |> should
      |> be_equal(True)
      |> or_fail_with("ab and the pattern **b")
    }),
    it("a value", fn() {
      settings.value(settings.parse("A=x"), "A")
      |> should
      |> be_equal(Ok("x"))
      |> or_fail_with("a value")
    }),
    it("an absent value", fn() {
      settings.value(settings.parse("A=x"), "B")
      |> should
      |> be_equal(Error(Nil))
      |> or_fail_with("an absent value")
    }),
    it("single quotes", fn() {
      settings.value(settings.parse("A='x y'"), "A")
      |> should
      |> be_equal(Ok("x y"))
      |> or_fail_with("single quotes")
    }),
    it("double quotes", fn() {
      settings.value(settings.parse("A=\"x\""), "A")
      |> should
      |> be_equal(Ok("x"))
      |> or_fail_with("double quotes")
    }),
    it("one quote stays", fn() {
      settings.value(settings.parse("A='"), "A")
      |> should
      |> be_equal(Ok("'"))
      |> or_fail_with("one quote stays")
    }),
    it("quotes that differ stay", fn() {
      settings.value(settings.parse("A='x\""), "A")
      |> should
      |> be_equal(Ok("'x\""))
      |> or_fail_with("quotes that differ stay")
    }),
    it("an equals sign in the value", fn() {
      settings.value(settings.parse("A=b=c"), "A")
      |> should
      |> be_equal(Ok("b=c"))
      |> or_fail_with("an equals sign in the value")
    }),
    it("an empty value", fn() {
      settings.value(settings.parse("A="), "A")
      |> should
      |> be_equal(Ok(""))
      |> or_fail_with("an empty value")
    }),
    it("the last value", fn() {
      settings.value(settings.parse("A=x\nA=y"), "A")
      |> should
      |> be_equal(Ok("y"))
      |> or_fail_with("the last value")
    }),
    it("a comment", fn() {
      settings.value(settings.parse("# A=x"), "A")
      |> should
      |> be_equal(Error(Nil))
      |> or_fail_with("a comment")
    }),
    it("node_modules is left out", fn() {
      specification.files(
        [specification.Place("s", "*", specification.default_form)],
        fn(_) { ["s/node_modules/x", "s/y"] },
      )
      |> should
      |> be_equal(["s/y"])
      |> or_fail_with("node_modules is left out")
    }),
    it("the paths are in order, over the places", fn() {
      specification.files(
        [
          specification.Place("b", "*", specification.default_form),
          specification.Place("a", "*", specification.default_form),
        ],
        fn(folder) { [folder <> "/2", folder <> "/1"] },
      )
      |> should
      |> be_equal(["a/1", "a/2", "b/1", "b/2"])
      |> or_fail_with("the paths are in order, over the places")
    }),
    it("no map gives the fault of each file", fn() {
      cli.run(
        ["spec", "check"],
        files([#("specs/test/core/x_test.gleam", "feature(\"a\"")]),
      )
      |> should
      |> be_equal(cli.Report(
        "FAIL  specs/test/core/x_test.gleam carries no feature id of docs/feature-map.yml. Add the id of its feature, in the form that the stack records give.\nok    checked 1 specification files for a feature id\n1 fault(s). Correct them and run the command again.",
      ))
      |> or_fail_with("no map gives the fault of each file")
    }),
  ])
}
