---
title: Common Mistakes
order: 1
summary: The mistakes that keep a check red in this lab, and how to fix each one.
---

# Common Mistakes

Each mistake below keeps one check red. The fix is one edit.

## report.sh still holds a value

The `script-env` check fails when `outpost`, `9090` or `tk-7f2a91c4` still appears anywhere in `report.sh`, also as a default such as `${PROBE_STATION:-outpost}` or in a comment. Remove the values and use only `$PROBE_STATION`, `$PROBE_PORT` and `${#PROBE_TOKEN}`.

## report.sh loads .env itself

A line `. ./.env` inside `report.sh` makes the script ignore the environment it is started with. The check starts the script with other values and expects to see them. Load `.env` in the shell, not in the script.

## .env does not load

A space around `=`, an `export` in front of a name, or a value with a space and no quotes breaks the file. Write exactly one `NAME=value` per line, as in `PROBE_PORT=9090`.

## .env.example has values

The `env-example` check wants the three names with nothing after `=`. Open the file in `nano` and delete every value.

## .gitignore skips too much or too little

`.env*` or `*.env*` also skips `.env.example`. `env` without the dot matches a file called `env`, not `.env`. Write the single line `.env`.
