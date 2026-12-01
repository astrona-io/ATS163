# Config Files And Environment Variables

A program can get its settings from a configuration file or from its environment. Both are used everywhere: a container image reads a variable to find its database, and a Kubernetes manifest passes variables to every container it starts. Knowing which one to use, and how to keep a password out of both the code and the project history, is part of every real setup.

This module moves the settings of a small script out of its code into environment variables, collects them in a `.env` file, and keeps the secret part of that file out of version control.

## What you will learn

After this module, you can:

- explain what an environment variable is, and read one with `printenv` and in a shell script;
- set a variable with `export` for the whole shell, or for one command only, and remove it with `unset`;
- decide whether a setting belongs in a configuration file or in an environment variable;
- write a `.env` file and load it into the shell with `set -a`;
- keep a `.env` file with secrets out of version control with `.gitignore`, and share a `.env.example` file instead.

## How the module is laid out

You start with **Environment Variables**: what they are and how a program reads them. **Files Or Variables** explains when a setting belongs in each place. **The .env File** collects a set of variables in one file. **Keep Secrets Out Of Version Control** shows how to share the names of the settings without their secret values, and a graded lab follows it.

## Before you start

You need a terminal and the commands `cd`, `ls`, `cat` and `nano`. You also need to know what a shell script is: a text file with shell commands that you run as a program, for example with `./report.sh`. A script prints text with `echo`, and `$name` inside double quotes is replaced by the value of `name`.

## Your playground

Your playground is a small Ubuntu virtual machine with `jq` 1.8.2, `yq` 4.54.3 and Python 3.12 installed. Your home folder holds one folder, `probe`, with two versions of a report script, a `.env` file and a small YAML settings file.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->
