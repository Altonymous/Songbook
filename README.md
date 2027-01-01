# Songbook

A shared item-category library for World of Warcraft addons. Bag, vendor and auction addons ask it which category an item is in, so they all show the same categories and the player sets them up once.

WoW Forever (Interface 16001) · no dependencies · version 1.4.0

## What it does

- Gives every item one category out of the box: Junk, Camp, Tackle, Weapons and the other [defaults](docs/default-categories.md), or one of the player's own.
- Lets the player make categories, nest them inside each other, put items in them by hand, and give each category a rule (quality, type, equip slot, binding, expansion, name, item level).
- Keeps the player's categories in one place, account-wide, so every addon gives the same answer.
- Tells other addons when the player changes a category.
- Offers to bring over the player's EllesmereUI Bags categories, rules and hand-placed items, showing where each one goes first; nothing changes unless the player says yes.

## What it does not do

- It draws no bag window and decides nothing about display (no display order, colors or hiding); its only windows are the import prompt and the debug window. Players see their categories through an addon that uses it.
- It does not move, sell or sort items in the bags.

## Where to go next

- **Seeing which categories come built in**: [docs/default-categories.md](docs/default-categories.md)
- **Writing an addon that uses Songbook**: [docs/addon-developers.md](docs/addon-developers.md)
- **Working on Songbook itself**: [docs/contributing.md](docs/contributing.md)

Changes: [CHANGELOG.md](CHANGELOG.md)
