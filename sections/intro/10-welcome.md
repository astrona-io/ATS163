# Welcome To The Course

Welcome, and thank you for joining. This course answers three questions that come up as soon as you work with real projects: where does a setting belong, in a file or in a variable, how do you read the configuration files that other people wrote, and how do teams keep one set of files for many environments? You will run every command yourself on a practice machine, and you will see the real output of each one.

This page tells you who the course is for, what you will be able to do, and how the course works. Read it once before you start. It takes about five minutes.

## Who this course is for

This course is for people who can read and write simple YAML and query it with `yq`. You do not need to be a programmer, and you do not need Docker, Podman or Kubernetes. You need to know how to open a terminal, move between folders with `cd`, list files with `ls` and print a file with `cat`. A terminal is a window where you type commands as text, and the program that reads them is called a shell. The course explains every other term the first time it appears.

The course is the last part of the YAML & Config Fundamentals track. The earlier parts taught you to write valid YAML, spot its common traps, and check a file with a linter and a schema. This part applies all of that to the configuration files of containers and Kubernetes.

## What you will be able to do

When you finish this course, you will be able to:

- Set and read environment variables, and decide whether a setting belongs in a file or in a variable.
- Write a `.env` file, load it into the shell, and keep its secrets out of version control.
- Read a `compose.yaml` file, a Quadlet `.container` file and a Kubernetes manifest, and find the image, ports and settings in each.
- Explain why Helm and Kustomize exist, and tell values from overlays.

## Words you will see

A few words come back on almost every page. The course uses the real technical terms, because these are the words you meet in tool output, in the YAML specification and in other people's projects.

- **Environment variable:** a name and a value that a running program carries, such as `HOME=/home/student`.
- **Secret:** a setting that must stay private, such as a password or an access token.
- **Container image:** a packaged copy of a program and its files, which a container runs.
- **Manifest:** a YAML file that describes an object for Kubernetes, such as a Deployment.

Each module defines the other terms it needs when they first appear.

## The examples

The examples use a few small, made-up services with short names: `probe`, `relay`, `bridge` and `scout`. The people in the examples have made-up names too, such as Nova Reyes and Kai Okafor. The names have no technical meaning. They are just easy to tell apart in a file or in a command.

In a lab, the work folder gets a number at the end, for example `probe-163-010-01-01`, so that each lab has its own folder.

## How the course is laid out

The course has one section with a short introduction and a few modules. Each module covers one topic. A module has four kinds of pages. The landing page lists the goals, what you should know first and the order of the parts. The parts do the real teaching, one idea per part. A graded lab comes right after the part it practises. The summary page closes the module and repeats the key ideas.

Each module comes with a playground. A playground is a private, ungraded practice machine that runs on your computer. It is a small Linux virtual machine (a complete computer simulated by a program on your real computer) with the YAML tools already installed. You use it to follow the hands-on steps in the parts. Labs run in their own separate machine, so you can try things in the playground without any risk to your lab score.

## How to read a page

Each part reads like a short chapter of a book. It opens with the problem it solves, explains how the file or the tool handles it, and then shows it on the playground. You run each command yourself and compare your output with the output on the page. Allow about 15 minutes per part, including the hands-on steps.

Each part ends with a "Common pitfalls" box. It lists the mistakes people make most often with that topic. Read it carefully, because the labs check exactly these details.

When you reach a lab, try to solve the task on your own first. The task says what you start with, what to do and how you know you are done. The platform checks your work when you submit. Open the solution only when you are done or truly stuck.

Ready? The next page shows you how to set up your machine for the course.
