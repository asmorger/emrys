//// The trailers of a commit of a decision: three lines that a program reads,
//// as the last paragraph of the message. The subject stays prose for a
//// person (feature record advance/0008).

import emrys/brief.{type FeatureRef, Maintenance, NoFeature, OfFeature}
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string

/// The format of the trailers. It changes only when a reader of this format
/// would read a trailer wrongly.
pub const format = "1"

/// What a commit of `emrys brief advance` records.
pub type Event {
  /// The brief got this status of its kind.
  Reached(status: String)
  /// The planning was merged into main.
  PlanningMerged
  /// The implementation was merged into main.
  ImplementationMerged
  /// The implementation was approved, and a person merges its pull request.
  ImplementationApproved
  /// The change does not continue, and the brief was deleted.
  Dropped
}

/// One decision, or one of the decisions of a fast-forward.
pub type Route {
  OneDecision
  InFastForward
}

/// The word of an event, as the glossary gives it.
pub fn word(event: Event) -> String {
  case event {
    Reached(status:) -> status
    PlanningMerged -> "planning-merged"
    ImplementationMerged -> "implementation-merged"
    ImplementationApproved -> "implementation-approved"
    Dropped -> "dropped"
  }
}

/// The three trailers of a decision about the brief with this name. The
/// person is the text of `--by`, whole: a reader does not split it.
pub fn lines(
  feature: FeatureRef,
  name: String,
  event: Event,
  route: Route,
  by: String,
) -> List(String) {
  [
    event_line(feature, name, event)
      <> case route {
      OneDecision -> ""
      InFastForward -> " fast-forward"
    },
    "Emrys-Decided-By: " <> by,
    "Emrys-Format: " <> format,
  ]
}

/// The message of a commit records this event of this brief.
pub fn records(
  message: String,
  feature: FeatureRef,
  name: String,
  event: Event,
) -> Bool {
  string.split(message, "\n")
  |> list.contains(event_line(feature, name, event))
}

fn event_line(feature: FeatureRef, name: String, event: Event) -> String {
  "Emrys-Event: " <> feature_word(feature) <> "/" <> name <> " " <> word(event)
}

/// The message of a commit: its subject, an empty line, and the trailers.
/// The ticket of the brief is a paragraph of its own between them, so that
/// the trailers stay the last paragraph (feature ticket-in-commits).
pub fn message(
  subject: String,
  ticket: Option(String),
  trailers: List(String),
) -> String {
  subject
  <> "\n\n"
  <> case ticket {
    Some(ticket) -> ticket <> "\n\n"
    None -> ""
  }
  <> join(trailers)
}

fn join(lines: List(String)) -> String {
  case lines {
    [] -> ""
    [line] -> line
    [line, ..rest] -> line <> "\n" <> join(rest)
  }
}

/// The first part of the path of an event: the id of the feature, or "none"
/// for a brief of no feature.
fn feature_word(feature: FeatureRef) -> String {
  case feature {
    OfFeature(id:) -> id
    Maintenance | NoFeature -> "none"
  }
}
