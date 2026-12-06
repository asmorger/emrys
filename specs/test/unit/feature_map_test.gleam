import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/feature_map.{Feature}
import gleam/string

pub fn tests() {
  describe("feature_map", [
    it("reads a feature", fn() {
      feature_map.parse(
        "features:\n  - id: a\n    name: A\n    horizon: now\n    after: [b, c]\n",
      )
      |> should
      |> be_equal(Ok([Feature("a", "A", "now", ["b", "c"])]))
      |> or_fail_with("reads a feature")
    }),
    it("an id in quotes has no quotes", fn() {
      feature_map.parse(
        "features:\n  - id: \"a\"\n    name: 'A'\n    horizon: now\n",
      )
      |> should
      |> be_equal(Ok([Feature("a", "A", "now", [])]))
      |> or_fail_with("an id in quotes has no quotes")
    }),
    it("a list of lines is a list", fn() {
      feature_map.parse(
        "features:\n  - id: a\n    name: A\n    horizon: now\n    after:\n      - b\n      - c\n",
      )
      |> should
      |> be_equal(Ok([Feature("a", "A", "now", ["b", "c"])]))
      |> or_fail_with("a list of lines is a list")
    }),
    it("ids with commas are a list", fn() {
      feature_map.parse(
        "features:\n  - id: a\n    name: A\n    horizon: now\n    after: b, c\n",
      )
      |> should
      |> be_equal(Ok([Feature("a", "A", "now", ["b", "c"])]))
      |> or_fail_with("ids with commas are a list")
    }),
    it("a number keeps its text", fn() {
      feature_map.parse(
        "features:\n  - id: 05\n    name: 1.50\n    horizon: now\n",
      )
      |> should
      |> be_equal(Ok([Feature("05", "1.50", "now", [])]))
      |> or_fail_with("a number keeps its text")
    }),
    it("true and false keep their text", fn() {
      feature_map.parse(
        "features:\n  - id: true\n    name: false\n    horizon: now\n",
      )
      |> should
      |> be_equal(Ok([Feature("true", "false", "now", [])]))
      |> or_fail_with("true and false keep their text")
    }),
    it("an absent value is empty", fn() {
      feature_map.parse("features:\n  - id: a\n")
      |> should
      |> be_equal(Ok([Feature("a", "", "", [])]))
      |> or_fail_with("an absent value is empty")
    }),
    it("a null value is empty", fn() {
      feature_map.parse(
        "features:\n  - id: a\n    name:\n    horizon:\n    after:\n",
      )
      |> should
      |> be_equal(Ok([Feature("a", "", "", [])]))
      |> or_fail_with("a null value is empty")
    }),
    it("an item with no id is not a feature", fn() {
      feature_map.parse("features:\n  - name: A\n")
      |> should
      |> be_equal(Ok([]))
      |> or_fail_with("an item with no id is not a feature")
    }),
    it("a comment after a value is dropped", fn() {
      feature_map.parse("features:\n  - id: a # x\n")
      |> should
      |> be_equal(Ok([Feature("a", "", "", [])]))
      |> or_fail_with("a comment after a value is dropped")
    }),
    it("an empty text has no feature", fn() {
      feature_map.parse("")
      |> should
      |> be_equal(Ok([]))
      |> or_fail_with("an empty text has no feature")
    }),
    it("a text with only a comment has no feature", fn() {
      feature_map.parse("# x\n")
      |> should
      |> be_equal(Ok([]))
      |> or_fail_with("a text with only a comment has no feature")
    }),
    it("an empty list has no feature", fn() {
      feature_map.parse("features: []\n")
      |> should
      |> be_equal(Ok([]))
      |> or_fail_with("an empty list has no feature")
    }),
    it("no list has no feature", fn() {
      feature_map.parse("features: 5\n")
      |> should
      |> be_equal(Ok([]))
      |> or_fail_with("no list has no feature")
    }),
    it("items that are not maps are no features", fn() {
      feature_map.parse("features: [a, b]\n")
      |> should
      |> be_equal(Ok([]))
      |> or_fail_with("items that are not maps are no features")
    }),
    it("Windows line endings", fn() {
      feature_map.parse(
        "features:\r\n  - id: a\r\n    name: A\r\n    horizon: now\r\n",
      )
      |> should
      |> be_equal(Ok([Feature("a", "A", "now", [])]))
      |> or_fail_with("Windows line endings")
    }),
    it("the order is the order of the map", fn() {
      feature_map.parse("features:\n  - id: b\n  - id: a\n")
      |> should
      |> be_equal(Ok([Feature("b", "", "", []), Feature("a", "", "", [])]))
      |> or_fail_with("the order is the order of the map")
    }),
    it("refuses a list that is not closed", fn() {
      fault_has(
        feature_map.parse("features:\n  - id: [a\n    name: x\n"),
        "line 3, column 9",
      )
      |> should
      |> be_equal(True)
      |> or_fail_with("refuses a list that is not closed")
    }),
    it("refuses a key two times", fn() {
      fault_has(
        feature_map.parse("features:\n  - id: a\n    id: b\n"),
        "duplicate mapping key",
      )
      |> should
      |> be_equal(True)
      |> or_fail_with("refuses a key two times")
    }),
    it("refuses a tab", fn() {
      fault_has(feature_map.parse("features:\n\t- id: a\n"), "line 2, column 1")
      |> should
      |> be_equal(True)
      |> or_fail_with("refuses a tab")
    }),
    it("refuses a colon in a name with no quotes", fn() {
      fault_has(
        feature_map.parse("features:\n  - id: a\n    name: See: the map\n"),
        "line 3",
      )
      |> should
      |> be_equal(True)
      |> or_fail_with("refuses a colon in a name with no quotes")
    }),
    it("no feature, no fault", fn() {
      feature_map.faults([], 3)
      |> should
      |> be_equal([])
      |> or_fail_with("no feature, no fault")
    }),
    it("a correct feature", fn() {
      feature_map.faults([Feature("a", "A", "now", [])], 3)
      |> should
      |> be_equal([])
      |> or_fail_with("a correct feature")
    }),
    it("the id a is correct", fn() {
      feature_map.faults([Feature("a", "A", "now", [])], 3)
      |> should
      |> be_equal([])
      |> or_fail_with("the id a is correct")
    }),
    it("the id a-b is correct", fn() {
      feature_map.faults([Feature("a-b", "A", "now", [])], 3)
      |> should
      |> be_equal([])
      |> or_fail_with("the id a-b is correct")
    }),
    it("the id a-b-c is correct", fn() {
      feature_map.faults([Feature("a-b-c", "A", "now", [])], 3)
      |> should
      |> be_equal([])
      |> or_fail_with("the id a-b-c is correct")
    }),
    it("the id v2 is correct", fn() {
      feature_map.faults([Feature("v2", "A", "now", [])], 3)
      |> should
      |> be_equal([])
      |> or_fail_with("the id v2 is correct")
    }),
    it("the id 2 is correct", fn() {
      feature_map.faults([Feature("2", "A", "now", [])], 3)
      |> should
      |> be_equal([])
      |> or_fail_with("the id 2 is correct")
    }),
    it("the id a1-b2 is correct", fn() {
      feature_map.faults([Feature("a1-b2", "A", "now", [])], 3)
      |> should
      |> be_equal([])
      |> or_fail_with("the id a1-b2 is correct")
    }),
    it("the id A is not correct", fn() {
      feature_map.faults([Feature("A", "A", "now", [])], 3)
      |> should
      |> be_equal([
        "docs/feature-map.yml: the id \"A\" must be lower case words with hyphens.",
      ])
      |> or_fail_with("the id A is not correct")
    }),
    it("the id aB is not correct", fn() {
      feature_map.faults([Feature("aB", "A", "now", [])], 3)
      |> should
      |> be_equal([
        "docs/feature-map.yml: the id \"aB\" must be lower case words with hyphens.",
      ])
      |> or_fail_with("the id aB is not correct")
    }),
    it("the id a_b is not correct", fn() {
      feature_map.faults([Feature("a_b", "A", "now", [])], 3)
      |> should
      |> be_equal([
        "docs/feature-map.yml: the id \"a_b\" must be lower case words with hyphens.",
      ])
      |> or_fail_with("the id a_b is not correct")
    }),
    it("the id a b is not correct", fn() {
      feature_map.faults([Feature("a b", "A", "now", [])], 3)
      |> should
      |> be_equal([
        "docs/feature-map.yml: the id \"a b\" must be lower case words with hyphens.",
      ])
      |> or_fail_with("the id a b is not correct")
    }),
    it("the id a.b is not correct", fn() {
      feature_map.faults([Feature("a.b", "A", "now", [])], 3)
      |> should
      |> be_equal([
        "docs/feature-map.yml: the id \"a.b\" must be lower case words with hyphens.",
      ])
      |> or_fail_with("the id a.b is not correct")
    }),
    it("the id -a is not correct", fn() {
      feature_map.faults([Feature("-a", "A", "now", [])], 3)
      |> should
      |> be_equal([
        "docs/feature-map.yml: the id \"-a\" must be lower case words with hyphens.",
      ])
      |> or_fail_with("the id -a is not correct")
    }),
    it("the id a- is not correct", fn() {
      feature_map.faults([Feature("a-", "A", "now", [])], 3)
      |> should
      |> be_equal([
        "docs/feature-map.yml: the id \"a-\" must be lower case words with hyphens.",
      ])
      |> or_fail_with("the id a- is not correct")
    }),
    it("the id a--b is not correct", fn() {
      feature_map.faults([Feature("a--b", "A", "now", [])], 3)
      |> should
      |> be_equal([
        "docs/feature-map.yml: the id \"a--b\" must be lower case words with hyphens.",
      ])
      |> or_fail_with("the id a--b is not correct")
    }),
    it("the id - is not correct", fn() {
      feature_map.faults([Feature("-", "A", "now", [])], 3)
      |> should
      |> be_equal([
        "docs/feature-map.yml: the id \"-\" must be lower case words with hyphens.",
      ])
      |> or_fail_with("the id - is not correct")
    }),
    it("the id é is not correct", fn() {
      feature_map.faults([Feature("é", "A", "now", [])], 3)
      |> should
      |> be_equal([
        "docs/feature-map.yml: the id \"é\" must be lower case words with hyphens.",
      ])
      |> or_fail_with("the id é is not correct")
    }),
    it("the horizon now is correct", fn() {
      feature_map.faults([Feature("a", "A", "now", [])], 3)
      |> should
      |> be_equal([])
      |> or_fail_with("the horizon now is correct")
    }),
    it("the horizon next is correct", fn() {
      feature_map.faults([Feature("a", "A", "next", [])], 3)
      |> should
      |> be_equal([])
      |> or_fail_with("the horizon next is correct")
    }),
    it("the horizon later is correct", fn() {
      feature_map.faults([Feature("a", "A", "later", [])], 3)
      |> should
      |> be_equal([])
      |> or_fail_with("the horizon later is correct")
    }),
    it("the horizon shipped is correct", fn() {
      feature_map.faults([Feature("a", "A", "shipped", [])], 3)
      |> should
      |> be_equal([])
      |> or_fail_with("the horizon shipped is correct")
    }),
    it("the horizon dropped is correct", fn() {
      feature_map.faults([Feature("a", "A", "dropped", [])], 3)
      |> should
      |> be_equal([])
      |> or_fail_with("the horizon dropped is correct")
    }),
    it("the horizon () is not correct", fn() {
      feature_map.faults([Feature("a", "A", "", [])], 3)
      |> should
      |> be_equal([
        "docs/feature-map.yml: feature \"a\" has the horizon \"\". Use now, next, later, shipped, or dropped.",
      ])
      |> or_fail_with("the horizon () is not correct")
    }),
    it("the horizon (Now) is not correct", fn() {
      feature_map.faults([Feature("a", "A", "Now", [])], 3)
      |> should
      |> be_equal([
        "docs/feature-map.yml: feature \"a\" has the horizon \"Now\". Use now, next, later, shipped, or dropped.",
      ])
      |> or_fail_with("the horizon (Now) is not correct")
    }),
    it("the horizon (soon) is not correct", fn() {
      feature_map.faults([Feature("a", "A", "soon", [])], 3)
      |> should
      |> be_equal([
        "docs/feature-map.yml: feature \"a\" has the horizon \"soon\". Use now, next, later, shipped, or dropped.",
      ])
      |> or_fail_with("the horizon (soon) is not correct")
    }),
    it("the horizon (now ) is not correct", fn() {
      feature_map.faults([Feature("a", "A", "now ", [])], 3)
      |> should
      |> be_equal([
        "docs/feature-map.yml: feature \"a\" has the horizon \"now \". Use now, next, later, shipped, or dropped.",
      ])
      |> or_fail_with("the horizon (now ) is not correct")
    }),
    it("the horizon (done) is not correct", fn() {
      feature_map.faults([Feature("a", "A", "done", [])], 3)
      |> should
      |> be_equal([
        "docs/feature-map.yml: feature \"a\" has the horizon \"done\". Use now, next, later, shipped, or dropped.",
      ])
      |> or_fail_with("the horizon (done) is not correct")
    }),
    it("a feature with no name", fn() {
      feature_map.faults([Feature("a", "", "now", [])], 3)
      |> should
      |> be_equal(["docs/feature-map.yml: feature \"a\" has no name."])
      |> or_fail_with("a feature with no name")
    }),
    it("the limit is included", fn() {
      feature_map.faults(
        [Feature("a", "A", "now", []), Feature("b", "A", "now", [])],
        2,
      )
      |> should
      |> be_equal([])
      |> or_fail_with("the limit is included")
    }),
    it("one above the limit", fn() {
      feature_map.faults(
        [
          Feature("a", "A", "now", []),
          Feature("b", "A", "now", []),
          Feature("c", "A", "now", []),
        ],
        2,
      )
      |> should
      |> be_equal([
        "docs/feature-map.yml: 3 features have the horizon \"now\". The limit is 2 (tools/settings.env). Move a feature to \"next\".",
      ])
      |> or_fail_with("one above the limit")
    }),
    it("only now counts for the limit", fn() {
      feature_map.faults(
        [
          Feature("a", "A", "now", []),
          Feature("b", "A", "next", []),
          Feature("c", "A", "later", []),
          Feature("d", "A", "shipped", []),
        ],
        1,
      )
      |> should
      |> be_equal([])
      |> or_fail_with("only now counts for the limit")
    }),
    it("a dependency on itself is not a circle", fn() {
      feature_map.faults([Feature("a", "A", "now", ["a"])], 3)
      |> should
      |> be_equal(["docs/feature-map.yml: feature \"a\" comes after itself."])
      |> or_fail_with("a dependency on itself is not a circle")
    }),
    it("a dependency that is not in the map is not a circle", fn() {
      feature_map.faults([Feature("a", "A", "now", ["g"])], 3)
      |> should
      |> be_equal([
        "docs/feature-map.yml: feature \"a\" comes after \"g\", which is not in the map.",
      ])
      |> or_fail_with("a dependency that is not in the map is not a circle")
    }),
    it("a long chain is not a circle", fn() {
      feature_map.faults(
        [
          Feature("a0", "A", "next", ["a1"]),
          Feature("a1", "A", "next", ["a2"]),
          Feature("a2", "A", "next", ["a3"]),
          Feature("a3", "A", "next", ["a4"]),
          Feature("a4", "A", "next", ["a5"]),
          Feature("a5", "A", "next", ["a6"]),
          Feature("a6", "A", "next", ["a7"]),
          Feature("a7", "A", "next", ["a8"]),
          Feature("a8", "A", "next", ["a9"]),
          Feature("a9", "A", "next", []),
        ],
        3,
      )
      |> should
      |> be_equal([])
      |> or_fail_with("a long chain is not a circle")
    }),
    it("two circles name four features", fn() {
      feature_map.faults(
        [
          Feature("a", "A", "next", ["b"]),
          Feature("b", "A", "next", ["a"]),
          Feature("c", "A", "next", ["d"]),
          Feature("d", "A", "next", ["c"]),
        ],
        3,
      )
      |> should
      |> be_equal([
        "docs/feature-map.yml: the dependencies of \"a\" make a circle.",
        "docs/feature-map.yml: the dependencies of \"b\" make a circle.",
        "docs/feature-map.yml: the dependencies of \"c\" make a circle.",
        "docs/feature-map.yml: the dependencies of \"d\" make a circle.",
      ])
      |> or_fail_with("two circles name four features")
    }),
    it("a repeated id is named one time", fn() {
      feature_map.faults(
        [
          Feature("a", "A", "next", []),
          Feature("a", "A", "next", []),
          Feature("a", "A", "next", []),
        ],
        3,
      )
      |> should
      |> be_equal([
        "docs/feature-map.yml: the id \"a\" is used two times. Each feature has one id.",
      ])
      |> or_fail_with("a repeated id is named one time")
    }),
    it("repeated ids are in alphabetical order", fn() {
      feature_map.faults(
        [
          Feature("b", "A", "next", []),
          Feature("a", "A", "next", []),
          Feature("b", "A", "next", []),
          Feature("a", "A", "next", []),
        ],
        3,
      )
      |> should
      |> be_equal([
        "docs/feature-map.yml: the id \"a b\" is used two times. Each feature has one id.",
      ])
      |> or_fail_with("repeated ids are in alphabetical order")
    }),
    it("count_now counts only now", fn() {
      feature_map.count_now([
        Feature("a", "A", "now", []),
        Feature("a", "A", "next", []),
        Feature("b", "A", "now", []),
      ])
      |> should
      |> be_equal(2)
      |> or_fail_with("count_now counts only now")
    }),
  ])
}

fn fault_has(result: Result(a, String), text: String) -> Bool {
  case result {
    Ok(_) -> False
    Error(fault) ->
      string.starts_with(fault, "docs/feature-map.yml: ")
      && string.contains(fault, text)
  }
}
