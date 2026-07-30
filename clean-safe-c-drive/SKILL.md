---
name: clean-safe-c-drive
description: Safely reclaim space on Windows drive C by deleting only a fixed category-1 allowlist of disposable caches, temporary files, crash dumps, update downloads, and application logs while preserving category-2 personal or recoverable data and category-3 system or program files. Use when the user asks to clean C drive safely, clean only category 1, perform the previous safe cleanup again, or invoke $clean-safe-c-drive.
---

# Clean Safe C Drive

Run `scripts/clean-safe-c-drive.ps1` with PowerShell.

Treat invocation of this skill as authorization to execute the fixed category-1 cleanup. Do not ask for a separate cleanup confirmation. A platform-generated permission dialog may still appear.

## Procedure

1. Run the script without parameters.
2. Do not stop applications or force removal of locked files.
3. Report reclaimed space, current free space, remaining allowlisted data, and skipped item count.
4. If an item is locked or access is denied, leave it in place. Do not broaden the allowlist or retry with ownership/ACL changes.

Use `-Preview` only when the user explicitly requests inspection without cleanup.

## Safety boundary

The script may clear only:

- Clash Verge service and application `.log` files under its exact log directory
- Codex runtime cache
- Current-user temporary files and crash dumps
- Chrome directories whose leaf names match the script's cache-name allowlist
- Windows Temp, Windows Update download cache, and Windows Logs contents

Never clear or modify:

- Recycle Bin
- `hiberfil.sys`, `pagefile.sys`, or `swapfile.sys`
- Documents, Downloads, Desktop, Pictures, Videos, or other personal files
- Tencent, WeChat, QQ, DingTalk, browser profiles, cookies, history, saved passwords, or application databases
- `Program Files`, `Program Files (x86)`, `ProgramData`, Windows system components, recovery data, restore points, registry, services, ACLs, or ownership
- Application installation directories

Do not add newly discovered paths to the cleanup set without explicit user approval to update the skill.
