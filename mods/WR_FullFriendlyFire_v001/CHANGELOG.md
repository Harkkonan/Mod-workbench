# Full Friendly Fire Changelog

## 0.1.0 - 2026-05-16

- Created first UE4SS Lua lab build.
- Applies runtime damageability/PVP-style flags to characters, ships, buildings, and common damageable components.
- Adds startup delays and F7 manual reporting.
- Keeps the repeating pass disabled by default so first-test logs stay readable.
- Fixes actor scan accounting so each pass can inspect up to `MAX_ACTORS_PER_PASS` actors without being capped by prior passes.
- Records candidate status pending in-game proof that friendly targets actually lose health.
