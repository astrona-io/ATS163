#!/usr/bin/env python3
"""Grade a YAML lab: bounded command checks and live.py.

Run with no argument to grade the whole lab, or with an outcome id to grade
one outcome. Each `behavior` entry in requirements.json and each
`if wants(...)` block in live.py belongs to one outcome; an entry without an
outcome is a guard and runs for every outcome. config.yaml lists one
validation script per outcome (validation/validate-<id>.sh), each with its
points. The file prints one `PASS:` or `FAIL:` line.

The lab runs in its own QEMU virtual machine. astrona runs this file inside
the VM as the VM administrator user, and the learner works as the `student`
user. Every run first checks that this VM is the lab's own: vm/install.sh
writes the lab name to /etc/astrona-lab, and it must equal "lab" in
requirements.json. Commands then run as `student` with `sudo -u student -H`,
in the lab workspace (requirements.json "workspace", a folder in
/home/student).

YAML files are parsed by real parsers from the course's Python environment
(/opt/yaml-tools): ruamel.yaml for the YAML 1.2 rules and PyYAML for the YAML
1.1 rules that many tools still follow. Both refuse duplicate keys here.
"""
import json
from pathlib import Path
import subprocess
import sys

DIRECTORY = Path(__file__).resolve().parent
REQUIREMENTS = json.loads((DIRECTORY / 'requirements.json').read_text())
LAB = REQUIREMENTS['lab']
WORKSPACE = REQUIREMENTS['workspace']
STUDENT = 'student'
MARKER = Path('/etc/astrona-lab')
YAML_PYTHON = '/opt/yaml-tools/bin/python3'
SELECTED = sys.argv[1] if len(sys.argv) > 1 else None
MATCHED = set()


def wants(outcome):
    """True when this outcome is being graded (or the whole lab is)."""
    if SELECTED is None or SELECTED == outcome:
        MATCHED.add(outcome)
        return True
    return False


def selected(check):
    outcome = check.get('outcome')
    return outcome is None or wants(outcome)


def command(args, *, success=True, cwd=None):
    result = subprocess.run(args, capture_output=True, text=True, timeout=20, cwd=cwd)
    if success:
        assert result.returncode == 0, 'Required command failed: ' + ' '.join(args[:4])
    return result


def as_student(*args, success=True):
    """Run a command as the student user, with student's HOME."""
    return command(['sudo', '-u', STUDENT, '-H', *args], success=success)


def git_result(*args, repo=WORKSPACE):
    """Run git as student in a repository and return the whole result."""
    return as_student('git', '-C', repo, *args, success=False)


def git(*args, repo=WORKSPACE):
    """Run git as student in a repository; fail the check when git fails."""
    result = git_result(*args, repo=repo)
    assert result.returncode == 0, 'git ' + ' '.join(args[:3]) + ' failed in ' + repo
    return result.stdout.strip()


def is_repository(repo=WORKSPACE):
    return git_result('rev-parse', '--git-dir', repo=repo).returncode == 0


def require_repository(repo=WORKSPACE):
    assert is_repository(repo), 'No Git repository in ' + repo


def exists(path):
    return command(['sudo', 'test', '-e', str(path)], success=False).returncode == 0


def read(path):
    """The text of a file in the VM; fails the check when it is missing."""
    result = command(['sudo', 'cat', str(path)], success=False)
    assert result.returncode == 0, 'Missing file ' + str(path)
    return result.stdout


def commits(rev='HEAD', repo=WORKSPACE):
    """Commit hashes reachable from rev, newest first; empty when rev is unknown."""
    result = git_result('rev-list', rev, '--', repo=repo)
    return result.stdout.split() if result.returncode == 0 else []


def resolve(rev, repo=WORKSPACE):
    """The commit hash of rev, or None when rev does not name a commit."""
    result = git_result('rev-parse', '--verify', '--quiet', rev + '^{commit}', repo=repo)
    return result.stdout.strip() if result.returncode == 0 else None


def changed_files(rev, repo=WORKSPACE):
    """The paths that one commit changed compared with its first parent."""
    return git('diff-tree', '--no-commit-id', '--name-only', '-r', '--root', rev, repo=repo).split()


def status_lines(repo=WORKSPACE):
    """`git status --porcelain` lines: two status letters, a space, the path."""
    return git_result('status', '--porcelain', repo=repo).stdout.splitlines()


# Runs in the course's Python environment as student: parse one file with
# YAML 1.2 rules (ruamel.yaml) or YAML 1.1 rules (PyYAML) and print every
# document as JSON. Dates and times become {"!!timestamp": "<text>"}.
PARSER = r"""
import json, sys
path, rules = sys.argv[1], sys.argv[2]
text = open(path, encoding='utf-8').read()


def parse_1_2():
    from ruamel.yaml import YAML
    return list(YAML(typ='safe', pure=True).load_all(text))


def parse_1_1():
    import yaml
    class Loader(yaml.SafeLoader):
        pass
    def mapping(loader, node, deep=False):
        keys = set()
        for key_node, _ in node.value:
            if key_node.tag == 'tag:yaml.org,2002:merge':
                continue
            key = loader.construct_object(key_node, deep=deep)
            if key in keys:
                raise yaml.constructor.ConstructorError(None, None, 'found duplicate key %r' % (key,), key_node.start_mark)
            keys.add(key)
        return yaml.SafeLoader.construct_mapping(loader, node, deep=deep)
    Loader.add_constructor(yaml.resolver.BaseResolver.DEFAULT_MAPPING_TAG,
                           lambda loader, node: dict(mapping(loader, node, deep=True)))
    return list(yaml.load_all(text, Loader=Loader))


try:
    documents = parse_1_2() if rules == '1.2' else parse_1_1()
except Exception as error:
    problem = getattr(error, 'problem', None) or str(error).strip().splitlines()[0]
    mark = getattr(error, 'problem_mark', None)
    where = ' (line %d, column %d)' % (mark.line + 1, mark.column + 1) if mark else ''
    sys.exit(problem + where)
print(json.dumps(documents, default=lambda value: {'!!timestamp': str(value)}))
"""


def parse_yaml(path, rules='1.2'):
    """Every document of a YAML file as Python data, parsed with YAML 1.2 rules
    (or '1.1'). Fails the check when the file is missing or does not parse."""
    assert exists(path), 'Missing file ' + str(path)
    result = as_student(YAML_PYTHON, '-c', PARSER, str(path), rules, success=False)
    if result.returncode != 0:
        lines = result.stderr.strip().splitlines() or ['no error message']
        raise AssertionError(str(path) + ' is not valid YAML: ' + lines[-1])
    return json.loads(result.stdout)


def load_yaml(path, rules='1.2'):
    """The one document of a YAML file; fails when it has another number."""
    documents = parse_yaml(path, rules)
    assert len(documents) == 1, str(path) + ' must hold exactly one YAML document'
    return documents[0]


def load_json(path):
    """The data of a JSON file; fails when it is missing or not valid JSON."""
    try:
        return json.loads(read(path))
    except json.JSONDecodeError as error:
        raise AssertionError(str(path) + ' is not valid JSON: ' + str(error)) from None


def behavior_check(check):
    result = command(check['args'], success=not check.get('denied', False))
    output = result.stdout.strip()
    if 'equals' in check:
        assert output == check['equals'], 'Command returned an unexpected value'
    for marker in check.get('contains', []):
        assert marker in output, 'Command did not return the expected result'
    return result


def main():
    if not MARKER.is_file() or MARKER.read_text().strip() != LAB:
        sys.exit('Refusing to run outside the lab VM ' + LAB)
    for check in REQUIREMENTS.get('behavior', []):
        if selected(check):
            behavior_check(check)
    extra = DIRECTORY / 'live.py'
    if extra.exists():
        exec(compile(extra.read_text(), str(extra), 'exec'), globals())
    assert SELECTED is None or SELECTED in MATCHED, 'Unknown outcome: ' + SELECTED
    print('PASS: ' + (SELECTED or 'every outcome'))


if __name__ == '__main__':
    try:
        main()
    except (AssertionError, KeyError, ValueError, OSError, subprocess.SubprocessError) as error:
        print('FAIL: ' + str(error))
        sys.exit(1)
