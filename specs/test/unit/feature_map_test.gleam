import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/feature_map.{Feature}
import gleam/option
import gleam/string

pub fn tests() {
  describe("feature_map", [
    it("reads a feature", fn() {
      feature_map.parse(
        "features:\n  - id: a\n    name: A\n    horizon: now\n    after: [b, c]\n",
      )
      |> should
      |> be_equal(
        Ok([
          Feature(
            "a",
            "A",
            feature_map.Now,
            ["b", "c"],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ]),
      )
      |> or_fail_with("reads a feature")
    }),
    it("an id in quotes has no quotes", fn() {
      feature_map.parse(
        "features:\n  - id: \"a\"\n    name: 'A'\n    horizon: now\n",
      )
      |> should
      |> be_equal(
        Ok([
          Feature(
            "a",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ]),
      )
      |> or_fail_with("an id in quotes has no quotes")
    }),
    it("a list of lines is a list", fn() {
      feature_map.parse(
        "features:\n  - id: a\n    name: A\n    horizon: now\n    after:\n      - b\n      - c\n",
      )
      |> should
      |> be_equal(
        Ok([
          Feature(
            "a",
            "A",
            feature_map.Now,
            ["b", "c"],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ]),
      )
      |> or_fail_with("a list of lines is a list")
    }),
    it("ids with commas are a list", fn() {
      feature_map.parse(
        "features:\n  - id: a\n    name: A\n    horizon: now\n    after: b, c\n",
      )
      |> should
      |> be_equal(
        Ok([
          Feature(
            "a",
            "A",
            feature_map.Now,
            ["b", "c"],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ]),
      )
      |> or_fail_with("ids with commas are a list")
    }),
    it("a number keeps its text", fn() {
      feature_map.parse(
        "features:\n  - id: 05\n    name: 1.50\n    horizon: now\n",
      )
      |> should
      |> be_equal(
        Ok([
          Feature(
            "05",
            "1.50",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ]),
      )
      |> or_fail_with("a number keeps its text")
    }),
    it("true and false keep their text", fn() {
      feature_map.parse(
        "features:\n  - id: true\n    name: false\n    horizon: now\n",
      )
      |> should
      |> be_equal(
        Ok([
          Feature(
            "true",
            "false",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ]),
      )
      |> or_fail_with("true and false keep their text")
    }),
    it("an absent value is empty", fn() {
      feature_map.parse("features:\n  - id: a\n")
      |> should
      |> be_equal(
        Ok([
          Feature(
            "a",
            "",
            feature_map.Other(""),
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ]),
      )
      |> or_fail_with("an absent value is empty")
    }),
    it("a null value is empty", fn() {
      feature_map.parse(
        "features:\n  - id: a\n    name:\n    horizon:\n    after:\n",
      )
      |> should
      |> be_equal(
        Ok([
          Feature(
            "a",
            "",
            feature_map.Other(""),
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ]),
      )
      |> or_fail_with("a null value is empty")
    }),
    it("an item with no id: a fault with its number", fn() {
      feature_map.parse("features:\n  - name: A\n")
      |> should
      |> be_equal(Error(
        "docs/feature-map.yml: number 1 of the list \"features\" has no id. Write its line \"id: <id>\".",
      ))
      |> or_fail_with("an item with no id: a fault with its number")
    }),
    it("a comment after a value is dropped", fn() {
      feature_map.parse("features:\n  - id: a # x\n")
      |> should
      |> be_equal(
        Ok([
          Feature(
            "a",
            "",
            feature_map.Other(""),
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ]),
      )
      |> or_fail_with("a comment after a value is dropped")
    }),
    it("an empty text: the map has no list of features", fn() {
      feature_map.parse("")
      |> should
      |> be_equal(Error(
        "docs/feature-map.yml: the map has no list \"features\". Write \"features:\", and below it one item \"- id: <id>\" for each feature. A map with no feature has \"features: []\".",
      ))
      |> or_fail_with("an empty text: the map has no list of features")
    }),
    it("a text with only a comment: the map has no list of features", fn() {
      feature_map.parse("# x\n")
      |> should
      |> be_equal(Error(
        "docs/feature-map.yml: the map has no list \"features\". Write \"features:\", and below it one item \"- id: <id>\" for each feature. A map with no feature has \"features: []\".",
      ))
      |> or_fail_with(
        "a text with only a comment: the map has no list of features",
      )
    }),
    it("an empty list has no feature", fn() {
      feature_map.parse("features: []\n")
      |> should
      |> be_equal(Ok([]))
      |> or_fail_with("an empty list has no feature")
    }),
    it("a number in place of the list: the map has no list of features", fn() {
      feature_map.parse("features: 5\n")
      |> should
      |> be_equal(Error(
        "docs/feature-map.yml: the map has no list \"features\". Write \"features:\", and below it one item \"- id: <id>\" for each feature. A map with no feature has \"features: []\".",
      ))
      |> or_fail_with(
        "a number in place of the list: the map has no list of features",
      )
    }),
    it("items that are not maps: a fault for the first one", fn() {
      feature_map.parse("features: [a, b]\n")
      |> should
      |> be_equal(Error(
        "docs/feature-map.yml: number 1 of the list \"features\" has no id. Write its line \"id: <id>\".",
      ))
      |> or_fail_with("items that are not maps: a fault for the first one")
    }),
    it("Windows line endings", fn() {
      feature_map.parse(
        "features:\r\n  - id: a\r\n    name: A\r\n    horizon: now\r\n",
      )
      |> should
      |> be_equal(
        Ok([
          Feature(
            "a",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ]),
      )
      |> or_fail_with("Windows line endings")
    }),
    it("the order is the order of the map", fn() {
      feature_map.parse("features:\n  - id: b\n  - id: a\n")
      |> should
      |> be_equal(
        Ok([
          Feature(
            "b",
            "",
            feature_map.Other(""),
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
          Feature(
            "a",
            "",
            feature_map.Other(""),
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ]),
      )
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
      faults_of([], 3)
      |> should
      |> be_equal([])
      |> or_fail_with("no feature, no fault")
    }),
    it("a correct feature", fn() {
      faults_of(
        [
          Feature(
            "a",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([])
      |> or_fail_with("a correct feature")
    }),
    it("the id a is correct", fn() {
      faults_of(
        [
          Feature(
            "a",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([])
      |> or_fail_with("the id a is correct")
    }),
    it("the id a-b is correct", fn() {
      faults_of(
        [
          Feature(
            "a-b",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([])
      |> or_fail_with("the id a-b is correct")
    }),
    it("the id a-b-c is correct", fn() {
      faults_of(
        [
          Feature(
            "a-b-c",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([])
      |> or_fail_with("the id a-b-c is correct")
    }),
    it("the id v2 is correct", fn() {
      faults_of(
        [
          Feature(
            "v2",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([])
      |> or_fail_with("the id v2 is correct")
    }),
    it("the id 2 is correct", fn() {
      faults_of(
        [
          Feature(
            "2",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([])
      |> or_fail_with("the id 2 is correct")
    }),
    it("the id a1-b2 is correct", fn() {
      faults_of(
        [
          Feature(
            "a1-b2",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([])
      |> or_fail_with("the id a1-b2 is correct")
    }),
    it(
      "the id none: a fault, because a brief of no feature has that word",
      fn() {
        faults_of(
          [
            Feature(
              "none",
              "N",
              feature_map.Later,
              [],
              option.None,
              [],
              option.None,
              [],
              feature_map.NoTicket,
            ),
          ],
          3,
        )
        |> should
        |> be_equal([
          "docs/feature-map.yml: the id \"none\" is not allowed: \"Feature: none\" in a brief means no feature.",
        ])
        |> or_fail_with("the id none is taken")
      },
    ),
    it("the id A is not correct", fn() {
      faults_of(
        [
          Feature(
            "A",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([
        "docs/feature-map.yml: the id \"A\" must be lower case words with hyphens.",
      ])
      |> or_fail_with("the id A is not correct")
    }),
    it("the id aB is not correct", fn() {
      faults_of(
        [
          Feature(
            "aB",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([
        "docs/feature-map.yml: the id \"aB\" must be lower case words with hyphens.",
      ])
      |> or_fail_with("the id aB is not correct")
    }),
    it("the id a_b is not correct", fn() {
      faults_of(
        [
          Feature(
            "a_b",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([
        "docs/feature-map.yml: the id \"a_b\" must be lower case words with hyphens.",
      ])
      |> or_fail_with("the id a_b is not correct")
    }),
    it("the id a b is not correct", fn() {
      faults_of(
        [
          Feature(
            "a b",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([
        "docs/feature-map.yml: the id \"a b\" must be lower case words with hyphens.",
      ])
      |> or_fail_with("the id a b is not correct")
    }),
    it("the id a.b is not correct", fn() {
      faults_of(
        [
          Feature(
            "a.b",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([
        "docs/feature-map.yml: the id \"a.b\" must be lower case words with hyphens.",
      ])
      |> or_fail_with("the id a.b is not correct")
    }),
    it("the id -a is not correct", fn() {
      faults_of(
        [
          Feature(
            "-a",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([
        "docs/feature-map.yml: the id \"-a\" must be lower case words with hyphens.",
      ])
      |> or_fail_with("the id -a is not correct")
    }),
    it("the id a- is not correct", fn() {
      faults_of(
        [
          Feature(
            "a-",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([
        "docs/feature-map.yml: the id \"a-\" must be lower case words with hyphens.",
      ])
      |> or_fail_with("the id a- is not correct")
    }),
    it("the id a--b is not correct", fn() {
      faults_of(
        [
          Feature(
            "a--b",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([
        "docs/feature-map.yml: the id \"a--b\" must be lower case words with hyphens.",
      ])
      |> or_fail_with("the id a--b is not correct")
    }),
    it("the id - is not correct", fn() {
      faults_of(
        [
          Feature(
            "-",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([
        "docs/feature-map.yml: the id \"-\" must be lower case words with hyphens.",
      ])
      |> or_fail_with("the id - is not correct")
    }),
    it("the id é is not correct", fn() {
      faults_of(
        [
          Feature(
            "é",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([
        "docs/feature-map.yml: the id \"é\" must be lower case words with hyphens.",
      ])
      |> or_fail_with("the id é is not correct")
    }),
    it("the horizon now is correct", fn() {
      faults_of(
        [
          Feature(
            "a",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([])
      |> or_fail_with("the horizon now is correct")
    }),
    it("the horizon next is correct", fn() {
      faults_of(
        [
          Feature(
            "a",
            "A",
            feature_map.Next,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([])
      |> or_fail_with("the horizon next is correct")
    }),
    it("the horizon later is correct", fn() {
      faults_of(
        [
          Feature(
            "a",
            "A",
            feature_map.Later,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([])
      |> or_fail_with("the horizon later is correct")
    }),
    it("the horizon shipped is correct", fn() {
      faults_of(
        [
          Feature(
            "a",
            "A",
            feature_map.Shipped,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([])
      |> or_fail_with("the horizon shipped is correct")
    }),
    it("the horizon dropped is correct", fn() {
      faults_of(
        [
          Feature(
            "a",
            "A",
            feature_map.Dropped,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([])
      |> or_fail_with("the horizon dropped is correct")
    }),
    it("the horizon () is not correct", fn() {
      faults_of(
        [
          Feature(
            "a",
            "A",
            feature_map.Other(""),
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([
        "docs/feature-map.yml: feature \"a\" has the horizon \"\". Use now, next, later, shipped, built, or dropped.",
      ])
      |> or_fail_with("the horizon () is not correct")
    }),
    it("the horizon (Now) is not correct", fn() {
      faults_of(
        [
          Feature(
            "a",
            "A",
            feature_map.Other("Now"),
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([
        "docs/feature-map.yml: feature \"a\" has the horizon \"Now\". Use now, next, later, shipped, built, or dropped.",
      ])
      |> or_fail_with("the horizon (Now) is not correct")
    }),
    it("the horizon (soon) is not correct", fn() {
      faults_of(
        [
          Feature(
            "a",
            "A",
            feature_map.Other("soon"),
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([
        "docs/feature-map.yml: feature \"a\" has the horizon \"soon\". Use now, next, later, shipped, built, or dropped.",
      ])
      |> or_fail_with("the horizon (soon) is not correct")
    }),
    it("the horizon (now ) is not correct", fn() {
      faults_of(
        [
          Feature(
            "a",
            "A",
            feature_map.Other("now "),
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([
        "docs/feature-map.yml: feature \"a\" has the horizon \"now \". Use now, next, later, shipped, built, or dropped.",
      ])
      |> or_fail_with("the horizon (now ) is not correct")
    }),
    it("the horizon (done) is not correct", fn() {
      faults_of(
        [
          Feature(
            "a",
            "A",
            feature_map.Other("done"),
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([
        "docs/feature-map.yml: feature \"a\" has the horizon \"done\". Use now, next, later, shipped, built, or dropped.",
      ])
      |> or_fail_with("the horizon (done) is not correct")
    }),
    it("a feature with no name", fn() {
      faults_of(
        [
          Feature(
            "a",
            "",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal(["docs/feature-map.yml: feature \"a\" has no name."])
      |> or_fail_with("a feature with no name")
    }),
    it("the limit is included", fn() {
      faults_of(
        [
          Feature(
            "a",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
          Feature(
            "b",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        2,
      )
      |> should
      |> be_equal([])
      |> or_fail_with("the limit is included")
    }),
    it("one above the limit", fn() {
      faults_of(
        [
          Feature(
            "a",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
          Feature(
            "b",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
          Feature(
            "c",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        2,
      )
      |> should
      |> be_equal([
        "docs/feature-map.yml: 3 features have the horizon \"now\". The limit is 2 (emrys.toml). Move a feature to \"next\".",
      ])
      |> or_fail_with("one above the limit")
    }),
    it("only now counts for the limit", fn() {
      faults_of(
        [
          Feature(
            "a",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
          Feature(
            "b",
            "A",
            feature_map.Next,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
          Feature(
            "c",
            "A",
            feature_map.Later,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
          Feature(
            "d",
            "A",
            feature_map.Shipped,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        1,
      )
      |> should
      |> be_equal([])
      |> or_fail_with("only now counts for the limit")
    }),
    it("a dependency on itself is not a circle", fn() {
      faults_of(
        [
          Feature(
            "a",
            "A",
            feature_map.Now,
            ["a"],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal(["docs/feature-map.yml: feature \"a\" comes after itself."])
      |> or_fail_with("a dependency on itself is not a circle")
    }),
    it("a dependency that is not in the map is not a circle", fn() {
      faults_of(
        [
          Feature(
            "a",
            "A",
            feature_map.Now,
            ["g"],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([
        "docs/feature-map.yml: feature \"a\" comes after \"g\", which is not in the map.",
      ])
      |> or_fail_with("a dependency that is not in the map is not a circle")
    }),
    it("a long chain is not a circle", fn() {
      faults_of(
        [
          Feature(
            "a0",
            "A",
            feature_map.Next,
            ["a1"],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
          Feature(
            "a1",
            "A",
            feature_map.Next,
            ["a2"],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
          Feature(
            "a2",
            "A",
            feature_map.Next,
            ["a3"],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
          Feature(
            "a3",
            "A",
            feature_map.Next,
            ["a4"],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
          Feature(
            "a4",
            "A",
            feature_map.Next,
            ["a5"],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
          Feature(
            "a5",
            "A",
            feature_map.Next,
            ["a6"],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
          Feature(
            "a6",
            "A",
            feature_map.Next,
            ["a7"],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
          Feature(
            "a7",
            "A",
            feature_map.Next,
            ["a8"],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
          Feature(
            "a8",
            "A",
            feature_map.Next,
            ["a9"],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
          Feature(
            "a9",
            "A",
            feature_map.Next,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([])
      |> or_fail_with("a long chain is not a circle")
    }),
    it("two circles name four features", fn() {
      faults_of(
        [
          Feature(
            "a",
            "A",
            feature_map.Next,
            ["b"],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
          Feature(
            "b",
            "A",
            feature_map.Next,
            ["a"],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
          Feature(
            "c",
            "A",
            feature_map.Next,
            ["d"],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
          Feature(
            "d",
            "A",
            feature_map.Next,
            ["c"],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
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
      faults_of(
        [
          Feature(
            "a",
            "A",
            feature_map.Next,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
          Feature(
            "a",
            "A",
            feature_map.Next,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
          Feature(
            "a",
            "A",
            feature_map.Next,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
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
      faults_of(
        [
          Feature(
            "b",
            "A",
            feature_map.Next,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
          Feature(
            "a",
            "A",
            feature_map.Next,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
          Feature(
            "b",
            "A",
            feature_map.Next,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
          Feature(
            "a",
            "A",
            feature_map.Next,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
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
        Feature(
          "a",
          "A",
          feature_map.Now,
          [],
          option.None,
          [],
          option.None,
          [],
          feature_map.NoTicket,
        ),
        Feature(
          "a",
          "A",
          feature_map.Next,
          [],
          option.None,
          [],
          option.None,
          [],
          feature_map.NoTicket,
        ),
        Feature(
          "b",
          "A",
          feature_map.Now,
          [],
          option.None,
          [],
          option.None,
          [],
          feature_map.NoTicket,
        ),
      ])
      |> should
      |> be_equal(2)
      |> or_fail_with("count_now counts only now")
    }),
    it(
      "reads the areas beside the features, with a limit that can be absent",
      fn() {
        feature_map.parse_map(
          "areas:\n  - id: set-up\n    name: Set up\n    limit: 1\n  - id: run\n    name: Run\nfeatures:\n  - id: a\n    name: A\n    horizon: now\n    area: run\n",
        )
        |> should
        |> be_equal(
          Ok(
            feature_map.Map(
              [
                feature_map.Area(
                  feature_map.AreaId("set-up"),
                  "Set up",
                  feature_map.Limit(1),
                  option.None,
                ),
                feature_map.Area(
                  feature_map.AreaId("run"),
                  "Run",
                  feature_map.NoLimit,
                  option.None,
                ),
              ],
              [
                Feature(
                  "a",
                  "A",
                  feature_map.Now,
                  [],
                  option.Some(feature_map.AreaId("run")),
                  [],
                  option.None,
                  [],
                  feature_map.NoTicket,
                ),
              ],
            ),
          ),
        )
        |> or_fail_with("reads the areas")
      },
    ),
    it("a map with no list areas has no areas", fn() {
      feature_map.parse_map("features:\n  - id: a\n")
      |> should
      |> be_equal(
        Ok(
          feature_map.Map([], [
            Feature(
              "a",
              "",
              feature_map.Other(""),
              [],
              option.None,
              [],
              option.None,
              [],
              feature_map.NoTicket,
            ),
          ]),
        ),
      )
      |> or_fail_with("no areas")
    }),
    it("a map with no areas: a feature with no area is no fault", fn() {
      faults_of(
        [
          Feature(
            "a",
            "A",
            feature_map.Now,
            [],
            option.None,
            [],
            option.None,
            [],
            feature_map.NoTicket,
          ),
        ],
        3,
      )
      |> should
      |> be_equal([])
      |> or_fail_with("no fault")
    }),
    it("an area at its limit is no fault", fn() {
      area_faults(
        [
          feature_map.Area(
            feature_map.AreaId("set-up"),
            "Set up",
            feature_map.Limit(1),
            option.None,
          ),
        ],
        "set-up",
      )
      |> should
      |> be_equal([])
      |> or_fail_with("1 now of a limit of 1")
    }),
    it("a feature that is next does not count in the limit of its area", fn() {
      feature_map.faults(
        feature_map.Map(
          [
            feature_map.Area(
              feature_map.AreaId("set-up"),
              "Set up",
              feature_map.Limit(1),
              option.None,
            ),
          ],
          [
            Feature(
              "a",
              "A",
              feature_map.Now,
              [],
              option.Some(feature_map.AreaId("set-up")),
              [],
              option.None,
              [],
              feature_map.NoTicket,
            ),
            Feature(
              "b",
              "B",
              feature_map.Next,
              [],
              option.Some(feature_map.AreaId("set-up")),
              [],
              option.None,
              [],
              feature_map.NoTicket,
            ),
          ],
        ),
        3,
      )
      |> should
      |> be_equal([])
      |> or_fail_with("only now counts")
    }),
    it(
      "the faults of the areas come after the features and before the limit of the map",
      fn() {
        feature_map.faults(
          feature_map.Map(
            [
              feature_map.Area(
                feature_map.AreaId("set-up"),
                "Set up",
                feature_map.Limit(1),
                option.None,
              ),
            ],
            [
              Feature(
                "a",
                "A",
                feature_map.Now,
                [],
                option.None,
                [],
                option.None,
                [],
                feature_map.NoTicket,
              ),
              Feature(
                "b",
                "B",
                feature_map.Now,
                [],
                option.Some(feature_map.AreaId("set-up")),
                [],
                option.None,
                [],
                feature_map.NoTicket,
              ),
              Feature(
                "c",
                "C",
                feature_map.Now,
                [],
                option.Some(feature_map.AreaId("set-up")),
                [],
                option.None,
                [],
                feature_map.NoTicket,
              ),
            ],
          ),
          2,
        )
        |> should
        |> be_equal([
          "docs/feature-map.yml: feature \"a\" has no area. The map has areas, so each feature names one.",
          "docs/feature-map.yml: 2 features of the area \"Set up\" have the horizon \"now\". The limit of the area is 1. Move a feature to \"next\".",
          "docs/feature-map.yml: 3 features have the horizon \"now\". The limit is 2 (emrys.toml). Move a feature to \"next\".",
        ])
        |> or_fail_with("the order of the faults")
      },
    ),
    it("the name of an area, or its id when the map does not declare it", fn() {
      [
        feature_map.area_name(
          [
            feature_map.Area(
              feature_map.AreaId("set-up"),
              "Set up",
              feature_map.NoLimit,
              option.None,
            ),
          ],
          feature_map.AreaId("set-up"),
        ),
        feature_map.area_name([], feature_map.AreaId("y")),
      ]
      |> should
      |> be_equal(["Set up", "y"])
      |> or_fail_with("the name of an area")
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

fn faults_of(features: List(feature_map.Feature), limit: Int) -> List(String) {
  feature_map.faults(feature_map.Map([], features), limit)
}

/// The faults of a map with these areas and one feature "a", now, in the
/// area "area".
fn area_faults(areas: List(feature_map.Area), area: String) -> List(String) {
  feature_map.faults(
    feature_map.Map(areas, [
      Feature(
        "a",
        "A",
        feature_map.Now,
        [],
        option.Some(feature_map.AreaId(area)),
        [],
        option.None,
        [],
        feature_map.NoTicket,
      ),
    ]),
    3,
  )
}
