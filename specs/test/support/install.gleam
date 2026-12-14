//// `emrys skills install` for the core, with a person who gives these answers and a
//// new folder on the disk (engine record 0024).

import emrys/cli
import emrys/files.{Files}
import emrys/skill_texts
import emrys/skills_sync
import gleam/list
import gleam/result
import gleam/string
import simplifile
import support/files as test_files

/// What a run did. Each path is from the new folder, `<root>` in a text.
pub type Installed {
  Installed(
    /// The questions, each with its answer, as the person saw them. Ctrl-D is
    /// "^D".
    seen: String,
    /// The last text of the command.
    text: String,
    exit_code: Int,
    /// Each file of the folder after the run, with its text.
    files: List(#(String, String)),
  )
}

/// Run `emrys skills install` in a new folder that holds these files. The home folder
/// of the person is `home`, and the current folder is `here`. Each answer is
/// a line, or Error(Nil) for the end of input. The run must use each answer.
pub fn install(
  before: List(#(String, String)),
  here: String,
  answers: List(Result(String, Nil)),
) -> Installed {
  run(cli.run(["skills", "install"], _), before, here, answers).0
}

/// The same for `emrys skills sync` with these words after it. It asks no
/// question (engine record 0043).
pub fn sync(
  before: List(#(String, String)),
  here: String,
  words: List(String),
) -> Installed {
  run(cli.run(["skills", "sync", ..words], _), before, here, []).0
}

/// `emrys skills sync` with no option, for these skills of a version: the
/// retired names of this version are an empty list.
pub fn sync_of(
  before: List(#(String, String)),
  here: String,
  skills: skills_sync.Skills,
) -> Installed {
  run(
    fn(files) {
      case skills_sync.sync(files, skills_sync.Found, skills) {
        skills_sync.Synced(text:) -> cli.Answer(text)
        skills_sync.Failed(text:) -> cli.Report(text)
      }
    },
    before,
    here,
    [],
  ).0
}

/// The same for `emrys skills remove`, which removes files and folders on the disk
/// (engine record 0025).
pub fn uninstall(
  before: List(#(String, String)),
  here: String,
  answers: List(Result(String, Nil)),
) -> Uninstalled {
  let #(installed, folders) =
    run(cli.run(["skills", "remove"], _), before, here, answers)
  Uninstalled(
    seen: installed.seen,
    text: installed.text,
    exit_code: installed.exit_code,
    files: installed.files,
    folders:,
  )
}

/// What `emrys skills remove` did: as `Installed`, and each folder after the run,
/// also an empty one.
pub type Uninstalled {
  Uninstalled(
    seen: String,
    text: String,
    exit_code: Int,
    files: List(#(String, String)),
    folders: List(String),
  )
}

fn run(
  act: fn(files.Files) -> cli.Outcome,
  before: List(#(String, String)),
  here: String,
  answers: List(Result(String, Nil)),
) -> #(Installed, List(String)) {
  let root = temporary_folder()
  list.each(before, fn(file) { write(root <> "/" <> file.0, file.1) })
  let assert Ok(Nil) = simplifile.create_directory_all(root <> "/" <> here)
  put("answers", answers)
  put("seen", "")
  let outcome =
    act(
      Files(
        ..test_files.files([]),
        read: fn(path) { simplifile.read(path) |> result.replace_error(Nil) },
        write: fn(path, text) {
          write(path, text)
          Ok(Nil)
        },
        list: fn(folder) { simplifile.get_files(folder) |> result.unwrap([]) },
        remove: fn(path) {
          simplifile.delete_file(path) |> result.replace_error(Nil)
        },
        remove_folder: remove_folder,
        home: fn() { root <> "/home" },
        here: fn() { root <> "/" <> here },
        terminal: fn() { True },
        git: fn(words) { panic as { "git " <> string.join(words, " ") } },
        ask: ask,
      ),
    )
  let assert Ok([]) = get("answers")
  let assert Ok(seen) = get("seen")
  let text = case outcome {
    cli.Answer(text:) | cli.Report(text:) | cli.Refusal(text:) -> text
  }
  let found =
    simplifile.get_files(root)
    |> result.unwrap([])
    |> list.sort(string.compare)
    |> list.map(fn(path) {
      let assert Ok(text) = simplifile.read(path)
      #(string.drop_start(path, string.length(root) + 1), text)
    })
  let folders =
    folders_in(root)
    |> list.map(string.drop_start(_, string.length(root) + 1))
    |> list.sort(string.compare)
  let _ = simplifile.delete(root)
  #(
    Installed(
      seen: string.replace(seen, root, "<root>"),
      text: string.replace(text, root, "<root>"),
      exit_code: cli.exit_code(outcome),
      files: found,
    ),
    folders,
  )
}

/// Each folder below this one, at any depth.
fn folders_in(folder: String) -> List(String) {
  simplifile.read_directory(folder)
  |> result.unwrap([])
  |> list.map(fn(name) { folder <> "/" <> name })
  |> list.filter(fn(path) { simplifile.is_directory(path) == Ok(True) })
  |> list.flat_map(fn(path) { [path, ..folders_in(path)] })
}

fn ask(text: String) -> Result(String, Nil) {
  let assert Ok(answers) = get("answers")
  let assert Ok(seen) = get("seen")
  case answers {
    [] -> panic as { "a question with no answer: " <> text }
    [answer, ..rest] -> {
      put("answers", rest)
      put(
        "seen",
        seen
          <> text
          <> case answer {
          Ok(line) -> line
          Error(Nil) -> "^D"
        }
          <> "\n",
      )
      answer
    }
  }
}

/// The five skills of emrys in this folder, from the new folder, with their
/// texts.
pub fn skills_in(folder: String) -> List(#(String, String)) {
  list.map(skill_texts.all, fn(skill) {
    #(folder <> "/" <> skill.0 <> "/SKILL.md", skill.1)
  })
}

/// The lines "ok    wrote" of the five skills in this folder.
pub fn wrote(folder: String) -> String {
  list.map(skill_texts.all, fn(skill) {
    "ok    wrote <root>/" <> folder <> "/" <> skill.0 <> "/SKILL.md"
  })
  |> string.join("\n")
}

/// The first question, with its choices.
pub const where =
  "Where do the skills go?
  1  profile  your home folder, for each of your projects
  2  project  the current folder
Answer (1, profile, 2, project): "

/// The second question, with its choices.
pub const which =
  "Which folder structure?
  1  .agents  .agents/skills, the folder of the open standard
  2  .claude  .claude/skills, the folder of Claude Code
Answer (1, .agents, 2, .claude): "

fn write(path: String, text: String) -> Nil {
  let parts = string.split(path, "/")
  let folder = list.take(parts, list.length(parts) - 1) |> string.join("/")
  let assert Ok(Nil) = simplifile.create_directory_all(folder)
  let assert Ok(Nil) = simplifile.write(to: path, contents: text)
  Nil
}

/// The function of the edge on Erlang (engine record 0025).
@external(erlang, "emrys_ffi", "remove_folder")
fn remove_folder(path: String) -> Result(Nil, Nil)

@external(erlang, "terminal_ffi", "new_folder")
fn temporary_folder() -> String

@external(erlang, "install_ffi", "put")
fn put(key: String, value: a) -> Nil

@external(erlang, "install_ffi", "get")
fn get(key: String) -> Result(a, Nil)

/// The first question of `emrys skills remove`, with its choices.
pub const where_are =
  "Where are the skills?
  1  profile  your home folder, for each of your projects
  2  project  the current folder
Answer (1, profile, 2, project): "

/// The lines "ok    removed" of the five skills in this folder.
pub fn removed(folder: String) -> String {
  list.map(skill_texts.all, fn(skill) {
    "ok    removed <root>/" <> folder <> "/" <> skill.0
  })
  |> string.join("\n")
}
