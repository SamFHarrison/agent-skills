# Agent Skills

My personal collection of AI agent skills, with a setup script for Codex, Claude, and Kiro.

## Install skills

Clone this repo somewhere you intend to keep it. List the available skills, then use `--skill` once per skill you want to install.

```sh
./install.sh --list
./install.sh --agent codex --skill write-pr-description
./install.sh --agent codex --skill track-nutrition --skill write-pr-description
```

Omit `--skill` to install every skill for the agent.

```sh
./install.sh --agent codex     # ~/.agents/skills/
./install.sh --agent claude    # ~/.claude/skills/
./install.sh --agent kiro      # ~/.kiro/skills/
```

All targets use one symlink per skill folder. Edits to existing skills are visible through those links. Rerun the installer with `--skill` to add another skill, or omit it to add all available skills. If a destination already contains a different file, folder, or link, the installer reports the conflict, preserves that entry, and continues with the other selected skills.

Use `--target-dir` for an explicit destination, including a project-scoped installation or another agent's skill directory.

```sh
./install.sh --agent codex --target-dir /path/to/project/.agents/skills
```

For SSH hosts, WSL, and dev containers, run the script inside the environment where the agent reads its skills. Keep the checkout accessible from that environment so the links resolve. ChatGPT workspace uploads and hosted Codex environments each have their own installation or provisioning flow.

Kiro IDE has an [open issue with symlinked skill discovery](https://github.com/kirodotdev/Kiro/issues/6401). To verify your version, open a Kiro chat, type `/`, and select the installed skill. If the skill has a bundled reference, ask Kiro to read it as part of the check.

