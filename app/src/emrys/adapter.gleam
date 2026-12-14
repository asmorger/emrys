//// The test adapter of each stack: a command in the settings, which emrys
//// starts with the words of a question (engine record 0009).

import emrys/files.{type Files}
import emrys/settings
import emrys/stacks
import gleam/list
import gleam/result
import gleam/string

pub type Adapter {
  /// The command, and the folder from the root where it starts (engine record
  /// 0040).
  Adapter(stack: String, command: List(String), folder: String)
  /// The settings have no command with this name.
  NoAdapter(stack: String, setting: String)
}

/// The adapters of the stacks, in the order of the settings (engine record
/// 0020).
pub fn all(files: Files) -> List(Adapter) {
  list.map(stacks.all(settings.read(files)), fn(stack) {
    case stack.adapter {
      [] -> NoAdapter(stack.name, stacks.setting(stack.name, "ADAPTER"))
      command -> Adapter(stack.name, command, stack.root)
    }
  })
}

/// The adapter of the stack that gives the page of the tests.
pub fn of_tests(files: Files) -> Adapter {
  let name = stacks.tests_stack(settings.read(files))
  list.find(all(files), fn(one) { one.stack == name })
  |> result.unwrap(NoAdapter(name, stacks.setting(name, "ADAPTER")))
}

/// The warning for a stack with no command, with no mark.
pub fn missing(stack: String, setting: String) -> String {
  "No adapter for the "
  <> stack
  <> ": "
  <> settings.path
  <> " has no "
  <> setting
  <> "."
}

/// What the adapter prints for these words, or the command that did not run.
pub fn ask(
  files: Files,
  command: List(String),
  folder: String,
  words: List(String),
) -> Result(String, String) {
  let command = list.append(command, words)
  files.run(folder, command)
  |> result.map(string.replace(_, "\r\n", "\n"))
  |> result.replace_error(string.join(command, " ") <> " did not run.")
}
