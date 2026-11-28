"""Verify frozen synthetic aggregate extracts, not the original pipeline."""
import csv, hashlib, json
from pathlib import Path

def verify(root):
    d=root/'data/synthetic'; pins=json.loads((d/'manifest.json').read_text(encoding='utf-8'))
    if len(pins)!=6: raise ValueError('Expected six synthetic extracts')
    for n,h in pins.items():
        if Path(n).name!=n or hashlib.sha256((d/n).read_bytes()).hexdigest()!=h: raise ValueError('Hash mismatch: '+n)
    def rows(n):
        with (d/n).open(encoding='utf-8-sig',newline='') as f:return list(csv.DictReader(f))
    def sums(n,keys,count):
        r=rows(n)
        if len(r)!=count:raise ValueError('Row count: '+n)
        return tuple(sum(int(x[k]) for x in r) for k in keys)
    a=sums('p7_capacity.csv',('available_slots','occupied_slots','overbooked'),72)
    b=sums('p7_complaints.csv',('complaints','open_as_of','overdue_as_of'),288)
    c=sums('p7_feedback.csv',('responses',),360)
    if (a,b,c)!=((40249,36019,0),(2000,747,678),(5000,)):raise ValueError('Control totals mismatch')
    return {'dataset_hashes':'6/6','available_slots':a[0],'occupied_slots':a[1],'booking_utilisation':round(100*a[1]/a[0],2),'open_complaints':b[1],'overdue_complaints':b[2],'feedback_responses':c[0]}
if __name__=='__main__':print(json.dumps(verify(Path(__file__).resolve().parents[1]),indent=2))
