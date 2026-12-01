# The .env File

Typing `export` for every setting each time you open a terminal is slow, and it is easy to forget one. Projects therefore keep their environment variables in one file, called `.env`, and load the whole file at once. Docker Compose and many other tools read this file by name.

This page shows the format of a `.env` file and how to load it into the shell.

## A hidden file

Move into the `probe` folder and list it:

```sh
cd ~/probe
ls
```

```text
report-v1.sh
report.sh
settings.yaml
```

The `.env` file is not in the list. A file whose name starts with a dot is a **hidden file**: `ls` skips it unless you add `-a` (all):

```sh
ls -a
```

```text
.
..
.env
report-v1.sh
report.sh
settings.yaml
```

`.` is the folder itself and `..` the folder above it.

## The format

Print the file:

```sh
cat .env
```

```text
# Settings for report.sh
PROBE_STATION=outpost
PROBE_PORT=9090
```

A `.env` file has one variable per line, written as `NAME=value`, and comment lines that start with `#`. The rules are the same as for an assignment in the shell:

- no spaces around `=`;
- a value with spaces needs quotes, such as `PROBE_NAME="Probe One"`;
- no `export` in front of the name; the next step exports the variables.

There is no single standard for `.env` files, and tools differ in the details. `docker run --env-file`, for example, keeps quotes as part of the value. Simple values without spaces and without quotes work the same in every tool.

## Load the file into the shell

The shell command `.` (a single dot) reads a file and runs its lines in the current shell. Load the file with it and run the script:

```sh
. ./.env
./report.sh
```

```text
Sending the probe report to  on port 
```

The values are still empty. The lines in `.env` are plain assignments, so they created shell variables, and the script does not see shell variables. `printenv` confirms that nothing was exported:

```sh
printenv PROBE_STATION
echo $?
```

```text
1
```

`set -a` fixes this. It tells the shell to export every variable that is assigned from now on, and `set +a` turns that off again. Load the file between the two:

```sh
set -a
. ./.env
set +a
./report.sh
```

```text
Sending the probe report to outpost on port 9090
```

Now both variables are in the environment:

```sh
printenv PROBE_PORT
```

```text
9090
```

## Undo: remove the variables

Loading a `.env` file changes only the current shell. Remove the variables with `unset`, or close the terminal:

```sh
unset PROBE_STATION PROBE_PORT
./report.sh
```

```text
Sending the probe report to  on port 
```

## Why this matters for Cloud Native

Docker Compose reads a file called `.env` in the project folder on its own, and uses its variables in `compose.yaml`. `docker run --env-file .env` and `podman run --env-file .env` pass every variable in the file into a container. In each case, the `.env` file is how one project folder gets the settings for one machine.

You now know how a `.env` file is written, why `.` alone does not export its variables, and how `set -a` loads them into the environment.

## Common pitfalls

> [!WARNING]
> - `ls` does not show `.env`. Use `ls -a`.
> - `. ./.env` without `set -a` creates shell variables only, and programs do not see them.
> - Write `./.env`, not `.env`, after the dot command. With a bare name, `sh` searches the folders in `PATH` for the file, not the current folder.
> - A space around `=` turns the line into a command, and loading the file prints an error such as `PROBE_PORT: not found`.
