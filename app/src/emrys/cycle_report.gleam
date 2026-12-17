//// `emrys report cycle`: one page of HTML for the people who do not read
//// git, for the commits since the newest report (feature cycle-report,
//// engine record 0034). It reads what it needs, decides the page in pure
//// functions, and writes one file.

import emrys/brief.{type Brief}
import emrys/brief_advance
import emrys/checks
import emrys/feature_map.{type Feature}
import emrys/feature_work
import emrys/files.{type Files}
import emrys/git
import emrys/kind
import emrys/paths.{type Paths}
import emrys/record
import emrys/report.{type Said, Done, Failed, Noted, Text, Warned}
import emrys/settings
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string
import nakai
import nakai/attr
import nakai/html.{type Node}

/// The folder of the cycle reports: each kind of report has its own folder
/// in the folder of the reports (engine record 0038).
pub fn folder(paths: Paths) -> String {
  paths.docs(paths, "reports/cycle")
}

/// The old place of the cycle reports, directly in the folder of the reports.
pub fn old_place(paths: Paths) -> String {
  paths.docs(paths, "reports")
}

pub fn template(paths: Paths) -> String {
  paths.templates(paths, "report.html")
}

fn brief_folder(paths: Paths) -> String {
  paths.docs(paths, "briefs")
}

/// A report that exists: its path, the date and the number of its name.
pub type Made {
  Made(path: String, date: String, number: Int)
}

/// A report as the run finds it: what it is in the folder of its kind, and
/// the path where its text is now. The two paths differ for a report of the
/// old place, before its move.
pub type Kept {
  Kept(made: Made, now_at: String)
}

/// Where the cycle starts.
pub type Start {
  /// No report: the cycle starts at the first commit.
  FirstCommit
  /// The newest report, and the full id of its commit.
  Since(report: Made, commit: String)
}

/// A brief in work, and the words of who does the next step.
pub type InWork {
  InWork(brief: Brief, who: String)
}

/// What the report is made of, as it was read.
pub type Read {
  Read(
    today: String,
    last_commit: String,
    start: Start,
    map: List(Feature),
    map_at_start: List(Feature),
    closed: List(Brief),
    in_work: List(InWork),
    proposed: List(String),
    owners: fn(String) -> Option(String),
    /// The folder of the records, where each path of `proposed` starts.
    records: String,
  )
}

/// What the command says, and the exit code that it gives.
pub fn run(files: Files) -> Result(List(Said), List(Said)) {
  let old = old_reports(files)
  case taken(files, old) {
    [] -> {
      let kept = list.append(made(files), old)
      // The run decides with the reports where they will be, then moves them.
      case read(files, kept) {
        Error(fault) -> Error([Failed(fault)])
        Ok(outcome) ->
          case move(files, old) {
            Error(said) -> Error(said)
            Ok(moved) -> written(files, kept, outcome, moved)
          }
      }
    }
    names ->
      Error(
        list.map(names, fn(kept) {
          Failed(
            kept.now_at
            <> " cannot move: "
            <> kept.made.path
            <> " exists already. Move or delete one of the two.",
          )
        }),
      )
  }
}

/// The reports of the old place, the oldest first, each with its path in the
/// folder of the cycle reports.
pub fn old_reports(files: Files) -> List(Kept) {
  let paths = paths.read(files)
  let old_place = old_place(paths)
  let folder = folder(paths)
  files.list(old_place)
  |> list.filter_map(fn(path) {
    made_in(old_place, path)
    |> result.map(fn(made) {
      Kept(
        Made(
          ..made,
          path: folder <> string.drop_start(path, string.length(old_place)),
        ),
        path,
      )
    })
  })
  |> list.sort(fn(a, b) { string.compare(order_of(a.made), order_of(b.made)) })
}

/// The old reports whose name in the new folder is taken.
fn taken(files: Files, old: List(Kept)) -> List(Kept) {
  list.filter(old, fn(kept) { result.is_ok(files.read(kept.made.path)) })
}

/// Move each old report: write it in the new folder, then delete it in the
/// old place. git is not asked (engine record 0038). A fault stops the move.
fn move(files: Files, old: List(Kept)) -> Result(List(Said), List(Said)) {
  list.try_fold(old, [], fn(said, kept) {
    let done =
      files.read(kept.now_at)
      |> result.try(files.write(kept.made.path, _))
      |> result.try(fn(_) { files.remove(kept.now_at) })
    case done {
      Ok(Nil) ->
        Ok(
          list.append(said, [
            Done("moved " <> kept.now_at <> " to " <> kept.made.path),
          ]),
        )
      Error(Nil) ->
        Error(
          list.append(said, [
            Failed("could not move " <> kept.now_at <> " to " <> kept.made.path),
          ]),
        )
    }
  })
}

fn written(
  files: Files,
  kept: List(Kept),
  outcome: Outcome,
  moved: List(Said),
) -> Result(List(Said), List(Said)) {
  case outcome {
    Nothing(since) ->
      Ok(
        list.append(moved, [
          Noted("No commit since " <> since.path <> ". No report is written."),
        ]),
      )
    Report(read, frame) -> {
      let path =
        next_path_at(
          paths.read(files),
          read.today,
          list.map(kept, fn(each) { each.made }),
        )
      case files.write(path, page(read, frame)) {
        Error(Nil) ->
          Error(list.append(moved, [Failed("could not write " <> path)]))
        Ok(Nil) ->
          Ok(
            list.flatten([
              moved,
              branch_warning(git.current_branch(files)),
              [
                Done("wrote " <> path),
                Text("      " <> covers(read)),
                Text("      " <> judged_line(read)),
                Text(
                  "      Read it, then commit it: the next report starts where this one ends.",
                ),
              ],
            ]),
          )
      }
    }
  }
}

fn branch_warning(branch: String) -> List(Said) {
  case branch {
    "main" | "" -> []
    _ -> [
      Warned(
        "This branch is "
        <> branch
        <> ": the report describes it, and not main.",
      ),
    ]
  }
}

fn covers(read: Read) -> String {
  case read.start {
    FirstCommit ->
      "It covers the repository from its first commit to "
      <> short(read.last_commit)
      <> "."
    Since(report:, commit:) ->
      "It covers "
      <> short(commit)
      <> " to "
      <> short(read.last_commit)
      <> ", since "
      <> report.path
      <> "."
  }
}

/// The id of a commit as a person reads it.
pub fn short(id: String) -> String {
  string.slice(id, 0, 7)
}

// Reading

type Outcome {
  Nothing(since: Made)
  Report(read: Read, frame: String)
}

fn read(files: Files, kept: List(Kept)) -> Result(Outcome, String) {
  use last_commit <- result.try(
    git.commit_of(files, "HEAD")
    |> result.replace_error(
      "emrys report cycle needs a repository of git with a commit.",
    ),
  )
  use start <- result.try(start(files, kept))
  case start {
    Since(report:, commit:) if commit == last_commit -> Ok(Nothing(report))
    _ -> {
      let paths = paths.read(files)
      let template = template(paths)
      use frame <- result.try(
        files.read(template)
        |> result.replace_error(template <> " does not exist."),
      )
      use map <- result.try(checks.the_map(files))
      let since = case start {
        FirstCommit -> None
        Since(commit:, ..) -> Some(commit)
      }
      let map_at_start = case since {
        None -> []
        Some(commit) ->
          git.file_at(files, commit, feature_map.path(paths))
          |> result.try(fn(text) {
            feature_map.parse(text) |> result.replace_error(Nil)
          })
          |> result.unwrap([])
      }
      let closed =
        git.deleted(files, since, brief_folder(paths))
        |> list.filter_map(fn(deleted) {
          let #(commit, path) = deleted
          git.file_at(files, commit <> "~1", path)
          |> result.map(brief.parse(path, _))
        })
      Ok(Report(
        Read(
          today: files.today(),
          last_commit:,
          start:,
          map: map.features,
          map_at_start:,
          closed:,
          in_work: in_work(files),
          proposed: proposed(files),
          owners: fn(area) {
            feature_map.area_owner(map.areas, feature_map.AreaId(area))
          },
          records: record.folder(paths),
        ),
        frame,
      ))
    }
  }
}

/// The reports of the folder of the cycle reports.
fn made(files: Files) -> List(Kept) {
  let folder = folder(paths.read(files))
  files.list(folder)
  |> list.filter_map(fn(path) {
    made_in(folder, path) |> result.map(Kept(_, path))
  })
}

/// A cycle report by its path: "docs/reports/cycle/<date>.html" or
/// "docs/reports/cycle/<date>-<number>.html".
pub fn made_of(path: String) -> Result(Made, Nil) {
  made_in(folder(paths.at_root()), path)
}

/// A report directly in a folder, by its path: the name is a date, with or
/// without a number.
pub fn made_in(place: String, path: String) -> Result(Made, Nil) {
  use name <- result.try(case string.split_once(path, place <> "/") {
    Ok(#("", name)) -> Ok(name)
    _ -> Error(Nil)
  })
  use stem <- result.try(case string.ends_with(name, ".html") {
    True -> Ok(string.drop_end(name, 5))
    False -> Error(Nil)
  })
  let date = string.slice(stem, 0, 10)
  use <- guard(is_date(date))
  case string.drop_start(stem, 10) {
    "" -> Ok(Made(path, date, 1))
    "-" <> number ->
      case int.parse(number) {
        Ok(n) if n > 1 -> Ok(Made(path, date, n))
        _ -> Error(Nil)
      }
    _ -> Error(Nil)
  }
}

fn guard(right: Bool, then: fn() -> Result(a, Nil)) -> Result(a, Nil) {
  case right {
    True -> then()
    False -> Error(Nil)
  }
}

fn is_date(text: String) -> Bool {
  case string.split(text, "-") {
    [year, month, day] ->
      string.length(year) == 4
      && string.length(month) == 2
      && string.length(day) == 2
      && list.all([year, month, day], fn(part) { result.is_ok(int.parse(part)) })
    _ -> False
  }
}

/// The newest of the reports: the last by its date, then by its number.
pub fn newest(reports: List(Made)) -> Result(Made, Nil) {
  list.sort(reports, fn(a, b) { string.compare(order_of(a), order_of(b)) })
  |> list.last
}

/// The date, then the number with zeros before it, so that the order of the
/// texts is the order of the reports.
fn order_of(made: Made) -> String {
  made.date <> "-" <> string.pad_start(int.to_string(made.number), 9, "0")
}

/// The path of a new report of today.
pub fn next_path(today: String, reports: List(Made)) -> String {
  next_path_at(paths.at_root(), today, reports)
}

/// The same, in the folder of the cycle reports of this repository.
pub fn next_path_at(
  paths: Paths,
  today: String,
  reports: List(Made),
) -> String {
  let folder = folder(paths)
  let numbers =
    list.filter(reports, fn(made) { made.date == today })
    |> list.map(fn(made) { made.number })
  case list.reduce(numbers, int.max) {
    Error(Nil) -> folder <> "/" <> today <> ".html"
    Ok(highest) ->
      folder <> "/" <> today <> "-" <> int.to_string(highest + 1) <> ".html"
  }
}

fn start(files: Files, kept: List(Kept)) -> Result(Start, String) {
  let newest_kept =
    newest(list.map(kept, fn(each) { each.made }))
    |> result.try(fn(made) { list.find(kept, fn(each) { each.made == made }) })
  case newest_kept {
    Error(Nil) -> Ok(FirstCommit)
    Ok(Kept(made: report, now_at:)) ->
      case files.read(now_at) |> result.map(commit_in) {
        Ok(Some(named)) ->
          git.commit_of(files, named)
          |> result.map(Since(report, _))
          |> result.replace_error(
            report.path
            <> " names the commit "
            <> named
            <> ", which git does not have. Correct the commit in that report, or delete the report.",
          )
        // A report with no line of its commit: the history starts again.
        Ok(None) | Error(Nil) -> Ok(FirstCommit)
      }
  }
}

const commit_mark = "<meta name=\"emrys-commit\" content=\""

/// The commit that a report names in its head.
pub fn commit_in(text: String) -> Option(String) {
  case string.split_once(text, commit_mark) {
    Ok(#(_, rest)) ->
      case string.split_once(rest, "\"") {
        Ok(#(id, _)) if id != "" -> Some(id)
        _ -> None
      }
    Error(Nil) -> None
  }
}

/// The briefs of the working tree, then each brief that is only on its
/// planning branch: not in the working tree, and never closed.
fn in_work(files: Files) -> List(InWork) {
  let pull_requests = settings.pull_requests(settings.read(files))
  let step = fn(item, on_main) {
    InWork(item, who(item, kind.planning(on_main:, pull_requests:)))
  }
  let here =
    checks.brief_texts(files)
    |> list.map(fn(item) { step(item, files.on_main(brief.path(item))) })
  let names = list.map(here, fn(work) { brief.name(work.brief) })
  let brief_folder = brief_folder(paths.read(files))
  let closed =
    git.deleted(files, None, brief_folder)
    |> list.map(fn(deleted) { brief.name_of(deleted.1) })
  let plans =
    brief_advance.in_folder(
      settings.branch_prefix(settings.read(files)),
      "plan",
    )
  let planned =
    git.branches_in(files, plans)
    |> list.filter_map(fn(branch) {
      let name = string.drop_start(branch, string.length(plans) + 1)
      let path = brief_folder <> "/" <> name <> ".md"
      case list.contains(names, name) || list.contains(closed, name) {
        True -> Error(Nil)
        False ->
          git.file_at(files, branch, path)
          |> result.map(fn(text) { step(brief.parse(path, text), False) })
      }
    })
  list.append(here, planned)
}

/// The words of the line "who" of the step of a brief, to the first full
/// stop.
fn who(item: Brief, planning: kind.Planning) -> String {
  case kind.locate(feature_work.shape(), item) {
    Ok(position) -> {
      let who = kind.step(position, brief.name(item), planning).who
      case string.split_once(who, ".") {
        Ok(#(first, _)) -> first
        Error(Nil) -> who
      }
    }
    Error(_) -> ""
  }
}

/// The paths of the records with the status proposed.
fn proposed(files: Files) -> List(String) {
  files.list(record.folder(paths.read(files)))
  |> list.filter(string.ends_with(_, ".md"))
  |> list.sort(string.compare)
  |> list.filter(fn(path) {
    files.read(path) |> result.map(record.is_proposed) |> result.unwrap(False)
  })
}

// The page

/// The template with each mark replaced by its part.
pub fn page(read: Read, frame: String) -> String {
  [
    #("title", text("Cycle report of " <> read.today)),
    #("commit", commit_line(read.last_commit)),
    #("period", text(period(read))),
    #("waiting", inline(waiting(read))),
    #("shipped", inline(shipped(read))),
    #("decisions", inline(decisions_section(read))),
    #("in-work", inline(in_work_section(read))),
    #("next", inline(next(read))),
  ]
  |> list.fold(frame, fn(page, part) {
    string.replace(page, "<!-- emrys:" <> part.0 <> " -->", part.1)
  })
}

fn inline(node: Node) -> String {
  nakai.to_inline_string(node)
}

fn text(words: String) -> String {
  inline(html.Text(words))
}

fn commit_line(id: String) -> String {
  inline(
    html.LeafElement("meta", [
      attr.Attr("name", "emrys-commit"),
      attr.Attr("content", id),
    ]),
  )
}

fn period(read: Read) -> String {
  case read.start {
    FirstCommit ->
      "From the first commit to "
      <> read.today
      <> " · up to "
      <> short(read.last_commit)
    Since(report:, commit:) ->
      report.date
      <> " to "
      <> read.today
      <> " · "
      <> short(commit)
      <> " to "
      <> short(read.last_commit)
  }
}

fn feature_of(read: Read, item: Brief) -> Result(Feature, Nil) {
  case brief.feature(item) {
    brief.OfFeature(id) -> list.find(read.map, fn(f) { f.id == id })
    brief.Maintenance | brief.NoFeature -> Error(Nil)
  }
}

fn is_shipped(feature: Feature) -> Bool {
  feature.horizon == feature_map.Shipped
}

/// Each closed brief whose feature is not shipped today, and each record
/// that is proposed.
pub fn waiting_items(read: Read) -> List(String) {
  let results =
    list.filter_map(read.closed, fn(closed) {
      use feature <- result.try(feature_of(read, closed))
      case is_shipped(feature) {
        True -> Error(Nil)
        False ->
          Ok(
            "The Product Owner accepts the result of \""
            <> feature.name
            <> "\" ("
            <> brief.name(closed)
            <> ")",
          )
      }
    })
  let records =
    list.map(read.proposed, fn(path) { who_accepts(read, path) <> path })
  list.append(results, records)
}

/// Who accepts a record, by its level: the Product Owner for the product,
/// the owner of an area for its area (or the Product Owner, with none), and
/// the architect for a stack or a feature.
fn who_accepts(read: Read, path: String) -> String {
  case
    string.split(string.drop_start(path, string.length(read.records) + 1), "/")
  {
    ["product", ..] -> "The Product Owner accepts "
    ["areas", area, ..] ->
      case read.owners(area) {
        Some(owner) -> owner <> " accepts "
        None -> "The Product Owner accepts "
      }
    _ -> "The architect accepts "
  }
}

fn waiting(read: Read) -> Node {
  list_or(waiting_items(read), "Nothing waits for a person.")
}

fn list_or(items: List(String), nothing: String) -> Node {
  case items {
    [] -> html.p_text([attr.class("note")], nothing)
    _ -> html.ul([], list.map(items, html.li_text([], _)))
  }
}

/// The features that are shipped today and were not at the start, with
/// their outcomes.
pub fn newly_shipped(read: Read) -> List(Feature) {
  list.filter(read.map, fn(feature) {
    is_shipped(feature)
    && !list.any(read.map_at_start, fn(before) {
      before.id == feature.id && is_shipped(before)
    })
  })
}

/// "<feature name> (<brief>)" for each closed brief of a feature that is
/// shipped today.
pub fn changed(read: Read) -> List(String) {
  list.filter_map(read.closed, fn(closed) {
    use feature <- result.try(feature_of(read, closed))
    case is_shipped(feature) {
      True -> Ok(feature.name <> " (" <> brief.name(closed) <> ")")
      False -> Error(Nil)
    }
  })
}

fn shipped(read: Read) -> Node {
  let features = newly_shipped(read)
  let changes = changed(read)
  case features, changes {
    [], [] ->
      html.p_text([attr.class("note")], "Nothing shipped in this cycle.")
    _, _ ->
      html.Fragment(
        list.flatten([
          case features {
            [] -> []
            _ -> [
              html.ul(
                [],
                list.map(features, fn(feature) {
                  html.li([], [
                    html.strong_text([], feature.name),
                    html.Text(ticket_after(feature) <> outcome_after(feature)),
                  ])
                }),
              ),
            ]
          },
          case changes {
            [] -> []
            _ -> [
              html.h3_text([], "Changed"),
              html.ul([], list.map(changes, html.li_text([], _))),
            ]
          },
        ]),
      )
  }
}

/// The ticket of a feature in brackets, after its name, or nothing.
fn ticket_after(feature: Feature) -> String {
  case feature_map.ticket_of(feature) {
    None -> ""
    Some(ticket) -> " (" <> ticket <> ")"
  }
}

fn outcome_after(feature: Feature) -> String {
  case feature.outcome {
    None -> ""
    Some(outcome) -> ": " <> outcome
  }
}

/// The name of the feature of a brief, as a cell of a table.
fn feature_cell(read: Read, item: Brief) -> String {
  case brief.feature(item) {
    brief.Maintenance -> "Maintenance"
    brief.NoFeature -> "-"
    brief.OfFeature(id) ->
      feature_of(read, item)
      |> result.map(fn(feature) { feature.name })
      |> result.unwrap(id)
  }
}

// The decisions of the Product Owner

/// The rows of "Decisions of the Product Owner": each brief that was closed
/// in the cycle, the name of its feature, and the count of its decisions as
/// it was at its close.
pub fn decision_rows(read: Read) -> List(List(String)) {
  list.map(read.closed, fn(closed) {
    [
      brief.name(closed),
      feature_cell(read, closed),
      int.to_string(feature_work.decisions(brief.text(closed))),
    ]
  })
}

/// The decisions of the closed briefs of the cycle, as one number.
pub fn decisions_judged(read: Read) -> Int {
  list.fold(read.closed, 0, fn(sum, closed) {
    sum + feature_work.decisions(brief.text(closed))
  })
}

const no_brief_closed = "No brief was closed in this cycle."

/// The words of the sum, with real words for one: "17 decisions in 2 briefs".
/// The kind of the briefs is "" or "closed ".
pub fn sum_words(decisions: Int, briefs: Int, kind: String) -> String {
  counted(decisions, "decision") <> " in " <> counted(briefs, kind <> "brief")
}

fn counted(count: Int, word: String) -> String {
  int.to_string(count)
  <> " "
  <> word
  <> case count {
    1 -> ""
    _ -> "s"
  }
}

/// What the command says about the decisions of the cycle.
pub fn judged_line(read: Read) -> String {
  case read.closed {
    [] -> no_brief_closed
    closed ->
      "The Product Owner judged "
      <> sum_words(decisions_judged(read), list.length(closed), "closed ")
      <> "."
  }
}

fn decisions_section(read: Read) -> Node {
  case decision_rows(read) {
    [] -> html.p_text([attr.class("note")], no_brief_closed)
    rows ->
      html.Fragment([
        html.table([], [
          html.thead([], [
            html.tr(
              [],
              list.map(["Brief", "Feature", "Decisions"], html.th_text([], _)),
            ),
          ]),
          html.tbody(
            [],
            list.map(rows, fn(row) {
              html.tr([], list.map(row, html.td_text([], _)))
            }),
          ),
        ]),
        html.p_text(
          [],
          sum_words(decisions_judged(read), list.length(rows), ""),
        ),
      ])
  }
}

/// The rows of "In work": the brief, the name of its feature, its status,
/// and who does the next step.
pub fn in_work_rows(read: Read) -> List(List(String)) {
  list.map(read.in_work, fn(work) {
    [
      brief.name(work.brief),
      feature_cell(read, work.brief),
      brief.status(work.brief),
      work.who,
    ]
  })
}

fn in_work_section(read: Read) -> Node {
  case in_work_rows(read) {
    [] -> html.p_text([attr.class("note")], "No brief is in work.")
    rows ->
      html.table([], [
        html.thead([], [
          html.tr(
            [],
            list.map(["Brief", "Feature", "Status", "Next"], html.th_text([], _)),
          ),
        ]),
        html.tbody(
          [],
          list.map(rows, fn(row) {
            html.tr([], list.map(row, html.td_text([], _)))
          }),
        ),
      ])
  }
}

/// The features that are "now" with no brief, then the features that are
/// "next", in the order of the map.
pub fn next_items(read: Read) -> List(String) {
  let with_brief =
    list.filter_map(read.in_work, fn(work) {
      case brief.feature(work.brief) {
        brief.OfFeature(id) -> Ok(id)
        brief.Maintenance | brief.NoFeature -> Error(Nil)
      }
    })
  let now =
    list.filter(read.map, fn(feature) {
      feature.horizon == feature_map.Now
      && !list.contains(with_brief, feature.id)
    })
    |> list.map(fn(feature) {
      feature.name <> ticket_after(feature) <> ": no brief yet"
    })
  let next =
    list.filter(read.map, fn(feature) { feature.horizon == feature_map.Next })
    |> list.map(fn(feature) {
      feature.name <> ticket_after(feature) <> outcome_after(feature)
    })
  list.append(now, next)
}

fn next(read: Read) -> Node {
  list_or(next_items(read), "Nothing is next in the map.")
}
