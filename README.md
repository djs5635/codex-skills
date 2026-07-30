# Codex Skills

Reusable personal skills for [OpenAI Codex](https://openai.com/codex/).

## Available skill

### clean-safe-c-drive

Safely reclaims space on a Windows system drive by deleting only a fixed allowlist of disposable caches, temporary files, crash dumps, update downloads, and application logs. It deliberately preserves personal data, recovery data, application databases, installed programs, and critical system files.

Review the [skill instructions](clean-safe-c-drive/SKILL.md) and [cleanup script](clean-safe-c-drive/scripts/clean-safe-c-drive.ps1) before installing.

## Install

Clone the repository and copy the skill directory into the Codex skills directory:

```powershell
git clone https://github.com/djs5635/codex-skills.git
Copy-Item -LiteralPath '.\codex-skills\clean-safe-c-drive' `
  -Destination "$env:USERPROFILE\.codex\skills\clean-safe-c-drive" -Recurse
```

Restart Codex, then invoke:

```text
Use $clean-safe-c-drive to clean only safe category-1 files from drive C.
```

To inspect candidates without deleting files, ask Codex to invoke the skill in preview mode.

## Safety

The cleanup script uses exact paths and a fixed cache-name allowlist. It skips locked or inaccessible files and never changes ownership or permissions. Read `SKILL.md` for the complete safety boundary.

## License

MIT