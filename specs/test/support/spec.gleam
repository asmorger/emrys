//// What each specification file uses: the feature id of the map.

import dream_test/unit.{type UnitNode, with_tags}
import gleam/list

/// Give each specification of a file the feature id of the map, as a tag:
///
///   describe("The commands of emrys", feature("usage", [it(...), pending(...)]))
///
/// "emrys check" reads the id from this call, and the adapters read
/// the tag from the report of the run.
pub fn feature(id: String, specifications: List(UnitNode)) -> List(UnitNode) {
  list.map(specifications, with_tags(_, [id]))
}
