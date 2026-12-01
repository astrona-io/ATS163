#!/usr/bin/env bash
# Runs inside the playground VM as the astrona user (Templating Preview). astrona copies
# only this file into the VM, so the helper functions are inlined below.
set -euo pipefail
getent passwd student >/dev/null || { printf 'The VM has no student user\n' >&2; exit 1; }

# Helper functions for the setup and solution scripts of a YAML lab.
# The scripts run inside the lab VM as the VM administrator user (astrona),
# which has passwordless sudo. The learner logs in as student, so every
# command and every file in the workspace runs or is written as student.
# The calling script sets lab_name after its lab guard.

student_home=/home/student

# Run a command as student, with student's HOME.
as_student() {
  sudo -u student -H "$@"
}

# Run git as student inside one repository: student_git <repository> <args>...
student_git() {
  local repository="$1"
  shift
  as_student git -C "$repository" "$@"
}

# Write standard input to a file that student owns, creating its folders:
# student_file <path> [mode]
student_file() {
  local path="$1" mode="${2:-0644}"
  as_student mkdir -p "$(dirname "$path")"
  as_student tee "$path" >/dev/null
  as_student chmod "$mode" "$path"
}

# Set student's global Git identity and defaults, the state a learner has
# after the first-time setup. Labs that teach the setup itself skip this.
student_git_identity() {
  as_student git config --global user.name "Lab Student"
  as_student git config --global user.email "student@lab.example"
  as_student git config --global init.defaultBranch main
  as_student git config --global core.editor nano
}

# Create an empty repository on branch main: new_repository <path>
new_repository() {
  as_student git init --quiet --initial-branch=main "$1"
}

# Commit what is staged, with a fixed author and date, so the commit hashes
# are the same in every run of the lab:
# fixed_commit <repository> <author name> <author email> <ISO date> <message>
fixed_commit() {
  local repository="$1" name="$2" email="$3" date="$4" message="$5"
  sudo -u student -H env \
    GIT_AUTHOR_NAME="$name" GIT_AUTHOR_EMAIL="$email" GIT_AUTHOR_DATE="$date" \
    GIT_COMMITTER_NAME="$name" GIT_COMMITTER_EMAIL="$email" GIT_COMMITTER_DATE="$date" \
    git -C "$repository" commit --quiet --message "$message"
}

# Write one file in a repository, stage it and commit it with a fixed author
# and date: commit_file <repository> <path in repository> <author name>
# <author email> <ISO date> <message>, with the file content on stdin.
commit_file() {
  local repository="$1" path="$2"
  student_file "$repository/$path"
  student_git "$repository" add -- "$path"
  fixed_commit "$repository" "$3" "$4" "$5" "$6"
}

# --- The YAML tools ------------------------------------------------------
# Every lab and playground of the course uses the same pinned tools:
#   jq 1.8.2, yq 4.54.3 (mikefarah/yq) and kubeconform 0.8.0 as release
#   binaries, each checked against its published SHA-256 before use;
#   yamllint 1.38.0 and check-jsonschema 0.39.0 from PyPI, in the Python
#   virtual environment /opt/yaml-tools. pip installs only the wheels whose
#   SHA-256 is listed below (--require-hashes). The same environment holds
#   ruamel.yaml (a YAML 1.2 parser) and PyYAML (a YAML 1.1 parser), which
#   the graders use.
# install_yaml_tools does nothing when the image already has these versions.
jq_version=1.8.2
jq_sha256_amd64=b1c22172dd303f3be49e935aa56aa48a8b7a46e0bc838b4997d3bb451495870f
jq_sha256_arm64=8b85c817833814ddca00a144c33705546355afccf0cf39b188f3cdb48b852309
yq_version=4.54.3
yq_sha256_amd64=129534601871538efe0ba4c5e62a34fb1d5f469bcb975c4fddeb467d82974973
yq_sha256_arm64=89f69310b61b68d1245065a1241d1fc843f7a36cd6103ffd77ad987613bd1b67
kubeconform_version=0.8.0
kubeconform_sha256_amd64=9bc2bffbf71f261128533edaf912153948b7ff238f9a531ae6d34466ec287883
kubeconform_sha256_arm64=1f53fc8e81258197a35e8603054162a5af1de8c5af13746c71ab680d9534ed87
yaml_tools=/opt/yaml-tools

# Download one release file and check it: fetch_checked <url> <sha256> <path>
fetch_checked() {
  curl -fsSL --retry 5 --retry-all-errors -o "$3" "$1"
  echo "$2  $3" | sha256sum -c --quiet -
}

yaml_tools_ready() {
  [[ "$(jq --version 2>/dev/null)" == "jq-$jq_version" ]] &&
    [[ "$(yq --version 2>/dev/null)" == *"version v$yq_version" ]] &&
    [[ "$(kubeconform -v 2>/dev/null)" == "v$kubeconform_version" ]] &&
    [[ "$(yamllint --version 2>/dev/null)" == "yamllint 1.38.0" ]] &&
    [[ "$(check-jsonschema --version 2>/dev/null)" == *"version 0.39.0" ]] &&
    "$yaml_tools/bin/python3" -c 'import ruamel.yaml, yaml' 2>/dev/null
}

install_yaml_tools() {
  local arch download
  if yaml_tools_ready; then
    return 0
  fi
  arch="$(dpkg --print-architecture)"
  case "$arch" in
    amd64 | arm64) ;;
    *) printf 'Unsupported architecture %s\n' "$arch" >&2; return 1 ;;
  esac
  download="$(mktemp -d)"
  local jq_sum="jq_sha256_$arch" yq_sum="yq_sha256_$arch" kubeconform_sum="kubeconform_sha256_$arch"
  fetch_checked "https://github.com/jqlang/jq/releases/download/jq-$jq_version/jq-linux-$arch" \
    "${!jq_sum}" "$download/jq"
  fetch_checked "https://github.com/mikefarah/yq/releases/download/v$yq_version/yq_linux_$arch" \
    "${!yq_sum}" "$download/yq"
  fetch_checked "https://github.com/yannh/kubeconform/releases/download/v$kubeconform_version/kubeconform-linux-$arch.tar.gz" \
    "${!kubeconform_sum}" "$download/kubeconform.tar.gz"
  tar -xzf "$download/kubeconform.tar.gz" -C "$download" kubeconform
  sudo install -m 0755 "$download/jq" "$download/yq" "$download/kubeconform" /usr/local/bin/
  if ! python3 -c 'import ensurepip' 2>/dev/null; then
    sudo DEBIAN_FRONTEND=noninteractive apt-get update -qq
    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq python3-venv >/dev/null
  fi
  sudo rm -rf "$yaml_tools"
  sudo python3 -m venv "$yaml_tools"
  cat >"$download/requirements.txt" <<'REQUIREMENTS'
attrs==26.1.0 --hash=sha256:c647aa4a12dfbad9333ca4e71fe62ddc36f4e63b2d260a37a8b83d2f043ac309
certifi==2026.10.23 --hash=sha256:e9b54de76e530bb6cf0ccd036787103acb58fd42ba930ea8bf948ddbaa2f61d1
charset-normalizer==3.5.2 --hash=sha256:b91363207bd9dc966a691e959bb47f64b30f7ac4b072be9968b366982f7db77c --hash=sha256:3d31298449090ab8d47b7b1b2a555ff73cac7ed438a08b7ac160980c7ebed649
check-jsonschema==0.39.0 --hash=sha256:14ce5c94871c551268ea948ffe21e9f1464dc48fb20bf9a4c13deeaaf756cf9b
click==8.5.1 --hash=sha256:8bb5376d2006950386f8c6427613334a2acadc5f559cb80e638d00b4df957e37
idna==3.20 --hash=sha256:ab7ae7122974553370f0bdb919e1a960b2cd1bc1ef0276416d896db81c14582c
jsonschema==4.26.0 --hash=sha256:d489f15263b8d200f8387e64b4c3a75f06629559fb73deb8fdfb525f2dab50ce
jsonschema-specifications==2025.9.1 --hash=sha256:98802fee3a11ee76ecaca44429fda8a41bff98b00a0f2838151b113f210cc6fe
pathspec==1.1.1 --hash=sha256:a00ce642f577bf7f473932318056212bc4f8bfdf53128c78bbd5af0b9b20b189
pyyaml==6.0.3 --hash=sha256:9149cad251584d5fb4981be1ecde53a1ca46c891a79788c0df828d2f166bda28 --hash=sha256:ba1cc08a7ccde2d2ec775841541641e4548226580ab850948cbfda66a1befcdc
referencing==0.37.0 --hash=sha256:381329a9f99628c9069361716891d34ad94af76e461dcb0335825aecc7692231
regress==2026.9.1 --hash=sha256:cc081b00a33cda5f209a9e8a96a9a4c6ca19c6834bdf5dc40b300c2760252477 --hash=sha256:cb43e6daa63d68133e125b550f66cc9a1ce6830fede5a1eb87ece9607c7bb622
requests==2.34.2 --hash=sha256:2a0d60c172f83ac6ab31e4554906c0f3b3588d37b5cb939b1c061f4907e278e0
rpds-py==2026.9.1 --hash=sha256:2693b2728bbcc48d09a981a356954b0c47c53ff25b545856f28a889ea619f69a --hash=sha256:addeda51556dac7c1a2f14cda62db8b621cd12afba3091d03a96c72932387eab
ruamel-yaml==0.19.1 --hash=sha256:27592957fedf6e0b62f281e96effd28043345e0e66001f97683aa9a40c667c93
typing-extensions==4.16.0 --hash=sha256:481caa481374e813c1b176ada14e97f1f67a4539ce9cfeb3f350d78d6370c2e8
urllib3==2.8.0 --hash=sha256:0cf3cae568d36aa9576b28dfb35f11328f1cb974ca7647d9475ebb86c75ac6e3
yamllint==1.38.0 --hash=sha256:fc394a5b3be980a4062607b8fdddc0843f4fa394152b6da21722f5d59013c220
REQUIREMENTS
  sudo "$yaml_tools/bin/pip" install --quiet --disable-pip-version-check --no-deps \
    --only-binary=:all: --require-hashes -r "$download/requirements.txt"
  sudo ln -sf "$yaml_tools/bin/yamllint" "$yaml_tools/bin/check-jsonschema" /usr/local/bin/
  rm -rf "$download"
  yaml_tools_ready
}

# --- The playground -------------------------------------------------------
# The folder deploy holds a small Helm chart (a template and two values files)
# and a Kustomize base with a production overlay. Read only; no Helm or Kustomize.
install_yaml_tools
folder="$student_home/deploy"
sudo rm -rf "$folder"
student_file "$folder/helm/values.yaml" <<'FILE'
replicas: 1
image:
  repository: registry.example.com/space/relay
  tag: "1.4"
mode: forward
FILE
student_file "$folder/helm/values-prod.yaml" <<'FILE'
replicas: 3
image:
  tag: "1.5"
FILE
student_file "$folder/helm/templates/deployment.yaml" <<'FILE'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: relay
spec:
  replicas: {{ .Values.replicas }}
  selector:
    matchLabels:
      app: relay
  template:
    metadata:
      labels:
        app: relay
    spec:
      containers:
        - name: relay
          image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
          env:
            - name: RELAY_MODE
              value: {{ .Values.mode | quote }}
FILE
student_file "$folder/kustomize/base/deployment.yaml" <<'FILE'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: relay
spec:
  replicas: 1
  selector:
    matchLabels:
      app: relay
  template:
    metadata:
      labels:
        app: relay
    spec:
      containers:
        - name: relay
          image: registry.example.com/space/relay:1.4
          env:
            - name: RELAY_MODE
              value: forward
FILE
student_file "$folder/kustomize/base/kustomization.yaml" <<'FILE'
resources:
  - deployment.yaml
FILE
student_file "$folder/kustomize/overlays/prod/kustomization.yaml" <<'FILE'
resources:
  - ../../base
patches:
  - path: replicas.yaml
FILE
student_file "$folder/kustomize/overlays/prod/replicas.yaml" <<'FILE'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: relay
spec:
  replicas: 3
FILE
