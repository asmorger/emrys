//// The test adapter of each stack: a command in the settings, which emrys
//// starts with the words of a question (engine record 0009).

import emrys/files.{type Files}
import emrys/settings
import emrys/stacks
import gleam/list
import gleam/result
import gleam/string

pub type Adapter {
  Adapter(stack: String, command: List(String))
  /// The settings have no command with this name.
  NoAdapter(stack: String, setting: String)
}

/// The adapters of the stacks, in the order of the settings (engine record
/// 0020).
pub fn all(files: Files) -> List(Adapter) {
  let text = files.read(settings.path) |> result.unwrap("")
  list.map(stacks.all(text), fn(stack) {
    case stack.adapter {
      [] -> NoAdapter(stack.name, stacks.setting(stack.name, "ADAPTER"))
      command -> Adapter(stack.name, command)
    }
  })
}

/// The adapter of the stack that gives the page of the tests.
pub fn of_tests(files: Files) -> Adapter {
  let text = files.read(settings.path) |> result.unwrap("")
  let name = stacks.tests_stack(text)
  list.find(all(files), fn(one) { one.stack == name })
  |> result.unwrap(NoAdapter(name, stacks.setting(name, "ADAPTER")))
}

/// The warning for a stack with no command.
pub fn missing(stack: String, setting: String) -> String {
  "warn  No adapter for the "
  <> stack
  <> ": "
  <> settings.path
  <> " has no "
  <> setting
  <> "."
}

/// What the command prints for these words, or the command that did not run.
pub fn ask(
  files: Files,
  command: List(String),
  words: List(String),
) -> Result(String, String) {
  let command = list.append(command, words)
  files.run(command)
  |> result.map(string.replace(_, "\r\n", "\n"))
  |> result.replace_error(string.join(command, " ") <> " did not run.")
}
