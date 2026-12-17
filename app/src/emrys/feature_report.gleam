//// The report of the test tool of each stack, for a person: each adapter
//// makes it and says where it is (engine record 0031). emrys checks the
//// place, and does not read the report.

import emrys/adapter.{Adapter, NoAdapter, NoStack}
import emrys/feature_map
import emrys/files.{type Files}
import emrys/git
import emrys/paths
import emrys/report.{type Said, Done, Failed, Noted, Warned}
import emrys/stacks
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string

/// What the report holds.
pub type Holds {
  /// Only the feature that was asked.
  OneFeature
  /// The whole run.
  AllFeatures
}

/// Where a person opens the report.
pub type Place {
  /// A path from the root, maybe with an anchor or a query after it.
  Path(path: String)
  /// An address that emrys prints as it is.
  Url(url: String)
}

/// The answer of an adapter to the question `report`.
pub type Answer {
  /// The tool of the stack makes no report for a person.
  NoReport
  Named(holds: Holds, place: Place)
}

/// The lines of the command: Ok when each adapter answered, Error when one
/// line is a fault.
pub fn lines(
  files: Files,
  feature: Option(String),
) -> Result(List(Said), List(Said)) {
  case known(files, feature) {
    Error(fault) -> Error([Failed(fault)])
    Ok(Nil) -> {
      let said =
        list.flat_map(adapter.all(files), fn(one) {
          of_stack(files, one, feature)
        })
      case list.any(said, is_fault) {
        True -> Error(said)
        False -> Ok(said)
      }
    }
  }
}

/// The answer of an adapter, from what it printed: its last line that is not
/// empty, so that the output of a build before it does not count. Error with
/// the line when it is not an answer.
pub fn parse(text: String, feature: Option(String)) -> Result(Answer, String) {
  let line =
    string.split(text, "\n")
    |> list.map(string.trim)
    |> list.filter(fn(line) { line != "" })
    |> list.last
  case line {
    Error(Nil) -> Ok(NoReport)
    Ok(line) ->
      case string.split_once(line, "\t") {
        Ok(#("feature", place)) if place != "" ->
          case feature {
            Some(_) -> Ok(Named(OneFeature, place_of(place)))
            None -> Error(line)
          }
        Ok(#("all", place)) if place != "" ->
          Ok(Named(AllFeatures, place_of(place)))
        _ -> Error(line)
      }
  }
}

fn place_of(text: String) -> Place {
  case
    string.starts_with(text, "http://") || string.starts_with(text, "https://")
  {
    True -> Url(text)
    False -> Path(text)
  }
}

/// The path of the file, with no anchor and no query.
pub fn file_of(path: String) -> String {
  let #(file, _) = string.split_once(path, "#") |> result.unwrap(#(path, ""))
  let #(file, _) = string.split_once(file, "?") |> result.unwrap(#(file, ""))
  file
}

fn known(files: Files, feature: Option(String)) -> Result(Nil, String) {
  case feature {
    None -> Ok(Nil)
    Some(feature) ->
      case feature_map.read(files) {
        Error(fault) -> Error(fault)
        Ok(features) ->
          case list.any(features, fn(known) { known.id == feature }) {
            True -> Ok(Nil)
            False -> Error(feature_map.not_in_map(paths.read(files), feature))
          }
      }
  }
}

fn of_stack(
  files: Files,
  one: adapter.Adapter,
  feature: Option(String),
) -> List(Said) {
  case one {
    NoStack -> [Warned(stacks.add_the_first)]
    NoAdapter(stack:, lacks:) -> [Warned(adapter.missing(stack, lacks))]
    Adapter(stack:, command:, folder:) -> {
      let words = case feature {
        Some(feature) -> ["report", feature]
        None -> ["report"]
      }
      case adapter.ask(files, command, folder, words) {
        Error(fault) -> [
          Failed(
            fault
            <> " An adapter with no report prints nothing for this question.",
          ),
        ]
        Ok(text) ->
          case parse(text, feature) {
            Error(line) -> [
              Failed(
                stack
                <> ": the adapter answers \""
                <> line
                <> "\". It prints feature or all, a tab, and a path or a URL, or nothing.",
              ),
            ]
            Ok(answer) -> said(files, stack, feature, answer)
          }
      }
    }
  }
}

fn said(
  files: Files,
  stack: String,
  feature: Option(String),
  answer: Answer,
) -> List(Said) {
  case answer {
    NoReport -> [Noted(stack <> ": the adapter gives no report.")]
    Named(holds:, place: Url(url)) -> [
      Done(stack <> ": " <> url <> holding(holds, feature)),
    ]
    Named(holds:, place: Path(path)) -> {
      let file = file_of(path)
      case files.read(file) {
        Error(Nil) -> [
          Failed(
            stack
            <> ": the adapter names "
            <> file
            <> ", and it does not exist.",
          ),
        ]
        Ok(_) -> {
          let found = Done(stack <> ": " <> path <> holding(holds, feature))
          case git.is_ignored(files, file) {
            True -> [found]
            False -> [
              found,
              Warned(
                file
                <> " is not ignored by git. A report is not committed: add its folder to .gitignore.",
              ),
            ]
          }
        }
      }
    }
  }
}

fn holding(holds: Holds, feature: Option(String)) -> String {
  case holds, feature {
    OneFeature, _ -> ""
    AllFeatures, Some(_) ->
      " (all features: the test tool cannot keep one feature)"
    AllFeatures, None -> " (all features)"
  }
}

fn is_fault(said: Said) -> Bool {
  case said {
    Failed(_) -> True
    _ -> False
  }
}
