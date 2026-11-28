"""Recovered Phase 3 RC generate() function, with a standalone CSV export CLI.
No NHS data downloads. Output is fictional; generator-to-A4 identity is assessed separately.
"""
import argparse,csv,random
from pathlib import Path

def generate():
 rng=random.Random(20261126);months=[f'{y}-{m:02}' for y in (2025,2026) for m in range(1,13)];deps=['Cardiology','Orthopaedics','General Medicine'];rows={}
 rows['appointments']=[(f'SYN-APT-{i:06}',rng.choice(months),rng.choice(deps),rng.choices(['Attended','DNA','Cancelled','Scheduled'],[75,10,10,5])[0]) for i in range(40000)]
 rows['complaints']=[]
 for i in range(2000):
  status=rng.choice(['Open','Resolved','Resolved']);rows['complaints'].append((f'SYN-CMP-{i:06}',rng.choice(months),rng.choice(deps),status,None if status=='Open' else rng.randint(0,60)))
 rows['feedback']=[(f'SYN-FDB-{i:06}',rng.choice(months),rng.choice(deps),rng.randint(1,5)) for i in range(5000)];return rows

HEADERS={"appointments":["appointment_id","reporting_month","department","status"],"complaints":["complaint_id","reporting_month","department","status","resolution_days"],"feedback":["feedback_id","reporting_month","department","rating"]}
def main():
    p=argparse.ArgumentParser();p.add_argument("output",type=Path);a=p.parse_args();a.output.mkdir(parents=True,exist_ok=False)
    for name,rows in generate().items():
        with (a.output/(name+".csv")).open("w",encoding="utf-8",newline="") as f:
            w=csv.writer(f);w.writerow(HEADERS[name]);w.writerows(rows)
        print(name,len(rows))
if __name__=="__main__":main()
