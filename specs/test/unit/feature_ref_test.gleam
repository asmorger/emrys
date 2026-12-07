import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/brief.{Maintenance, NoFeature, OfFeature}

pub fn tests() {
  describe("the feature of a brief", [
    it(
      "an id, none for maintenance, and no line, an empty line or the template text for no feature",
      fn() {
        [
          brief.feature_of_text("Feature: a"),
          brief.feature_of_text("Feature: none"),
          brief.feature_of_text("Status: draft"),
          brief.feature_of_text("Feature: "),
          brief.feature_of_text("Feature: <feature id>"),
        ]
        |> should
        |> be_equal([
          OfFeature("a"),
          Maintenance,
          NoFeature,
          NoFeature,
          NoFeature,
        ])
        |> or_fail_with("the feature of the text")
      },
    ),
    it("a word of a command: the template text is an id", fn() {
      [
        brief.feature_of_word(""),
        brief.feature_of_word("none"),
        brief.feature_of_word("<x>"),
      ]
      |> should
      |> be_equal([NoFeature, Maintenance, OfFeature("<x>")])
      |> or_fail_with("the feature of a word")
    }),
    it("the briefs of a feature and of maintenance", fn() {
      let briefs = [
        brief.parse("docs/briefs/a.md", "Feature: none"),
        brief.parse("docs/briefs/b.md", "Feature: x"),
      ]
      #(
        brief.of_maintenance(briefs) |> list_names,
        brief.for_feature(briefs, "x") |> list_names,
        brief.for_feature(briefs, "none") |> list_names,
      )
      |> should
      |> be_equal(#(["a"], ["b"], []))
      |> or_fail_with("the briefs of a feature")
    }),
  ])
}

fn list_names(briefs: List(brief.Brief)) -> List(String) {
  case briefs {
    [] -> []
    [first, ..rest] -> [brief.name(first), ..list_names(rest)]
  }
}
