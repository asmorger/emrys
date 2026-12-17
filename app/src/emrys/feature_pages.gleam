//// The pages of a feature: its pending specifications, all of them, and the
//// full page with its tests and recorded cases too (engine record 0014).

import emrys/adapter.{Adapter, NoAdapter, NoStack}
import emrys/feature_map
import emrys/files.{type Files}
import emrys/paths
import emrys/report.{Failed, Warned}
import emrys/stacks
import gleam/list
import gleam/result
import gleam/string

pub type Page {
  Pending
  Specs
  /// The specifications, then the tests that carry the feature id.
  Full
}

/// The lines of the page, or the lines that stop it.
pub fn lines(
  files: Files,
  page: Page,
  feature: String,
) -> Result(List(String), List(String)) {
  case feature_map.read(files) {
    Error(fault) -> Error([report.render(Failed(fault))])
    Ok(features) ->
      case list.any(features, fn(known) { known.id == feature }) {
        True ->
          case page {
            Full ->
              result.try(parts(files, page, feature), fn(lines) {
                result.map(tests(files, feature), list.append(lines, _))
              })
            _ -> parts(files, page, feature)
          }
        False ->
          Error([
            report.render(
              Failed(feature_map.not_in_map(paths.read(files), feature)),
            ),
          ])
      }
  }
}

fn parts(
  files: Files,
  page: Page,
  feature: String,
) -> Result(List(String), List(String)) {
  let asked = fn(so_far, adapter) {
    let #(warnings, texts) = so_far
    case adapter {
      NoStack ->
        Ok(#([report.render(Warned(stacks.add_the_first)), ..warnings], texts))
      NoAdapter(stack:, lacks:) ->
        Ok(#(
          [report.render(Warned(adapter.missing(stack, lacks))), ..warnings],
          texts,
        ))
      Adapter(command:, folder:, ..) ->
        case
          adapter.ask(files, command, folder, ["render", feature, mode(page)])
        {
          Ok(text) -> Ok(#(warnings, [without_last_lines(text), ..texts]))
          Error(fault) ->
            Error(list.reverse([report.render(Failed(fault)), ..warnings]))
        }
    }
  }
  case list.try_fold(adapter.all(files), #([], []), asked) {
    Error(lines) -> Error(lines)
    Ok(#(warnings, texts)) ->
      Ok(
        list.flatten([
          list.reverse(warnings),
          heading(page, feature),
          list.filter(texts, fn(text) { text != "" })
            |> list.reverse
            |> body,
        ]),
      )
  }
}

fn mode(page: Page) -> String {
  case page {
    Pending -> "pending"
    Specs | Full -> "all"
  }
}

/// The tests of the feature, from the engine adapter: the tests call the
/// core. With no engine adapter, the warning of the page is enough.
fn tests(files: Files, feature: String) -> Result(List(String), List(String)) {
  case adapter.of_tests(files) {
    Adapter(command:, folder:, ..) ->
      case adapter.ask(files, command, folder, ["render", feature, "tests"]) {
        Ok(text) ->
          case without_last_lines(text) {
            "" ->
              Ok([
                "No tests or recorded cases carry the id \"" <> feature <> "\".",
                "",
              ])
            text -> Ok([text, ""])
          }
        Error(fault) -> Error([report.render(Failed(fault))])
      }
    NoAdapter(..) | NoStack -> Ok([])
  }
}

fn heading(page: Page, feature: String) -> List(String) {
  case page {
    Pending -> [
      "# Pending specifications of \"" <> feature <> "\"",
      "",
      "These specifications are written and the code is not. Read each sentence and each row.",
      "The Product Owner changes Part 1 of the brief if one is wrong.",
      "",
    ]
    Specs | Full -> ["# Specifications of \"" <> feature <> "\"", ""]
  }
}

fn body(texts: List(String)) -> List(String) {
  case texts {
    [] -> ["None."]
    _ -> list.flat_map(texts, fn(text) { [text, ""] })
  }
}

fn without_last_lines(text: String) -> String {
  case string.ends_with(text, "\n") {
    True -> without_last_lines(string.drop_end(text, 1))
    False -> text
  }
}

/// The feature has a pending specification in a stack, from its adapter. A
/// stack with no adapter has none. The error is the fault of an adapter.
pub fn has_pending(files: Files, feature: String) -> Result(Bool, String) {
  list.try_fold(adapter.all(files), False, fn(found, stack) {
    case found, stack {
      True, _ -> Ok(True)
      False, NoAdapter(..) | False, NoStack -> Ok(False)
      False, Adapter(command:, folder:, ..) ->
        adapter.ask(files, command, folder, ["render", feature, "pending"])
        |> result.map(fn(text) { string.trim(text) != "" })
    }
  })
}
