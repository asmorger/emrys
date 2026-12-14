# 0001. The specifications of @@stack@@ are Bobcat specifications on xUnit v3

Status: proposed
Date: @@date@@
Level: @@stack@@
Superseded by:

## Decision or non-goal
The specifications of the stack @@stack@@ are Bobcat specifications on xUnit v3, in the
project in `specs/@@stack@@`, in files `*Specs.cs`. A class of specifications carries its
feature id as a trait: `[Trait("feature", "<id>")]`. A pending specification is
`[Fact(Skip = "pending", DisplayName = "<sentence>")]` with an empty body. xUnit skips
it. A Bobcat specification with the lifecycle Acceptance that fails is pending too: xUnit
skips it, and no code makes it pass yet. So is `[BobcatSpec(Pending = true)]`. The adapter is `tools/adapters/@@stack@@.cs`, a .NET file-based
app, and the HTML page of Bobcat is the report for a person.

## Reason
emrys wrote this record from its template bobcat. The template is on xUnit v3: a trait or
a category is the only filter that the four runners of Bobcat share. The adapter is in C#,
the language of the stack, so it needs no other program.

## Consequences
A developer of @@stack@@ needs the .NET 10 SDK. `emrys stack install @@stack@@` restores
the Bobcat tool and the packages. A team on TUnit, NUnit or MSTest changes the adapter: it
belongs to the team, and emrys does not update it. The architect accepts this record.
