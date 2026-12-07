"""Checks that the dashboards stay importable from grafana.com and free of instance-specific values."""
import json
import re
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[1]
FILES = sorted((ROOT / 'dashboards').glob('*.json'))
INFINITY = 'yesoreyeram-infinity-datasource'


def strings(o):
    if isinstance(o, dict):
        for k, v in o.items():
            yield k
            yield from strings(v)
    elif isinstance(o, list):
        for v in o:
            yield from strings(v)
    elif isinstance(o, str):
        yield o


def load(path):
    return json.loads(path.read_text(encoding='utf-8'))


def test_three_dashboards_with_unique_uids():
    assert len(FILES) == 3
    assert len({load(f)['uid'] for f in FILES}) == 3


@pytest.mark.parametrize('path', FILES, ids=lambda p: p.name)
def test_import_inputs(path):
    d = load(path)
    assert d['id'] is None
    assert {i['name']: i['type'] for i in d['__inputs']} == {'DS_OPENPROJECT': 'datasource', 'VAR_OPENPROJECT_URL': 'constant'}
    assert any(r['id'] == INFINITY for r in d['__requires'])


@pytest.mark.parametrize('path', FILES, ids=lambda p: p.name)
def test_datasource_and_url_only_through_inputs(path):
    d = load(path)
    text = json.dumps(d)
    assert set(re.findall(r'"uid": "([^"]+)"', text)) - {d['uid']} == {'${DS_OPENPROJECT}'}
    urls = [s for s in strings(d) if '/api/v3/' in s and not s.startswith('total,')]
    assert urls and all(u.startswith('${openproject_url}/api/v3/') for u in urls)
    assert not re.search(r'https?://(?!openproject\.example\.com)', text), 'hard-coded host'


@pytest.mark.parametrize('path', FILES, ids=lambda p: p.name)
def test_no_hard_coded_status_or_priority_ids(path):
    for s in strings(load(path)):
        assert not re.search(r'"(status|priority)": \{"operator": "=", "values": \["\d', s), s


@pytest.mark.parametrize('path', FILES, ids=lambda p: p.name)
def test_name_based_variables_use_non_capturing_regex(path):
    # A capturing group would make Grafana send the matched name instead of the ID; OpenProject then answers HTTP 400.
    for v in load(path)['templating']['list']:
        if v['name'] in ('status_new', 'status_in_progress', 'priority_high'):
            assert v['regex'].startswith('/^(?:') and v['includeAll'] and v['current']['value'] == ['$__all']


@pytest.mark.parametrize('path', FILES, ids=lambda p: p.name)
def test_english_only(path):
    for s in strings(load(path)):
        assert not re.search(r'[äöüÄÖÜß„]', s), s
