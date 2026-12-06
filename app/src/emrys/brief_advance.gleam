//// The bookkeeping of a decision: the status, the commit with the name of
//// the person, the branches, and the local merges (engine record 0010).
////
//// Each step adds the lines that a person reads. A fault gives the lines
//// before it, and then its own.

import emrys/brief
import emrys/brief_next
import emrys/brief_status
import emrys/checks.{Fault, FileFault, Line}
import emrys/document
import emrys/feature_map
import emrys/feature_work
import emrys/files.{type Files}
import emrys/kind
import emrys/new_records
import emrys/settings
import gleam/int
import gleam/list
import gleam/result
import gleam/string

/// The words of the command.
pub type Asked {
  Asked(name: String, by: String)
  /// The words name no person.
  NoPerson(name: String)
  NotAsked
}

pub fn asked(words: List(String)) -> Asked {
  case words_of(words, [], "") {
    Ok(#([name], "")) if name != "" -> NoPerson(name)
    Ok(#([name], by)) if name != "" -> Asked(name, by)
    _ -> NotAsked
  }
}

fn words_of(
  words: List(String),
  names: List(String),
  by: String,
) -> Result(#(List(String), String), Nil) {
  case words {
    [] -> Ok(#(list.reverse(names), by))
    ["--by"] -> Ok(#(list.reverse(names), ""))
    ["--by", by, ..rest] -> words_of(rest, names, by)
    ["--by=" <> by, ..rest] -> words_of(rest, names, by)
    [name, ..rest] -> words_of(rest, [name, ..names], by)
  }
}

pub fn no_person(name: String) -> String {
  "Give the person who made the decision: emrys brief advance "
  <> name
  <> " --by \"<name of the person>\". An agent does not decide a status."
}

/// What all steps of one advance know.
type Work {
  Work(
    files: Files,
    path: String,
    name: String,
    by: String,
    plan: String,
    impl: String,
    pull_requests: Bool,
  )
}

type Steps =
  Result(List(String), List(String))

pub fn advance(files: Files, name: String, by: String) -> Steps {
  let path = checks.brief_path(name)
  let name = brief.name(#(path, ""))
  let work =
    Work(
      files:,
      path:,
      name:,
      by:,
      plan: "plan/" <> name,
      impl: "impl/" <> name,
      pull_requests: files.read(settings.path)
        |> result.unwrap("")
        |> settings.pull_requests,
    )
  use _ <- needs(
    has(work, ["rev-parse", "--is-inside-work-tree"]),
    [],
    "This folder is not a git repository.",
  )
  use _ <- needs(
    has(work, ["rev-parse", "--verify", "-q", "main"]),
    [],
    "No branch named main.",
  )
  let branch = current_branch(work)
  case files.read(path) {
    Error(Nil) -> land(work, branch)
    Ok(text) -> {
      let status = document.field(text, "Status")
      let names = kind.names(feature_work.kind([], ""))
      let after =
        list.drop_while(names, fn(found) { found != status }) |> list.drop(1)
      case list.contains(names, status), after {
        False, _ ->
          fail(
            [],
            "The status \""
              <> status
              <> "\" is not valid. Use one of: "
              <> string.join(names, " ")
              <> ".",
          )
        True, [] -> {
          use _ <- needs(
            is_clean(work),
            [],
            "Some changes are not committed. Commit them, then run this command again.",
          )
          use lines <- result.try(to_implementation(work, []))
          with_next(work, text, lines)
        }
        True, [new, ..later] -> plan(work, branch, text, new, later == [])
      }
    }
  }
}

/// The next status of the planning: its branch, the checks, and the commit.
fn plan(
  work: Work,
  branch: String,
  text: String,
  new: String,
  is_last: Bool,
) -> Steps {
  use lines <- result.try(on_plan_branch(work, branch))
  use _ <- result.try(case is_last {
    True -> records_accepted(work, text, lines)
    False -> Ok(lines)
  })
  use change <- result.try(
    brief_status.change(work.files, work.path, new)
    |> result.map_error(fn(fault) {
      list.append(lines, ["FAIL  " <> string.join(fault, "\n")])
    }),
  )
  use _ <- needs(
    work.files.write(work.path, change.text) |> result.is_ok,
    lines,
    work.path <> " could not be written.",
  )
  let lines = list.append(lines, ["ok    " <> first(change.lines)])
  let faults =
    list.filter_map(checks.changed(work.files), fn(printed) {
      case printed {
        Fault(text:) | FileFault(text:, ..) -> Ok("FAIL  " <> text)
        Line(_) -> Error(Nil)
      }
    })
  let status = document.field(text, "Status")
  case faults {
    [_, ..] -> {
      let _ = work.files.write(work.path, text)
      fail(
        list.append(lines, faults),
        "The checks fail, so nothing was committed and the status is \""
          <> status
          <> "\" again. Correct the faults, then run this command again.",
      )
    }
    [] -> {
      use lines <- result.try(commit(work, text, status, new, lines))
      use lines <- result.try(case is_last {
        True -> to_implementation(work, lines)
        False -> Ok(lines)
      })
      with_next(work, change.text, lines)
    }
  }
}

fn on_plan_branch(work: Work, branch: String) -> Steps {
  let exists = has(work, ["rev-parse", "--verify", "-q", work.plan])
  case branch {
    "main" if exists ->
      fail(
        [],
        "The planning branch "
          <> work.plan
          <> " exists already. Run: git checkout "
          <> work.plan,
      )
    "main" ->
      git(work, ["checkout", "-q", "-b", work.plan], [], fn() {
        "Could not create the branch " <> work.plan <> "."
      })
      |> result.map(fn(_) { ["ok    created the branch " <> work.plan] })
    _ if branch == work.plan -> Ok([])
    _ ->
      fail(
        [],
        "The planning of this brief belongs on the branch "
          <> work.plan
          <> ". You are on \""
          <> branch
          <> "\".",
      )
  }
}

/// The code is built on the records of the stacks, so the architect accepts
/// them before the last status.
fn records_accepted(work: Work, text: String, lines: List(String)) -> Steps {
  case feature_work.architecture(text) {
    False -> Ok(lines)
    True -> {
      let added = new_records.added(work.files, "main...HEAD")
      let proposed =
        list.find(added, fn(path) {
          let record = work.files.read(path) |> result.unwrap("")
          document.field(record, "Status") == "proposed"
        })
      case added, proposed {
        [], _ ->
          fail(
            lines,
            "\"Architecture\" is yes, but the planning adds no engine or client record. Write it now (emrys record new <engine|client> <slug>), so the architect decides the shape before the code.",
          )
        _, Ok(path) ->
          fail(
            lines,
            path
              <> " has the status proposed. The architect accepts it before \"specified\": the code is built on it.",
          )
        _, Error(Nil) -> Ok(lines)
      }
    }
  }
}

fn commit(
  work: Work,
  before: String,
  status: String,
  new: String,
  lines: List(String),
) -> Steps {
  let message =
    "Brief " <> work.name <> ": " <> new <> " (decided by " <> work.by <> ")"
  let committed =
    work.files.git(["add", "-A"])
    |> result.try(fn(_) { work.files.git(["commit", "-q", "-m", message]) })
  case committed {
    Error(said) -> {
      // The status and what git holds for the commit go back.
      let _ = work.files.write(work.path, before)
      let _ = work.files.git(["add", "--", work.path])
      fail(
        lines,
        "The commit failed, and the status is \""
          <> status
          <> "\" again."
          <> files.said(said),
      )
    }
    Ok(_) -> {
      let count =
        work.files.git(["show", "--name-only", "--format=", "HEAD"])
        |> result.unwrap("")
        |> document.lines
        |> list.count(fn(line) { line != "" })
      Ok(
        list.append(lines, [
          "ok    committed on "
          <> work.plan
          <> ": \""
          <> message
          <> "\" ("
          <> int.to_string(count)
          <> " file(s))",
        ]),
      )
    }
  }
}

/// The branch of the implementation, after the planning is on main.
fn to_implementation(work: Work, lines: List(String)) -> Steps {
  let is_there = current_branch(work) == work.impl
  let exists = has(work, ["rev-parse", "--verify", "-q", work.impl])
  let is_on_main = has(work, ["cat-file", "-e", "main:./" <> work.path])
  case is_there, exists, is_on_main || !work.pull_requests {
    True, _, _ -> Ok(lines)
    False, True, _ ->
      git(work, ["checkout", "-q", work.impl], lines, fn() {
        "Could not switch to the branch " <> work.impl <> "."
      })
      |> result.map(fn(_) {
        list.append(lines, ["ok    switched to the branch " <> work.impl])
      })
    // The next step names the pull request.
    False, False, False -> Ok(lines)
    False, False, True -> {
      use lines <- result.try(case is_on_main {
        True -> Ok(lines)
        False -> merge_plan(work, lines)
      })
      use _ <- result.map(
        git(work, ["checkout", "-q", "-b", work.impl, "main"], lines, fn() {
          "Could not create the branch " <> work.impl <> " from main."
        }),
      )
      list.append(lines, [
        "ok    created the branch " <> work.impl <> " from main",
      ])
    }
  }
}

fn merge_plan(work: Work, lines: List(String)) -> Steps {
  use _ <- result.map(merge(
    work,
    work.plan,
    "Merge the planning of " <> work.name <> " (specified by " <> work.by <> ")",
    lines,
    ", then run this command again.",
  ))
  list.append(lines, [
    "ok    merged "
    <> work.plan
    <> " into main (specified by "
    <> work.by
    <> ")",
  ])
}

/// After the close, the brief is gone. What remains is to land the
/// implementation.
fn land(work: Work, branch: String) -> Steps {
  use _ <- needs(
    branch == work.impl,
    [],
    work.path
      <> " does not exist on the branch \""
      <> branch
      <> "\". For a new change: emrys brief new "
      <> work.name
      <> " <feature>",
  )
  use _ <- needs(
    is_clean(work),
    [],
    "The brief is closed, but some changes are not committed. Commit them, then run this command again.",
  )
  case work.pull_requests {
    True ->
      Ok([
        "next    Open the implementation pull request for the branch "
        <> work.impl
        <> ". The architect or the lead developer approves it.",
      ])
    False -> {
      use _ <- result.map(merge(
        work,
        work.impl,
        "Merge the implementation of "
          <> work.name
          <> " (approved by "
          <> work.by
          <> ")",
        [],
        ".",
      ))
      [
        "ok    merged "
          <> work.impl
          <> " into main (approved by "
          <> work.by
          <> ")",
        "next    The Product Owner compares the result with the done-when sentence, and decides the horizon of the feature in "
          <> feature_map.path
          <> ".",
        "who     Product Owner",
      ]
    }
  }
}

fn merge(
  work: Work,
  branch: String,
  message: String,
  lines: List(String),
  end: String,
) -> Steps {
  let fault = fn() {
    "The merge of " <> branch <> " into main failed. Resolve it by hand" <> end
  }
  use _ <- result.try(git(work, ["checkout", "-q", "main"], lines, fault))
  git(work, ["merge", "-q", "--no-ff", branch, "-m", message], lines, fault)
}

fn with_next(work: Work, text: String, lines: List(String)) -> Steps {
  brief_next.lines(work.files, work.path, text)
  |> result.map(fn(next) { list.flatten([lines, [""], next]) })
}

/// Run git. The lines go on, or they end with the fault and what git said.
fn git(
  work: Work,
  words: List(String),
  lines: List(String),
  fault: fn() -> String,
) -> Steps {
  case work.files.git(words) {
    Ok(_) -> Ok(lines)
    Error(said) -> fail(lines, fault() <> files.said(said))
  }
}

fn has(work: Work, words: List(String)) -> Bool {
  result.is_ok(work.files.git(words))
}

fn current_branch(work: Work) -> String {
  work.files.git(["rev-parse", "--abbrev-ref", "HEAD"])
  |> result.unwrap("")
  |> string.trim
}

/// A warning of git is not a change: a change has two signs and a space.
fn is_clean(work: Work) -> Bool {
  case work.files.git(["status", "--porcelain"]) {
    Error(_) -> False
    Ok(text) ->
      document.lines(text)
      |> list.all(fn(line) { string.slice(line, 2, 1) != " " })
  }
}

fn needs(
  is_so: Bool,
  lines: List(String),
  fault: String,
  next: fn(Nil) -> Steps,
) -> Steps {
  case is_so {
    True -> next(Nil)
    False -> fail(lines, fault)
  }
}

fn fail(lines: List(String), fault: String) -> Steps {
  Error(list.append(lines, ["FAIL  " <> fault]))
}

fn first(lines: List(String)) -> String {
  list.first(lines) |> result.unwrap("")
}
