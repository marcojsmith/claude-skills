# claude-skills

Personal Claude Code skills, synced across PCs.

Each folder is one skill (<name>/SKILL.md). Link a skill into ~/.claude/skills:

```powershell
git clone https://github.com/marcojsmith/claude-skills $HOME\claude-skills
cmd /c mklink /J "$HOME\.claude\skills\<name>" "$HOME\claude-skills\<name>"
```

Skills: thread-orchestrator, design-to-ship, full-send, project-bootstrap, design-director, ux-board, monthly-thread-review, wp-brief, model-router.
