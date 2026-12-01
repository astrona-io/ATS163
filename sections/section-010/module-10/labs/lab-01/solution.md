# Move Hard-Coded Settings Into Environment Variables — Solution

You solve this lab with `nano` and one `printf` command. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check passes as you finish its task.

## Step 1: look at the starting state

The terminal starts in another folder. Move into the lab folder and list all files, hidden ones too:

```sh
cd ~/probe-163-010-01-01
ls -a
```

```text
.
..
report.sh
```

Print the script:

```sh
cat report.sh
```

```text
#!/bin/sh
# Sends a status report for the probe.
station=outpost
port=9090
token=tk-7f2a91c4
echo "Sending the probe report to $station on port $port"
echo "The access token has ${#token} characters"
```

Write down the three values: `outpost`, `9090` and `tk-7f2a91c4`. `${#token}` is the number of characters in the value of `token`. Run the script to see the two lines it must keep printing:

```sh
./report.sh
```

```text
Sending the probe report to outpost on port 9090
The access token has 11 characters
```

## Step 2: read the settings from the environment (check `script-env`)

Open `report.sh` in `nano`:

```sh
nano report.sh
```

Delete the three assignment lines and use the environment variables in the two `echo` lines, so the file reads:

```text
#!/bin/sh
# Sends a status report for the probe.
echo "Sending the probe report to $PROBE_STATION on port $PROBE_PORT"
echo "The access token has ${#PROBE_TOKEN} characters"
```

Save with Ctrl+O and Enter, and leave with Ctrl+X. Run the script; the variables are not set yet, so the values are empty:

```sh
./report.sh
```

```text
Sending the probe report to  on port 
The access token has 0 characters
```

## Step 3: write the .env file (check `env-file`)

Open a new file `.env` in `nano`:

```sh
nano .env
```

Write the three variables with the values from step 1, one per line, with no spaces around `=` and no `export`:

```text
PROBE_STATION=outpost
PROBE_PORT=9090
PROBE_TOKEN=tk-7f2a91c4
```

Save and leave `nano`. Load the file into the environment and run the script:

```sh
set -a
. ./.env
set +a
./report.sh
```

```text
Sending the probe report to outpost on port 9090
The access token has 11 characters
```

The output is the same as at the start. Try one other value for one command only:

```sh
PROBE_STATION=bridge ./report.sh
```

```text
Sending the probe report to bridge on port 9090
The access token has 11 characters
```

## Step 4: write the .env.example file (check `env-example`)

Open a new file `.env.example` in `nano`:

```sh
nano .env.example
```

Write the same three names with nothing after `=`:

```text
PROBE_STATION=
PROBE_PORT=
PROBE_TOKEN=
```

Save, leave `nano` and print the file:

```sh
cat .env.example
```

```text
PROBE_STATION=
PROBE_PORT=
PROBE_TOKEN=
```

## Step 5: skip .env in version control (check `gitignore`)

Write one line, `.env`, to `.gitignore`. The `printf` command writes the text and `>` writes it to the file:

```sh
printf '.env\n' > .gitignore
cat .gitignore
```

```text
.env
```

The pattern `.env` matches only the file `.env`, so `.env.example` stays in version control.

## Step 6: submit

When `astrona submit --watch` shows every check passing, stop it with Ctrl+C and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

## Common pitfalls

> [!WARNING]
> - A default such as `${PROBE_STATION:-outpost}` keeps the value in the script. The `script-env` check looks for the old values in `report.sh`.
> - `PROBE_PORT = 9090` with spaces is not a variable assignment. Loading the file prints `PROBE_PORT: not found`.
> - A `.gitignore` line `.env*` also skips `.env.example`. Write `.env` alone.
> - `.env.example` must not hold the token. Leave every value empty.
