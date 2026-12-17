//// `emrys stack install <name>`: run the install command of a stack, on the
//// word of a person, in the folder of the stack (engine record 0040). emrys
//// runs the command that the team names, and does not guess one.

import emrys/files.{type Files}
import emrys/report.{type Said, Done, Failed, Text}
import emrys/settings.{type Settings}
import emrys/stacks.{type Stack}
import gleam/list
import gleam/result
import gleam/string

/// What `stack install` does, from the settings.
pub type Decision {
  /// The settings have no stack with this name.
  NoStack(name: String, known: List(String))
  /// The stack names no install command.
  NoCommand(stack: Stack)
  /// Run the install command of the stack.
  Install(stack: Stack, command: List(String))
}

pub fn decide(env: Settings, name: String) -> Decision {
  case stacks.find(env, name) {
    Error(Nil) -> NoStack(name, stacks.names(env))
    Ok(stack) ->
      case stack.install {
        [] -> NoCommand(stack)
        command -> Install(stack, command)
      }
  }
}

/// The lines of the run: Ok when the command installed the tools.
pub fn run(files: Files, name: String) -> Result(List(Said), List(Said)) {
  case decide(settings.read(files), name) {
    NoStack(name:, known:) ->
      Error([
        Failed(
          "The stack "
          <> name
          <> " does not exist. "
          <> case known {
            [] -> stacks.add_the_first
            _ -> "The stacks are: " <> string.join(known, ", ") <> "."
          },
        ),
      ])
    NoCommand(stack:) -> Error([Failed(line(stack))])
    Install(stack:, command:) -> {
      let shown = string.join(command, " ")
      case files.run(stack.root, command) {
        Ok(output) ->
          Ok(
            list.append(printed(output), [
              Done("installed the tools of " <> stack.name <> ": " <> shown),
            ]),
          )
        Error(files.NotFound) -> Error([Failed(not_found(command, stack.name))])
        Error(files.Failed) ->
          Error([
            Failed(
              shown
              <> " ended with a fault. Read its errors above, correct the fault, and run: emrys stack install "
              <> stack.name,
            ),
          ])
      }
    }
  }
}

/// The program of the command is not on this computer. emrys does not say
/// where to get it.
fn not_found(command: List(String), stack: String) -> String {
  let program = list.first(command) |> result.unwrap("")
  program
  <> " is not on this computer. The install command of "
  <> stack
  <> " needs it: install it first."
}

/// What the command printed, line by line, with no empty end.
fn printed(output: String) -> List(Said) {
  case string.trim_end(string.replace(output, "\r\n", "\n")) {
    "" -> []
    text -> string.split(text, "\n") |> list.map(Text)
  }
}

/// The line that names the install of a stack, below a fault of `ready`.
pub fn line(stack: Stack) -> String {
  case stack.install {
    [] ->
      stack.name
      <> " names no install command. Set "
      <> settings.named(settings.OfStack(stack.name, settings.Install))
      <> "."
    command ->
      "To install the tools of "
      <> stack.name
      <> ", run: emrys stack install "
      <> stack.name
      <> " ("
      <> string.join(command, " ")
      <> ")"
  }
}
