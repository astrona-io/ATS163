# The lab's own checks. check.py runs this file with wants(), read(),
# exists(), load_yaml() and command() defined.

EXPECTED = {
    'compose': {
        'beacon_image': 'registry.example.com/space/beacon:2.1',
        'beacon_host_port': '9443',
        'beacon_interval': '30s',
        'beacon_depends_on': 'db',
    },
    'quadlet': {
        'host_port': '10443',
        'data_volume_path': '/var/lib/beacon',
        'environment_count': '2',
        'restart': 'on-failure',
    },
    'kubernetes': {
        'replicas': '2',
        'container_port': '8443',
        'service_port': '443',
        'interval': '15s',
    },
}


def answer(value):
    """An answer as text. Each answer is one value, so a list or mapping is wrong."""
    if value is None or isinstance(value, (list, dict)):
        return None
    return str(value).strip()


def check_answers(group):
    answers = load_yaml(WORKSPACE + '/answers.yaml')
    assert isinstance(answers, dict), 'answers.yaml must be a mapping with compose, quadlet and kubernetes'
    section = answers.get(group)
    assert isinstance(section, dict), 'answers.yaml has no mapping under ' + group
    lists = [key for key in EXPECTED[group] if isinstance(section.get(key), (list, dict))]
    assert not lists, ('write one value, not a list, for these answers under ' + group + ': '
                       + ', '.join(lists))
    wrong = [key for key, value in EXPECTED[group].items()
             if answer(section.get(key)) != value]
    assert not wrong, 'these answers under ' + group + ' are missing or not right: ' + ', '.join(wrong)


if wants('compose-answers'):
    check_answers('compose')

if wants('quadlet-answers'):
    check_answers('quadlet')

if wants('kubernetes-answers'):
    check_answers('kubernetes')
