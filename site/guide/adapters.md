# Test adapters

emrys knows no language and no test tool. Each stack of a repository has
a **test adapter**: a command that runs the specifications of that stack
and answers a few questions about them. With an adapter, emrys works for
Gleam, Go, Rust, C# or anything else that has tests.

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
| `<adapter> report <feature>` | It runs the tests and makes the report of its test tool that a person reads. Then one line: `feature`, a tab, and a path from the root or a URL. When the tool cannot keep one feature, `all` in place of `feature`. Nothing when the tool has no such report |
| `<adapter> report` | The same for the whole run: `all`, a tab, and the path or URL, or nothing |

For `report`, emrys checks that the path exists and that git ignores it,
and does not read the report: a report is made fresh at each question,
and is never committed (engine record 0031). An adapter that has no
report prints nothing, and emrys says so.

The adapter finds the specifications of a feature by the feature id that
each one carries, in the form that the stack's record gives. `emrys
ready` starts each adapter once, to see that it runs.

What emrys does with the answers is on the [Feature](/reference/features/feature),
[Check](/reference/features/check), [Ready](/reference/features/ready),
[Stacks](/reference/features/stacks) and [Reports](/reference/features/reports) pages.

## Examples

An adapter is often a short script. It runs the test tool once, reads
its report or the source of the specifications, and prints the lines
above. The [tutorials](/tutorials/adapters/) make one for four stacks:
[C#](/tutorials/adapters/csharp), [Gleam](/tutorials/adapters/gleam)
(the adapter of emrys itself), [Go](/tutorials/adapters/go), and
[TypeScript](/tutorials/adapters/typescript).

## One record for each stack

Each stack has a record in `docs/records/<stack>` that says how a
specification carries its feature id, and how a pending specification is
written. `emrys ready` asks for it, and an agent reads it before it
writes a stub.
