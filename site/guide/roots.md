# Several roots in one repository

emrys works in a **root**: a folder with a feature map,
`docs/feature-map.yml`, its templates and its settings. Usually the root
is the top of the repository. It can also be a folder of a larger
repository, and one repository can hold more than one root: for example
a folder `samples/` with several example projects, or a monorepo where
each product keeps its own process.

Roots are not [areas](./areas). Areas split one map among the teams of
one product. Roots are separate processes, each with its own map,
briefs, records and settings.

## Start a root in a folder

Run `emrys init` in the folder. It writes the starting files there, and
not in a root that it finds above:

```sh
cd samples/demo
emrys init
emrys ready
```

`emrys init` writes the map, the seven templates, `emrys.toml`
with each setting explained and no value, and the folders `docs/briefs`,
`docs/findings` and `docs/discovery`. It keeps a file that exists, and refuses a folder
that already has a map. The [Init](/reference/features/init) page gives
the details.

## Which root a command uses

A command uses the nearest folder, from the current one upward, that
holds `docs/feature-map.yml` or `emrys.toml`. In `samples/demo/docs`, it is
`samples/demo`; at the top of the repository, it is the root at the top,
if there is one.

The commits of `emrys brief advance` hold only the files of that root. A
change outside it, at the top of the repository or in another root,
stays out of the commit, and does not stop the command. A change that is
not committed inside the root still stops it, as it does in a repository
with one root. The [In a folder](/reference/features/in-a-folder) page
gives the details.

## Name the branches of each root

Each brief has two branches, `plan/<name>` and `impl/<name>`. Two roots
with a brief of the same name would share them. Give each root a folder
of branches with `branch_prefix` in its `emrys.toml`:

```toml
branch_prefix = "samples/demo"
```

Then `emrys brief advance` creates, finds and merges
`samples/demo/plan/<name>` and `samples/demo/impl/<name>`. A "/" at the
end of the value is ignored. With no value, the branches are
`plan/<name>` and `impl/<name>`, as before.

The prefix is a folder of branches, so a branch with its name cannot
exist beside them: with `samples/demo`, a branch `samples` or
`samples/demo` makes git refuse, and emrys shows what git said. A team that sets or changes the prefix
while a brief is in work renames its branch with git: emrys does not.
The [Branch names](/reference/features/branch-names) page gives the
details.
