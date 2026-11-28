"""Local synthetic Phase 3 batch companion; not a VBA module or production loader."""
import csv,io,re,sqlite3,hashlib,json,datetime as dt
from pathlib import Path
from contextlib import closing
HEAD={'appointments':['id','month','department','status'],'complaints':['id','month','department','status','days'],'feedback':['id','month','department','rating']}
PREFIX={'appointments':'APT','complaints':'CMP','feedback':'FDB'}
DEPT={'Cardiology','General Medicine','Orthopaedics'}
def sha(b):return hashlib.sha256(b).hexdigest()
def validate(kind,raw):
    if kind not in HEAD:raise ValueError('unknown entity')
    good=[];errors=[];seen=set()
    try:
        r=csv.reader(io.StringIO(raw.decode('utf-8-sig'),newline=''),strict=True)
        if next(r,None)!=HEAD[kind]:return [],[{'row':1,'reason':'schema mismatch'}]
        for i,row in enumerate(r,2):
            why=[]
            if len(row)!=len(HEAD[kind]):why.append('column count')
            else:
                id,month,dep,*tail=row
                if not re.fullmatch('SYN-'+PREFIX[kind]+r'-[0-9]{6,}',id):why.append('synthetic ID')
                if id in seen:why.append('duplicate ID')
                seen.add(id)
                if not re.fullmatch(r'[0-9]{4}-(0[1-9]|1[0-2])',month) or not 2000<=int(month[:4])<=2100:why.append('month')
                if dep not in DEPT:why.append('department')
                if kind=='appointments' and tail[0] not in {'Attended','DNA','Cancelled','Scheduled'}:why.append('status')
                if kind=='complaints':
                    st,d=tail
                    if not ((st=='Open' and d=='') or (st=='Resolved' and re.fullmatch(r'[0-9]{1,5}',d) and int(d)<=36500)):why.append('lifecycle')
                if kind=='feedback' and tail[0] not in {'1','2','3','4','5'}:why.append('rating')
            if why:errors.append({'row':i,'reason':'; '.join(why)})
            else:good.append(row)
    except (UnicodeError,csv.Error) as e:errors.append({'row':None,'reason':type(e).__name__})
    if not good and not errors:errors.append({'row':None,'reason':'empty batch'})
    return good,errors
class Store:
    def __init__(self,path):
        self.db=sqlite3.connect(path);self.db.execute('PRAGMA foreign_keys=ON');self.db.executescript('''CREATE TABLE IF NOT EXISTS batch(kind TEXT, digest TEXT, raw BLOB NOT NULL, status TEXT NOT NULL, errors TEXT NOT NULL, created TEXT NOT NULL, PRIMARY KEY(kind,digest)); CREATE TABLE IF NOT EXISTS records(kind TEXT, id TEXT, digest TEXT, payload TEXT NOT NULL, PRIMARY KEY(kind,id), FOREIGN KEY(kind,digest) REFERENCES batch(kind,digest));''')
    def close(self):self.db.close()
    def ingest(self,kind,raw):
        digest=sha(raw);rows,errors=validate(kind,raw)
        self.db.execute('BEGIN IMMEDIATE')
        try:
            prior=self.db.execute('SELECT status FROM batch WHERE kind=? AND digest=?',(kind,digest)).fetchone()
            if prior:self.db.commit();return 'REPLAY_'+prior[0],digest
            for row in rows:
                if self.db.execute('SELECT 1 FROM records WHERE kind=? AND id=?',(kind,row[0])).fetchone():errors.append({'id':row[0],'reason':'existing business ID'})
            status='REJECTED' if errors else 'APPROVED'
            self.db.execute('INSERT INTO batch VALUES (?,?,?,?,?,?)',(kind,digest,raw,status,json.dumps(errors),dt.datetime.now(dt.timezone.utc).isoformat()))
            if not errors:self.db.executemany('INSERT INTO records VALUES (?,?,?,?)',[(kind,r[0],digest,json.dumps(r)) for r in rows])
            self.db.commit();return status,digest
        except BaseException:self.db.rollback();raise
    def export(self,kind,digest,dest):
        status=self.db.execute('SELECT status FROM batch WHERE kind=? AND digest=?',(kind,digest)).fetchone()
        if status!=('APPROVED',):raise ValueError('not approved')
        rows=[json.loads(r[0]) for r in self.db.execute('SELECT payload FROM records WHERE kind=? AND digest=? ORDER BY id',(kind,digest))]
        with Path(dest).open('x',encoding='utf-8',newline='') as f:w=csv.writer(f);w.writerow(HEAD[kind]);w.writerows(rows)
        return len(rows)
    def backup(self,dest):
        if Path(dest).exists():raise FileExistsError(dest)
        with closing(sqlite3.connect(dest)) as dst:self.db.backup(dst)
