# Working on Songbook

## Repository layout

```
Songbook/
├── Songbook.toc         load order and metadata; SavedVariables: SongbookDB
├── Lists.lua            item lists for the defaults the game has no flag for (loads first)
├── Logic.lua            all category rules, pure Lua, no game calls
├── Import.lua           turns EllesmereUI Bags categories into an import list, pure Lua
├── ImportPrompt.lua     the EllesmereUI import prompt, and the window parts both windows share
├── DebugWindow.lua      the debug window
├── Core.lua             Songbook.API, item data from the game, notifications, messages
├── Slash.lua            /songbook, and /sb when no other addon has it
├── .addon-checks.json   settings for the shared automatic checks
├── README.md            what it is, links to the role docs
├── CHANGELOG.md         changes per version, for players and addon authors
├── docs/
│   ├── addon-developers.md   using Songbook from another addon
│   ├── default-categories.md the default categories and what goes in each
│   └── contributing.md       this file
└── tests/
    ├── test_logic.lua   tests for Logic.lua
    ├── test_import.lua  tests for Import.lua
    ├── run.sh           runs every test; non-zero on a failure
    └── smoke.lua        loads the addon with stubbed game functions and drives the API
```

- `Logic.lua`: Every decision lives here, so it can be tested without the game. Takes the saved table as its first argument.
- `Import.lua`: Reads EllesmereUI's category manager and converts its categories and rules. Core runs it once at login when EllesmereUI Bags is installed.
- `Core.lua`: Only glue: reads item data with `C_Item`, wraps each `Logic` call, sends notifications.
- `_forever_/WTF/Account/*/SavedVariables/Songbook.lua`: The player's saved categories (`SongbookDB`), written on logout or `/reload`.
- `Lists.lua`: Item lists for the defaults the game has no flag for, one item per line: `[id] = "name"`.
- What the game loads: Only the files the TOC lists: `Lists.lua`, `Logic.lua`, `Import.lua`, `ImportPrompt.lua`, `DebugWindow.lua`, `Core.lua`, `Slash.lua`. Docs and tests are ignored by the game.

## Add an item to a default list

Players put any item in any category in game, by hand. To make an item part of a default for everyone:

1. Find its id: drop the item on the `/songbook` debug window; it shows the id, where the item goes now and why.
2. Add a line to the right list in `Lists.lua`: `[id] = "Item Name",`.
3. Add it under **Unreleased** in `CHANGELOG.md`, and raise the patch number of `## Version` in `Songbook.toc` (1.0 to 1.0.1, then 1.0.2).
4. Run the tests.

## Run the tests

```sh
sh tests/run.sh
```

## Try it in the game

This folder is the game's AddOns folder: edit, then `/reload` in game (full restart the first time).

- `/songbook` (or `/sb`, when no other addon has it): opens the debug window. Drop an item on its slot, or shift-click an item link while it is open, to see its category, why, and the game's data for it. It also shows Songbook's messages and the stats line: version, category count, hand-placed items, listeners, items still loading.
- `/songbook import`: shows the EllesmereUI Bags import prompt again after "No thanks".

## Changes

Record every change for players and addon authors in [CHANGELOG.md](../CHANGELOG.md).

Back to the [README](../README.md).
