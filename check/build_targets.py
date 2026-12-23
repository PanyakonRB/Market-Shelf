"""Rebuild check/targets.json: products in data.json that still have no registration number (เลขจดแจ้ง)
or only an expired or unverified one,
grouped by formula (brand + name) so one number covers every size. Run from the repo root:
    python3 check/build_targets.py"""
import json, collections
d = json.load(open('data.json'))
groups = collections.OrderedDict()
for p in d['products']:
    if p.get('registrationNumber') and not p.get('regStatus'):
        continue
    key = (p['cat'], p['brand'].strip(), p['name'].strip())
    g = groups.setdefault(key, {'id': p['id'], 'cat': p['cat'], 'brand': key[1], 'name': key[2],
                                'sizes': [], 'ids': [], 'image': ''})
    g['ids'].append(p['id'])
    if p.get('size') and p['size'] not in g['sizes']:
        g['sizes'].append(p['size'])
    if not g['image'] and p.get('image'):
        g['image'] = p['image']
out = {'built_from': 'data.json', 'count': len(groups), 'targets': list(groups.values())}
json.dump(out, open('check/targets.json', 'w'), ensure_ascii=False, indent=0)
print(len(groups), 'formulas without a confirmed registration number')
