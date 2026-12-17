import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief
import emrys/feature_map.{Feature}
import emrys/map_next.{First, NoBrief, NoOrder}
import emrys/map_queue.{
  NamedTwice, NoMap, NotInMap, NotWritten, OnBranchOfBrief, Write,
}
import gleam/list
import gleam/option.{None, Some}
import support/spec.{feature}

const map = "features:\n  - id: a\n    name: A\n    horizon: now\n"

pub fn tests() {
  describe(
    "the queue of a feature, in the text of the map",
    feature("brief-queue", [
      it(
        "a new line comes at the end of the feature, above the empty lines, and the features around it do not change",
        fn() {
          feature_map.with_queue(
            "# The map\nareas:\n  - id: s\n    name: S\n\nfeatures:\n  - id: b\n    name: B\n    horizon: later\n\n  - id: \"a\"\n    name: A\n    horizon: now\n    after: [b]\n\n  - id: c\n    name: C\n    horizon: later\n",
            "a",
            ["y", "z"],
          )
          |> should
          |> be_equal(Ok(
            "# The map\nareas:\n  - id: s\n    name: S\n\nfeatures:\n  - id: b\n    name: B\n    horizon: later\n\n  - id: \"a\"\n    name: A\n    horizon: now\n    after: [b]\n    queue: [y, z]\n\n  - id: c\n    name: C\n    horizon: later\n",
          ))
          |> or_fail_with("the line of the queue, and no other change")
        },
      ),
      it(
        "the line that exists changes in its place, for a list with no indent, and for a last feature with no line ending",
        fn() {
          #(
            feature_map.with_queue(
              "features:\n- id: a\n  queue: [y]\n  name: A\n  horizon: now\n- id: b\n  name: B\n  horizon: later\n",
              "a",
              ["z", "y"],
            ),
            feature_map.with_queue(
              "features:\n  - id: a\n    name: A\n    horizon: now",
              "a",
              ["y"],
            ),
          )
          |> should
          |> be_equal(#(
            Ok(
              "features:\n- id: a\n  queue: [z, y]\n  name: A\n  horizon: now\n- id: b\n  name: B\n  horizon: later\n",
            ),
            Ok(
              "features:\n  - id: a\n    name: A\n    horizon: now\n    queue: [y]",
            ),
          ))
          |> or_fail_with("the line in its place")
        },
      ),
      it(
        "no text for a feature that the map does not have, for a queue that the map writes on more than one line, and for a name that is not a plain word of YAML",
        fn() {
          [
            feature_map.with_queue(map, "b", ["y"]),
            feature_map.with_queue(
              "features:\n  - id: a\n    name: A\n    horizon: now\n    queue:\n      - y\n",
              "a",
              ["z"],
            ),
            feature_map.with_queue(map, "a", ["y, z"]),
          ]
          |> should
          |> be_equal([Error(Nil), Error(Nil), Error(Nil)])
          |> or_fail_with("emrys writes only what it reads back")
        },
      ),
      it(
        "the order of the briefs of a feature: none, one with no queue, the first of the queue with the names after it, a name of the queue with no brief, and a brief that the queue does not name",
        fn() {
          let briefs =
            list.map(["w", "x", "y"], fn(name) {
              brief.parse("docs/briefs/" <> name <> ".md", "Feature: a")
            })
          let assert [_, x, y] = briefs
          let queued = fn(queue) { Feature(..a(), queue:) }
          [
            map_next.in_order(a(), []),
            map_next.in_order(a(), [x]),
            map_next.in_order(queued(["y", "x", "w"]), briefs),
            map_next.in_order(queued(["closed", "x", "later"]), briefs),
            map_next.in_order(queued(["closed"]), briefs),
          ]
          |> should
          |> be_equal([
            NoBrief,
            First(x, [], []),
            First(y, ["x", "w"], []),
            First(x, [], ["w", "y"]),
            NoOrder(["w", "x", "y"]),
          ])
          |> or_fail_with("the order of the briefs")
        },
      ),
      it("the names that a queue has two times, one time each", fn() {
        feature_map.named_twice(["y", "z", "y", "x", "z", "y"])
        |> should
        |> be_equal(["y", "z"])
        |> or_fail_with("each name one time")
      }),
      it(
        "the decision of map queue: no map, no feature, a name two times, a planning branch, an implementation branch below a prefix, a text that does not take the line, and the text to write",
        fn() {
          [
            map_queue.plan(Error(Nil), "main", None, "a", ["y"]),
            map_queue.plan(Ok(map), "main", None, "b", ["y"]),
            map_queue.plan(Ok(map), "plan/y", None, "a", ["y", "y"]),
            map_queue.plan(Ok(map), "plan/y", None, "a", ["y"]),
            map_queue.plan(Ok(map), "team/impl/y", Some("team"), "a", ["y"]),
            map_queue.plan(Ok(map), "main", None, "a", ["y, z"]),
            map_queue.plan(Ok(map), "planning", Some("team"), "a", ["y"]),
          ]
          |> should
          |> be_equal([
            NoMap,
            NotInMap("b"),
            NamedTwice("y"),
            OnBranchOfBrief("plan/y"),
            OnBranchOfBrief("team/impl/y"),
            NotWritten,
            Write(map <> "    queue: [y]\n"),
          ])
          |> or_fail_with("each decision")
        },
      ),
    ]),
  )
}

fn a() -> feature_map.Feature {
  Feature(
    id: "a",
    name: "A",
    horizon: feature_map.Now,
    after: [],
    area: None,
    after_areas: [],
    outcome: None,
    queue: [],
    ticket: feature_map.NoTicket,
  )
}
