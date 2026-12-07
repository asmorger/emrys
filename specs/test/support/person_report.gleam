//// The report of dream_test for a person, that the adapter of emrys names
//// (engine record 0031): the BDD text of the run, in a file, and only the
//// tests of one feature when a tag is asked. The runner reads its words
//// here, and gives the run to dream_test.

import dream_test/file
import dream_test/reporters/bdd
import dream_test/reporters/json
import dream_test/reporters/types.{type ResultsReporter, Custom} as _
import dream_test/types.{type RunReport, type TestInfo}
import gleam/list
import gleam/option.{type Option, None, Some}

/// What the words after `gleam test --` ask of the runner. It does not read
/// `--only`: dream_test reads it.
pub type Asked {
  Asked(
    /// The report on the standard output.
    output: Output,
    /// A file for the report of a person, a path from the folder specs.
    file: Option(String),
    /// The id of a feature: only the tests that carry it run.
    tag: Option(String),
  )
}

/// The form of the report on the standard output.
pub type Output {
  /// JSON, for the adapter.
  Json
  /// The BDD text, for a person at the terminal.
  Text
}

/// What the words ask. A word that is not known is left for dream_test.
pub fn asked(words: List(String)) -> Asked {
  read(words, Asked(output: Text, file: None, tag: None))
}

fn read(words: List(String), asked: Asked) -> Asked {
  case words {
    [] -> asked
    ["--json", ..rest] -> read(rest, Asked(..asked, output: Json))
    ["--report", path, ..rest] -> read(rest, Asked(..asked, file: Some(path)))
    ["--tag", tag, ..rest] -> read(rest, Asked(..asked, tag: Some(tag)))
    [_, ..rest] -> read(rest, asked)
  }
}

/// The reporters of the run, in the order that they write.
pub fn reporters(asked: Asked) -> List(ResultsReporter) {
  let output = case asked.output {
    Json -> json.new()
    Text -> bdd.new()
  }
  case asked.file {
    None -> [output]
    Some(path) -> [output, Custom(fn(report) { written(report, path) })]
  }
}

/// Whether a test runs: each test with no tag asked, or the tests that
/// carry the tag.
pub fn runs(asked: Asked) -> fn(TestInfo) -> Bool {
  case asked.tag {
    None -> fn(_) { True }
    Some(tag) -> fn(info: TestInfo) { list.contains(info.tags, tag) }
  }
}

/// Writes the BDD text of the run to the file. It says nothing on the
/// standard output, so that the JSON stays the last line: when the file
/// cannot be written, the adapter sees no file.
pub fn written(report: RunReport, path: String) -> String {
  let _ = file.write(path, text(report))
  ""
}

/// The text of the report for a person: the BDD report of dream_test, with
/// no colour.
pub fn text(report: RunReport) -> String {
  bdd.format(report)
}
