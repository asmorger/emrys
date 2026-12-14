//// `emrys skills sync`: write the skills of emrys again, with no question
//// (feature skills, engine record 0043). With no option it refreshes each
//// folder of skills that holds a skill of emrys. With a place and a folder
//// structure it writes into that one folder.

import emrys/files.{type Files}
import emrys/install.{type Said}
import emrys/report
import emrys/skill_texts
import emrys/uninstall
import gleam/list
import gleam/result
import gleam/string

/// Which folders a run refreshes.
pub type Target {
  /// Each folder that holds a skill of emrys.
  Found
  /// One folder, also when it holds no skill yet.
  Named(place: Place, structure: Structure)
}

/// Where a folder of skills is.
pub type Place {
  Profile
  Project
}

/// The folder structure of a harness.
pub type Structure {
  Agents
  Claude
}

/// Why the options of a run are not a target.
pub type OptionFault {
  /// One of the two options has no other.
  NotBoth
  NotAPlace(word: String)
  NotAStructure(word: String)
  /// A word that is not one of the two options, or an option two times.
  NotAnOption
}

/// How a run ends.
pub type Ending {
  Synced(text: String)
  /// A file could not be written or removed.
  Failed(text: String)
}

/// The skills of a version: each name with its text, and the names that an
/// older version shipped and that this one no longer has.
pub type Skills {
  Skills(now: List(#(String, String)), retired: List(String))
}

/// The skills of this version of emrys.
pub fn of_this_version() -> Skills {
  Skills(skill_texts.all, skill_texts.retired)
}

/// The target that the words after `emrys skills sync` name.
pub fn target(words: List(String)) -> Result(Target, OptionFault) {
  use #(place, structure) <- result.try(options(words, Error(Nil), Error(Nil)))
  case place, structure {
    Error(Nil), Error(Nil) -> Ok(Found)
    Ok(place), Ok(structure) -> {
      use place <- result.try(place_of(place))
      use structure <- result.map(structure_of(structure))
      Named(place, structure)
    }
    Ok(_), Error(Nil) | Error(Nil), Ok(_) -> Error(NotBoth)
  }
}

fn options(
  words: List(String),
  place: Result(String, Nil),
  structure: Result(String, Nil),
) -> Result(#(Result(String, Nil), Result(String, Nil)), OptionFault) {
  case words, place, structure {
    [], _, _ -> Ok(#(place, structure))
    ["--place"], _, Error(Nil) | ["--structure"], Error(Nil), _ ->
      Error(NotBoth)
    ["--place", word, ..rest], Error(Nil), _ ->
      options(rest, Ok(word), structure)
    ["--structure", word, ..rest], _, Error(Nil) ->
      options(rest, place, Ok(word))
    _, _, _ -> Error(NotAnOption)
  }
}

fn place_of(word: String) -> Result(Place, OptionFault) {
  case word {
    "profile" -> Ok(Profile)
    "project" -> Ok(Project)
    _ -> Error(NotAPlace(word))
  }
}

fn structure_of(word: String) -> Result(Structure, OptionFault) {
  case word {
    "agents" -> Ok(Agents)
    "claude" -> Ok(Claude)
    _ -> Error(NotAStructure(word))
  }
}

/// The words of a fault of the options. `NotAnOption` has none: the table of
/// the commands shows the form.
pub fn describe_fault(fault: OptionFault) -> Result(String, Nil) {
  let form =
    " Give both: emrys skills sync --place <profile|project> --structure <agents|claude>. With no option, emrys refreshes each folder that has skills of emrys."
  case fault {
    NotBoth ->
      Ok(
        "emrys skills sync needs the place and the folder structure together."
        <> form,
      )
    NotAPlace(word) ->
      Ok("\"" <> word <> "\" is not a place: profile or project." <> form)
    NotAStructure(word) ->
      Ok(
        "\""
        <> word
        <> "\" is not a folder structure: agents or claude."
        <> form,
      )
    NotAnOption -> Error(Nil)
  }
}

pub fn run(files: Files, target: Target) -> Ending {
  sync(files, target, of_this_version())
}

/// The run, for the skills of any version.
pub fn sync(files: Files, target: Target, skills: Skills) -> Ending {
  let folders = case target {
    Named(place, structure) -> [folder(files, place, structure)]
    Found -> list.filter(known_folders(files), holds_a_skill(files, _, skills))
  }
  case folders {
    [] -> Synced(none_found(files))
    folders -> {
      let said =
        list.fold(folders, install.nothing_said, fn(said, folder) {
          refresh(files, folder, skills, said)
        })
      let text = string.join(said.lines, "\n")
      case said.failed {
        True -> Failed(text)
        False -> Synced(text)
      }
    }
  }
}

/// The four folders of skills that emrys knows, each one time.
pub fn known_folders(files: Files) -> List(String) {
  [
    folder(files, Profile, Agents),
    folder(files, Profile, Claude),
    folder(files, Project, Agents),
    folder(files, Project, Claude),
  ]
  |> list.unique
}

fn folder(files: Files, place: Place, structure: Structure) -> String {
  let base = case place {
    Profile -> files.home()
    Project -> files.here()
  }
  let structure = case structure {
    Agents -> ".agents"
    Claude -> ".claude"
  }
  trim_slash(base) <> "/" <> structure <> "/skills"
}

fn trim_slash(path: String) -> String {
  case string.ends_with(path, "/") && path != "/" {
    True -> trim_slash(string.drop_end(path, 1))
    False -> path
  }
}

fn holds_a_skill(files: Files, folder: String, skills: Skills) -> Bool {
  list.map(skills.now, fn(skill) { skill.0 })
  |> list.append(skills.retired)
  |> list.any(fn(name) {
    result.is_ok(files.read(folder <> "/" <> name <> "/SKILL.md"))
  })
}

fn none_found(files: Files) -> String {
  report.text([
    report.Done(
      "No skill of emrys is in "
      <> string.join(known_folders(files), ", ")
      <> ": nothing is written.",
    ),
    report.Text(
      "      To write the skills in a folder: emrys skills sync --place <profile|project> --structure <agents|claude>",
    ),
  ])
}

/// Write each skill of this version into the folder, and remove each retired
/// one. A fault in one folder does not stop the next folder.
fn refresh(files: Files, folder: String, skills: Skills, before: Said) -> Said {
  let said =
    list.fold(
      skills.now,
      install.Said(..before, failed: False),
      fn(said, skill) {
        let path = folder <> "/" <> skill.0 <> "/SKILL.md"
        case files.read(path) {
          Error(Nil) -> install.write(files, path, skill.1, "wrote", said)
          Ok(found) if found == skill.1 ->
            install.add(said, report.render(report.Done("unchanged " <> path)))
          Ok(_) -> install.write(files, path, skill.1, "replaced", said)
        }
      },
    )
  let said =
    list.fold(skills.retired, said, fn(said, name) {
      let skill = folder <> "/" <> name
      case files.read(skill <> "/SKILL.md") {
        Error(Nil) -> said
        Ok(_) -> uninstall.remove(files, skill, said)
      }
    })
  // The last line of a folder is true only when each file is in place.
  case said.failed {
    True -> said
    False ->
      install.Said(
        ..install.add(said, "The skills of emrys are in " <> folder),
        failed: before.failed,
      )
  }
}
