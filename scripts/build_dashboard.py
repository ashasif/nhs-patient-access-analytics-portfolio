"""Rebuild the offline synthetic dashboard from pinned CSV extracts."""
import csv,hashlib,json
from pathlib import Path
root=Path(__file__).resolve().parents[1]; d=root/'data/synthetic'
pins=json.loads((d/'manifest.json').read_text(encoding='utf-8'))
data={}
for n in ('p7_capacity','p7_complaints','p7_feedback'):
    p=d/(n+'.csv')
    if hashlib.sha256(p.read_bytes()).hexdigest()!=pins[p.name]:raise ValueError('Hash mismatch: '+p.name)
    with p.open(encoding='utf-8-sig',newline='') as f:data[n]=list(csv.DictReader(f))
blob=json.dumps(data,separators=(',',':')).replace('<','\\u003c')
(root/'dashboard/index.html').write_text((root/'scripts/dashboard_template.html').read_text(encoding='utf-8').replace('__DATA_JSON__',blob),encoding='utf-8',newline='\n')
print('OFFLINE_DASHBOARD_BUILD=PASS')
