# Test adapters

emrys knows no language and no test tool. Each stack of a repository has
a **test adapter**: a command that runs the specifications of that stack
and answers a few questions about them. With an adapter, emrys works for
Gleam, Go, Rust, .NET or anything else that has tests.

## Where the adapter is named

The settings give the command of each stack's adapter, for example
`ENGINE_ADAPTER='node tools/adapters/engine.mjs'`. emrys adds the words of
its question to the command, and starts it from the root of the
repository, with no shell. See [Settings](/reference/settings).

## The questions

| emrys runs | The adapter prints |
| --- | --- |
| `<adapter> results <feature>` | One line for each specification of the feature: `passed`, `failed` or `pending`, a tab, and its sentence |
| `<adapter> render <feature> pending` | The pending specifications of the feature, as Markdown |
| `<adapter> render <feature> all` | All the specifications of the feature, as Markdown |
| `<adapter> render <feature> tests` | The tests of the feature that are not specifications: `## <group>` headings, and `- <name>` lines |

The adapter finds the specifications of a feature by the feature id that
each one carries, in the form that the stack's record gives. `emrys
ready` starts each adapter once, to see that it runs.

What emrys does with the answers is on the [Feature](/reference/features/feature),
[Check](/reference/features/check), [Ready](/reference/features/ready) and
[Stacks](/reference/features/stacks) pages.

## A small adapter

An adapter can be a short script. This one, in shell, is for a Go stack
whose specifications are subtests with the feature id in their name:

```sh
#!/bin/sh
# results <feature> | render <feature> pending|all|tests
case "$1 $3" in
  "results "*)
    go test ./... -run "Spec/$2" -v -json | your-converter --results ;;
  "render pending"|"render all")
    go test ./... -run "Spec/$2" -v -json | your-converter --render "$3" ;;
  "render tests")
    go test ./... -run "Test" -v -json | your-converter --tests "$2" ;;
esac
```

The converter reads the test tool's report and prints the lines above.
The adapter of the emrys repository itself, `tools/adapters/emrys.mjs`,
reads the JSON report of its Gleam test tool, and is a complete example.

## One record for each stack

Each stack has a record in `docs/records/<stack>` that says how a
specification carries its feature id, and how a pending specification is
written. `emrys ready` asks for it, and an agent reads it before it
writes a stub.
