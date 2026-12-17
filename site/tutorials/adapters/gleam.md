# Gleam

This is the adapter of emrys itself. The emrys repository runs its own
process, and its specifications are Gleam tests of
[dream_test](https://hexdocs.pm/dream_test/). Each file named on this page
is in the [emrys repository](https://github.com/asmorger/emrys), so you
can read the complete version.

What it shows: a test tool that writes a **JSON report**, and a feature
id that is a **tag** of each test. The adapter runs the tests once, and
reads only the report.

## 1. The form of a specification

A specification is an `it` of dream_test, with the sentence as its name.
A stub is a `pending`: a sentence with no body. dream_test reports it as
pending, so a stub needs no filter and does not fail the run.

The feature id is given once for each file, by a small helper that puts
the id on each specification as a tag:

```gleam
// specs/test/support/spec.gleam
import dream_test/unit.{type UnitNode, with_tags}
import gleam/list

pub fn feature(id: String, specifications: List(UnitNode)) -> List(UnitNode) {
  list.map(specifications, with_tags(_, [id]))
}
```

A specification file then reads like this:

```gleam
import dream_test/unit.{describe, it, pending}
import support/spec.{feature}

pub fn tests() {
  describe(
    "Greet a person",
    feature("greet", [
      it("greets a person by name: greet(\"Ada\") is \"Hello, Ada!\"", fn() {
        greet.greet("Ada")
        |> should
        |> be_equal(Ok("Hello, Ada!"))
        |> or_fail_with("a name should be greeted")
      }),
      pending("greets in French when the language is fr: \"Bonjour, Ada !\""),
    ]),
  )
}
```

The text `feature("greet"` is what emrys looks for in the file. The tag
is what the adapter looks for in the report.

## 2. The record of the stack

The record states the form, so that an agent writes a stub the same way
each time. In emrys it is engine record 0001, in
`docs/records/engine/`. Its decision, in short:

> Each specification of the core is an `it` of dream_test in a file
> `specs/test/core/<name>_test.gleam`, inside one `describe`. The file
> gives the feature id of the map with `feature("<id>", [...])`, which
> puts the id on each specification as a tag. A stub is
> `pending("<sentence>")`: it has the sentence and no body.

The client stack has its own record with the same form.

## 3. A runner with a JSON report

The specifications are a Gleam project of their own, `specs/`, on
Erlang. Its runner finds the test files in three suites, and writes JSON
when it gets the argument `--json`:

```gleam
// specs/test/emrys_specs_test.gleam
pub fn main() {
  let reporter = case list.contains(argv.load().arguments, "--json") {
    True -> json.new()
    False -> bdd.new()
  }
  runner.new([
    discover.tests("core/**_test.gleam") |> discover.to_suite("core"),
    discover.tests("command/**_test.gleam") |> discover.to_suite("command"),
    discover.tests("unit/**_test.gleam") |> discover.to_suite("unit"),
  ])
  |> runner.results_reporters([reporter])
  |> runner.run()
}
```

`core` holds the specifications of the engine, `command` the ones of the
client, and `unit` the tests that are not specifications. A new file
needs no registration.

## 4. The adapter

`tools/adapters/emrys.mjs` is one Node script for both stacks. Its first
word is the stack. It runs the suite once and keeps the last line of
JSON:

```js
const run = spawnSync("gleam", ["test", "--", "--json", "--only", suite], {
  cwd: `${root}specs`,
  stdio: ["ignore", "pipe", "ignore"],
  encoding: "utf8",
});
const report = (run.stdout ?? "").split(/\r?\n/).filter((l) => l.startsWith("{")).at(-1);
```

It keeps the tests of the suite that carry the feature as a tag:

```js
const tests = JSON.parse(report).tests.filter(
  (t) => t.full_name[0] === suite && t.tags.includes(feature),
);
```

**results** prints one line for each one. dream_test already says
`passed` or `pending`; each other status is a failure:

```js
for (const t of tests) {
  const result = t.status === "passed" || t.status === "pending" ? t.status : "failed";
  console.log(`${result}\t${t.full_name.slice(1).join(": ")}`);
}
```

**render** groups the tests by their `describe`, and prints a `##`
heading for each group and a `-` line for each sentence. With
`pending`, it keeps only the stubs. With `tests`, it reads the suite
`unit` in place of the specifications.

**report** answers `emrys report tests` (engine record 0031). The
runner takes two more words: `--tag <feature>` keeps only the tests that
carry the feature id, with `runner.filter_tests`, and `--report <file>`
adds a `Custom` reporter of dream_test that writes the BDD text of the
run, `bdd.format(report)`, to the file. The adapter deletes the old
file, runs the suite, and names the new one:

```js
spawnSync("gleam", ["test", "--", "--only", suite, "--tag", feature,
  "--report", `build/reports/${stack}/${feature}.txt`], { cwd: `${root}specs` });
console.log(`feature\tspecs/build/reports/${stack}/${feature}.txt`);
```

With no feature, it runs the whole suite, writes
`build/reports/<stack>.txt`, and prints `all`. Git already ignores
`build/`.

When the tests do not run at all, the adapter prints the reason and
exits with 1. When they run, it exits with 0, whatever their results:
a failed specification is an answer, not a fault of the adapter.

## 5. The settings

```toml
[[stacks]]
name = "engine"
folder = "specs/test/core"
spec_files = "*_test.gleam"
feature_id = 'feature("{id}"'
adapter = "node tools/adapters/emrys.mjs engine"

[[stacks]]
name = "client"
folder = "specs/test/command"
spec_files = "*_test.gleam"
feature_id = 'feature("{id}"'
adapter = "node tools/adapters/emrys.mjs client"
```

## 6. Check it

```sh
emrys ready
emrys spec check
emrys spec list greet
emrys spec list greet --pending
emrys report tests greet
```

`emrys ready` starts each adapter once. `spec check` confirms that each
specification file carries a feature id of the map. The two `feature`
commands print the pages that the Product Owner reads.

## What to know

- **A file that does not compile gives no page.** The report comes from
  a run, so one broken file stops the answers for each feature. The
  adapter prints the reason, and exits with 1.
- **dream_test runs on Erlang only.** A JavaScript build of a Gleam
  project also compiles its `test` folder, so the specifications are a
  second project, `specs/`, with the target Erlang (engine record 0003).
