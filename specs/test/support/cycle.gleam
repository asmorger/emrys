//// `emrys cycle report` for the core, with the files of a repository, the
//// answers of git, and the date of today; each file that it writes is kept.

import emrys/cli
import emrys/files.{Files}
import gleam/list
import gleam/string
import support/files as test_files

/// What a run did.
pub type Cycle {
  Cycle(text: String, exit_code: Int, written: List(#(String, String)))
}

@external(erlang, "install_ffi", "put")
fn put(key: String, value: a) -> Nil

@external(erlang, "install_ffi", "get")
fn get(key: String) -> Result(a, Nil)

/// Run `emrys cycle report` on 2026-12-10. git gives these answers, each one
/// for its words, and no other words are right.
pub fn cycle_report(
  content: List(#(String, String)),
  git: List(#(String, Result(String, String))),
) -> Cycle {
  put("written", [])
  let outcome =
    cli.run(
      ["cycle", "report"],
      Files(
        ..test_files.files(content),
        today: fn() { "2026-12-10" },
        write: fn(path, text) {
          let assert Ok(written) = get("written")
          put("written", list.append(written, [#(path, text)]))
          Ok(Nil)
        },
        git: fn(words) {
          case list.key_find(git, string.join(words, " ")) {
            Ok(answer) -> answer
            Error(Nil) -> panic as { "git " <> string.join(words, " ") }
          }
        },
      ),
    )
  let assert Ok(written) = get("written")
  let text = case outcome {
    cli.Answer(text:) | cli.Report(text:) | cli.Refusal(text:) -> text
  }
  Cycle(text, cli.exit_code(outcome), written)
}

/// The last commit.
pub fn head(id: String) -> #(String, Result(String, String)) {
  #("rev-parse --verify -q HEAD^{commit}", Ok(id <> "\n"))
}

/// A commit that git has, or not.
pub fn commit(id: String, has: Bool) -> #(String, Result(String, String)) {
  #("rev-parse --verify -q " <> id <> "^{commit}", case has {
    True -> Ok(id <> "\n")
    False -> Error("")
  })
}

/// The current branch.
pub fn branch(name: String) -> #(String, Result(String, String)) {
  #("rev-parse --abbrev-ref HEAD", Ok(name <> "\n"))
}

/// The briefs that git deleted, "HEAD" for the whole history or "<id>..HEAD":
/// each one with the commit that deleted it.
pub fn deleted(
  range: String,
  briefs: List(#(String, String)),
) -> #(String, Result(String, String)) {
  #(
    "-c core.quotepath=off log --diff-filter=D --name-only --relative --format=commit %H "
      <> range
      <> " -- docs/briefs",
    Ok(
      list.map(briefs, fn(deleted) {
        "commit " <> deleted.0 <> "\n\ndocs/briefs/" <> deleted.1 <> ".md\n"
      })
      |> string.concat,
    ),
  )
}

/// The branches of the planning.
pub fn plans(names: List(String)) -> #(String, Result(String, String)) {
  #(
    "for-each-ref --format=%(refname:short) refs/heads/plan",
    Ok(list.map(names, fn(name) { "plan/" <> name <> "\n" }) |> string.concat),
  )
}

/// A file as it was at a revision.
pub fn file_at(
  revision: String,
  path: String,
  text: String,
) -> #(String, Result(String, String)) {
  #("show " <> revision <> ":./" <> path, Ok(text))
}

/// The text of the one page that the run wrote.
pub fn page(cycle: Cycle) -> String {
  case cycle.written {
    [#(_, text)] -> text
    _ -> panic as "no page, or more than one"
  }
}

/// The part of a page between "<name>" and "</name>", as the template of the
/// tests puts each section.
pub fn section(page: String, name: String) -> String {
  case string.split_once(page, "<" <> name <> ">") {
    Ok(#(_, rest)) ->
      case string.split_once(rest, "</" <> name <> ">") {
        Ok(#(inside, _)) -> inside
        Error(Nil) -> ""
      }
    Error(Nil) -> ""
  }
}
