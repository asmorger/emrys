import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief
import emrys/cli.{Answer, Refusal, Report}
import emrys/feature_map.{Feature}
import emrys/map_next
import emrys/paths
import gleam/list
import gleam/option
import support/files.{files}

pub fn tests() {
  describe("map next", [
    it("a map that is not YAML gives its fault, with no count", fn() {
      cli.run(
        ["map", "next"],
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
    it("a word after the area is refused", fn() {
      cli.run(["map", "next", "set-up", "extra"], files([]))
      |> should
      |> be_equal(Refusal(
        "\"map next set-up extra\" is not a command of emrys. Run \"emrys help\" to see the commands.",
      ))
      |> or_fail_with("a word after the area is refused")
    }),
    it("a list of \"after\" over several lines counts", fn() {
      cli.run(
        ["map", "next"],
        files([
          #(
            "docs/feature-map.yml",
            "features:\n  - id: a\n    name: A\n    horizon: now\n    after:\n      - b\n",
          ),
        ]),
      )
      |> should
      |> be_equal(Answer("wait   a (A): comes after b, which is not shipped"))
      |> or_fail_with("a list of \"after\" over several lines counts")
    }),
    it("a name with a colon, in quotes", fn() {
      cli.run(
        ["map", "next"],
        files([
          #(
            "docs/feature-map.yml",
            "features:\n  - id: a\n    name: \"A: b\"\n    horizon: now\n",
          ),
        ]),
      )
      |> should
      |> be_equal(Answer(
        "ready  a (A: b): no brief. The Product Owner can start one: emrys brief new <name> a",
      ))
      |> or_fail_with("a name with a colon, in quotes")
    }),
    it("no features and no briefs", fn() {
      lines_of([], [])
      |> should
      |> be_equal([
        "No feature has the horizon \"now\". The Product Owner sets the order in docs/feature-map.yml.",
      ])
      |> or_fail_with("no features and no briefs")
    }),
    it("two briefs of a feature with no queue have no order", fn() {
      lines_of([a()], [
        #("docs/briefs/x.md", "Feature: a"),
        #("docs/briefs/y.md", "Feature: b"),
        #("docs/briefs/z.md", "Feature: a"),
      ])
      |> should
      |> be_equal([
        "wait   a (A): the briefs x and z have no order. The Product Owner decides it. Then: emrys map queue a <names in order>",
      ])
      |> or_fail_with("two briefs of a feature with no queue")
    }),
    it("a brief on Windows", fn() {
      lines_of([a()], [
        #("docs/briefs/x.md", "Status: draft\r\nFeature: a\r\n"),
      ])
      |> should
      |> be_equal([
        "work   a (A): docs/briefs/x.md is \"draft\". Run: emrys brief next x",
      ])
      |> or_fail_with("a brief on Windows")
    }),
  ])
}

fn a() -> feature_map.Feature {
  Feature(
    id: "a",
    name: "A",
    horizon: feature_map.Now,
    after: [],
    area: option.None,
    after_areas: [],
    outcome: option.None,
    queue: [],
    ticket: feature_map.NoTicket,
  )
}

fn lines_of(
  features: List(feature_map.Feature),
  briefs: List(#(String, String)),
) -> List(String) {
  map_next.lines(
    paths.at_root(),
    feature_map.Map([], features),
    list.map(briefs, fn(pair) { brief.parse(pair.0, pair.1) }),
    [],
    fn(_) { brief.NoFeature },
  )
}
