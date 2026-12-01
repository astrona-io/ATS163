# Config Files And Environment Variables Playground

Author README for the ungraded playground. The guide is in `docs/overview.md`.

The playground runs one QEMU VM from the `24.04-cks` image of
[qcow2-base-image](https://github.com/astrona-io/qcow2-base-image). The image
reference is set once, in `config.yaml`. `bootstrap/setup.sh` runs inside the
VM as the `astrona` user. It installs the pinned YAML tools with
`install_yaml_tools` (jq 1.8.2, yq 4.54.3, kubeconform 0.8.0 and the Python
tools in `/opt/yaml-tools`, every download checked by SHA-256) and creates
`/home/student/probe` with the files the module pages print. The helper
functions of `scripts/ci/lab-files/vm-helpers.sh` are inlined, because
astrona copies only this file into the VM.

The learner logs in as `student` with
`astrona ssh astro-ats-163-playground-010-01`. `validate.sh` only checks that
the example files and tools are in place; the playground grades nothing.

Not run end to end yet: the outputs on the pages were captured with the same
tool versions in an Ubuntu 24.04 container.
