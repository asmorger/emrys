//// `emrys agents sync`: write again the section of AGENTS.md that emrys owns
//// (feature init, engine record 0044). emrys owns the lines from the start
//// mark to the end mark, and no other line of the file.

import emrys/feature_map
import emrys/files.{type Files}
import emrys/paths
import emrys/report
import emrys/starting_files
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string

/// The instructions file of an agent, at the top of the root.
pub const path = "AGENTS.md"

/// The first line of the section of emrys.
pub const start = "<!-- emrys:start -->"

/// The last line of the section of emrys.
pub const end = "<!-- emrys:end -->"

/// What to do with the file, from its text.
pub type Plan {
  /// No file: write the whole starting file.
  Write(text: String)
  /// A file with no section: the section goes at its end.
  Add(text: String)
  /// A section whose text is not that of this version.
  Replace(text: String)
  /// The file that emrys init wrote before the marks existed.
  Mark(text: String)
  Unchanged
  /// The marks do not make one section: nothing is written.
  Broken(fault: MarkFault)
}

/// Why the marks of a file do not make one section. Each line is counted
/// from 1.
pub type MarkFault {
  StartWithNoEnd(line: Int)
  EndWithNoStart(line: Int)
  SecondSection(line: Int)
}

/// How a run ends.
pub type Ending {
  Synced(text: String)
  Failed(text: String)
}

/// The decision, from the text of the file, or None when there is no file.
pub fn plan(found: Option(String)) -> Plan {
  case found {
    None -> Write(starting_files.agents)
    Some(text) -> {
      let windows = string.contains(text, "\r\n")
      case
        string.replace(text, "\r\n", "\n")
        == starting_files.agents_before_the_marks
      {
        True -> Mark(with_endings(starting_files.agents, windows))
        False -> plan_of_lines(text, windows)
      }
    }
  }
}

fn plan_of_lines(text: String, windows: Bool) -> Plan {
  // A line keeps its "\r": the lines outside the marks keep each byte.
  let lines = string.split(text, "\n")
  let marks =
    list.index_map(lines, fn(line, index) { #(string.trim(line), index) })
    |> list.filter(fn(line) { line.0 == start || line.0 == end })
  case marks {
    [] ->
      Add(added(
        text,
        with_endings(starting_files.agents_section, windows),
        windows,
      ))
    [#(first, from), #(second, to)] if first == start && second == end -> {
      let new =
        list.flatten([
          list.take(lines, from),
          section_lines(windows, last_ends_as: list.drop(lines, to)),
          list.drop(lines, to + 1),
        ])
        |> string.join("\n")
      case new == text {
        True -> Unchanged
        False -> Replace(new)
      }
    }
    marks -> Broken(fault_of(marks))
  }
}

/// The lines of the section, with the line ending of the file. The end mark
/// ends as the end mark of the file did: a file can end at the mark.
fn section_lines(
  windows: Bool,
  last_ends_as from_the_end_mark: List(String),
) -> List(String) {
  let plain =
    string.drop_end(starting_files.agents_section, 1) |> string.split("\n")
  let ending = case windows {
    True -> "\r"
    False -> ""
  }
  let end_ending = case from_the_end_mark {
    [mark, ..] ->
      case string.ends_with(mark, "\r") {
        True -> "\r"
        False -> ""
      }
    [] -> ending
  }
  let count = list.length(plain)
  list.index_map(plain, fn(line, index) {
    case index == count - 1 {
      True -> line <> end_ending
      False -> line <> ending
    }
  })
}

/// The first fault of marks that are not one start and then one end.
fn fault_of(marks: List(#(String, Int))) -> MarkFault {
  case marks {
    [] -> StartWithNoEnd(0)
    [#(mark, index)] ->
      case mark == start {
        True -> StartWithNoEnd(index + 1)
        False -> EndWithNoStart(index + 1)
      }
    [#(first, index), #(second, next), ..rest] ->
      case first == start, second == end {
        False, _ -> EndWithNoStart(index + 1)
        True, False -> StartWithNoEnd(index + 1)
        True, True ->
          case rest {
            [] -> StartWithNoEnd(next + 1)
            [#(third, at), ..] ->
              case third == start {
                True -> SecondSection(at + 1)
                False -> EndWithNoStart(at + 1)
              }
          }
      }
  }
}

/// The text of a file with the section after it, and one empty line between
/// them.
fn added(text: String, section: String, windows: Bool) -> String {
  let ending = eol(windows)
  case text == "" {
    True -> section
    False ->
      case string.ends_with(text, "\n") {
        True -> text <> ending <> section
        False -> text <> ending <> ending <> section
      }
  }
}

fn eol(windows: Bool) -> String {
  case windows {
    True -> "\r\n"
    False -> "\n"
  }
}

fn with_endings(text: String, windows: Bool) -> String {
  case windows {
    True -> string.replace(text, "\n", "\r\n")
    False -> text
  }
}

/// The words of a fault of the marks.
pub fn describe_fault(fault: MarkFault) -> String {
  let line = fn(number) { path <> ", line " <> int.to_string(number) <> ": " }
  let then =
    " emrys changed nothing. Correct the marks, and run emrys agents sync again."
  case fault {
    StartWithNoEnd(number) ->
      line(number) <> "the mark " <> start <> " has no " <> end <> " after it."
    EndWithNoStart(number) ->
      line(number) <> "the mark " <> end <> " has no " <> start <> " before it."
    SecondSection(number) ->
      line(number)
      <> "a second section of emrys starts here. A file has one section."
  }
  <> then
}

pub fn run(files: Files) -> Ending {
  let map = feature_map.path(paths.read(files))
  case files.read(map) {
    Error(Nil) ->
      Failed(
        report.render(report.Failed(
          map
          <> " does not exist: this folder is not a root of emrys. Start one with: emrys init",
        )),
      )
    Ok(_) -> {
      let found = case files.read(path) {
        Ok(text) -> Some(text)
        Error(Nil) -> None
      }
      case plan(found) {
        Unchanged -> done("unchanged " <> path)
        Broken(fault) ->
          Failed(report.render(report.Failed(describe_fault(fault))))
        Write(text) -> write(files, text, "wrote " <> path)
        Add(text) ->
          write(files, text, "added the section of emrys to " <> path)
        Replace(text) ->
          write(files, text, "replaced the section of emrys in " <> path)
        Mark(text) ->
          write(
            files,
            text,
            "wrote " <> path <> " again, with the marks of the section of emrys",
          )
      }
    }
  }
}

fn done(text: String) -> Ending {
  Synced(report.render(report.Done(text)))
}

fn write(files: Files, text: String, said: String) -> Ending {
  case files.write(path, text) {
    Ok(Nil) -> done(said)
    Error(Nil) ->
      Failed(report.render(report.Failed("could not write " <> path)))
  }
}
