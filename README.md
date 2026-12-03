# claude-skills-setup

Installer for the Claude Code skills used in my cloud sessions. The cloud environment's setup script clones this
repository and runs `install.sh` at the start of every new session.

`install.sh` installs into `~/.claude`:
- video, animation, sound, design, writing and agent skills from public GitHub repositories (each one MIT or as licensed
  by its author; see each repository);
- ECC (affaan-m/ECC): its skills, agents, commands, rules and hooks (profile `standard`), run from `~/.claude/plugins/ecc`.

Nothing here contains keys or personal data. To add a skill, edit `install.sh` and push; new sessions pick it up.
