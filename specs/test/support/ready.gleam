//// A repository with all conditions of "emrys ready", for its tests.

import emrys/files.{type Files, Files}
import support/files.{files_and_programs} as _

pub const good = "Status: accepted\n\nA Feature ID. A stub is PENDING.\n"

pub const settings =
  "gate = 'g all'\n\n[[stacks]]\nname = 'engine'\nadapter = 'e'\n\n[[stacks]]\nname = 'client'\nadapter = 'c'\n"

/// The answers of git, and of the two adapters and the gate. A program that is
/// not here is wrong.
pub fn complete(
  content: List(#(String, String)),
  gate: Result(String, Nil),
) -> Files {
  with_programs(content, [
    #("e results none", Ok("")),
    #("c results none", Ok("")),
    #("g all", gate),
  ])
}

pub fn with_programs(
  content: List(#(String, String)),
  programs: List(#(String, Result(String, Nil))),
) -> Files {
  Files(..files_and_programs(content, programs), git: fn(_) { Ok("") })
}

pub fn content(engine: String, settings: String) -> List(#(String, String)) {
  [
    #("specs/test/core/a_test.gleam", "feature"),
    #("docs/records/engine/1.md", engine),
    #("docs/records/client/1.md", good),
    #("emrys.toml", settings),
    #("docs/architecture/model.c4", "model {}"),
  ]
}
