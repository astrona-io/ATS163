# Config In Practice

You can now read and write YAML, check it and query it. This section puts that knowledge to work on the configuration you meet every day with containers and Kubernetes. Real programs take their settings from two places, files and environment variables, and real projects keep their configuration in files that other tools read: Compose files, Quadlet units and Kubernetes manifests.

The section starts with environment variables. You learn what they are, when a setting belongs in a variable and when in a file, how a `.env` file holds a set of variables, and why a password or a token must never end up in version control.

Next, you read three real configuration files: a `compose.yaml` file, a Quadlet `.container` file and a Kubernetes manifest. You find the image, the ports and the settings in each one, and you see that they describe the same kind of thing in three different formats.

The section ends with a preview of templating. When one application runs in several places, such as a test system and a production system, its configuration files are almost the same. You learn why tools such as Helm and Kustomize exist, and how their two ideas, values and overlays, solve this problem.

## What you will learn

When you finish this section, you will be able to:

- Explain what an environment variable is, set one for a single command or for the whole shell, and read it in a script.
- Decide whether a setting belongs in a configuration file or in an environment variable.
- Write a `.env` file and load it into the shell, and keep secrets out of version control with `.gitignore` and a `.env.example` file.
- Read a `compose.yaml` file, a Quadlet `.container` file and a Kubernetes manifest, and find the image, the ports and the environment in each.
- Explain why Helm and Kustomize exist, and tell values and templates apart from bases and overlays.
