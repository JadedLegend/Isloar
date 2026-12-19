# Crucible development

Read docs/sources/PLAN.md for the current scope. Preserve both original specs; record new decisions separately.

The downloaded gamedev-skills/awesome-gamedev-agent-skills toolkit is shared with sibling projects. From the repository root, read the applicable `../.agents/skills/<name>/SKILL.md` before working:

- Movement and scene layout: godot-3d-essentials, godot-nodes-scenes
- Gameplay scripts and tests: godot-gdscript, godot-gdscript-headless-testing
- Packaging: godot-export

If this checkout lacks the shared folder, report that rather than assuming the skills loaded. Target the installed Godot 4.4.1 Compatibility renderer, not the toolkit examples targeting 4.8. Keep player input separate from party decisions. Verify with the actual engine and inspect logs even on exit 0. Record physical device tests separately from APK creation.

## Git workflow

Use main for day-to-day work. Create a separate branch only if Michael explicitly asks for one or a repository rule requires it. Remove temporary branches after verifying their work is on main.
