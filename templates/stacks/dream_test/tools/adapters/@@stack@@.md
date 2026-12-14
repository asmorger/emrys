# Create the dream_test specification project of the stack @@stack@@

You are an agent. emrys wrote the adapter of the stack @@stack@@, its record and one example
specification. Create the specification project that they need. Do not change the files in
`specs/@@stack@@/test`, and do not change the settings of @@stack@@ in `tools/settings.env`.

Read `docs/records/@@stack@@/0001-dream-test-specifications.md` first. It says how a
specification carries its feature id, and how a pending specification is written.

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

Tell the person what you created, and which check did not pass.
