# Hook: StartMelee

Hook: StartMelee is a World of Warcraft 1.12.1 addon that starts auto-attack when you use a recognized melee ability.

> **WARNING: Do not rename the addon folder to `HookStartMelee_ClassicAPI`.** ClassicAPI automatically reads the addon's TOC file; no special folder name is needed. If the downloaded folder ends in `-master` or a branch name, remove that suffix so the folder is named `HookStartMelee`.

## Features

- Recognizes selected melee abilities for `Warriors`, `Rogues`, `Paladins`, `Shamans`, `Druids`, and `Hunters`.
- Optionally detects abilities in macros. Macro support is enabled by default.
- The regular version includes spell-name lists for `English`, `German`, `French`, and `Spanish` clients.
- With the [ClassicAPI DLL](https://github.com/brues-code/ClassicAPI) installed, spell recognition works for `all` client languages supported by ClassicAPI.

## Recognized abilities

### Warrior

`Heroic Strike`, `Cleave`, `Rend`, `Hamstring`, `Sunder Armor`, `Mortal Strike`
`Bloodthirst`, `Whirlwind`, `Execute`, `Overpower`, `Revenge`, `Slam`
`Shield Slam`, `Shield Bash`, `Pummel`, `Thunder Clap`, `Mocking Blow`, `Disarm`
`Concussion Blow`, `Taunt`, `Charge`, `Intercept`

### Rogue

`Sinister Strike`, `Backstab`, `Eviscerate`, `Hemorrhage`, `Kick`, `Ghostly Strike`
`Riposte`, `Rupture`, `Kidney Shot`, `Expose Armor`, `Feint`

### Paladin

`Judgement`, `Hammer of Justice`

### Shaman

`Stormstrike`, `Earth Shock`, `Flame Shock`, `Frost Shock`

### Druid

`Claw`, `Rake`, `Shred`, `Maul`, `Swipe`
`Rip`, `Ferocious Bite`, `Bash`, `Feral Charge`, `Growl`

### Hunter

`Raptor Strike`, `Mongoose Bite`, `Wing Clip`, `Counterattack`

## Installation

1. Copy the `HookStartMelee` folder into your WoW `Interface\AddOns\` directory.
2. Enable **Hook: StartMelee** on the character selection screen.

The regular version has no external dependencies. The ClassicAPI version requires the [ClassicAPI DLL](https://github.com/brues-code/ClassicAPI).

## Language support

To use the addon with other client languages, install the [ClassicAPI DLL](https://github.com/brues-code/ClassicAPI) and use the ClassicAPI version of the addon. It identifies spells by ID rather than relying on this addon's translated spell-name lists.

## Usage

Use an action-bar button containing a recognized ability to start auto-attack.
Macro recognition checks whether a macro's text contains a recognized ability name. It does not evaluate macro conditions or determine which branch will run.

Type `/hsm` to show the command help.
Type `/hsm macro` to toggle macro recognition.
Type `/hsm list` to print the recognized abilities for your class in your client's language.

## Limitations

- Only abilities listed for the player's class are recognized.
- Clicking an ability directly in the spellbook is not detected!
- Macro detection searches the macro text for a listed spell name. It does not evaluate conditions, so a name in a branch that does not run can still trigger detection.
