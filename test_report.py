import unittest
import tempfile
from pathlib import Path
from report import prepare,calculate,render
class ReportTests(unittest.TestCase):
    def setUp(self):self.conn=prepare();self.result=calculate(self.conn,"2026-12-21")
    def tearDown(self):self.conn.close()
    def test_summary(self):
        x=self.result["Laboratory workload"][0]
        self.assertEqual((x["total_tests"],x["completed"],x["oos"]),(8,6,1))
    def test_rate(self):
        r=next(x for x in self.result["Quality by product"] if x["product"].startswith("Paracetamol"))
        self.assertEqual(r["oos_pct"],33.3)
    def test_overdue(self):
        self.assertEqual(self.result["Overdue tests"][0]["days_overdue"],13)
    def test_render(self):
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)/"r.html";render(self.result,"2026-12-21",p)
            self.assertIn("Batches requiring assessment",p.read_text())
    def test_historical_rejected(self):
        with self.assertRaises(ValueError):calculate(self.conn,"2026-12-01")
