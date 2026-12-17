//// `emrys settings migrate`: write emrys.toml from the old file of the
//// settings, and delete the old file. The module of the settings knows the
//// two files, and the two names of each setting (engine record 0048).

import emrys/files.{type Files}
import emrys/report.{type Said, Done, Failed, Noted, Text}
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
  case plan(files.read(settings.path), files.read(settings.old_path)) {
    TomlExists ->
      Error([
        Failed(settings.path <> " exists already. emrys migrates nothing."),
      ])
    NothingToMigrate ->
      Error([
        Failed(
          settings.old_path <> " does not exist. emrys has nothing to migrate.",
        ),
      ])
    Faults(faults) ->
      Error(
        list.map(faults, fn(fault) {
          Failed(settings.describe_migration_fault(fault))
        }),
      )
    Migrate(toml) ->
      case files.write(settings.path, toml) {
        Error(Nil) -> Error([Failed("could not write " <> settings.path)])
        Ok(Nil) -> {
          let wrote =
            Done("wrote " <> settings.path <> " from " <> settings.old_path)
          case files.remove(settings.old_path) {
            Ok(Nil) ->
              Ok([
                wrote,
                Done("deleted " <> settings.old_path),
                Noted(
                  "emrys 0.9.0 and earlier do not read "
                  <> settings.path
                  <> ". Each person of the team needs a later version before you commit.",
                ),
                Text(
                  "Next: read "
                  <> settings.path
                  <> ", run emrys check, and commit.",
                ),
              ])
            Error(Nil) ->
              Error([
                wrote,
                Failed(
                  "could not delete "
                  <> settings.old_path
                  <> ". "
                  <> settings.two_files_fault,
                ),
              ])
          }
        }
      }
  }
}
