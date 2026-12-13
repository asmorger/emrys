//// The next step of a brief.

import emrys/brief.{type Brief}
import emrys/feature_work
import emrys/files.{type Files, Files}
import emrys/git
import emrys/kind.{type NextStep}
import emrys/report.{Field, Noted}
import emrys/settings
import gleam/list
import gleam/option
import gleam/result
import gleam/string

/// The lines of the step, or the lines for a status that is not valid.
pub fn lines(files: Files, found: Brief) -> Result(List(String), List(String)) {
  let path = brief.path(found)
  let with_brief = fn(next) {
    ["brief   " <> path, "status  " <> brief.status(found), ..next]
  }
  case kind.locate(feature_work.shape(), found) {
    Ok(position) ->
      kind.step(position, brief.name(found), !files.on_main(path))
      |> step_lines
      |> with_brief
      |> Ok
    Error(kind.NotAStatus(names:, ..)) ->
      Error(
        with_brief([
          "next    The status is not valid. Use one of: "
          <> string.join(names, " ")
          <> ".",
        ]),
      )
  }
}

/// A brief that is not in the files of this branch: after a fetch of the
/// remote of main, the brief on the planning branch or on main of that
/// remote, and its step. No branch of the person changes (engine record
/// 0036). None with no remote, or when the remote does not have the brief.
pub fn elsewhere(files: Files, path: String) -> Result(List(String), Nil) {
  use remote <- result.try(
    git.remote_of(files, "main") |> option.to_result(Nil),
  )
  // A fetch that fails leaves the branches of the remote that git has.
  let _ = git.fetch(files, remote)
  let plan =
    settings.branch_in_folder(
      settings.read(files),
      "plan/" <> brief.name_of(path),
    )
  [#(plan, False), #("main", True)]
  |> list.find_map(fn(place) {
    let #(branch, is_main) = place
    use text <- result.map(git.file_at(files, remote <> "/" <> branch, path))
    let get = case is_main {
      True -> "git switch main, then git pull"
      False -> "git switch " <> branch
    }
    [
      report.render(Noted(
        "The brief is on "
        <> branch
        <> " of "
        <> remote
        <> ", not on this branch. Get it: "
        <> get
        <> ".",
      )),
      ..case
        lines(
          Files(..files, on_main: fn(_) { is_main }),
          brief.parse(path, text),
        )
      {
        Ok(step) | Error(step) -> step
      }
    ]
  })
}

/// The lines of a step: "next", its lines below it, "skill" and "who".
pub fn step_lines(step: NextStep) -> List(String) {
  list.flatten([
    list.index_map(step.next, fn(line, index) {
      case index {
        0 -> Field("next", line)
        _ -> Field("", line)
      }
    }),
    option.map(step.skill, fn(skill) { [Field("skill", skill)] })
      |> option.unwrap([]),
    [Field("who", step.who)],
  ])
  |> list.map(report.render)
}
