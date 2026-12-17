import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/feature_map.{
  AfterItself, AreaLimitNotAllowed, Feature, FeatureHasNoArea, FeatureIdTwice,
  HorizonNotAllowed, InCircle, OverNowLimit,
}
import gleam/option

pub fn tests() {
  describe("the faults of the map, as values", [
    it(
      "a feature after itself, a horizon the map does not allow, and an id two times",
      fn() {
        feature_map.map_faults(
          feature_map.Map([], [
            Feature(
              "a",
              "A",
              feature_map.Other("soon"),
              ["a"],
              option.None,
              [],
              option.None,
              [],
              feature_map.NoTicket,
            ),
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
          3,
        )
        |> should
        |> be_equal([
          FeatureIdTwice(["a"]),
          HorizonNotAllowed("a", "soon"),
          AfterItself("a"),
        ])
        |> or_fail_with("the faults as values")
      },
    ),
    it(
      "two features after each other make a circle each, and the limit counts now",
      fn() {
        feature_map.map_faults(
          feature_map.Map([], [
            Feature(
              "a",
              "A",
              feature_map.Now,
              ["b"],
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
              ["a"],
              option.None,
              [],
              option.None,
              [],
              feature_map.NoTicket,
            ),
          ]),
          1,
        )
        |> should
        |> be_equal([
          OverNowLimit(2, 1, "tools/settings.env"),
          InCircle("a"),
          InCircle("b"),
        ])
        |> or_fail_with("a circle and the limit")
      },
    ),
    it(
      "a map with areas: a feature with no area, and a limit that is not a number",
      fn() {
        feature_map.map_faults(
          feature_map.Map(
            [
              feature_map.Area(
                feature_map.AreaId("run"),
                "Run",
                feature_map.BadLimit("x"),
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
            ],
          ),
          3,
        )
        |> should
        |> be_equal([FeatureHasNoArea("a"), AreaLimitNotAllowed("run", "x")])
        |> or_fail_with("the faults of areas")
      },
    ),
    it("the words of a fault name the map", fn() {
      feature_map.describe_fault(InCircle("a"))
      |> should
      |> be_equal(
        "docs/feature-map.yml: the dependencies of \"a\" make a circle.",
      )
      |> or_fail_with("the words of a fault")
    }),
  ])
}
