//// `emrys skills install`: write the skills of emrys into a folder of the person
//// (feature skills, engine record 0024). It asks where, and which folder
//// structure, through `Files`, and reads no map and no setting: it runs in
//// any folder.

import emrys/files.{type Files}
import emrys/report
import emrys/skill_texts
import gleam/list
import gleam/result
import gleam/string

/// How a run ends.
pub type Ending {
  /// The skills are written, kept or unchanged.
  Installed(text: String)
  /// A file could not be written.
  Failed(text: String)
  /// The person gave no answer: nothing is written.
  Stopped(text: String)
  /// No person can answer: nothing is written.
  NoTerminal(text: String)
}

/// One choice of a question: its number, its word, and what it means.
type Choice {
  Choice(number: String, word: String, meaning: String)
}

const places = [
  Choice("1", "profile", "your home folder, for each of your projects"),
  Choice("2", "project", "the current folder"),
]

const structures = [
  Choice("1", ".agents", ".agents/skills, the folder of the open standard"),
  Choice("2", ".claude", ".claude/skills, the folder of Claude Code"),
]

pub fn run(files: Files) -> Ending {
  case files.terminal() {
    False -> NoTerminal(no_terminal("skills install"))
    True ->
      case ask_folder(files, "Where do the skills go?") {
        Error(Nil) ->
          Stopped(
            report.render(report.Failed("No answer: nothing is written.")),
          )
        Ok(folder) -> install(files, folder)
      }
  }
}

/// What a command that asks says with no terminal.
pub fn no_terminal(command: String) -> String {
  "emrys "
  <> command
  <> " asks two questions, and needs a terminal to ask them. Run it in a terminal."
}

/// Ask where the skills are, and which folder structure: the folder of the
/// skills, or an error when the person gave no answer. `emrys skills remove`
/// asks the same.
pub fn ask_folder(files: Files, where: String) -> Result(String, Nil) {
  use place <- result.try(choose(files, where, places))
  use structure <- result.map(choose(
    files,
    "Which folder structure?",
    structures,
  ))
  folder(files, place, structure)
}

/// The folder of the skills, as an absolute path.
fn folder(files: Files, place: Choice, structure: Choice) -> String {
  let base = case place.word {
    "profile" -> files.home()
    _ -> files.here()
  }
  trim_slash(base) <> "/" <> structure.word <> "/skills"
}

fn trim_slash(path: String) -> String {
  case string.ends_with(path, "/") && path != "/" {
    True -> trim_slash(string.drop_end(path, 1))
    False -> path
  }
}

/// Ask until the answer is a choice. An empty answer, or the end of input, is
/// an error.
fn choose(
  files: Files,
  question: String,
  choices: List(Choice),
) -> Result(Choice, Nil) {
  choose_after(files, question, choices, "")
}

fn choose_after(
  files: Files,
  question: String,
  choices: List(Choice),
  before: String,
) -> Result(Choice, Nil) {
  case files.ask(before <> question_text(question, choices)) {
    Error(Nil) -> Error(Nil)
    Ok(answer) ->
      case string.trim(answer) {
        "" -> Error(Nil)
        answer ->
          case
            list.find(choices, fn(choice) {
              answer == choice.number || string.lowercase(answer) == choice.word
            })
          {
            Ok(choice) -> Ok(choice)
            Error(Nil) ->
              choose_after(
                files,
                question,
                choices,
                "\""
                  <> answer
                  <> "\" is not one of the choices: "
                  <> choice_words(choices)
                  <> ".\n",
              )
          }
      }
  }
}

fn question_text(question: String, choices: List(Choice)) -> String {
  let lines =
    list.map(choices, fn(choice) {
      "  "
      <> choice.number
      <> "  "
      <> string.pad_end(choice.word, 9, " ")
      <> choice.meaning
    })
  [question, ..lines]
  |> string.join("\n")
  <> "\nAnswer ("
  <> choice_words(choices)
  <> "): "
}

fn choice_words(choices: List(Choice)) -> String {
  list.flat_map(choices, fn(choice) { [choice.number, choice.word] })
  |> string.join(", ")
}

/// What a run has said: the lines in order, how many of them a question has
/// printed already, and if a write failed.
pub type Said {
  Said(lines: List(String), printed: Int, failed: Bool)
}

/// Nothing said yet.
pub const nothing_said = Said([], 0, False)

/// The lines that no question printed yet.
pub fn not_printed(said: Said) -> List(String) {
  list.drop(said.lines, said.printed)
}

/// Write each skill into the folder, and say what happened to each one.
fn install(files: Files, folder: String) -> Ending {
  let said =
    list.fold(skill_texts.all, nothing_said, fn(said, skill) {
      let #(name, text) = skill
      install_one(files, folder <> "/" <> name <> "/SKILL.md", text, said)
    })
  let rest = not_printed(said)
  case said.failed {
    True -> Failed(string.join(rest, "\n"))
    False ->
      Installed(
        list.append(rest, ["The skills of emrys are in " <> folder])
        |> string.join("\n"),
      )
  }
}

fn install_one(files: Files, path: String, text: String, said: Said) -> Said {
  case files.read(path) {
    Error(Nil) -> write(files, path, text, "wrote", said)
    Ok(found) ->
      case found == text {
        True -> add(said, report.render(report.Done("unchanged " <> path)))
        False ->
          case
            confirm(
              files,
              path
                <> " is different from the skill of emrys.\nReplace it? (y/N): ",
              said,
            )
          {
            #(True, said) -> write(files, path, text, "wrote", said)
            #(False, said) -> add(said, report.render(report.Kept(path)))
          }
      }
  }
}

pub fn add(said: Said, line: String) -> Said {
  Said(..said, lines: list.append(said.lines, [line]))
}

/// Ask a question of yes or no, where no is the default. The lines that no
/// question printed yet go out first: the person sees them before they answer.
pub fn confirm(files: Files, question: String, said: Said) -> #(Bool, Said) {
  let shown =
    list.drop(said.lines, said.printed)
    |> list.map(fn(line) { line <> "\n" })
    |> string.concat
  let answer = files.ask(shown <> question)
  let yes = case answer {
    Ok(answer) ->
      list.contains(["y", "yes"], string.lowercase(string.trim(answer)))
    Error(Nil) -> False
  }
  #(yes, Said(..said, printed: list.length(said.lines)))
}

/// Write a skill, and say it with this word: "wrote" or "replaced".
pub fn write(
  files: Files,
  path: String,
  text: String,
  did: String,
  said: Said,
) -> Said {
  case files.write(path, text) {
    Ok(Nil) -> add(said, report.render(report.Done(did <> " " <> path)))
    Error(Nil) ->
      Said(
        ..add(said, report.render(report.Failed("could not write " <> path))),
        failed: True,
      )
  }
}
