//// `emrys settings migrate`: write emrys.toml from the old file of the
//// settings, and delete the old file. The module of the settings knows the
//// two files, and the two names of each setting (engine record 0045).

import emrys/files.{type Files}
import emrys/report.{type Said, Done, Failed, Text}
import emrys/settings.{type MigrationFault}
import gleam/list

/// What the command does, from the two files of the settings.
pub type Plan {
  /// emrys.toml exists: emrys reads it already.
  TomlExists
  /// The root has no old file of the settings.
  NothingToMigrate
  /// The old file has faults: nothing is written.
  Faults(List(MigrationFault))
  /// Write this text of emrys.toml, then delete the old file.
  Migrate(toml: String)
}

/// The decision. Each text is the text of the file, or none.
pub fn plan(toml: Result(String, Nil), env: Result(String, Nil)) -> Plan {
  case toml, env {
    Ok(_), _ -> TomlExists
    Error(Nil), Error(Nil) -> NothingToMigrate
    Error(Nil), Ok(text) ->
      case settings.to_toml(text) {
        Ok(toml) -> Migrate(toml)
        Error(faults) -> Faults(faults)
      }
  }
}

/// What the command says: an answer, or a report with faults.
pub fn run(files: Files) -> Result(List(Said), List(Said)) {
  case plan(files.read(settings.toml_path), files.read(settings.path)) {
    TomlExists ->
      Error([
        Failed(settings.toml_path <> " exists already. emrys migrates nothing."),
      ])
    NothingToMigrate ->
      Error([
        Failed(
          settings.path <> " does not exist. emrys has nothing to migrate.",
        ),
      ])
    Faults(faults) ->
      Error(
        list.map(faults, fn(fault) {
          Failed(settings.describe_migration_fault(fault))
        }),
      )
    Migrate(toml) ->
      case files.write(settings.toml_path, toml) {
        Error(Nil) -> Error([Failed("could not write " <> settings.toml_path)])
        Ok(Nil) -> {
          let wrote =
            Done("wrote " <> settings.toml_path <> " from " <> settings.path)
          case files.remove(settings.path) {
            Ok(Nil) ->
              Ok([
                wrote,
                Done("deleted " <> settings.path),
                Text(
                  "Next: read "
                  <> settings.toml_path
                  <> ", run emrys check, and commit.",
                ),
              ])
            Error(Nil) ->
              Error([
                wrote,
                Failed(
                  "could not delete "
                  <> settings.path
                  <> ". "
                  <> settings.two_files_fault,
                ),
              ])
          }
        }
      }
  }
}
