# Tutorials

A tutorial takes one task from the start to the end, with real files. The
[Guide](/guide/) explains why emrys works as it does, and the
[Reference](/reference/) gives what each command does. A tutorial shows
how, in one repository.

## Test adapters

emrys knows no language and no test tool. Each stack of your repository
has a small test adapter, and these tutorials make one for four stacks:

| Language | Test tool |
| --- | --- |
| [C#](./adapters/csharp) | Bobcat, on xUnit v3 |
| [Gleam](./adapters/gleam) | dream_test |
| [Go](./adapters/go) | `go test`, no framework |
| [TypeScript](./adapters/typescript) | Serenity/JS, on Playwright Test, for a React client |

Start with [Test adapters](./adapters/): it gives the steps that are the
same for each stack.
