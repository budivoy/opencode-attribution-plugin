# AGENTS.md

*   Design documents live in `docs/` and are never committed.
*   The plugin imports only `node:` modules,
    so it loads from a plain folder without `npm install`.
*   `attribution/bin/git` is POSIX `sh` and must stay executable.
*   Commands are in `DEVELOPMENT.md`.
