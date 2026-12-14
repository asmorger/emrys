//// `emrys skills remove`: remove the skills of emrys from a folder of the person
//// (feature skills, engine record 0025). It asks the two questions of `emrys
//// install`, removes only the five names of emrys, and removes a folder only
//// when it is empty. It does not uninstall emrys itself.

import emrys/files.{type Files}
import emrys/install.{type Said, Said}
import emrys/report
import emrys/skill_texts
import gleam/list
import gleam/string

/// How a run ends.
pub type Ending {
  /// The skills are removed or kept, or there was none.
  Uninstalled(text: String)
  /// A file or a folder could not be removed.
  Failed(text: String)
  /// The person gave no answer: nothing is removed.
  Stopped(text: String)
  /// No person can answer: nothing is removed.
  NoTerminal(text: String)
}

pub fn run(files: Files) -> Ending {
  case files.terminal() {
    False -> NoTerminal(install.no_terminal("skills remove"))
    True ->
      case install.ask_folder(files, "Where are the skills?") {
        Error(Nil) ->
          Stopped(
            report.render(report.Failed("No answer: nothing is removed.")),
          )
        Ok(folder) -> uninstall(files, folder)
      }
  }
}

/// Remove each skill of emrys from the folder, and say what happened to each
/// one.
fn uninstall(files: Files, folder: String) -> Ending {
  let found =
    list.filter_map(skill_texts.all, fn(skill) {
      let #(name, text) = skill
      let path = folder <> "/" <> name <> "/SKILL.md"
      case files.read(path) {
        Ok(found) -> Ok(#(folder <> "/" <> name, found == text))
        Error(Nil) -> Error(Nil)
      }
    })
  case found {
    [] ->
      Uninstalled(
        report.render(report.Done("No skill of emrys is in " <> folder)),
      )
    found -> {
      let said =
        list.fold(found, install.nothing_said, fn(said, skill) {
          remove_one(files, skill.0, skill.1, said)
        })
      let rest = install.not_printed(said)
      case said.failed {
        True -> Failed(string.join(rest, "\n"))
        False ->
          Uninstalled(
            list.append(rest, [
              "The skills of emrys are removed from " <> folder,
            ])
            |> string.join("\n"),
          )
      }
    }
  }
}

/// Remove the skill in this folder: at once when it is the skill of emrys,
/// and after a yes when the person changed it.
fn remove_one(files: Files, skill: String, same: Bool, said: Said) -> Said {
  let path = skill <> "/SKILL.md"
  case same {
    True -> remove(files, skill, said)
    False ->
      case
        install.confirm(
          files,
          path <> " is different from the skill of emrys.\nRemove it? (y/N): ",
          said,
        )
      {
        #(True, said) -> remove(files, skill, said)
        #(False, said) -> install.add(said, report.render(report.Kept(skill)))
      }
  }
}

/// Delete SKILL.md, then the folder when it is empty.
pub fn remove(files: Files, skill: String, said: Said) -> Said {
  let path = skill <> "/SKILL.md"
  case files.remove(path) {
    Error(Nil) ->
      fail(said, report.render(report.Failed("could not remove " <> path)))
    Ok(Nil) ->
      case files.remove_folder(skill) {
        Ok(Nil) ->
          install.add(said, report.render(report.Done("removed " <> skill)))
        Error(Nil) ->
          case files.list(skill) {
            [] ->
              fail(
                said,
                report.render(report.Failed("could not remove " <> skill)),
              )
            _ ->
              install.add(
                said,
                report.text([
                  report.Done("removed " <> path),
                  report.Kept(skill <> ": the folder holds other files"),
                ]),
              )
          }
      }
  }
}

fn fail(said: Said, line: String) -> Said {
  Said(..install.add(said, line), failed: True)
}
