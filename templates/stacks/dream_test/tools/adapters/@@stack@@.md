# Create the dream_test specification project of the stack @@stack@@

You are an agent. emrys wrote the adapter of the stack @@stack@@, its record and one example
specification. Create the specification project that they need. In the
files of `specs/@@stack@@/test` and in the settings of @@stack@@ in `emrys.toml`, change only
the folder of the project, and only as the next part says.

Read `docs/records/@@stack@@/0001-dream-test-specifications.md` first. It says how a
specification carries its feature id, and how a pending specification is written.

## Follow the conventions of the project

Do this before you create a file.

1. Look at how the repository keeps its tests: the folders, the names of the packages, and
   the versions that they use. Follow what you find, also when a name below is
   different. With no convention, use the names below. With two, ask the person.
2. The specification project is in `specs/@@stack@@`. If that is not the
   folder `@@stack@@` in `specs`, a person gave it with `--folder`: keep it. If the tests of the repository are in another place, move the project
   to a folder that follows them, for example `backend/specs/core`. Do not use a folder
   with the name `bin`, `obj`, `dist`, `reports`, `test-results` or `node_modules`: emrys reads
   no specification there.
3. After a move, the same folder must be in each of these places:
   - `root`, and `folder`, which ends with `/test/specifications`, of @@stack@@ in `emrys.toml`;
   - the adapter, `specs/@@stack@@/test/emrys/adapter.gleam`;
   - the record, `docs/records/@@stack@@/0001-dream-test-specifications.md`;
   - the example: move its file;
   - the ignored folders below.

A convention does not change the form of the feature id, the form of a pending specification, or
the folder of the report in the project: the adapter needs them.

## What exists

- `specs/@@stack@@/test/emrys/adapter.gleam`: the adapter. emrys starts it in
  `specs/@@stack@@` with `gleam run --module emrys/adapter`.
- `specs/@@stack@@/test/emrys/spec.gleam`: the function `feature` of each specification file.
- `specs/@@stack@@/test/@@module@@_specs_test.gleam`: the main module of `gleam test`.
- `specs/@@stack@@/test/specifications/example_test.gleam`: one pending specification.
- `docs/records/@@stack@@/0001-dream-test-specifications.md`: the record of the stack.

## What you create

The versions below are the versions that emrys tested. Use them. Do not run `gleam new`:
the folder exists.

1. Gleam 1.19 or later and Erlang/OTP 27 or later must be on the computer: `gleam --version`
   and `erl -version`. If not, stop and tell the person. Do not install them.
2. `specs/@@stack@@/gleam.toml`. The name must be `@@module@@_specs`: `gleam test` runs the
   module `@@module@@_specs_test`.

   ```toml
   name = "@@module@@_specs"
   version = "1.0.0"
   target = "erlang"

   [dependencies]
   gleam_stdlib = ">= 1.0.0 and < 2.0.0"

   [dev_dependencies]
   dream_test = ">= 3.0.0 and < 4.0.0"
   argv = ">= 1.1.0 and < 2.0.0"
   ```

   If the specifications call the code of a Gleam package of this repository, add it to
   `[dependencies]` by its path, for example `app = { path = "../../app" }`. That package
   must compile to Erlang.
3. `specs/@@stack@@/src/@@module@@_specs.gleam`. Gleam needs a folder `src`:

   ```gleam
   //// The specifications of the stack @@stack@@. Their code is in the folder test.

   pub fn main() -> Nil {
     Nil
   }
   ```

4. Make git ignore the folder `build/` of `specs/@@stack@@`. The adapter writes its reports
   in `specs/@@stack@@/build/reports`.

## Check

1. Run `emrys stack install @@stack@@`. It downloads the packages, and writes
   `specs/@@stack@@/manifest.toml`. Commit that file.
2. In `specs/@@stack@@`, run `gleam run --module emrys/adapter results example`. It prints
   `pending`, a tab, and the sentence of the example.
3. Run `emrys ready`. The line of the @@stack@@ adapter is ok.
4. Run `emrys check`. While `docs/feature-map.yml` has no feature, it warns that the example
   waits for the first feature. That is expected: do not add a feature for it. When the map has
   a feature, the example is a fault: ask the person which id it gets, or delete it.

Tell the person what you created, and which check did not pass.
