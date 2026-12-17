//// The Feature Map: its text is read as YAML, and checked. This is the one
//// module that calls yamleam (engine record 0004).

import emrys/files.{type Files}
import emrys/paths.{type Paths}
import emrys/settings
import emrys/ticket_words
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string
import yamleam
import yamleam/error
import yamleam/exact
import yamleam/node.{
  type ExactNode, ExactBool, ExactList, ExactMap, ExactNull, ExactNumber,
  ExactString,
}

/// The path of the map, in the folder of the documents.
pub fn path(paths: Paths) -> String {
  paths.docs(paths, "feature-map.yml")
}

/// The horizon of a feature (engine record 0028). Built is a feature that
/// works and has no specification yet: code that existed before emrys.
/// Other is a text that the map does not allow: the map still reads, and the
/// check reports it.
pub type Horizon {
  Now
  Next
  Later
  Shipped
  Built
  Dropped
  Other(text: String)
}

/// The text of a horizon, as the map writes it.
pub fn horizon_text(horizon: Horizon) -> String {
  case horizon {
    Now -> "now"
    Next -> "next"
    Later -> "later"
    Shipped -> "shipped"
    Built -> "built"
    Dropped -> "dropped"
    Other(text) -> text
  }
}

/// The code of the feature works: it is shipped, or it is built. A feature
/// that comes after it can start.
pub fn works(horizon: Horizon) -> Bool {
  case horizon {
    Shipped | Built -> True
    Now | Next | Later | Dropped | Other(_) -> False
  }
}

fn to_horizon(text: String) -> Horizon {
  case text {
    "now" -> Now
    "next" -> Next
    "later" -> Later
    "shipped" -> Shipped
    "built" -> Built
    "dropped" -> Dropped
    _ -> Other(text)
  }
}

/// The id of an area (engine record 0028). It is a type of its own, so that
/// an id of an area is never taken for the id of a feature.
pub type AreaId {
  AreaId(text: String)
}

/// A feature names the id of its area, or none. It comes after the features
/// of "after", and after each feature of the areas of "after_areas".
pub type Feature {
  Feature(
    id: String,
    name: String,
    horizon: Horizon,
    after: List(String),
    area: Option(AreaId),
    after_areas: List(AreaId),
    /// The outcome, as the map writes it, or none.
    outcome: Option(String),
    /// The names of the briefs of the feature, in the order of their work.
    queue: List(String),
    /// The ticket of the feature on a board, as its line "ticket" says.
    ticket: TicketLine,
  )
}

/// The line "ticket" of a feature: none, a ticket in the form of a ticket
/// system that emrys knows, or a text of another form. The check reports a
/// text of another form, and a ticket of a system that is not the system of
/// the settings (`ticket_faults`).
pub type TicketLine {
  NoTicket
  Ticket(text: String)
  NotATicket(text: String)
}

/// The ticket of a feature, or none with no line or with another form.
pub fn ticket_of(feature: Feature) -> Option(String) {
  case feature.ticket {
    Ticket(text:) -> Some(text)
    NoTicket | NotATicket(_) -> None
  }
}

fn to_ticket(text: String) -> TicketLine {
  let known =
    list.any([ticket_words.AzureBoards, ticket_words.GitHubIssues], fn(system) {
      ticket_words.of_word(text, system) == Some(text)
    })
  case text, known {
    "", _ -> NoTicket
    _, True -> Ticket(text)
    _, False -> NotATicket(text)
  }
}

/// The limit of "now" of an area: none, a whole number above 0, or a text
/// that is not one, which the check reports.
pub type AreaLimit {
  NoLimit
  Limit(Int)
  BadLimit(text: String)
}

fn to_limit(text: String) -> AreaLimit {
  case text, int.parse(text) {
    "", _ -> NoLimit
    _, Ok(limit) if limit > 0 -> Limit(limit)
    _, _ -> BadLimit(text)
  }
}

/// An area of features (engine record 0026), and its owner, if the map names
/// one.
pub type Area {
  Area(id: AreaId, name: String, limit: AreaLimit, owner: Option(String))
}

/// A feature of this area.
pub fn in_area(feature: Feature, area: AreaId) -> Bool {
  feature.area == Some(area)
}

/// The areas and the features of the map, in its order.
pub type Map {
  Map(areas: List(Area), features: List(Feature))
}

/// The features of the files: none with no map. A map that cannot be read is
/// a fault.
pub fn read(files: Files) -> Result(List(Feature), String) {
  read_map(files) |> result.map(fn(map) { map.features })
}

/// The areas and the features of the map, or the fault that stops the
/// reading. No map is a map with no areas and no features.
pub fn read_map(files: Files) -> Result(Map, String) {
  let paths = paths.read(files)
  case files.read(path(paths)) {
    Error(Nil) -> Ok(Map([], []))
    Ok(text) -> parse_map_at(paths, text)
  }
}

/// The features in the order of the map, or the fault that stops the reading.
pub fn parse(text: String) -> Result(List(Feature), String) {
  parse_map(text) |> result.map(fn(map) { map.features })
}

/// The areas and the features of the map, or the fault that stops the
/// reading.
pub fn parse_map(text: String) -> Result(Map, String) {
  parse_map_at(paths.at_root(), text)
}

/// The same, for a map at its place in this repository: a fault names its
/// path.
pub fn parse_map_at(paths: Paths, text: String) -> Result(Map, String) {
  map_of(text)
  |> result.map_error(fn(reason) { path(paths) <> ": " <> describe(reason) })
}

/// Why the text is not a map. With one of these, a feature could disappear
/// with no fault, so no command reads such a map.
type Unreadable {
  NotYaml(reason: yamleam.YamlError)
  /// The map has no list "features": no such key, or another form.
  NoFeatureList
  /// The map has the key "areas", and it is not a list.
  AreasNotAList
  /// An item of one of the two lists has no id. The first item is 1.
  NoId(list: String, number: Int)
}

fn map_of(text: String) -> Result(Map, Unreadable) {
  use tree <- result.try(exact.parse(text) |> result.map_error(NotYaml))
  use areas <- result.try(case value(tree, "areas") {
    ExactNull -> Ok([])
    ExactList(items) -> with_ids("areas", items)
    _ -> Error(AreasNotAList)
  })
  use features <- result.map(case value(tree, "features") {
    ExactList(items) -> with_ids("features", items)
    _ -> Error(NoFeatureList)
  })
  Map(list.map(areas, to_area), list.map(features, to_feature))
}

/// The items, when each one has an id.
fn with_ids(
  name: String,
  items: List(ExactNode),
) -> Result(List(ExactNode), Unreadable) {
  list.index_map(items, fn(item, index) {
    case scalar(value(item, "id")) {
      "" -> Error(NoId(name, index + 1))
      _ -> Ok(item)
    }
  })
  |> result.all
}

fn to_area(item: ExactNode) -> Area {
  Area(
    id: AreaId(scalar(value(item, "id"))),
    name: scalar(value(item, "name")),
    limit: to_limit(scalar(value(item, "limit"))),
    owner: optional(scalar(value(item, "owner"))),
  )
}

/// The owner of an area, or none when it has none or the map does not
/// declare it.
pub fn area_owner(areas: List(Area), id: AreaId) -> Option(String) {
  case list.find(areas, fn(area) { area.id == id }) {
    Ok(area) -> area.owner
    Error(Nil) -> None
  }
}

/// The name of an area, or its id when the map has no area with that id.
pub fn area_name(areas: List(Area), id: AreaId) -> String {
  case list.find(areas, fn(area) { area.id == id }) {
    Ok(area) -> area.name
    Error(Nil) -> id.text
  }
}

fn describe(reason: Unreadable) -> String {
  case reason {
    NotYaml(reason:) -> error.to_string(reason)
    NoFeatureList ->
      "the map has no list \"features\". Write \"features:\", and below it one item \"- id: <id>\" for each feature. A map with no feature has \"features: []\"."
    AreasNotAList ->
      "\"areas\" is not a list. Write \"areas:\", and below it one item \"- id: <id>\" for each area."
    NoId(list:, number:) ->
      "number "
      <> int.to_string(number)
      <> " of the list \""
      <> list
      <> "\" has no id. Write its line \"id: <id>\"."
  }
}

fn to_feature(item: ExactNode) -> Feature {
  Feature(
    id: scalar(value(item, "id")),
    name: scalar(value(item, "name")),
    horizon: to_horizon(scalar(value(item, "horizon"))),
    after: ids(value(item, "after")),
    area: optional(scalar(value(item, "area"))) |> option.map(AreaId),
    after_areas: ids(value(item, "after_areas")) |> list.map(AreaId),
    outcome: optional(scalar(value(item, "outcome"))),
    queue: ids(value(item, "queue")),
    ticket: to_ticket(scalar(value(item, "ticket"))),
  )
}

/// Each feature that this one comes after: the features of "after", then
/// the features of the areas of "after_areas", in the order of the map.
pub fn after_all(feature: Feature, features: List(Feature)) -> List(String) {
  let of_areas =
    features
    |> list.filter(fn(other) {
      other.id != feature.id
      && case other.area {
        Some(area) -> list.contains(feature.after_areas, area)
        None -> False
      }
    })
    |> list.map(fn(other) { other.id })
  list.unique(list.append(feature.after, of_areas))
}

fn optional(text: String) -> Option(String) {
  case text {
    "" -> None
    _ -> Some(text)
  }
}

fn value(tree: ExactNode, key: String) -> ExactNode {
  case tree {
    ExactMap(pairs) ->
      case list.key_find(pairs, key) {
        Ok(found) -> found
        Error(Nil) -> ExactNull
      }
    _ -> ExactNull
  }
}

fn scalar(found: ExactNode) -> String {
  case found {
    ExactString(text) | ExactNumber(text) -> text
    ExactBool(True) -> "true"
    ExactBool(False) -> "false"
    ExactNull | ExactList(_) | ExactMap(_) -> ""
  }
}

/// A list, or ids with commas between them.
fn ids(found: ExactNode) -> List(String) {
  case found {
    ExactList(items) -> list.map(items, scalar)
    other -> string.split(scalar(other), ",") |> list.map(string.trim)
  }
  |> list.filter(fn(id) { id != "" })
}

/// Each name that a queue has more than one time, one time each, in order.
pub fn named_twice(queue: List(String)) -> List(String) {
  list.unique(queue)
  |> list.filter(fn(name) { list.count(queue, fn(each) { each == name }) > 1 })
}

/// The text of a map with this queue in the feature of this id: the line
/// "queue" of the feature changes, or a new line comes at the end of the
/// feature. No other line changes. An error when the text has no such
/// feature, or when the new text does not read as this queue.
pub fn with_queue(
  text: String,
  id: String,
  queue: List(String),
) -> Result(String, Nil) {
  with_line(
    text,
    id,
    "queue",
    "[" <> string.join(queue, ", ") <> "]",
    fn(feature) { feature.queue == queue },
  )
}

/// The text of a map with this ticket in the feature of this id, in quotes:
/// YAML reads a "#" with no quotes as a comment. The line "ticket" of the
/// feature changes, or a new line comes at the end of the feature. An error
/// when the text has no such feature, or when the new text does not read as
/// this ticket.
pub fn with_ticket(
  text: String,
  id: String,
  ticket: String,
) -> Result(String, Nil) {
  with_line(text, id, "ticket", "\"" <> ticket <> "\"", fn(feature) {
    feature.ticket == Ticket(ticket)
  })
}

/// The text of a map with this line in the feature of this id. No other line
/// changes. An error when the new text does not read as the feature should.
fn with_line(
  text: String,
  id: String,
  key: String,
  value: String,
  reads: fn(Feature) -> Bool,
) -> Result(String, Nil) {
  let lines = string.split(text, "\n")
  let #(before, from) =
    list.split_while(lines, fn(line) { !starts_feature(line, id) })
  use #(first, rest) <- result.try(case from {
    [first, ..rest] -> Ok(#(first, rest))
    [] -> Error(Nil)
  })
  let dash = indent_of(first)
  let #(inside, after) =
    list.split_while(rest, fn(line) {
      string.trim(line) == "" || indent_of(line) > dash
    })
  // The empty lines at the end of the feature stay below the new line.
  let #(end, body) =
    list.reverse(inside)
    |> list.split_while(fn(line) { string.trim(line) == "" })
  let body = list.reverse(body)
  let line = string.repeat(" ", dash + 2) <> key <> ": " <> value
  let is_queue = fn(each) {
    indent_of(each) == dash + 2
    && string.starts_with(string.trim(each), key <> ":")
  }
  let body = case list.any(body, is_queue) {
    True ->
      list.map(body, fn(each) {
        case is_queue(each) {
          True -> line
          False -> each
        }
      })
    False -> list.append(body, [line])
  }
  let new =
    list.flatten([before, [first], body, list.reverse(end), after])
    |> string.join("\n")
  case parse(new) {
    Ok(features) ->
      case list.find(features, fn(feature) { feature.id == id }) {
        Ok(feature) ->
          case reads(feature) {
            True -> Ok(new)
            False -> Error(Nil)
          }
        Error(Nil) -> Error(Nil)
      }
    Error(_) -> Error(Nil)
  }
}

/// The line starts the feature of this id: "- id: a", with or with no quotes.
fn starts_feature(line: String, id: String) -> Bool {
  case string.trim(line) {
    "- id:" <> word ->
      {
        string.trim(word)
        |> string.replace("\"", "")
        |> string.replace("'", "")
      }
      == id
    _ -> False
  }
}

/// The number of spaces that a line starts with.
fn indent_of(line: String) -> Int {
  string.length(line) - string.length(string.trim_start(line))
}

/// How many features have the horizon "now".
pub fn count_now(features: List(Feature)) -> Int {
  list.count(features, fn(feature) { feature.horizon == Now })
}

/// A fault of the map (engine record 0028). `describe_fault` gives its words.
pub type MapFault {
  /// Feature ids that more than one feature has, in order.
  FeatureIdTwice(ids: List(String))
  FeatureIdNotSlug(id: String)
  /// The id is the word of a brief of no feature, "Feature: none".
  FeatureIdIsNone
  HorizonNotAllowed(feature: String, text: String)
  FeatureHasNoName(feature: String)
  QueueNamesTwice(feature: String, name: String)
  /// The line "ticket" of the feature does not have the form of the ticket
  /// system of the settings.
  TicketNotOfForm(feature: String, text: String, system: ticket_words.System)
  /// The line "ticket" of the feature starts with "#" and has no quotes, so
  /// YAML reads a comment and no value.
  TicketWithNoQuotes(feature: String, text: String)
  AfterUnknownFeature(feature: String, after: String)
  AfterItself(feature: String)
  AfterUnknownArea(feature: String, area: String)
  AfterOwnArea(feature: String, area: String)
  /// The map has areas, and this feature names none.
  FeatureHasNoArea(feature: String)
  FeatureInUnknownArea(feature: String, area: String)
  /// Area ids that more than one area has, in order.
  AreaIdTwice(ids: List(String))
  AreaIdNotSlug(id: String)
  AreaHasNoName(area: String)
  AreaLimitNotAllowed(area: String, text: String)
  AreaOverLimit(name: String, now: Int, limit: Int)
  OverNowLimit(now: Int, limit: Int, file: String)
  InCircle(feature: String)
}

/// The largest number of features with the horizon "now", and the file of
/// the settings that gives it, for the words of the fault.
pub type NowLimit {
  NowLimit(most: Int, file: String)
}

/// The faults of the lines "ticket" of the map, for the ticket system of the
/// settings: a ticket of another form, and a ticket that the text of the map
/// has with no quotes.
pub fn ticket_faults(
  map: Map,
  text: String,
  system: ticket_words.System,
) -> List(MapFault) {
  list.append(
    list.filter_map(map.features, fn(feature) {
      let other = fn(text) { Ok(TicketNotOfForm(feature.id, text, system)) }
      case feature.ticket {
        NoTicket -> Error(Nil)
        NotATicket(text:) -> other(text)
        Ticket(text:) ->
          case ticket_words.of_word(text, system) {
            Some(_) -> Error(Nil)
            None -> other(text)
          }
      }
    }),
    with_no_quotes(string.split(text, "\n"), "", []),
  )
}

/// Each line "ticket: #..." of the text of the map, with the id of the
/// feature above it.
fn with_no_quotes(
  lines: List(String),
  id: String,
  found: List(MapFault),
) -> List(MapFault) {
  case lines {
    [] -> list.reverse(found)
    [line, ..rest] ->
      case string.trim(line) {
        "- id:" <> id -> with_no_quotes(rest, string.trim(id), found)
        "ticket:" <> written ->
          case string.trim(written) {
            "#" <> _ as ticket ->
              with_no_quotes(rest, id, [TicketWithNoQuotes(id, ticket), ..found])
            _ -> with_no_quotes(rest, id, found)
          }
        _ -> with_no_quotes(rest, id, found)
      }
  }
}

/// Each fault of the map, in the order that a person corrects them.
pub fn map_faults(map: Map, now_limit: Int) -> List(MapFault) {
  map_faults_of(map, NowLimit(now_limit, settings.path))
}

/// The faults of the map, with the file of the settings that gives the
/// limit.
pub fn map_faults_of(map: Map, now_limit: NowLimit) -> List(MapFault) {
  let Map(areas:, features:) = map
  let known = list.map(features, fn(feature) { feature.id })
  let area_ids = list.map(areas, fn(area) { area.id })
  list.flatten([
    repeated(known) |> when_any(FeatureIdTwice),
    list.flat_map(features, feature_faults(_, known, area_ids)),
    repeated(list.map(area_ids, fn(id) { id.text }))
      |> when_any(AreaIdTwice),
    list.flat_map(areas, area_faults(_, features)),
    when(
      count_now(features) > now_limit.most,
      OverNowLimit(count_now(features), now_limit.most, now_limit.file),
    ),
    circles(features, known),
  ])
}

/// The words of each fault of the map, with its path.
pub fn faults(map: Map, now_limit: Int) -> List(String) {
  map_faults(map, now_limit) |> list.map(describe_fault)
}

/// The words of the faults, with the file of the settings that gives the
/// limit.
pub fn faults_of(paths: Paths, map: Map, now_limit: NowLimit) -> List(String) {
  map_faults_of(map, now_limit) |> list.map(describe_fault_at(paths, _))
}

/// The words of a fault of the map, with its path at the root.
pub fn describe_fault(fault: MapFault) -> String {
  describe_fault_at(paths.at_root(), fault)
}

/// The words of a fault of the map, with its path in this repository.
pub fn describe_fault_at(paths: Paths, fault: MapFault) -> String {
  let feature = fn(id) { "feature \"" <> id <> "\" " }
  let area = fn(id) { "area \"" <> id <> "\" " }
  let twice = fn(what, ids, each) {
    what
    <> " \""
    <> string.join(ids, " ")
    <> "\" is used two times. Each "
    <> each
    <> " has one id."
  }
  let text = case fault {
    FeatureIdTwice(ids) -> twice("the id", ids, "feature")
    FeatureIdNotSlug(id) ->
      "the id \"" <> id <> "\" must be lower case words with hyphens."
    FeatureIdIsNone ->
      "the id \"none\" is not allowed: \"Feature: none\" in a brief means no feature."
    HorizonNotAllowed(id, text) ->
      feature(id)
      <> "has the horizon \""
      <> text
      <> "\". Use now, next, later, shipped, built, or dropped."
    FeatureHasNoName(id) -> feature(id) <> "has no name."
    QueueNamesTwice(id, name) ->
      feature(id)
      <> "names the brief \""
      <> name
      <> "\" two times in \"queue\"."
    TicketNotOfForm(id, text, system) ->
      feature(id)
      <> "has the ticket \""
      <> text
      <> "\". Write it as "
      <> case system {
        ticket_words.GitHubIssues ->
          "\"" <> ticket_words.form(system) <> "\", in quotes."
        ticket_words.AzureBoards | ticket_words.UnknownSystem(_) ->
          ticket_words.form(system) <> "."
      }
    TicketWithNoQuotes(id, text) ->
      feature(id)
      <> "has a ticket with no quotes. Write it as ticket: \""
      <> text
      <> "\"."
    AfterUnknownFeature(id, after) ->
      feature(id) <> "comes after \"" <> after <> "\", which is not in the map."
    AfterItself(id) -> feature(id) <> "comes after itself."
    AfterUnknownArea(id, name) ->
      feature(id)
      <> "comes after the area \""
      <> name
      <> "\", which is not in the map."
    AfterOwnArea(id, name) ->
      feature(id) <> "comes after its own area \"" <> name <> "\"."
    FeatureHasNoArea(id) ->
      feature(id)
      <> "has no area. The map has areas, so each feature names one."
    FeatureInUnknownArea(id, name) ->
      feature(id)
      <> "names the area \""
      <> name
      <> "\", which is not in the map."
    AreaIdTwice(ids) -> twice("the area id", ids, "area")
    AreaIdNotSlug(id) ->
      "the area id \"" <> id <> "\" must be lower case words with hyphens."
    AreaHasNoName(id) -> area(id) <> "has no name."
    AreaLimitNotAllowed(id, text) ->
      area(id)
      <> "has the limit \""
      <> text
      <> "\". Use a whole number above 0."
    AreaOverLimit(name, now, limit) ->
      int.to_string(now)
      <> " features of the area \""
      <> name
      <> "\" have the horizon \"now\". The limit of the area is "
      <> int.to_string(limit)
      <> ". Move a feature to \"next\"."
    OverNowLimit(now, limit, file) ->
      int.to_string(now)
      <> " features have the horizon \"now\". The limit is "
      <> int.to_string(limit)
      <> " ("
      <> file
      <> "). Move a feature to \"next\"."
    InCircle(id) -> "the dependencies of \"" <> id <> "\" make a circle."
  }
  path(paths) <> ": " <> text
}

/// The ids that are there more than one time, sorted.
fn repeated(known: List(String)) -> List(String) {
  list.unique(known)
  |> list.filter(fn(id) { list.count(known, fn(k) { k == id }) > 1 })
  |> list.sort(string.compare)
}

fn when_any(ids: List(String), fault: fn(List(String)) -> MapFault) {
  case ids {
    [] -> []
    _ -> [fault(ids)]
  }
}

/// The area of a feature: none is a fault only when the map has areas
/// (engine record 0026).
fn area_of_feature(feature: Feature, area_ids: List(AreaId)) -> List(MapFault) {
  case area_ids, feature.area {
    [], _ -> []
    _, None -> [FeatureHasNoArea(feature.id)]
    _, Some(area) ->
      when(
        !list.contains(area_ids, area),
        FeatureInUnknownArea(feature.id, area.text),
      )
  }
}

fn area_faults(area: Area, features: List(Feature)) -> List(MapFault) {
  let limit = case area.limit {
    NoLimit -> []
    Limit(limit) -> {
      let now =
        list.count(features, fn(feature) {
          in_area(feature, area.id) && feature.horizon == Now
        })
      when(now > limit, AreaOverLimit(area.name, now, limit))
    }
    BadLimit(text) -> [AreaLimitNotAllowed(area.id.text, text)]
  }
  list.flatten([
    when(!is_slug(area.id.text), AreaIdNotSlug(area.id.text)),
    when(area.name == "", AreaHasNoName(area.id.text)),
    limit,
  ])
}

fn feature_faults(
  feature: Feature,
  known: List(String),
  area_ids: List(AreaId),
) -> List(MapFault) {
  let id = feature.id
  list.flatten([
    when(!is_slug(id), FeatureIdNotSlug(id)),
    when(id == "none", FeatureIdIsNone),
    case feature.horizon {
      Other(text) -> [HorizonNotAllowed(id, text)]
      Now | Next | Later | Shipped | Built | Dropped -> []
    },
    when(feature.name == "", FeatureHasNoName(id)),
    named_twice(feature.queue) |> list.map(QueueNamesTwice(id, _)),
    list.flat_map(feature.after, fn(dependency) {
      list.append(
        when(
          !list.contains(known, dependency),
          AfterUnknownFeature(id, dependency),
        ),
        when(dependency == id, AfterItself(id)),
      )
    }),
    list.flat_map(feature.after_areas, fn(area) {
      list.append(
        when(!list.contains(area_ids, area), AfterUnknownArea(id, area.text)),
        when(feature.area == Some(area), AfterOwnArea(id, area.text)),
      )
    }),
    area_of_feature(feature, area_ids),
  ])
}

fn circles(features: List(Feature), known: List(String)) -> List(MapFault) {
  let free = resolve(features, known, [])
  known
  |> list.filter(fn(id) { !list.contains(free, id) })
  |> list.map(InCircle)
}

/// The ids whose dependencies all resolve. A dependency on itself, or on an
/// id that is not in the map, has its own fault and is no circle.
fn resolve(
  features: List(Feature),
  known: List(String),
  free: List(String),
) -> List(String) {
  let next =
    list.filter(features, fn(feature) {
      list.contains(free, feature.id)
      || list.all(after_all(feature, features), fn(dependency) {
        dependency == feature.id
        || !list.contains(known, dependency)
        || list.contains(free, dependency)
      })
    })
    |> list.map(fn(feature) { feature.id })
    |> list.unique
  case list.length(next) == list.length(free) {
    True -> next
    False -> resolve(features, known, next)
  }
}

fn when(wrong: Bool, fault: a) -> List(a) {
  case wrong {
    True -> [fault]
    False -> []
  }
}

/// Lower case words with hyphens: "checklist-progress".
pub fn is_slug(id: String) -> Bool {
  string.split(id, "-")
  |> list.all(fn(word) {
    word != ""
    && list.all(string.to_graphemes(word), string.contains(
      "abcdefghijklmnopqrstuvwxyz0123456789",
      _,
    ))
  })
}

/// The fault of a feature that the map does not have.
pub fn not_in_map(paths: Paths, id: String) -> String {
  "Feature \"" <> id <> "\" is not in " <> path(paths) <> "."
}

pub fn area_not_in_map(paths: Paths, id: String) -> String {
  "Area \"" <> id <> "\" is not in " <> path(paths) <> "."
}
