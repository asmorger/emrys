//// `emrys map queue`: write the order of the briefs of a feature in the map.
//// A person decides the order. A skill proposes it.

import emrys/feature_map
import emrys/files.{type Files}
import emrys/git
import emrys/paths
import emrys/report.{type Said, Done, Failed, Text}
import emrys/settings
import gleam/list
import gleam/option.{type Option}
import gleam/result
import gleam/string

/// What the command does.
pub type Plan {
  /// The root has no map to write.
  NoMap
  /// The map has no feature of this id.
  NotInMap(id: String)
  /// The words name one brief more than one time.
  NamedTwice(name: String)
  /// The branch is a planning or an implementation branch.
  OnBranchOfBrief(branch: String)
  /// The text of the map does not take the line.
  NotWritten
  /// Write this text of the map.
  Write(text: String)
}

/// The decision, from the text of the map, the current branch, and the
/// prefix of the branches of the settings.
pub fn plan(
  map: Result(String, Nil),
  branch: String,
  prefix: Option(String),
  id: String,
  queue: List(String),
) -> Plan {
  let of_brief =
    list.any(["plan", "impl"], fn(folder) {
      string.starts_with(branch, settings.in_folder(prefix, folder) <> "/")
    })
  case map, feature_map.named_twice(queue), of_brief {
    Error(Nil), _, _ -> NoMap
    Ok(text), twice, of_brief ->
      case has_feature(text, id), twice, of_brief {
        False, _, _ -> NotInMap(id)
        True, [name, ..], _ -> NamedTwice(name)
        True, [], True -> OnBranchOfBrief(branch)
        True, [], False ->
          case feature_map.with_queue(text, id, queue) {
            Ok(new) -> Write(new)
            Error(Nil) -> NotWritten
          }
      }
  }
}

fn has_feature(text: String, id: String) -> Bool {
  case feature_map.parse(text) {
    Ok(features) -> list.any(features, fn(feature) { feature.id == id })
    Error(_) -> False
  }
}

/// What the command says: an answer, or a report with a fault.
pub fn run(
  files: Files,
  id: String,
  queue: List(String),
) -> Result(List(Said), List(Said)) {
  let places = paths.read(files)
  let path = feature_map.path(places)
  let fail = fn(text) { Error([Failed(text)]) }
  use _ <- result.try(
    feature_map.read(files) |> result.map_error(fn(fault) { [Failed(fault)] }),
  )
  case
    plan(
      files.read(path),
      git.current_branch(files),
      settings.branch_prefix(settings.read(files)),
      id,
      queue,
    )
  {
    NoMap | NotInMap(_) -> fail(feature_map.not_in_map(places, id))
    NamedTwice(name) ->
      fail("The queue names the brief \"" <> name <> "\" two times.")
    OnBranchOfBrief(branch) ->
      fail(
        "You are on \""
        <> branch
        <> "\". Write the queue on the main branch. Two planning branches that change the order collide in the map.",
      )
    NotWritten ->
      fail(
        "emrys could not write the line \"queue\" of the feature \""
        <> id
        <> "\" in "
        <> path
        <> ". Write it by hand: queue: ["
        <> string.join(queue, ", ")
        <> "]",
      )
    Write(text) ->
      case files.write(path, text) {
        Error(Nil) -> fail("could not write " <> path)
        Ok(Nil) ->
          Ok([
            Done(
              path
              <> ": the queue of \""
              <> id
              <> "\" is "
              <> string.join(queue, ", "),
            ),
            Text("      Commit the map with the name of the Product Owner."),
          ])
      }
  }
}
