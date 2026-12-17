# Test adapters

emrys knows no language and no test tool. Each stack of a repository has
a **test adapter**: a command that runs the specifications of that stack
and answers a few questions about them. With an adapter, emrys works for
Gleam, Go, Rust, C# or anything else that has tests.

## Where the adapter is named

The settings give the command of each stack's adapter. The table of the
stack in `emrys.toml` has a line for it, for example
`adapter = "node tools/adapters/engine.mjs"`. emrys adds the words of
its question to the command, and starts it from the root of the
repository, with no shell. With a line `root`, it starts the command in
that folder: for example, `gleam run` must start in the folder of its
project. See [Settings](/reference/settings).

## A template of a known stack

emrys has a template for three test tools. One command adds a stack from
a template:

```sh
emrys stack new api bobcat
```

| Template | Test tool | The adapter |
| --- | --- | --- |
| `bobcat` | Bobcat on xUnit v3, for .NET | `tools/adapters/<name>.cs`, a .NET file-based app |
| `serenity-js` | Serenity/JS on Playwright Test | `tools/adapters/<name>.ts`, which Node 22.18 or later runs |
| `dream_test` | dream_test, for Gleam on Erlang | `test/emrys/adapter.gleam`, a module of the specification project |

The command writes the settings of the stack, the adapter in the language
of the stack, the record of the stack, one example of a pending
specification, and a prompt, `tools/adapters/<name>.md`. Give the prompt
to an agent: it creates the specification project, which emrys does not
create. Then run `emrys ready`. After that, the files belong to the team,
and emrys does not update them (engine record 0039).

The specification project is in `specs/<name>`. When the project keeps its
tests in another place, give that folder, from the root:

```sh
emrys stack new api bobcat --folder backend/tests/specs/Project.Specs
```

The settings, the adapter, the record and the prompt then name it. The
prompt also tells the agent to look for the conventions of the project, and
to follow them.

In a new repository, the map has no feature yet, and no id can make the
example correct. `emrys check` then warns that the example waits for the
first feature, and passes. With the first feature, give the example its id,
or delete the file: after that, the check fails for it.

For another test tool, write the adapter yourself, with the questions
below.

## The tools of a stack

A stack can name the command that installs its tools, in the line
`install` of its table, with the rules of an adapter. Each template names one.
`emrys stack install <name>` runs it, on the word of a person. When an
adapter fails, `emrys ready` names that command, or the setting when the
stack has none. When the gate fails, it names the command of each stack
that has one. emrys does not install .NET, Node or
Gleam, and does not guess a command (engine record 0040).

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
