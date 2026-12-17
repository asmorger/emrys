//// `emrys init`: write the starting files of a root of emrys in the current
//// folder (feature init, engine record 0030). It writes in the current
//// folder, and not in a root that it finds above: the root that it starts
//// does not exist yet. It writes no file of the technical foundation.

import emrys/files.{type Files}
import emrys/report
import emrys/starting_files
import gleam/list
import gleam/result
import gleam/string

/// The starting files, by their path from the new root, in the order of the
/// lines.
pub const all = [
  #(map_path, starting_files.map),
  #("templates/brief.md", starting_files.brief),
  #("templates/record.md", starting_files.record),
  #("templates/finding.md", starting_files.finding),
  #("templates/discovery.md", starting_files.discovery),
  #("templates/foundation-stack.md", starting_files.foundation_stack),
  #("templates/foundation-project.md", starting_files.foundation_project),
  #("templates/report.html", starting_files.report),
  #("tools/settings.env", starting_files.settings),
  #("docs/briefs/.gitkeep", ""),
  #("docs/findings/.gitkeep", ""),
  #("docs/discovery/.gitkeep", ""),
  #(agents_path, starting_files.agents),
]

/// The map of a new root. `emrys init` writes the three folders at the root,
/// with their own names (engine record 0046).
const map_path = "docs/feature-map.yml"

/// The instructions file of an agent, at the top of the root.
pub const agents_path = "AGENTS.md"

/// What a team runs for an instructions file that it has already: emrys
/// owns a section of it, and no other line (engine record 0044).
pub const agents_line =
  "Run \"emrys agents sync\" to add the section of emrys to AGENTS.md."

/// What to do with one starting file.
pub type Action {
  Write(path: String, text: String)
  /// The file exists: its text is the team's.
  Keep(path: String)
}

/// What `emrys init` does, from the starting files that exist already.
pub type Plan {
  /// The folder has a map: it is a root already, and nothing is written.
  IsARoot
  Actions(List(Action))
}

/// How a run ends.
pub type Ending {
  Started(text: String)
  Failed(text: String)
}

/// The decision, from the paths of the starting files that exist.
pub fn plan(existing: List(String)) -> Plan {
  case list.contains(existing, map_path) {
    True -> IsARoot
    False ->
      Actions(
        list.map(all, fn(file) {
          case list.contains(existing, file.0) {
            True -> Keep(file.0)
            False -> Write(file.0, file.1)
          }
        }),
      )
  }
}

pub fn run(files: Files) -> Ending {
  let here = string.replace(files.here(), "\\", "/")
  let at = fn(path) { trim_slash(here) <> "/" <> path }
  let existing =
    list.filter_map(all, fn(file) {
      case files.read(at(file.0)) {
        Ok(_) -> Ok(file.0)
        Error(Nil) -> Error(Nil)
      }
    })
  case plan(existing) {
    IsARoot ->
      Failed(
        report.render(report.Failed(
          map_path <> " exists: this folder is a root of emrys already.",
        )),
      )
    Actions(actions) -> {
      let said =
        list.map(actions, fn(action) {
          case action {
            Keep(path) -> Ok(report.Kept(path))
            Write(path, text) ->
              case files.write(at(path), text) {
                Ok(Nil) -> Ok(report.Done("wrote " <> path))
                Error(Nil) -> Error(report.Failed("could not write " <> path))
              }
          }
        })
      let lines =
        list.flat_map(said, fn(line) {
          case line {
            Ok(report.Kept(path)) if path == agents_path -> [
              report.Kept(path),
              report.Text("      " <> agents_line),
            ]
            Ok(said) | Error(said) -> [said]
          }
        })
      case list.any(said, result.is_error) {
        True -> Failed(report.text(lines))
        False ->
          Started(
            report.text(list.append(lines, [report.Text("Next: emrys ready")])),
          )
      }
    }
  }
}

fn trim_slash(path: String) -> String {
  case string.ends_with(path, "/") && path != "/" {
    True -> trim_slash(string.drop_end(path, 1))
    False -> path
  }
}
