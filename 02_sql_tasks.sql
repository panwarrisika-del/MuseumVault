SELECT TABLE_NAME, TABLE_TYPE
FROM information_schema.TABLES
WHERE TABLE_SCHEMA='museumvault_db'
ORDER BY TABLE_TYPE, TABLE_NAME;


SELECT * FROM Donors ORDER BY donor_id LIMIT 3;

SELECT COLUMN_NAME, DATA_TYPE, IS_NULLABLE
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'museumvault_db' AND TABLE_NAME = 'Artifacts'
ORDER BY ORDINAL_POSITION;

SELECT TABLE_NAME, COLUMN_NAME, REFERENCED_TABLE_NAME, REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'museumvault_db' AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, COLUMN_NAME;

DESCRIBE Artifacts;

SHOW CREATE TABLE Artifacts;



SELECT title, COUNT(*) AS copies FROM Artifacts GROUP BY title HAVING COUNT(*) > 1;

SELECT COUNT(*) AS artifacts,
       COUNT(DISTINCT artifact_id) AS distinct_ids,
       COUNT(DISTINCT accession_no) AS distinct_accession_nos
FROM Artifacts;


SELECT exhibition_id, display_order, COUNT(*) AS n
FROM Exhibition_Artifacts
GROUP BY exhibition_id, display_order
HAVING COUNT(*) > 1;


SELECT treatment_id, treatment_type, start_date, end_date,
       DATEDIFF(end_date, start_date) AS duration_days
FROM Conservation_Treatments
ORDER BY treatment_id LIMIT 8;


SELECT COUNT(*) AS cardinality FROM Donors;

SELECT COUNT(*) AS degree
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA='museumvault_db' AND TABLE_NAME='Donors';

SELECT * FROM Donors WHERE donor_id IN (1, 2);



SELECT TABLE_NAME, COLUMN_NAME, IS_NULLABLE
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA='museumvault_db'
  AND ((TABLE_NAME='Artifacts' AND COLUMN_NAME IN ('donor_id', 'gallery_id', 'category_id'))
       OR (TABLE_NAME='Exhibitions' AND COLUMN_NAME='gallery_id'))
ORDER BY TABLE_NAME, COLUMN_NAME;




SELECT * FROM Artifacts WHERE condition_status='Poor';

SELECT accession_no, title FROM Artifacts WHERE condition_status='Poor';

SELECT artifact_id FROM Condition_Reports
INTERSECT
SELECT artifact_id FROM Conservation_Treatments
ORDER BY artifact_id;

SELECT artifact_id FROM Condition_Reports
EXCEPT
SELECT artifact_id FROM Conservation_Treatments
ORDER BY artifact_id;


USE museumvault_db;

-- Q13
SHOW DATABASES LIKE 'museumvault_db';
SHOW TABLES;
DESCRIBE Galleries;

-- Q14
SHOW CREATE TABLE Exhibition_Artifacts;

-- Q15
SHOW CREATE TABLE Conservation_Treatments;

SELECT 0.1e0 + 0.2e0 = 0.3e0 AS float_sum_equals_0_3,
       0.1 + 0.2 = 0.3 AS decimal_sum_equals_0_3;
       
       
       -- Q16
ALTER TABLE Donors ADD COLUMN phone VARCHAR(20) NULL;
DESCRIBE Donors;

ALTER TABLE Condition_Reports MODIFY findings VARCHAR(500);
DESCRIBE Condition_Reports;

ALTER TABLE Staff ADD CONSTRAINT chk_staff_role
  CHECK (role IN ('Curator', 'Conservator', 'Registrar', 'Collections Manager'));

SELECT CONSTRAINT_NAME, CHECK_CLAUSE
FROM information_schema.CHECK_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA='museumvault_db' AND CONSTRAINT_NAME='chk_staff_role';

ALTER TABLE Artifacts ADD COLUMN last_inspection_date DATE;
DESCRIBE Artifacts;

-- Q17
CREATE TABLE Temp_Visitor_Notes (note_id INT PRIMARY KEY, note_text VARCHAR(100));
DROP TABLE Temp_Visitor_Notes;

ALTER TABLE Artifacts DROP COLUMN last_inspection_date;
SHOW COLUMNS FROM Artifacts LIKE 'last_inspection_date';

DROP TABLE Departments;


-- Q18
SELECT 'Departments' AS table_name, COUNT(*) AS row_count FROM Departments
UNION ALL SELECT 'Artifact_Categories', COUNT(*) FROM Artifact_Categories
UNION ALL SELECT 'Donors', COUNT(*) FROM Donors
UNION ALL SELECT 'Galleries', COUNT(*) FROM Galleries;

-- Q19
SELECT 'Staff' AS table_name, COUNT(*) AS row_count FROM Staff
UNION ALL SELECT 'Artifacts', COUNT(*) FROM Artifacts
UNION ALL SELECT 'Exhibitions', COUNT(*) FROM Exhibitions
UNION ALL SELECT 'Exhibition_Artifacts', COUNT(*) FROM Exhibition_Artifacts
UNION ALL SELECT 'Condition_Reports', COUNT(*) FROM Condition_Reports
UNION ALL SELECT 'Conservation_Treatments', COUNT(*) FROM Conservation_Treatments
UNION ALL SELECT 'Loans', COUNT(*) FROM Loans;

SELECT SUM(donor_id IS NULL) AS no_donor,
       SUM(gallery_id IS NULL) AS no_gallery,
       SUM(donor_id IS NULL AND gallery_id IS NULL) AS neither
FROM Artifacts;

INSERT INTO Artifacts (accession_no, title, category_id, department_id, acquisition_date, acquisition_value)
VALUES ('MV-2026-901', 'Invalid Category Test', 99, 1, '2026-01-01', 100.00);


-- Q20
SELECT artifact_id, title, status FROM Artifacts WHERE artifact_id = 17;
UPDATE Artifacts SET status = 'Under Conservation' WHERE artifact_id = 17;
SELECT artifact_id, title, status FROM Artifacts WHERE artifact_id = 17;

SELECT treatment_id, status, start_date, end_date FROM Conservation_Treatments WHERE treatment_id = 4;
UPDATE Conservation_Treatments SET status = 'Completed', end_date = CURDATE() WHERE treatment_id = 4;
SELECT treatment_id, status, start_date, end_date FROM Conservation_Treatments WHERE treatment_id = 4;

SELECT loan_id, artifact_id, status, insurance_value FROM Loans WHERE artifact_id = 40 AND status = 'Approved';
UPDATE Loans SET insurance_value = ROUND(insurance_value * 1.10, 2) WHERE artifact_id = 40 AND status = 'Approved';
SELECT loan_id, artifact_id, status, insurance_value FROM Loans WHERE artifact_id = 40 AND status = 'Approved';

-- Q21
INSERT INTO Exhibitions (exhibition_title, gallery_id, curator_id, start_date, end_date, status)
VALUES ('Disposable Pop-up Test', 6, 1, '2026-12-01', '2026-12-10', 'Cancelled');

INSERT INTO Exhibition_Artifacts (exhibition_id, artifact_id, display_order)
SELECT MAX(exhibition_id), 14, 1 FROM Exhibitions
UNION ALL
SELECT MAX(exhibition_id), 28, 2 FROM Exhibitions;

SELECT e.exhibition_id, e.exhibition_title, e.status, COUNT(ea.artifact_id) AS display_rows
FROM Exhibitions e
LEFT JOIN Exhibition_Artifacts ea ON ea.exhibition_id = e.exhibition_id
WHERE e.exhibition_title = 'Disposable Pop-up Test'
GROUP BY e.exhibition_id, e.exhibition_title, e.status;

DELETE FROM Exhibitions WHERE exhibition_title = 'Disposable Pop-up Test' AND status = 'Cancelled';

SELECT (SELECT COUNT(*) FROM Exhibitions) AS exhibitions_left,
       (SELECT COUNT(*) FROM Exhibition_Artifacts) AS display_rows_left;

DELETE FROM Departments WHERE department_id = 1;

INSERT INTO Donors (donor_name, email, city, donor_type)
VALUES ('Temporary Test Donor', 'temp@donors.example', 'Testville', 'Individual');

DELETE FROM Donors
WHERE donor_name = 'Temporary Test Donor'
  AND donor_id NOT IN (SELECT donor_id FROM Artifacts WHERE donor_id IS NOT NULL);

SELECT COUNT(*) AS donors_left FROM Donors;


-- Q22
SELECT accession_no, title, origin_country, condition_status
FROM Artifacts
WHERE condition_status IN ('Poor', 'Critical')
ORDER BY title ASC;


-- Q23
SELECT accession_no, title, acquisition_date, acquisition_value
FROM Artifacts
WHERE acquisition_date BETWEEN '2005-01-01' AND '2015-12-31'
  AND acquisition_value > 50000
ORDER BY acquisition_value DESC, title;

-- Q24
SELECT accession_no, title, origin_country, creation_year
FROM Artifacts
WHERE (origin_country IN ('Egypt', 'Greece', 'India') OR title LIKE '%Vase%')
  AND creation_year < 1000
ORDER BY origin_country, creation_year;


-- Q25
SELECT accession_no, title, gallery_id, acquisition_value
FROM Artifacts
WHERE donor_id IS NULL AND gallery_id IS NOT NULL
ORDER BY gallery_id, title;


-- Q26
SELECT treatment_id, artifact_id, treatment_type, cost,
       DATEDIFF(end_date, start_date) AS duration_days
FROM Conservation_Treatments
WHERE status = 'Completed' AND cost BETWEEN 1000 AND 5000
ORDER BY duration_days DESC;


-- Q27
SELECT COUNT(*) AS total_artifacts,
       COUNT(donor_id) AS artifacts_with_donor,
       COUNT(DISTINCT origin_country) AS distinct_origin_countries
FROM Artifacts;

-- Q28
SELECT ROUND(SUM(acquisition_value), 2) AS total_value,
       ROUND(AVG(acquisition_value), 2) AS average_value,
       ROUND(MIN(acquisition_value), 2) AS minimum_value,
       ROUND(MAX(acquisition_value), 2) AS maximum_value
FROM Artifacts;

-- Q29
SELECT category_id, COUNT(*) AS artifact_count, SUM(acquisition_value) AS total_value
FROM Artifacts
GROUP BY category_id
ORDER BY total_value DESC;

-- Q30
SELECT condition_status, COUNT(*) AS artifact_count
FROM Artifacts
GROUP BY condition_status
HAVING COUNT(*) > 3
ORDER BY artifact_count DESC;

-- Q31
SELECT treatment_type, COUNT(*) AS treatments,
       SUM(cost) AS total_cost, ROUND(AVG(cost), 2) AS average_cost
FROM Conservation_Treatments
WHERE status = 'Completed'
GROUP BY treatment_type
HAVING SUM(cost) > 2000
ORDER BY total_cost DESC;

-- Q32
SELECT artifact_id, COUNT(*) AS report_count,
       ROUND(AVG(condition_rating), 2) AS avg_rating
FROM Condition_Reports
GROUP BY artifact_id
HAVING COUNT(*) >= 2 AND AVG(condition_rating) < 2.5
ORDER BY avg_rating;


-- Q33
SELECT a.accession_no, a.title, c.category_name, d.department_name
FROM Artifacts a
INNER JOIN Artifact_Categories c ON a.category_id = c.category_id
INNER JOIN Departments d ON a.department_id = d.department_id
ORDER BY a.accession_no;



-- Q34
SELECT g.gallery_id, g.gallery_name, COUNT(a.artifact_id) AS artifact_count
FROM Galleries g
LEFT JOIN Artifacts a ON a.gallery_id = g.gallery_id
GROUP BY g.gallery_id, g.gallery_name
ORDER BY g.gallery_id;


-- Q35
SELECT a.accession_no, a.title, a.acquisition_date
FROM Artifacts a
LEFT JOIN Condition_Reports cr ON cr.artifact_id = a.artifact_id
WHERE cr.report_id IS NULL
ORDER BY a.accession_no;


-- Q36
SELECT a.accession_no, a.title, g.gallery_name
FROM Galleries g
RIGHT JOIN Artifacts a ON a.gallery_id = g.gallery_id
ORDER BY a.accession_no LIMIT 12;

SELECT a.accession_no, a.title, g.gallery_name
FROM Artifacts a
LEFT JOIN Galleries g ON a.gallery_id = g.gallery_id
ORDER BY a.accession_no LIMIT 12;

SELECT
  (SELECT COUNT(*) FROM (
     SELECT a.accession_no, g.gallery_name FROM Galleries g RIGHT JOIN Artifacts a ON a.gallery_id = g.gallery_id
     EXCEPT
     SELECT a.accession_no, g.gallery_name FROM Artifacts a LEFT JOIN Galleries g ON a.gallery_id = g.gallery_id
  ) x) AS only_in_right_join,
  (SELECT COUNT(*) FROM (
     SELECT a.accession_no, g.gallery_name FROM Artifacts a LEFT JOIN Galleries g ON a.gallery_id = g.gallery_id
     EXCEPT
     SELECT a.accession_no, g.gallery_name FROM Galleries g RIGHT JOIN Artifacts a ON a.gallery_id = g.gallery_id
  ) y) AS only_in_left_join;
  
  
  -- Q37
SELECT e.exhibition_title, g.gallery_name, s.staff_name AS curator,
       e.start_date, e.end_date, COUNT(ea.artifact_id) AS artifacts_displayed
FROM Exhibitions e
JOIN Galleries g ON e.gallery_id = g.gallery_id
JOIN Staff s ON e.curator_id = s.staff_id
LEFT JOIN Exhibition_Artifacts ea ON ea.exhibition_id = e.exhibition_id
WHERE e.status = 'Open'
GROUP BY e.exhibition_id, e.exhibition_title, g.gallery_name, s.staff_name, e.start_date, e.end_date
ORDER BY e.exhibition_id;


-- Q38
SELECT d.donor_id, d.donor_name, a.artifact_id, a.title
FROM Donors d LEFT JOIN Artifacts a ON a.donor_id = d.donor_id
UNION
SELECT d.donor_id, d.donor_name, a.artifact_id, a.title
FROM Donors d RIGHT JOIN Artifacts a ON a.donor_id = d.donor_id
ORDER BY donor_id IS NULL, donor_id, artifact_id LIMIT 12;

SELECT * FROM (
  SELECT d.donor_id, d.donor_name, a.artifact_id, a.title
  FROM Donors d LEFT JOIN Artifacts a ON a.donor_id = d.donor_id
  UNION
  SELECT d.donor_id, d.donor_name, a.artifact_id, a.title
  FROM Donors d RIGHT JOIN Artifacts a ON a.donor_id = d.donor_id
) f
WHERE donor_id IS NULL OR artifact_id IS NULL
ORDER BY artifact_id IS NULL DESC, artifact_id LIMIT 5;

SELECT COUNT(*) AS total_rows,
       SUM(donor_id IS NULL) AS artifacts_without_donor,
       SUM(artifact_id IS NULL) AS donors_without_artifacts,
       SUM(donor_id IS NOT NULL AND artifact_id IS NOT NULL) AS matched_pairs
FROM (
  SELECT d.donor_id, a.artifact_id FROM Donors d LEFT JOIN Artifacts a ON a.donor_id = d.donor_id
  UNION
  SELECT d.donor_id, a.artifact_id FROM Donors d RIGHT JOIN Artifacts a ON a.donor_id = d.donor_id
) f;


-- Q39
SELECT accession_no, title, acquisition_value
FROM Artifacts
WHERE acquisition_value > (SELECT AVG(acquisition_value) FROM Artifacts)
ORDER BY acquisition_value DESC;

SELECT accession_no, title, acquisition_value
FROM Artifacts
WHERE acquisition_value = (SELECT MAX(acquisition_value) FROM Artifacts);


-- Q40
SELECT artifact_id, accession_no, title
FROM Artifacts
WHERE artifact_id IN (
  SELECT artifact_id FROM Conservation_Treatments WHERE status = 'In Progress'
)
ORDER BY artifact_id;

SELECT COUNT(*) AS never_loaned
FROM Artifacts
WHERE artifact_id NOT IN (SELECT artifact_id FROM Loans);

SELECT artifact_id, accession_no, title
FROM Artifacts
WHERE artifact_id NOT IN (SELECT artifact_id FROM Loans)
ORDER BY artifact_id LIMIT 10;

-- Q41
SELECT d.donor_id, d.donor_name
FROM Donors d
WHERE EXISTS (
  SELECT 1 FROM Artifacts a WHERE a.donor_id = d.donor_id AND a.status = 'On Display'
);

SELECT s.staff_id, s.staff_name
FROM Staff s
WHERE s.role = 'Conservator'
  AND NOT EXISTS (
    SELECT 1 FROM Conservation_Treatments t WHERE t.conservator_id = s.staff_id
  );
  
  -- Q42
SELECT a.accession_no, a.title, cr.report_date, cr.condition_rating
FROM Artifacts a
JOIN Condition_Reports cr ON cr.artifact_id = a.artifact_id
WHERE cr.report_date = (
  SELECT MAX(c2.report_date)
  FROM Condition_Reports c2
  WHERE c2.artifact_id = a.artifact_id
)
AND cr.condition_rating <= 2
ORDER BY cr.condition_rating, a.accession_no;

-- Q43
SELECT d.department_name, dc.artifact_count
FROM (
  SELECT department_id, COUNT(*) AS artifact_count
  FROM Artifacts
  GROUP BY department_id
) dc
JOIN Departments d ON d.department_id = dc.department_id
WHERE dc.artifact_count > (
  SELECT AVG(artifact_count)
  FROM (
    SELECT COUNT(*) AS artifact_count
    FROM Artifacts
    GROUP BY department_id
  ) x
)
ORDER BY dc.artifact_count DESC;

-- Q44
SELECT staff_name AS person_name, 'Staff' AS source FROM Staff
UNION
SELECT donor_name, 'Donors' FROM Donors
ORDER BY source, person_name LIMIT 10;

SELECT
  (SELECT COUNT(*) FROM (
     SELECT staff_name AS n, 'Staff' AS s FROM Staff
     UNION
     SELECT donor_name, 'Donors' FROM Donors
   ) u) AS union_rows,
  (SELECT COUNT(*) FROM (
     SELECT staff_name AS n, 'Staff' AS s FROM Staff
     UNION ALL
     SELECT donor_name, 'Donors' FROM Donors
   ) ua) AS union_all_rows;
   
   
   -- Q45
SELECT artifact_id FROM Exhibition_Artifacts
INTERSECT
SELECT artifact_id FROM Loans
ORDER BY artifact_id;

SELECT DISTINCT ea.artifact_id
FROM Exhibition_Artifacts ea
INNER JOIN Loans l ON l.artifact_id = ea.artifact_id
ORDER BY ea.artifact_id;

SELECT DISTINCT artifact_id
FROM Exhibition_Artifacts
WHERE artifact_id IN (SELECT artifact_id FROM Loans)
ORDER BY artifact_id;

SELECT DISTINCT ea.artifact_id
FROM Exhibition_Artifacts ea
WHERE EXISTS (SELECT 1 FROM Loans l WHERE l.artifact_id = ea.artifact_id)
ORDER BY ea.artifact_id;

SELECT
  (SELECT COUNT(*) FROM (
     SELECT origin_country FROM Artifacts
     UNION
     SELECT origin_country FROM Artifacts
   ) u1) AS union_rows,
  (SELECT COUNT(*) FROM (
     SELECT origin_country FROM Artifacts
     UNION ALL
     SELECT origin_country FROM Artifacts
   ) u2) AS union_all_rows;
   
   
 -- Q46
SELECT DISTINCT ea.artifact_id, a.title
FROM Exhibition_Artifacts ea
JOIN Artifacts a ON a.artifact_id = ea.artifact_id
WHERE NOT EXISTS (
  SELECT 1 FROM Condition_Reports cr WHERE cr.artifact_id = ea.artifact_id
)
ORDER BY ea.artifact_id;

SELECT DISTINCT ea.artifact_id, a.title
FROM Exhibition_Artifacts ea
JOIN Artifacts a ON a.artifact_id = ea.artifact_id
LEFT JOIN Condition_Reports cr ON cr.artifact_id = ea.artifact_id
WHERE cr.report_id IS NULL
ORDER BY ea.artifact_id;

SELECT artifact_id FROM Exhibition_Artifacts
EXCEPT
SELECT artifact_id FROM Condition_Reports
ORDER BY artifact_id;

SELECT COUNT(*) AS donors_found_by_NOT_IN
FROM Donors
WHERE donor_id NOT IN (SELECT donor_id FROM Artifacts);

SELECT COUNT(*) AS donors_found_by_NOT_EXISTS
FROM Donors d
WHERE NOT EXISTS (SELECT 1 FROM Artifacts a WHERE a.donor_id = d.donor_id);


-- Q48
CREATE VIEW vw_artifact_catalogue AS
SELECT a.accession_no, a.title, c.category_name, d.department_name,
       a.condition_status, a.status
FROM Artifacts a
JOIN Artifact_Categories c ON a.category_id = c.category_id
JOIN Departments d ON a.department_id = d.department_id;

SELECT * FROM vw_artifact_catalogue WHERE status = 'Under Conservation' ORDER BY accession_no;


-- Q49
CREATE VIEW vw_active_treatments AS
SELECT t.treatment_id, a.title AS artifact_title, s.staff_name AS conservator_name,
       t.treatment_type, t.start_date, t.cost
FROM Conservation_Treatments t
JOIN Artifacts a ON a.artifact_id = t.artifact_id
JOIN Staff s ON s.staff_id = t.conservator_id
WHERE t.status IN ('Planned', 'In Progress');

SELECT * FROM vw_active_treatments ORDER BY treatment_id;

SELECT conservator_name, COUNT(*) AS treatments, SUM(cost) AS total_cost
FROM vw_active_treatments
GROUP BY conservator_name
ORDER BY total_cost DESC;


-- Q50
CREATE VIEW vw_exhibition_summary AS
SELECT e.exhibition_title, g.gallery_name, s.staff_name AS curator_name,
       e.status, COUNT(ea.artifact_id) AS artifacts_displayed
FROM Exhibitions e
JOIN Galleries g ON g.gallery_id = e.gallery_id
JOIN Staff s ON s.staff_id = e.curator_id
LEFT JOIN Exhibition_Artifacts ea ON ea.exhibition_id = e.exhibition_id
GROUP BY e.exhibition_id, e.exhibition_title, g.gallery_name, s.staff_name, e.status;

SELECT * FROM vw_exhibition_summary WHERE status = 'Open';

UPDATE vw_exhibition_summary SET status = 'Closed' WHERE exhibition_title = 'Textile Traditions';


-- Q51
CREATE OR REPLACE VIEW vw_artifact_catalogue AS
SELECT a.accession_no, a.title, c.category_name, d.department_name,
       a.condition_status, a.status, dn.donor_name
FROM Artifacts a
JOIN Artifact_Categories c ON a.category_id = c.category_id
JOIN Departments d ON a.department_id = d.department_id
LEFT JOIN Donors dn ON a.donor_id = dn.donor_id;

ALTER VIEW vw_artifact_catalogue AS
SELECT a.accession_no, a.title, c.category_name, d.department_name,
       a.condition_status, a.status, dn.donor_name
FROM Artifacts a
JOIN Artifact_Categories c ON a.category_id = c.category_id
JOIN Departments d ON a.department_id = d.department_id
LEFT JOIN Donors dn ON a.donor_id = dn.donor_id;

SELECT COUNT(*) AS total_rows_in_view, SUM(donor_name IS NULL) AS rows_without_donor
FROM vw_artifact_catalogue;

SELECT accession_no, title, donor_name
FROM vw_artifact_catalogue
WHERE donor_name IS NULL
ORDER BY accession_no LIMIT 6;


-- Q52
CREATE VIEW vw_poor_condition_artifacts AS
SELECT artifact_id, accession_no, title, condition_status, status
FROM Artifacts
WHERE condition_status IN ('Poor', 'Critical')
WITH CHECK OPTION;

SELECT * FROM vw_poor_condition_artifacts ORDER BY artifact_id;

UPDATE vw_poor_condition_artifacts SET condition_status = 'Critical' WHERE artifact_id = 15;
UPDATE vw_poor_condition_artifacts SET condition_status = 'Good' WHERE artifact_id = 15;
UPDATE Artifacts SET condition_status = 'Poor' WHERE artifact_id = 15;

DROP VIEW vw_poor_condition_artifacts;
SHOW FULL TABLES WHERE Table_type = 'VIEW';