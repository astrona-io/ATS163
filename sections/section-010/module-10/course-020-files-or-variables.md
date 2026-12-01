# Files Or Variables

You now have two places for a setting: a configuration file and an environment variable. Both work, so how do you choose? A wrong choice makes a program hard to run in a new place, or puts a password where everyone can read it.

This page compares the two places and gives a simple rule for each kind of setting.

## What a configuration file is good at

A configuration file holds structure. Print the settings file in your playground:

```sh
cd ~/probe
cat settings.yaml
```

```text
# Settings for the probe that rarely change
name: probe
engine:
  type: ion
  thrust: 0.75
sensors:
  - camera
  - magnetometer
```

The file has a nested mapping (`engine`), a list (`sensors`) and a comment that explains it. A tool can read any part of it:

```sh
yq '.sensors' settings.yaml
```

```text
- camera
- magnetometer
```

An environment variable holds only one line of text. A list must be squeezed into a string such as `camera,magnetometer`, and the program must split it again. Comments are not possible at all. A file can also be reviewed line by line and kept in version control, the history of all changes to a project's files.

## What an environment variable is good at

An environment variable is easy to change for one run, one machine or one container, without touching any file in the project. The same program and the same image run everywhere, and only the environment differs. This makes variables a good fit for the few values that change from place to place:

- the address or port of another service, such as a database;
- a switch such as debug output on a test system;
- a **secret**: a password, a token or a key that gives access to something.

A secret must not sit in a file that is kept in version control, because everyone who can read the project can then read the secret. An environment variable keeps it out of the project files.

## A rule of thumb

Use the place that fits the setting:

| Setting | Place | Why |
| --- | --- | --- |
| Structure: lists, nested settings, long text | configuration file | A variable holds one line of text. |
| The same on every machine | configuration file | Reviewed once and kept in version control. |
| Different on each machine or system | environment variable | Changed without editing the project. |
| A password, token or key | environment variable, or a secret store | Kept out of version control. |

Many programs combine both. They read their full configuration from a file, and an environment variable **overrides** (replaces) one value of it when it is set. That way the file holds a sensible default and the variable changes only what must change.

## Why this matters for Cloud Native

The same split runs through Kubernetes. A **ConfigMap** holds settings and a **Secret** holds secret values, and a manifest can hand both to a container as files or as environment variables. Container images follow the rule too: one image, many environments, with the differences passed in as variables.

You now know that a configuration file fits structured settings that stay the same, and an environment variable fits the few values that change and the secrets that must stay out of the project.

## Common pitfalls

> [!WARNING]
> - Do not squeeze a list or a nested structure into a variable when a file can hold it.
> - Never write a password or token into a file that goes into version control.
> - When a program reads both, check which one wins. Often the environment variable overrides the file.
