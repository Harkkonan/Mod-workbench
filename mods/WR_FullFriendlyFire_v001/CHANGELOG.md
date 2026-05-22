# Full Friendly Fire Changelog

## 0.1.2 - retired historical route - 2026-05-22

- Retired the Workbench route as historical evidence only.
- Preserved the old source, staged files, notes, and pending session summary for reference.
- Removed Full Friendly Fire from the active planning path because Brian is not pursuing it and similar/base-game routes make it a poor use of current project time.

## 0.1.1 - safety-default-polish - 2026-05-17

- Changed startup apply and damage-event hooks to manual-first defaults so the next test cannot mutate a real world by accident.
- Lowered the per-pass actor cap to keep the first throwaway-world F7 test tighter and easier to read.
- Clarified README/session notes that any generated package in `dist/` is local-only until release approval.

## 0.1.0 - 2026-05-16

- Created first UE4SS Lua lab build.
- Applies runtime damageability/PVP-style flags to characters, ships, buildings, and common damageable components.
- Adds startup delays and F7 manual reporting.
- Keeps the repeating pass disabled by default so first-test logs stay readable.
- Fixes actor scan accounting so each pass can inspect up to `MAX_ACTORS_PER_PASS` actors without being capped by prior passes.
- Records candidate status pending in-game proof that friendly targets actually lose health.
