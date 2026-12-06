//// The next step of a brief.

import emrys/brief
import emrys/document
import emrys/feature_work
import emrys/files.{type Files}
import emrys/kind

/// The lines of the step, or the lines for a status that is not valid.
pub fn lines(
  files: Files,
  path: String,
  text: String,
) -> Result(List(String), List(String)) {
  let status = document.field(text, "Status")
  let with_brief = fn(next) {
    ["brief   " <> path, "status  " <> status, ..next]
  }
  let step =
    feature_work.kind([], "")
    |> kind.step(status, brief.name(#(path, text)), !files.on_main(path))
  case step {
    Ok(next) -> Ok(with_brief(next))
    Error(fault) -> Error(with_brief(["next    " <> fault]))
  }
}
