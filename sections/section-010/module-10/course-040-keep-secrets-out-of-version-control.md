# Keep Secrets Out Of Version Control

Projects keep their files in **version control**, a system that records every change to every file, such as Git. Everyone who can read the project can read its whole history. A `.env` file often holds a secret, such as a password or an access token, and a secret in the history stays readable even after you delete the file.

This page adds a secret to the `.env` file, tells version control to skip that file, and shares the names of the settings in a second file without their values.

## A secret in the .env file

A **token** is a long random string that a service accepts in place of a password. Open `.env` in `nano` and add a third line, so the file reads:

```text
# Settings for report.sh
PROBE_STATION=outpost
PROBE_PORT=9090
PROBE_TOKEN=tk-demo-5d1e
```

Save with Ctrl+O and Enter, and leave `nano` with Ctrl+X. The token in this playground is made up, but treat it like a real one: it must not reach version control.

## Tell version control to skip the file

Git reads a file called `.gitignore` in the project folder. Each line is a **pattern**, a file name that can contain wildcards such as `*`, and Git skips every file that matches. Create the file with one line, `.env`. The `printf` command writes the text, and `>` writes it to the file:

```sh
cd ~/probe
printf '.env\n' > .gitignore
cat .gitignore
```

```text
.env
```

From now on, Git does not offer `.env` for a commit, so the secret stays on this machine. The Git Fundamentals course shows how Git uses this file in detail. `.gitignore` itself is a normal project file and goes into version control, so everyone who works on the project skips `.env` too.

## Share the names, not the values

The next person who clones the project gets no `.env` file, so they do not know which variables the script needs. The usual answer is a second file, `.env.example`, with the same names and no secret values. Open a new file in `nano`:

```sh
nano .env.example
```

Write the three names, each with an empty value, and save the file:

```text
# Copy this file to .env and fill in the values
PROBE_STATION=
PROBE_PORT=
PROBE_TOKEN=
```

Print it to check:

```sh
cat .env.example
```

```text
# Copy this file to .env and fill in the values
PROBE_STATION=
PROBE_PORT=
PROBE_TOKEN=
```

`.env.example` goes into version control. A new team member copies it with `cp .env.example .env` and fills in their own values. Some projects leave harmless defaults in the example, such as `PROBE_PORT=9090`, but never a real secret.

## If a secret was committed

Deleting the file in a later commit is not enough, because the old commit still holds the secret. Treat the secret as known to everyone: create a new token or password at the service that issued it, and turn the old one off. Then add the file to `.gitignore` so it does not happen again.

## Undo

To remove what you made on this page, delete the two new files and take the token line out of `.env` in `nano`:

```sh
rm .gitignore .env.example
```

## Why this matters for Cloud Native

Container and Kubernetes projects keep a lot of configuration in version control, and tools such as Argo CD deploy straight from it. Secrets therefore travel a separate way: as environment variables set on the machine, as Kubernetes Secrets, or from a secret store. The `.gitignore` and `.env.example` pattern is the first step of that habit.

You now know how to keep a `.env` file with secrets out of version control with `.gitignore`, how to share the names of the settings with `.env.example`, and what to do when a secret was committed by mistake.

## Common pitfalls

> [!WARNING]
> - A pattern such as `.env*` in `.gitignore` also skips `.env.example`. Write `.env` on its own line.
> - `.gitignore` only affects files that are not yet in version control. A file that was already committed stays tracked.
> - Never put a real secret in `.env.example`. Leave the value empty or use a harmless default.
> - A secret that reached version control is no longer secret. Replace it at the service that issued it.
