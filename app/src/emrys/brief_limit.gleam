//// The limit of the briefs of the folder: a team keeps a brief only for
//// work that starts now (feature briefs-at-their-turn). The decision is a
//// pure function of the briefs and the limit.

import emrys/feature_map.{type Horizon, Built, Now, Shipped}
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}

/// What the limit says about the briefs of a folder.
pub type Verdict {
  /// No limit, or the folder is not above it.
  Within
  /// Above the limit: each of these briefs is not specified yet, and
  /// cannot start.
  CannotStart(paths: List(String))
  /// Above the limit, and each brief is specified: nothing new starts.
  OnlyAbove
}

/// The verdict for these briefs, each with its path and its status.
pub fn verdict(briefs: List(#(String, String)), limit: Option(Int)) -> Verdict {
  case limit {
    None -> Within
    Some(most) ->
      case list.length(briefs) > most {
        False -> Within
        True ->
          case list.filter(briefs, fn(brief) { brief.1 != "specified" }) {
            [] -> OnlyAbove
            planning -> CannotStart(list.map(planning, fn(brief) { brief.0 }))
          }
      }
  }
}

/// "The folder has 3 briefs. The limit is 2 (<the file of the settings>)."
pub fn above(count: Int, most: Int, file: String) -> String {
  "The folder has "
  <> int.to_string(count)
  <> " briefs. The limit is "
  <> int.to_string(most)
  <> " ("
  <> file
  <> ")."
}

/// The work of a feature with this horizon starts now, or its code works
/// already: a change to a shipped feature is normal work.
pub fn at_its_turn(horizon: Horizon) -> Bool {
  case horizon {
    Now | Shipped | Built -> True
    _ -> False
  }
}

/// What a new brief says about the horizon of its feature, or nothing.
pub fn horizon_note(id: String, horizon: Horizon) -> Option(String) {
  case at_its_turn(horizon) {
    True -> None
    False ->
      Some(
        "The feature \""
        <> id
        <> "\" has the horizon \""
        <> feature_map.horizon_text(horizon)
        <> "\", and not \"now\". The Product Owner decides when its work starts.",
      )
  }
}
