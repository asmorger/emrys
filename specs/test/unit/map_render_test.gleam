import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief
import emrys/cli.{Answer, Refusal, Report}
import support/files.{files}

pub fn tests() {
  describe("map render", [
    it("a name in quotes has no quotes", fn() {
      cli.run(
        ["map", "render"],
        files([
          #(
            "docs/feature-map.yml",
            "features:\n  - id: a\n    name: \"A: b\"\n    horizon: now\n",
          ),
        ]),
      )
      |> should
      |> be_equal(Answer(
        "| Feature | Id | Horizon | After | Brief | Records |\n| --- | --- | --- | --- | --- | --- |\n| A: b | a | now | none | none | 0 |",
      ))
      |> or_fail_with("a name in quotes has no quotes")
    }),
    it("a map that is not YAML gives its fault, with no count", fn() {
      cli.run(
        ["map", "render"],
        files([
          #("docs/feature-map.yml", "features:\n  - id: a\n    name: A: b\n"),
        ]),
      )
      |> should
      |> be_equal(Report(
        "FAIL  docs/feature-map.yml: yaml parse error at line 3, column 1: value contains multiple tokens; quote the value if it includes ':' followed by space",
      ))
      |> or_fail_with("a map that is not YAML gives its fault, with no count")
    }),
    it("an extra word is refused", fn() {
      cli.run(["map", "render", "extra"], files([]))
      |> should
      |> be_equal(Refusal(
        "\"map render extra\" is not a command of emrys. Run \"emrys help\" to see the commands.",
      ))
      |> or_fail_with("an extra word is refused")
    }),
    it("the name of a brief", fn() {
      brief.name_of("docs/briefs/a.b.md")
      |> should
      |> be_equal("a.b")
      |> or_fail_with("the name of a brief")
    }),
    it("the last brief of a feature", fn() {
      brief.of_feature(
        [
          brief.parse("x", "Feature: a"),
          brief.parse("y", "Feature: a"),
          brief.parse("z", "Feature: b"),
        ],
        "a",
      )
      |> should
      |> be_equal(Ok(brief.parse("y", "Feature: a")))
      |> or_fail_with("the last brief of a feature")
    }),
    it("no brief of a feature", fn() {
      brief.of_feature([brief.parse("x", "Feature: a")], "b")
      |> should
      |> be_equal(Error(Nil))
      |> or_fail_with("no brief of a feature")
    }),
    it(
      "an area with no feature has no table, and a feature with no area is in a last table No area",
      fn() {
        cli.run(
          ["map", "render"],
          files([
            #(
              "docs/feature-map.yml",
              "areas:\n  - id: set-up\n    name: Set up\n  - id: run\n    name: Run\nfeatures:\n  - id: a\n    name: A\n    horizon: now\n  - id: b\n    name: B\n    horizon: now\n    area: run\n  - id: c\n    name: C\n    horizon: now\n    area: ghost\n",
            ),
            #("docs/briefs/x.md", "Status: draft\nFeature: none\n"),
          ]),
        )
        |> should
        |> be_equal(Answer(
          "## Run\n\n| Feature | Id | Horizon | After | Brief | Records |\n| --- | --- | --- | --- | --- | --- |\n| B | b | now | none | none | 0 |\n\n## No area\n\n| Feature | Id | Horizon | After | Brief | Records |\n| --- | --- | --- | --- | --- | --- |\n| A | a | now | none | none | 0 |\n| C | c | now | none | none | 0 |\n\nMaintenance briefs (Feature: none): x",
        ))
        |> or_fail_with("no area has its table last, and the briefs come after")
      },
    ),
    it("map next names an area that the map does not declare by its id", fn() {
      cli.run(
        ["map", "next"],
        files([
          #(
            "docs/feature-map.yml",
            "areas:\n  - id: run\n    name: Run\nfeatures:\n  - id: a\n    name: A\n    horizon: now\n    area: ghost\n  - id: b\n    name: B\n    horizon: now\n",
          ),
        ]),
      )
      |> should
      |> be_equal(Answer(
        "ready  a (A), in \"ghost\": no brief. The Product Owner can start one: emrys brief new <name> a\nready  b (B): no brief. The Product Owner can start one: emrys brief new <name> b",
      ))
      |> or_fail_with("an area that is not declared shows its id")
    }),
  ])
}
