import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/feature_map.{Feature}
import gleam/list
import gleam/option
import support/spec.{feature}

pub fn tests() {
  describe(
    "the form of an area",
    feature("map", [
      it(
        "an area id \"Set_up\", an area id used two times, an area with no name, and a limit of 0, -1, 1.5 or x: a fault for each",
        fn() {
          [
            faults(
              [
                feature_map.Area(
                  feature_map.AreaId("Set_up"),
                  "Set up",
                  feature_map.NoLimit,
                  option.None,
                ),
              ],
              "Set_up",
            ),
            faults(
              [
                feature_map.Area(
                  feature_map.AreaId("set-up"),
                  "Set up",
                  feature_map.NoLimit,
                  option.None,
                ),
                feature_map.Area(
                  feature_map.AreaId("set-up"),
                  "Again",
                  feature_map.NoLimit,
                  option.None,
                ),
              ],
              "set-up",
            ),
            faults(
              [
                feature_map.Area(
                  feature_map.AreaId("set-up"),
                  "",
                  feature_map.NoLimit,
                  option.None,
                ),
              ],
              "set-up",
            ),
            ..list.map(["0", "-1", "1.5", "x"], fn(limit) {
              faults(with_limit(limit), "set-up")
            })
          ]
          |> list.flatten
          |> should
          |> be_equal([
            "docs/feature-map.yml: the area id \"Set_up\" must be lower case words with hyphens.",
            "docs/feature-map.yml: the area id \"set-up\" is used two times. Each area has one id.",
            "docs/feature-map.yml: area \"set-up\" has no name.",
            "docs/feature-map.yml: area \"set-up\" has the limit \"0\". Use a whole number above 0.",
            "docs/feature-map.yml: area \"set-up\" has the limit \"-1\". Use a whole number above 0.",
            "docs/feature-map.yml: area \"set-up\" has the limit \"1.5\". Use a whole number above 0.",
            "docs/feature-map.yml: area \"set-up\" has the limit \"x\". Use a whole number above 0.",
          ])
          |> or_fail_with("each fault of the form of an area")
        },
      ),
    ]),
  )
}

/// The areas of a map with one area "set-up", read with this limit.
fn with_limit(limit: String) -> List(feature_map.Area) {
  let assert Ok(map) =
    feature_map.parse_map(
      "areas:\n  - id: set-up\n    name: Set up\n    limit: "
      <> limit
      <> "\nfeatures: []\n",
    )
  map.areas
}

/// The faults of a map with these areas and one feature "a", now, in this
/// area.
fn faults(areas: List(feature_map.Area), area: String) -> List(String) {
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
