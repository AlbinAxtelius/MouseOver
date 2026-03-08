# MouseOver

A World of Warcraft addon that creates mouseover macros for spells. Cast on the unit under your cursor without changing targets—ideal for healers and damage dealers.

## Features

- **Single macro creation** – Create mouseover macros for any spell by name or ID
- **Friendly & hostile** – Healing macros target friendly units; damage macros target enemies
- **Create All** – Batch-create macros for healing spells (heals, HoTs, defensives, cleanses) or damage spells
- **Graphical UI** – Optional interface for spell selection and macro creation

## Installation

1. Copy the `MouseOver` folder into `World of Warcraft\_retail_\Interface\AddOns\`
2. Restart WoW or use `/reload`

## Usage

### Slash Commands

| Command | Description |
|---------|-------------|
| `/mo` or `/mouseover` | Show help |
| `/mo ui` | Open the graphical interface |
| `/mo create SpellName` | Create friendly/healing mouseover macro |
| `/mo create harm SpellName` | Create hostile/damage mouseover macro |
| `/mo create 2061` | Create macro by spell ID |
| `/mo createall` | Create macros for healing spells (max 15) |
| `/mo createall harm` | Create macros for damage spells (max 15) |

### UI Commands

| Command | Description |
|---------|-------------|
| `/moui` or `/mouseoverui` | Open the graphical interface |

### Examples

```
/mo create Flash Heal
/mo create harm Shadow Word: Pain
/mo create 2061
/mo createall
```

## How It Works

Macros are created as **per-character** macros and named with a ` MO` suffix (e.g., `Flash Heal MO`). They use the standard mouseover targeting pattern:

- **Friendly**: `[@mouseover,help,nodead][@target,help,nodead][@player]`
- **Hostile**: `[@mouseover,harm,nodead][@target,harm,nodead]`

Place the macro on your action bar and cast while hovering over a unit frame or nameplate.

## Requirements

- World of Warcraft Retail (Interface: 120000)

## Limitations

- Cannot create macros while in combat
- Per-character macro limit: 18 (Create All uses up to 15)
- Account macro limit: 120
