# Large products: areas

One feature map works well for one team. A product with hundreds of
features and several teams needs more: each team wants to see its own
work, keep its own limit of work in progress, and keep the decisions
that only it needs. emrys does this with **areas**: the parts of a
product that a team owns, declared in the map.

Areas split one map. For separate processes in one repository, each
with its own map, see [Several roots in one repository](./roots).

A repository that declares no area works as before. Add areas when one
list of features is too long to read, or when more than one team decides.

## Declare the areas

An area has an id, a name, and two optional fields: a limit of features
with the horizon `now`, and an owner. Each feature then names its area.

```yaml
areas:
  - id: checkout
    name: Checkout
    limit: 2
    owner: Ana Ruiz
  - id: catalog
    name: Catalog
    owner: The catalog team

features:
  - id: saved-carts
    name: Saved carts
    horizon: now
    area: checkout
  - id: search-filters
    name: Search filters
    horizon: next
    area: catalog
    after_areas: [checkout]
```

When the map has areas, each feature names one, and `emrys map check`
gives a fault for a feature with no area, or with an area that the map
does not declare. The limit of an area sits beside the limit of the
whole map, `NOW_LIMIT` in [the settings](/reference/settings): a team
keeps its own work small, and the product stays small as a whole. Engine
record 0026 gives the reasons for this form.

Areas are one level. An area holds features, not other areas: a very
large product names more areas side by side (feature record map/0003).

## The owner

The owner is the person or the team that decides for an area. emrys
names the owner where a person or an agent needs to know whom to ask:

- `emrys map render` gives one table for each area, with its owner.
- `emrys map next` names the area and the owner of each line.
- `emrys context` names the owner for each brief of the area.

The owner accepts the records of the area. Otherwise, **the owner does
not block anybody**. Any person can decide for any brief, because a team
that trusts its people does not wait for one name, and an owner can be
away. When the person who decides is not the owner, the commit of the
status names the owner beside them, as in
`(decided by Bo, owner Ana Ruiz)`, so the history shows who decided in
place of the owner. The [Advance](/reference/features/advance) page
gives the details.

## The records of an area

An area has its own level of [records](./concepts#records), in
`docs/records/areas/<id>`, between the stacks and the features. It keeps
a decision for the features of one area, such as a rule of one part of
the product, that the rest of the product does not need. Create one with:

```sh
emrys record new area <slug> <area id>
```

The owner of the area accepts its records, or the Product Owner when the
area has no owner, before the brief that adds them is `specified`. A
[fast-forward](./process#the-fast-forward) stops at `accepted` for such a
record, as it does for a record of a stack.

`emrys context` gives the records of the area of a brief, and not the
records of the other areas: a decision of one area is not read by the
briefs of the others. When the feature comes after a feature of another
area, the list also gives the records of that area, because a change
here can break a decision there. The [Context](/reference/features/context)
page gives the details.

## Order across areas

A feature comes after other features with `after`. With `after_areas`, it
comes after a whole area: it waits until each feature of that area is
shipped, and its list stays right when the area gets a new feature.
`emrys map check` finds a circle through an area as it does through a
feature.

## The work of one area

`emrys map next` gives what can start now, in every area. A team gives
the id of its area to see its own work alone:

```sh
emrys map next checkout
```

The [reference pages of the features](/reference/features/) follow the
areas too, and the [Map](/reference/features/map) page gives the details
of each command.
