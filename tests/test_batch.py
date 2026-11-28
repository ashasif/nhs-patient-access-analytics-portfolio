import unittest,tempfile,sqlite3
from pathlib import Path
from contextlib import closing
from unittest.mock import patch
from batch import Store,validate
GOOD=b'id,month,department,status\nSYN-APT-900001,2026-11,Cardiology,Attended\nSYN-APT-900002,2026-11,Orthopaedics,DNA\n'
class Tests(unittest.TestCase):
 def test_valid(self):self.assertEqual(len(validate('appointments',GOOD)[0]),2)
 def test_missing(self):self.assertTrue(validate('appointments',b'id,month\nx,2026-01')[1])
 def test_corrupt(self):self.assertTrue(validate('appointments',b'\xff\xfe')[1])
 def test_date(self):self.assertTrue(validate('appointments',GOOD.replace(b'2026-11',b'2026-13'))[1])
 def test_duplicate(self):self.assertTrue(validate('appointments',GOOD.replace(b'900002',b'900001'))[1])
 def test_lifecycle(self):self.assertTrue(validate('complaints',b'id,month,department,status,days\nSYN-CMP-900001,2026-11,Cardiology,Open,4')[1])
 def test_rating(self):self.assertTrue(validate('feedback',b'id,month,department,rating\nSYN-FDB-900001,2026-11,Cardiology,6')[1])
 def test_batch(self):
  with tempfile.TemporaryDirectory() as d:
   p=Path(d);s=Store(p/'store.db')
   try:
    status,h=s.ingest('appointments',GOOD);self.assertEqual(status,'APPROVED');self.assertEqual(s.ingest('appointments',GOOD)[0],'REPLAY_APPROVED');self.assertEqual(s.export('appointments',h,p/'approved.csv'),2)
    status,bad=s.ingest('appointments',GOOD.replace(b'900002',b'900003').replace(b'DNA',b'bad'));self.assertEqual(status,'REJECTED');self.assertEqual(s.db.execute('SELECT count(*) FROM records').fetchone()[0],2)
    self.assertRaises(ValueError,s.export,'appointments',bad,p/'bad.csv');self.assertEqual(s.ingest('appointments',GOOD.replace(b'Attended',b'DNA'))[0],'REJECTED');s.backup(p/'backup.db')
    with closing(sqlite3.connect(p/'backup.db')) as db:self.assertEqual(db.execute('SELECT count(*) FROM records').fetchone()[0],2)
   finally:s.close()
 def test_backup_connection_closed(self):
  with tempfile.TemporaryDirectory() as d:
   p=Path(d);s=Store(p/'store.db')
   try:
    s.ingest('appointments',GOOD)
    dst=sqlite3.connect(p/'backup.db')
    # Store.backup refuses existing destinations; use an in-memory connection
    # to observe its lifetime without depending on POSIX/Windows file semantics.
    dst.close()
    (p/'backup.db').unlink()
    dst=sqlite3.connect(':memory:')
    with patch('batch.sqlite3.connect',return_value=dst):
     s.backup(p/'backup.db')
    with self.assertRaises(sqlite3.ProgrammingError):dst.execute('SELECT 1')
   finally:s.close()
 def test_backup_can_be_removed_while_store_open(self):
  with tempfile.TemporaryDirectory() as d:
   p=Path(d);s=Store(p/'store.db')
   try:
    s.ingest('appointments',GOOD);s.backup(p/'backup.db')
    with closing(sqlite3.connect(p/'backup.db')) as db:
     self.assertEqual(db.execute('SELECT count(*) FROM records').fetchone()[0],2)
    (p/'backup.db').unlink()
    self.assertFalse((p/'backup.db').exists())
   finally:s.close()
if __name__=='__main__':unittest.main()
