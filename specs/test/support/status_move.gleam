//// The move of a brief to a status, as `emrys brief advance` asks it of the
//// core: the rules of the kind, with no git. The recorded cases of
//// fixtures/brief-status and the tests of the move run it. emrys has no
//// command for the move alone (engine record 0042).

import emrys/brief
import emrys/brief_status
import emrys/checks
import emrys/cli.{type Outcome, Answer, Refusal, Report}
import emrys/files.{type Files}
import emrys/kind
import emrys/report
import gleam/result
import gleam/string

/// The words are the name of the brief, and the new status.
pub fn run(words: List(String), files: Files) -> Outcome {
  case words {
    [name, new] -> move(files, name, new)
    _ -> Refusal("A move takes the name of a brief and a status.")
  }
}

fn move(files: Files, name: String, new: String) -> Outcome {
  let path = checks.brief_path(files, name)
  let change =
    brief.read(files, path)
    |> result.replace_error([path <> " does not exist."])
    |> result.try(brief_status.of_brief(files, _, new))
  case change {
    Error(lines) -> failed(string.join(lines, "\n"))
    Ok(change) ->
      case files.write(brief.path(change.brief), brief.text(change.brief)) {
        Error(Nil) ->
          failed(brief.path(change.brief) <> " could not be written.")
        Ok(Nil) ->
          Answer(
            report.render(
              report.Done(string.join(
                [brief_status.moved(change), ..kind.entered(change.move)],
                "\n      ",
              )),
            ),
          )
      }
  }
}

fn failed(fault: String) -> Outcome {
  Report(report.render(report.Failed(fault)))
}
