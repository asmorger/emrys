//// What each specification file of the stack @@stack@@ uses: the feature id of the map. emrys
//// wrote it from the template dream_test, and it belongs to the team now.

import dream_test/unit.{type UnitNode, with_tags}
import gleam/list

/// Give each specification of a file the feature id of the map, as a tag:
///
///   describe("The commands", feature("usage", [it(...), pending(...)]))
///
/// "emrys check" reads the id from this call, and the adapter reads the tag
/// from the results of the run.
pub fn feature(id: String, specifications: List(UnitNode)) -> List(UnitNode) {
  list.map(specifications, with_tags(_, [id]))
}
