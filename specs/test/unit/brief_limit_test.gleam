import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief_limit.{CannotStart, OnlyAbove, Within}
import emrys/feature_map.{Built, Dropped, Later, Next, Now, Other, Shipped}
import emrys/settings
import emrys/starting_files
import gleam/list
import gleam/option.{None, Some}
import gleam/string
import support/files.{files}
import support/spec.{feature}

pub fn tests() {
  let briefs = [
    #("a.md", "specified"),
    #("b.md", "accepted"),
    #("c.md", "draft"),
  ]
  describe(
    "the limit of the briefs",
    feature("briefs-at-their-turn", [
      it(
        "with no limit, and at the limit, the folder is within it; above it, each brief that is not specified cannot start; above it with specified briefs only, nothing stops",
        fn() {
          #(
            brief_limit.verdict(briefs, None),
            brief_limit.verdict(briefs, Some(3)),
            brief_limit.verdict(briefs, Some(2)),
            brief_limit.verdict([#("a.md", "specified")], Some(0)),
          )
          |> should
          |> be_equal(#(
            Within,
            Within,
            CannotStart(["b.md", "c.md"]),
            OnlyAbove,
          ))
          |> or_fail_with("the verdict of the limit")
        },
      ),
      it(
        "a new brief gets a line for a feature at next, later, dropped or an unknown horizon, and none for a feature at now, shipped or built",
        fn() {
          [Now, Shipped, Built, Next, Later, Dropped, Other("soon")]
          |> list.map(fn(horizon) {
            brief_limit.horizon_note("f", horizon) |> option.is_some
          })
          |> should
          |> be_equal([False, False, False, True, True, True, True])
          |> or_fail_with("only work that does not start now is named")
        },
      ),
      it(
        "BRIEF_LIMIT is a number of the settings, with no limit for no value or a value that is not a number, and emrys init writes it with no value",
        fn() {
          let limit = fn(text) {
            settings.read(files([#("tools/settings.env", text)]))
            |> settings.brief_limit
          }
          #(
            limit("BRIEF_LIMIT=4\n"),
            limit(""),
            limit("BRIEF_LIMIT=many\n"),
            string.contains(starting_files.settings, "\n# BRIEF_LIMIT=\n"),
          )
          |> should
          |> be_equal(#(Some(4), None, None, True))
          |> or_fail_with("the setting of the limit")
        },
      ),
    ]),
  )
}
