# Summary

An environment variable is a name and a value that a running program carries, such as `HOME=/home/student`. A program passes a copy of its environment to every program it starts. `printenv NAME` prints one variable, and a shell script reads it as `$NAME`. A variable that is not set reads as empty text, with no error.

`export NAME=value` sets a variable for every program the shell starts from now on. `NAME=value command` sets it for one command only, and `unset NAME` removes it. A plain `NAME=value` creates a shell variable, which programs do not see.

A configuration file fits structured settings that stay the same everywhere: lists, nested mappings and comments, reviewed and kept in version control. An environment variable fits the few values that change from place to place, and secrets. Many programs read a file and let a variable override one value.

A `.env` file holds one `NAME=value` per line, with `#` comments and no spaces around `=`. Load it into the environment with `set -a`, `. ./.env` and `set +a`. Docker Compose reads `.env` on its own, and `docker run --env-file` passes it into a container.

A `.env` file with secrets never goes into version control. A `.env` line in `.gitignore` makes Git skip it, and a `.env.example` file shares the names of the variables with empty values. A secret that was committed must be replaced at the service that issued it.

Key facts to remember:

- `export` for the shell, `NAME=value command` for one command, `unset` to remove.
- Files for structure, variables for what changes and for secrets.
- `set -a` before `. ./.env`, `set +a` after.
- `.env` in `.gitignore`, `.env.example` in version control.

<!-- astrona:playground:destroy -->
