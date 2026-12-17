//// The next step of a brief.

import emrys/brief.{type Brief}
import emrys/checks
import emrys/feature_map
import emrys/feature_work
import emrys/files.{type Files, Files}
import emrys/git
import emrys/kind.{type NextStep}
import emrys/queue
import emrys/report.{Field, Noted}
import emrys/settings
import emrys/ticket_words
import emrys/worktree_work.{type Held}
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/string

/// The lines of the step, or the lines for a status that is not valid.
pub fn lines(files: Files, found: Brief) -> Result(List(String), List(String)) {
  let path = brief.path(found)
  let with_brief = fn(next) {
    ["brief   " <> path, "status  " <> brief.status(found), ..next]
  }
  case kind.locate(feature_work.shape(), found) {
    Ok(position) -> {
      let env = settings.read(files)
      let planning = case files.on_main(path), in_queue(files, found) {
        True, Some(waits) -> waits
        on_main, _ ->
          kind.planning(on_main:, pull_requests: settings.pull_requests(env))
      }
      let name = brief.name(found)
      let step = kind.step(position, name, planning)
      // The words for the description of a pull request, when the brief has
      // a ticket.
      let words = fn(of, state) {
        ticket_words.of_brief(
          brief.text(found),
          ticket_words.system(settings.ticket_system(env)),
          of,
          state,
        )
      }
      let planning_words =
        words(ticket_words.Planning, settings.planning_ticket_state(env))
      let drafts = settings.draft_pull_requests(env)
      let moment = case drafts {
        True -> feature_work.pull_request_moment(brief.status(found), planning)
        False -> feature_work.NoPullRequestNow
      }
      // A draft pull request is the first line of the step.
      let draft = case moment {
        feature_work.DraftOfPlanning ->
          feature_work.draft_pull_request(
            moment,
            settings.branch_in_folder(env, "plan/" <> name),
            planning_words,
          )
        feature_work.DraftOfImplementation ->
          feature_work.draft_pull_request(
            moment,
            settings.branch_in_folder(env, "impl/" <> name),
            words(
              ticket_words.Implementation,
              settings.implementation_ticket_state(env),
            ),
          )
        feature_work.PlanningIsReady | feature_work.NoPullRequestNow -> None
      }
      // A planning that waits for its pull request: the words for the
      // description, and "ready for review" with draft pull requests.
      case planning, kind.later(position), planning_words, draft {
        _, _, _, Some(line) -> kind.NextStep(..step, next: [line, ..step.next])
        kind.WaitsForPullRequest, [], Some(_), None
        | kind.WaitsForPullRequest, [], None, None
          if drafts || planning_words != None
        ->
          kind.NextStep(..step, next: [
            feature_work.planning_pull_request(name, planning_words, drafts),
          ])
        _, _, _, None -> step
      }
      |> step_lines
      |> with_brief
      |> Ok
    }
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

/// The wait of a brief in the queue of its feature, from the files of the
/// tree. None when the brief has the turn, has an implementation branch
/// already, or has no feature.
fn in_queue(files: Files, found: Brief) -> option.Option(kind.Planning) {
  let name = brief.name(found)
  let prefix = settings.branch_prefix(settings.read(files))
  let branch = fn(of) { settings.in_folder(prefix, "impl/" <> of) }
  use id <- option.then(case brief.feature(found) {
    brief.OfFeature(id) -> Some(id)
    brief.Maintenance | brief.NoFeature -> None
  })
  let open =
    brief.for_feature(checks.brief_texts(files), id) |> list.map(brief.name)
  // One brief asks git nothing.
  use _ <- option.then(case open {
    [] | [_] -> None
    _ -> Some(Nil)
  })
  use _ <- option.then(case git.branch_exists(files, branch(name)) {
    True -> None
    False -> Some(Nil)
  })
  let queue =
    feature_map.read(files)
    |> result.unwrap([])
    |> list.find(fn(feature) { feature.id == id })
    |> result.map(fn(feature) { feature.queue })
    |> result.unwrap([])
  // A brief that is closed on its branch and waits for its pull request is
  // not open for the turn of the briefs after it.
  let waiting =
    closed_and_waiting(files, list.filter(open, fn(other) { other != name }))
  let open = list.filter(open, fn(other) { !list.contains(waiting, other) })
  let implementing =
    list.filter(open, fn(other) {
      other != name && git.branch_exists(files, branch(other))
    })
  case queue.turn(name, queue, open, implementing) {
    queue.HasTurn -> None
    queue.After(before) ->
      Some(kind.WaitsForBrief(before, id, kind.BeforeInQueue))
    queue.InWork(other) ->
      Some(kind.WaitsForBrief(other, id, kind.ImplementationInWork))
    queue.NoPlace(_) -> Some(kind.WaitsForOrder(id))
  }
}

/// The briefs of these names that are closed and wait for their merge: a
/// person merges pull requests, the implementation branch exists, and that
/// branch does not have the brief. Without pull requests, none, and git is
/// not asked.
pub fn closed_and_waiting(files: Files, names: List(String)) -> List(String) {
  let env = settings.read(files)
  case settings.pull_requests(env) {
    False -> []
    True ->
      list.filter(names, fn(name) {
        let branch = settings.branch_in_folder(env, "impl/" <> name)
        git.branch_exists(files, branch)
        && !git.has_path(files, branch, checks.brief_path(files, name))
      })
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

/// A brief that is not in the files of this folder, and that another
/// worktree holds: the note of the folder, and the step of the brief from
/// the commits of that branch. None when the branch has no such brief.
pub fn in_worktree(
  files: Files,
  path: String,
  held: Held,
) -> Result(List(String), Nil) {
  use text <- result.map(worktree_work.brief_text(files, held))
  [
    report.render(Noted(
      "The brief is in the worktree "
      <> worktree_work.place(held)
      <> ", and not in this folder. Continue there.",
    )),
    ..case
      lines(Files(..files, on_main: fn(_) { False }), brief.parse(path, text))
    {
      Ok(step) | Error(step) -> step
    }
  ]
}

/// The line "folder" of a brief whose branch another worktree holds, or no
/// line.
pub fn folder(held: List(Held), found: Brief) -> List(String) {
  case worktree_work.of(held, brief.name(found)) {
    Ok(place) -> [
      report.render(Field(
        "folder",
        worktree_work.place(place) <> ". Continue the work there.",
      )),
    ]
    Error(Nil) -> []
  }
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
