# Codex Skills

Reusable personal skills for [OpenAI Codex](https://openai.com/codex/).

## Available skills

### clean-safe-c-drive

Safely reclaims space on a Windows system drive by deleting only a fixed allowlist of disposable caches, temporary files, crash dumps, update downloads, and application logs. It deliberately preserves personal data, recovery data, application databases, installed programs, and critical system files.

Review the [skill instructions](clean-safe-c-drive/SKILL.md) and [cleanup script](clean-safe-c-drive/scripts/clean-safe-c-drive.ps1) before installing.

### chinese-invention-patent-drafting

Turns Chinese technical materials into a structured Chinese invention patent application draft. It supports prior-art comparison, invention-point extraction, claim-scope design, claims and specification drafting, abstracts, and consistency review. Its output is a drafting aid and must be reviewed by a qualified patent professional before filing.

Review the [skill instructions](chinese-invention-patent-drafting/SKILL.md), [drafting references](chinese-invention-patent-drafting/references), and [structural lint script](chinese-invention-patent-drafting/scripts/patent_lint.py) before use.

## Install

Clone the repository and copy the skill directory into the Codex skills directory:

```powershell
git clone https://github.com/djs5635/codex-skills.git
Copy-Item -LiteralPath '.\codex-skills\clean-safe-c-drive' `
  -Destination "$env:USERPROFILE\.codex\skills\clean-safe-c-drive" -Recurse
```

Replace `clean-safe-c-drive` with `chinese-invention-patent-drafting` in both paths to install the patent-drafting skill.

Restart Codex, then invoke:

```text
Use $clean-safe-c-drive to clean only safe category-1 files from drive C.
```

For patent drafting, invoke:

```text
Use $chinese-invention-patent-drafting to turn my technical materials into a Chinese invention patent draft.
```

To inspect candidates without deleting files, ask Codex to invoke the skill in preview mode.

## Safety

The cleanup script uses exact paths and a fixed cache-name allowlist. It skips locked or inaccessible files and never changes ownership or permissions. Read `SKILL.md` for the complete safety boundary.

## License

MIT
