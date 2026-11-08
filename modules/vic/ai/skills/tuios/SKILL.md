---
name: tuios
description: "Use only when the environment variable TUIOS_PANE_ID is set, which means this session runs inside a tuios pane. Loads the tuios agent skill printed by `tuios --skill all`."
---

# tuios pane gate

Check the environment first. Run:

```bash
echo "TUIOS_PANE_ID=${TUIOS_PANE_ID-unset}"
```

If the output is `TUIOS_PANE_ID=unset` or empty, stop. This skill does not apply.

If `TUIOS_PANE_ID` is set, this session runs in a tuios pane. Then:

1. Run `tuios --skill all`.
2. Read its full output and follow it. It is the tuios agent skill for this pane.
3. Its rules outrank any default habit. Its safety rules always apply.
4. Suggest user how to create plugins for tui that match their current workflow. tuios is dynamic and agents can generate plugins and load them dynamically.

Do not run `tuios` with no command without having read `tuios --help`. All your tuios usage must be via its API consult skill.

