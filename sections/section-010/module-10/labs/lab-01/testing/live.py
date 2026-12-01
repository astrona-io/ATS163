# The lab's own checks. check.py runs this file with wants(), read(),
# exists(), as_student() and command() defined.
import fnmatch

NAMES = ['PROBE_STATION', 'PROBE_PORT', 'PROBE_TOKEN']
VALUES = {'PROBE_STATION': 'outpost', 'PROBE_PORT': '9090', 'PROBE_TOKEN': 'tk-7f2a91c4'}
CLEAN_PATH = 'PATH=/usr/local/bin:/usr/bin:/bin'


def in_workspace(script, *environment):
    """Run a sh script as student in the workspace with a clean environment."""
    return as_student('env', '-i', CLEAN_PATH, *environment, 'sh', '-c',
                      'cd "$1" && ' + script, 'sh', WORKSPACE, success=False)


def env_lines(path):
    """NAME=value pairs of a .env-style file, comments and blank lines skipped."""
    pairs = {}
    for line in read(path).splitlines():
        line = line.strip()
        if not line or line.startswith('#'):
            continue
        assert '=' in line, path.split('/')[-1] + ' has a line without =: ' + line
        name, value = line.split('=', 1)
        assert name == name.strip(), path.split('/')[-1] + ' has a space before = in: ' + line
        assert not name.startswith('export '), path.split('/')[-1] + ' uses export; write NAME=value only: ' + line
        pairs[name] = value
    return pairs


def ignored(patterns, name):
    result = False
    for pattern in patterns:
        negate = pattern.startswith('!')
        pattern = pattern.lstrip('!').lstrip('/')
        if fnmatch.fnmatch(name, pattern):
            result = not negate
    return result


if wants('script-env'):
    text = read(WORKSPACE + '/report.sh')
    for value in VALUES.values():
        assert value not in text, 'report.sh still holds the value ' + value + '; read it from the environment'
    result = in_workspace('sh ./report.sh', 'PROBE_STATION=check-station', 'PROBE_PORT=7070', 'PROBE_TOKEN=abc12')
    expected = 'Sending the probe report to check-station on port 7070\nThe access token has 5 characters'
    assert result.returncode == 0 and result.stdout.strip() == expected, \
        'report.sh does not print the values of PROBE_STATION, PROBE_PORT and PROBE_TOKEN in its two lines'

if wants('env-file'):
    pairs = env_lines(WORKSPACE + '/.env')
    for name in NAMES:
        assert name in pairs, '.env does not set ' + name
    result = in_workspace('set -a && . ./.env && set +a && printf "%s\\n" "$PROBE_STATION" "$PROBE_PORT" "$PROBE_TOKEN"')
    assert result.returncode == 0, '.env cannot be loaded with ". ./.env": ' + result.stderr.strip()
    assert result.stdout.split('\n')[:3] == [VALUES[name] for name in NAMES], \
        '.env does not set the values that report.sh had (outpost, 9090 and the token)'

if wants('env-example'):
    pairs = env_lines(WORKSPACE + '/.env.example')
    assert sorted(pairs) == sorted(NAMES), '.env.example must list exactly PROBE_STATION, PROBE_PORT and PROBE_TOKEN'
    for name in NAMES:
        assert pairs[name] == '', '.env.example gives ' + name + ' a value; leave every value empty'

if wants('gitignore'):
    patterns = [line.strip() for line in read(WORKSPACE + '/.gitignore').splitlines()
                if line.strip() and not line.strip().startswith('#')]
    assert ignored(patterns, '.env'), '.gitignore does not make Git skip .env'
    assert not ignored(patterns, '.env.example'), '.gitignore also skips .env.example; it must stay in version control'
