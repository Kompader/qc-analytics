PRAGMA foreign_keys=ON;
CREATE TABLE products(id INTEGER PRIMARY KEY,name TEXT UNIQUE NOT NULL);
CREATE TABLE batches(id INTEGER PRIMARY KEY,product_id INTEGER NOT NULL REFERENCES products(id),code TEXT UNIQUE NOT NULL);
CREATE TABLE test_results(
 id INTEGER PRIMARY KEY,batch_id INTEGER NOT NULL REFERENCES batches(id),sample_id TEXT NOT NULL,test_name TEXT NOT NULL,
 received_at TEXT NOT NULL,due_at TEXT NOT NULL,completed_at TEXT,
 status TEXT NOT NULL CHECK(status IN ('Pending','Approved','OOS','In review')));
INSERT INTO products VALUES (1,'Paracetamol 500 mg'),(2,'Ibuprofen 200 mg'),(3,'Metformin 850 mg');
INSERT INTO batches VALUES(1,1,'B001'),(2,1,'B002'),(3,2,'B003'),(4,3,'B004');
INSERT INTO test_results VALUES
 (1,1,'S001','Assay','2026-12-01','2026-12-04','2026-12-02','Approved'),
 (2,1,'S001','Dissolution','2026-12-01','2026-12-04','2026-12-03','Approved'),
 (3,2,'S002','Assay','2026-12-05','2026-12-08','2026-12-07','OOS'),
 (4,2,'S002','Dissolution','2026-12-05','2026-12-08',NULL,'Pending'),
 (5,3,'S003','Assay','2026-12-08','2026-12-12','2026-12-13','Approved'),
 (6,3,'S003','Impurities','2026-12-08','2026-12-12','2026-12-11','In review'),
 (7,4,'S004','Assay','2026-12-15','2026-12-22',NULL,'Pending'),
 (8,4,'S004','Dissolution','2026-12-15','2026-12-22','2026-12-16','Approved');
CREATE VIEW linked_results AS
SELECT r.*,b.code AS batch_code,p.name AS product FROM test_results r
JOIN batches b ON b.id=r.batch_id JOIN products p ON p.id=b.product_id;
