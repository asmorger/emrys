//// The trackers of a repository, from its settings, and the link of a brief
//// to each one (engine record 0029).

import emrys/document
import emrys/files.{type Files}
import emrys/settings.{type Settings}
import emrys/stacks
import gleam/list
import gleam/result
import gleam/string

/// A tracker: its name, and the command of its adapter.
pub type Tracker {
  Tracker(name: String, adapter: Adapter)
}

pub type Adapter {
  Command(words: List(String))
  /// The settings have no command with this name.
  NoCommand(setting: String)
}

/// A question that emrys asks the adapter of a tracker about a link.
pub type Question {
  /// Does the tracker accept the link?
  Check
  /// Is the work of the link done?
  Done
}

/// The trackers of the settings, in their order: TRACKERS, or none.
pub fn all(env: Settings) -> List(Tracker) {
  settings.value(env, "TRACKERS")
  |> result.unwrap("")
  |> string.split(" ")
  |> list.filter(fn(word) { word != "" })
  |> list.map(fn(name) {
    let name_of_setting = setting(name)
    case settings.command(env, name_of_setting) {
      [] -> Tracker(name, NoCommand(name_of_setting))
      words -> Tracker(name, Command(words))
    }
  })
}

/// The setting of the command of a tracker: its name in capitals, "_" for
/// "-", and "_TRACKER".
pub fn setting(name: String) -> String {
  stacks.setting(name, "TRACKER")
}

/// The key of the line of a tracker in a brief: "Tracker <name>".
pub fn key(name: String) -> String {
  "Tracker " <> name
}

/// The line of a tracker in a new brief, with no link.
pub fn empty_line(name: String) -> String {
  key(name) <> ": <link>"
}

/// The link of a tracker in a brief, or none when the line is not there or
/// holds no link.
pub fn link(text: String, name: String) -> Result(String, Nil) {
  case document.field(text, key(name)) {
    "" -> Error(Nil)
    "<" <> _ -> Error(Nil)
    found -> Ok(found)
  }
}

/// A fault of the lines of the trackers in a brief.
pub type LinkFault {
  /// A tracker of the settings has no line with a link.
  NoLink(tracker: String)
  /// A line names a tracker that the settings do not have.
  UnknownTracker(name: String)
}

/// The words of a fault of the links.
pub fn describe_link_fault(fault: LinkFault) -> String {
  case fault {
    NoLink(name) ->
      "The brief has no line \""
      <> empty_line(name)
      <> "\". Each tracker of TRACKERS needs one link."
    UnknownTracker(name) ->
      "\""
      <> key(name)
      <> "\" names no tracker of TRACKERS in "
      <> settings.path
      <> "."
  }
}

/// The rule of the links: a line for each tracker of the settings, and no
/// line for another tracker. It starts no program.
pub fn rule(env: Settings) -> fn(String) -> List(LinkFault) {
  let known = list.map(all(env), fn(tracker) { tracker.name })
  fn(text) {
    let missing =
      list.filter_map(known, fn(name) {
        case link(text, name) {
          Ok(_) -> Error(Nil)
          Error(Nil) -> Ok(NoLink(name))
        }
      })
    let unknown =
      named(text)
      |> list.filter(fn(name) { !list.contains(known, name) })
      |> list.map(UnknownTracker)
    list.append(missing, unknown)
  }
}

/// The names of the trackers that the lines of a brief name.
fn named(text: String) -> List(String) {
  document.lines(text)
  |> list.filter_map(fn(line) {
    case line {
      "Tracker " <> rest ->
        case string.split_once(rest, ":") {
          Ok(#(name, _)) if name != "" -> Ok(string.trim(name))
          _ -> Error(Nil)
        }
      _ -> Error(Nil)
    }
  })
  |> list.unique
}

/// The faults of the answers of the trackers about the links of a brief. A
/// tracker with no link is a fault of the rule, and it is not asked.
pub fn ask(files: Files, text: String, question: Question) -> List(String) {
  all(settings.read(files))
  |> list.filter_map(fn(tracker) {
    use link <- result.try(link(text, tracker.name))
    case tracker.adapter {
      NoCommand(name_of_setting) ->
        Ok(
          "No adapter for the tracker "
          <> tracker.name
          <> ": "
          <> settings.path
          <> " has no "
          <> name_of_setting
          <> ".",
        )
      Command(words) -> {
        let asked = list.append(words, [word(question), link])
        case files.run(files.root, asked) {
          Ok(_) -> Error(Nil)
          Error(_) -> Ok(refused(tracker.name, link, question, asked))
        }
      }
    }
  })
}

fn word(question: Question) -> String {
  case question {
    Check -> "check"
    Done -> "done"
  }
}

fn refused(
  name: String,
  link: String,
  question: Question,
  asked: List(String),
) -> String {
  let command = "\"" <> string.join(asked, " ") <> "\" ended with a fault."
  case question {
    Check ->
      "The tracker " <> name <> " does not accept " <> link <> ": " <> command
    Done ->
      "The tracker "
      <> name
      <> " says that "
      <> link
      <> " is not done: "
      <> command
  }
}
