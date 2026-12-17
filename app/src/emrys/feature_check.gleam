//// Compares the results of a feature's specifications with the map, and with
//// the brief of the feature.

import emrys/adapter.{type Adapter, Adapter, NoAdapter, NoStack}
import emrys/brief
import emrys/checks.{type Printed, Fault, Line}
import emrys/feature_map.{type Feature}
import emrys/files.{type Files}
import emrys/paths
import emrys/report.{Done, Skipped, Text, Warned}
import emrys/settings
import emrys/stacks
import gleam/int
import gleam/list
import gleam/result
import gleam/string

type Counts {
  Counts(passed: Int, failed: Int, pending: Int)
}

/// The lines of the check. A feature that the map does not have gives no
/// lines, and its fault.
pub fn lines(files: Files, id: String) -> Result(List(Printed), String) {
  use features <- result.try(feature_map.read(files))
  use feature <- result.map(
    list.find(features, fn(feature) { feature.id == id })
    |> result.replace_error(feature_map.not_in_map(paths.read(files), id)),
  )
  let adapters = adapter.all(files)
  let ran =
    list.any(adapters, fn(adapter) {
      case adapter {
        Adapter(..) -> True
        NoAdapter(..) | NoStack -> False
      }
    })
  let results = list.map(adapters, results(files, _, id))
  let printed = list.flat_map(results, fn(result) { result.0 })
  case ran {
    False ->
      list.append(printed, [
        Line(Skipped(
          "feature verify for \""
          <> id
          <> "\": no adapters in "
          <> settings.path
          <> ".",
        )),
      ])
    True -> list.append(printed, compare(files, feature, sum(results), printed))
  }
}

fn results(
  files: Files,
  adapter: Adapter,
  id: String,
) -> #(List(Printed), Counts) {
  case adapter {
    NoStack -> #([Line(Warned(stacks.add_the_first))], Counts(0, 0, 0))
    NoAdapter(stack:, lacks:) -> #(
      [
        Line(Warned(
          adapter.missing(stack, lacks)
          <> " The "
          <> stack
          <> " specifications are not checked.",
        )),
      ],
      Counts(0, 0, 0),
    )
    Adapter(stack:, command:, folder:) ->
      case adapter.ask(files, command, folder, ["results", id]) {
        Error(fault) -> #([Fault(fault)], Counts(0, 0, 0))
        Ok(text) -> {
          let lines = string.split(text, "\n")
          #(
            starting_with(lines, "failed")
              |> list.map(fn(line) {
                Line(Text("      " <> stack <> ": " <> line))
              }),
            Counts(
              passed: list.length(starting_with(lines, "passed")),
              failed: list.length(starting_with(lines, "failed")),
              pending: list.length(starting_with(lines, "pending")),
            ),
          )
        }
      }
  }
}

fn starting_with(lines: List(String), word: String) -> List(String) {
  list.filter(lines, string.starts_with(_, word))
}

fn sum(results: List(#(List(Printed), Counts))) -> Counts {
  list.fold(results, Counts(0, 0, 0), fn(total, result) {
    Counts(
      passed: total.passed + { result.1 }.passed,
      failed: total.failed + { result.1 }.failed,
      pending: total.pending + { result.1 }.pending,
    )
  })
}

fn compare(
  files: Files,
  feature: Feature,
  counts: Counts,
  before: List(Printed),
) -> List(Printed) {
  let in_work =
    result.is_ok(brief.of_feature(checks.brief_texts(files), feature.id))
  let faults =
    [
      #(
        feature_map.works(feature.horizon) && counts.failed > 0,
        "Feature \""
          <> feature.id
          <> "\" is "
          <> feature_map.horizon_text(feature.horizon)
          <> ", and "
          <> int.to_string(counts.failed)
          <> " of its specifications fail.",
      ),
      #(
        feature.horizon == feature_map.Shipped && counts == Counts(0, 0, 0),
        "Feature \""
          <> feature.id
          <> "\" is shipped, and it has no specification.",
      ),
      #(
        counts.pending > 0 && !in_work,
        "Feature \""
          <> feature.id
          <> "\" has "
          <> int.to_string(counts.pending)
          <> " pending specifications and no brief. Pending work must belong to a brief in work.",
      ),
    ]
    |> list.filter_map(fn(rule) {
      case rule.0 {
        True -> Ok(Fault(rule.1))
        False -> Error(Nil)
      }
    })
  let end = case list.any(before, checks.is_fault), faults {
    False, [] -> [Line(Done("feature " <> feature.id))]
    _, _ -> faults
  }
  [
    Line(Text(
      "      "
      <> feature.id
      <> " ("
      <> feature_map.horizon_text(feature.horizon)
      <> "): "
      <> int.to_string(counts.passed)
      <> " passed, "
      <> int.to_string(counts.failed)
      <> " failed, "
      <> int.to_string(counts.pending)
      <> " pending, brief in work: "
      <> case in_work {
        True -> "yes"
        False -> "no"
      },
    )),
    ..end
  ]
}
