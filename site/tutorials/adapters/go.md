# Go

This adapter is for a Go repository with no test framework: only the
`testing` package and `go test`. The example is a repository with one
feature, `greet`, a package `greet` for the engine, and a command
`cmd/greet` for the client.

What it shows: an adapter that reads the **sentences from the source**,
with the parser of the Go standard library, and the **results from
`go test -json`**.

## 1. The form of a specification

A specification is a subtest: `t.Run`, with the sentence as its name.
A stub is a subtest that calls `t.Skip("pending")`. The test function
gives the feature id with a helper that does nothing at run time; it is
there for emrys and for the adapter to read:

```go
// internal/spec/spec.go
package spec

import "testing"

// Feature names the feature id of docs/feature-map.yml that the
// specifications of this test belong to.
func Feature(t *testing.T, id string) { t.Helper() }
```

The specifications of the engine, in `greet/spec_test.go`:

```go
func TestGreetSpecs(t *testing.T) {
	spec.Feature(t, "greet")

	t.Run(`greets a person by name: Greet("Ada") is "Hello, Ada!"`, func(t *testing.T) {
		if got, _ := Greet("Ada"); got != "Hello, Ada!" {
			t.Fatalf("got %q", got)
		}
	})
	t.Run(`refuses an empty name with the error "a name is needed"`, func(t *testing.T) {
		if _, err := Greet(""); err == nil || err.Error() != "a name is needed" {
			t.Fatalf("got %v", err)
		}
	})
	t.Run(`greets in French when the language is fr: "Bonjour, Ada !"`, func(t *testing.T) {
		t.Skip("pending")
	})
}
```

Write the sentence as a raw string, between backquotes, so that it can
hold double quotes.

The client, in `cmd/greet/spec_test.go`, has the same form. Its
specification starts the command, as a person runs it:

```go
func TestCommandSpecs(t *testing.T) {
	spec.Feature(t, "greet")

	t.Run(`greet Ada: prints "Hello, Ada!" with exit code 0`, func(t *testing.T) {
		out, err := exec.Command("go", "run", ".", "Ada").Output()
		if err != nil || string(out) != "Hello, Ada!\n" {
			t.Fatalf("got %q, %v", out, err)
		}
	})
}
```

## 2. The records of the stacks

`docs/records/engine/0001-specifications-in-go.md`, and the same for
the client:

> A specification is a subtest: t.Run with the sentence as its name, in
> a file \*spec_test.go. The test gives the feature id with
> spec.Feature(t, "&lt;id&gt;"). A pending specification is a subtest
> that calls t.Skip("pending").
>
> Reason: the standard tooling of Go, with no framework.

## 3. The adapter

The adapter is a Go program, `tools/adapter/main.go`, built to
`tools/adapter/adapter` by the gate. Its first word is the stack:

```go
var folders = map[string]string{"engine": "greet", "client": "cmd/greet"}
var headings = map[string]string{"engine": "Core", "client": "Command line"}
```

### Read the sentences

`go test` does not know which feature a test belongs to, so the adapter
reads the source with `go/parser`. It keeps each `Test` function that
calls `spec.Feature(t, "<feature>")`, and each `t.Run` in it. A
`t.Run` whose body calls `t.Skip` is pending:

```go
case "spec.Feature":
	if len(call.Args) == 2 && literal(call.Args[1]) == feature {
		carries = true
	}
case "t.Run":
	if len(call.Args) == 2 {
		pending := false
		ast.Inspect(call.Args[1], func(m ast.Node) bool {
			if c, ok := m.(*ast.CallExpr); ok && name(c) == "t.Skip" {
				pending = true
			}
			return true
		})
		g.specs = append(g.specs, spec{literal(call.Args[0]), pending})
	}
	return false
```

**render** prints these, and runs nothing: a `## Core: TestGreetSpecs`
heading for each test function, and a `-` line for each sentence.

### Run them

**results** runs only the test functions of the feature, and reads the
events of `go test -json`:

```go
cmd := exec.Command("go", "test", "-json", "-run", "^("+strings.Join(names, "|")+")$", "./"+folder)
```

Each event has an `Action` and a `Test`. A subtest is named
`<function>/<sentence>`, and `go test` writes each space of the
sentence as `_`. So the adapter looks up each sentence in that form, and
maps `pass`, `fail` and `skip` to `passed`, `failed` and `pending`. A
sentence with no event has failed:

```go
action, ok := actions[g.test+"/"+strings.ReplaceAll(s.sentence, " ", "_")]
if !ok {
	action = "fail"
}
fmt.Printf("%s\t%s: %s\n", words[action], g.test, s.sentence)
```

### The other tests

**render tests** lists the tests that are not specifications. Here they
are in `greet/unit*_test.go`, and a file names its feature in a comment,
`// Feature: greet`. The adapter prints the `Test` functions of those
files under `## Tests: greet`. With no such test, it prints nothing, and
emrys says that no test carries the id.

### report

`go test` makes no report for a person: its `-json` output is for
programs. So the adapter answers `report` with nothing, and exits with
0:

```go
case "report":
	// go test makes no report for a person (engine record 0031).
	return
```

emrys then says `note  engine: the adapter gives no report.` An
adapter that does not know the question fails, and emrys names the
answer to print. If the team adopts a tool that writes a report, for
example an HTML page made from the `-json` events, the adapter runs it
there, and prints `feature`, a tab, and the path of the page.

## 4. The settings

```toml
gate = "sh tools/precommit"

[[stacks]]
name = "engine"
folder = "greet"
spec_files = "*spec_test.go"
feature_id = 'spec.Feature(t, "{id}"'
adapter = "tools/adapter/adapter engine"

[[stacks]]
name = "client"
folder = "cmd/greet"
spec_files = "*spec_test.go"
feature_id = 'spec.Feature(t, "{id}"'
adapter = "tools/adapter/adapter client"
```

The gate builds the adapter before it runs the tests, so the adapter is
never older than its source:

```sh
#!/bin/sh
set -e
cd "$(dirname "$0")/.."
go vet ./...
go build -o tools/adapter/adapter ./tools/adapter
go test ./...
```

## 5. Check it

```sh
emrys ready
emrys spec check
emrys spec list greet --all
emrys spec list greet --pending
emrys report tests greet
```

`emrys spec list greet --all` gives the page of the Product Owner,
and then the other tests:

```md
## Core: TestGreetSpecs

- greets a person by name: Greet("Ada") is "Hello, Ada!"
- refuses an empty name with the error "a name is needed"
- greets in French when the language is fr: "Bonjour, Ada !"

## Command line: TestCommandSpecs

- greet Ada: prints "Hello, Ada!" with exit code 0

## Tests: greet

- TestTrimsTheSpacesAroundAName
```

## What to know

- **A sentence must be a string literal.** The adapter reads it from
  the source. A sentence built at run time, for example in a loop over a
  table, gives the adapter no text. Write one `t.Run` for each row.
- **The spaces of a subtest name.** `go test` reports
  `TestGreetSpecs/greets_a_person_by_name...`. Match on that form, or a
  passed specification looks like a missing one.
