//// The turn of a brief in the queue of its feature. A feature has one
//// implementation in work, and its queue gives the order of its briefs
//// (feature record brief-queue/0001).

import gleam/list
import gleam/option.{type Option}

/// If the implementation of a brief can start.
pub type Turn {
  /// It can start.
  HasTurn
  /// The brief before it in the queue is open.
  After(before: String)
  /// Another brief of the feature has an implementation branch.
  InWork(other: String)
  /// Other briefs of the feature are open, and the queue does not name
  /// this brief.
  NoPlace(others: List(String))
}

/// The turn of the brief of this name. The queue is the line of the map.
/// "open" has the name of each open brief of the feature, with this one.
/// "implementing" has the names of those with an implementation branch.
pub fn turn(
  name: String,
  queue: List(String),
  open: List(String),
  implementing: List(String),
) -> Turn {
  let others = list.filter(open, fn(each) { each != name })
  let by_queue = case
    others,
    list.split_while(in_order(queue, open), fn(each) { each != name })
  {
    [], _ -> HasTurn
    _, #(_, []) -> NoPlace(others)
    _, #(before, _) ->
      case list.last(before) {
        Ok(last) -> After(last)
        Error(Nil) -> HasTurn
      }
  }
  // The order gives the reason first. A brief that is first by the order
  // still waits for an implementation that is in work.
  case by_queue, list.find(others, list.contains(implementing, _)) {
    HasTurn, Ok(other) -> InWork(other)
    found, _ -> found
  }
}

/// The brief that a new implementation builds on: the nearest name before
/// this one in the queue that is closed and waits for its merge, or none.
pub fn base(
  name: String,
  queue: List(String),
  waiting: List(String),
) -> Option(String) {
  list.take_while(queue, fn(each) { each != name })
  |> list.filter(list.contains(waiting, _))
  |> list.last
  |> option.from_result
}

/// The first open brief of the queue: the next one, after a brief closed.
pub fn first(queue: List(String), open: List(String)) -> Option(String) {
  in_order(queue, open) |> list.first |> option.from_result
}

/// The names of the queue that are open, in the order of the queue. A name
/// with no brief is passed over.
fn in_order(queue: List(String), open: List(String)) -> List(String) {
  list.filter(queue, list.contains(open, _))
}
