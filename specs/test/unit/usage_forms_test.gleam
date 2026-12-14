import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/unit.{describe, it}
import emrys/cli.{Answer, Refusal}
import gleam/list
import gleam/string
import support/files.{no_files}
import support/spec.{feature}

/// A wrong form of each command that refuses with "Use: emrys ...". A new
/// command with a refusal is added here.
const wrong_forms = [
  ["context"],
  ["discovery", "new"],
  ["finding", "new"],
  ["foundation", "new"],
  ["record", "new"],
  ["brief", "next"],
  ["brief", "close"],
  ["brief", "new"],
  ["brief", "advance"],
  ["brief", "sync"],
  ["feature", "verify"],
  ["spec", "list"],
  ["ready", "x"],
  ["spec", "search"],
]

pub fn tests() {
  describe(
    "emrys help and the refusals",
    feature("usage", [
      it(
        "each command that refuses with \"Use: emrys ...\": its words and flags are the words and flags of its line in emrys help",
        fn() {
          list.filter_map(wrong_forms, differs)
          |> should
          |> be_equal([])
          |> or_fail_with("the list and the refusals should agree")
        },
      ),
      it(
        "emrys spec list with no feature: the refusal \"Use: emrys spec list <feature> [--all] [--pending]\" on the error stream, exit code 2",
        fn() {
          cli.run(["spec", "list"], no_files())
          |> should
          |> be_equal(Refusal(
            "Use: emrys spec list <feature> [--all] [--pending]",
          ))
          |> or_fail_with("the refusal should not change")
        },
      ),
      it(
        "the words and flags of a form: literal words and flags in brackets, and no placeholder, also one with spaces",
        fn() {
          shape(
            "emrys context <brief name or feature id> [feature] [--all] [name ...]",
          )
          |> should
          |> be_equal(["emrys", "context", "--all"])
          |> or_fail_with("the shape of a form")
        },
      ),
    ]),
  )
}

/// The difference of a command, as "<command>: the refusal says ..., emrys help
/// says ...".
fn differs(words: List(String)) -> Result(String, Nil) {
  let refusal = case cli.run(words, no_files()) {
    Refusal(text) ->
      text
      |> string.split(". ")
      |> list.first
      |> result_or("")
      |> string.replace("Use: ", "")
    _ -> ""
  }
  let command = shape(refusal) |> list.take(command_length(refusal))
  let line =
    list.find(help_forms(), fn(form) {
      list.take(shape(form), list.length(command)) == command
    })
    |> result_or("")
  case shape(refusal) == shape(line) && refusal != "" {
    True -> Error(Nil)
    False ->
      Ok(
        string.join(list.drop(command, 1), " ")
        <> ": the refusal says \""
        <> refusal
        <> "\", emrys help says \""
        <> line
        <> "\"",
      )
  }
}

/// The words of the command: up to the first placeholder or flag.
fn command_length(form: String) -> Int {
  string.split(form, " ")
  |> list.take_while(fn(word) {
    !string.starts_with(word, "<") && !string.starts_with(word, "[")
  })
  |> list.length
}

fn help_forms() -> List(String) {
  case cli.run(["help"], no_files()) {
    Answer(text) ->
      string.split(text, "\n")
      |> list.filter(string.starts_with(_, "  emrys "))
      |> list.map(fn(line) {
        string.trim(line)
        |> string.split("  ")
        |> list.first
        |> result_or("")
      })
    _ -> []
  }
}

/// The literal words and the flags of a form. A placeholder can hold spaces:
/// "<brief name or feature id>" is one part.
pub fn shape(form: String) -> List(String) {
  string.split(form, " ")
  |> list.fold(#([], False), fn(state, word) {
    let #(found, inside) = state
    let opens = string.starts_with(word, "<") || string.starts_with(word, "[<")
    case inside || opens {
      True -> #(found, !string.contains(word, ">"))
      False -> {
        let bare = word |> string.replace("[", "") |> string.replace("]", "")
        case
          string.starts_with(bare, "--"),
          string.contains(word, "[") || string.contains(word, "]")
        {
          True, _ -> #([bare, ..found], False)
          False, True -> #(found, False)
          False, False -> #([word, ..found], False)
        }
      }
    }
  })
  |> fn(state) { list.reverse(state.0) }
}

fn result_or(result: Result(a, b), default: a) -> a {
  case result {
    Ok(value) -> value
    Error(_) -> default
  }
}
