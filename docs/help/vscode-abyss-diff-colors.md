# VS Code diffs are unreadable with the Abyss theme

Abyss puts strong red and green behind changed text, on top of VS Code's own line colours. Its dark blue comments, keywords and HTML tag names disappear on that.

The fix keeps Abyss and overrides only those colours.

## The fix

Open the settings with `Ctrl+Shift+P` > **Preferences: Open User Settings (JSON)**
(`~/.config/Code/User/settings.json`) and add:

```json
"workbench.colorCustomizations": {
    "[Abyss]": {
        "diffEditor.insertedLineBackground": "#00ff8812",
        "diffEditor.insertedTextBackground": "#00ff8826",
        "diffEditor.removedLineBackground": "#ff335518",
        "diffEditor.removedTextBackground": "#ff335530",
        "diffEditor.diagonalFill": "#ffffff10"
    }
},
"editor.tokenColorCustomizations": {
    "[Abyss]": {
        "textMateRules": [
            { "scope": "comment", "settings": { "foreground": "#7080c0" } },
            { "scope": ["keyword", "storage", "entity.name.tag"], "settings": { "foreground": "#4090d0" } }
        ]
    }
},
```

If one of these settings already exists, merge into it. A second copy of the same key overrides the first.

Changes show as soon as you save the file.

## Adjust it

The last two digits of a diff colour are its strength: `00` is invisible, `ff` is solid.

| Setting                  | What it colours                              |
|--------------------------|----------------------------------------------|
| `insertedLineBackground` | the whole added line                         |
| `insertedTextBackground` | the exact characters that were added         |
| `removedLineBackground`  | the whole removed line                       |
| `removedTextBackground`  | the exact characters that were removed       |
| `diagonalFill`           | the striped area where one side has no lines |

- **Still too heavy:** lower the last two digits, for example `26` to `18`.
- **Changes are hard to spot:** raise them, for example `12` to `20`.
- **Text is still too dark:** use a lighter `foreground`. This also changes the normal editor, because VS Code can't set text colours for diffs only.

To find the scope of any other dark text, run **Developer: Inspect Editor Tokens and Scopes** from the command palette and click the text.

## Undo it

Remove both `"[Abyss]"` blocks. Other themes are never affected.
