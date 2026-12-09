# Skill Helper

A World of Warcraft addon that tracks your professions in one small window. Each profession gets a skill bar showing your rank, and buttons that open the profession or cast its extra spell, so you don't need them on your action bars.

Built for Midnight (retail, interface 12.1.7).

## Status

This update comes with no promise of more. LownIgnitus is retired from WoW, and JerichoHM, the original author, made this update during a return to the game that may be brief. Bug reports are welcome in [GitHub issues](https://github.com/lownignitus/SkillHelper/issues), the one place they are tracked, and will be looked at when time allows, but further releases are not guaranteed.

## What it shows

One bar for each profession you have: both primary professions, Archaeology, Fishing and Cooking. Each bar reads `Name: rank+bonus/max`.

| Bar color | Meaning |
|---|---|
| Green | Normal progress. |
| Red | You are close to your current maximum and can train to raise it. |
| Blue | Your rank has reached its maximum. |

The red training alert comes from the older trainer-based skill caps and is being reviewed for Midnight's professions.

Beside each bar:

- **Profession button:** opens or closes the profession's window. For Herbalism, Mining, Skinning and Fishing it shows the profession's journal.
- **Spell button**, where the profession has one: Disenchant, Prospecting, Milling, Survey, Cooking Fire, or the gathering profession's own spell.

The window hides itself during pet battles and comes back when the battle ends.

## Layouts

- **New layout** (default): a title bar with buttons to hide the window, lock it in place, open your professions book, and open the options page.
- **Old layout:** a compact window with only the bars.
- **Reverse:** puts the buttons on the left of the bars instead of the right.

Reverse applies right away. Switching layout takes a UI reload; the options page has a Reload button beside the layout setting.

## Options

Open **Options > AddOns > Skill Helper**, right-click Skill Helper in the addon list beside the minimap, or type `/shelper options`.

- **Mouseover:** fades the window when your mouse isn't over it, down to the **Minimum Alpha** slider's value.
- **Hide** each bar: first primary, second primary, Archaeology, Fishing, Cooking.
- **Layout** and **Reverse**, as above.
- **Scale:** the window's size, from 0.5 to 1.5.

Left-click Skill Helper in the addon list beside the minimap to show or hide the window.

| Command | Does |
|---|---|
| `/shelper toggle` | Shows or hides the window |
| `/shelper lock` | Locks or unlocks the window's position |
| `/shelper layout` | Switches between the new and old layouts (reload to apply) |
| `/shelper options` | Opens the options page |
| `/shelper info` | Prints the version and authors |
| `/shelper` | Lists these commands |

`/skillhelper` works the same as `/shelper`. Settings are saved per character.

## Install

Install Skill Helper from CurseForge with the CurseForge app, or copy the addon folder into `World of Warcraft/_retail_/Interface/AddOns/SkillHelper/`.

## Authors

JerichoHM and LownIgnitus.

## For contributors

The addon is plain Lua, with no libraries. Files load in the order listed in `SkillHelper.toc` and share one namespace (`local addonName, ns = ...`):

| File | Holds |
|---|---|
| `Data.lua` | Profession data, second-button spells, skill caps and backdrop styles |
| `Settings.lua` | Saved settings defaults, slash commands and the toggles behind them |
| `Options.lua` | The options page and the addon list entry |
| `Bars.lua` | Draws and updates the profession bars and their buttons |
| `Display.lua` | The main window, its layout, mouseover, and pet battle hiding |
| `Core.lua` | Events and startup |

The bars carry secure action buttons, which the game won't let addons create or change in combat. Updates during combat wait until it ends.

Commits follow [Conventional Commits](https://www.conventionalcommits.org/). `release.sh` cuts a release from `master`: it sets the version and date in `SkillHelper.toc`, regenerates `CHANGELOG.md` with [git-cliff](https://git-cliff.org/), then tags and pushes. Run `./release.sh` to let git-cliff pick the next version from the commits, or `./release.sh 6.0.0` to set it.
