DROP DATABASE IF EXISTS museumvault_db;
CREATE DATABASE museumvault_db;
USE museumvault_db;

-- ==========================================
-- Q13: Parent Tables
-- ==========================================
CREATE TABLE Departments (
  department_id INT AUTO_INCREMENT PRIMARY KEY,
  department_name VARCHAR(100) NOT NULL UNIQUE,
  location VARCHAR(100) NULL,
  contact_email VARCHAR(150) NULL UNIQUE
);

CREATE TABLE Artifact_Categories (
  category_id INT AUTO_INCREMENT PRIMARY KEY,
  category_name VARCHAR(100) NOT NULL UNIQUE,
  description VARCHAR(255) NULL
);

CREATE TABLE Donors (
  donor_id INT AUTO_INCREMENT PRIMARY KEY,
  donor_name VARCHAR(120) NOT NULL,
  email VARCHAR(150) NULL UNIQUE,
  city VARCHAR(60) NULL,
  donor_type VARCHAR(20) NOT NULL,
  CONSTRAINT chk_donor_type CHECK (donor_type IN ('Individual', 'Foundation', 'Institution'))
);

CREATE TABLE Galleries (
  gallery_id INT AUTO_INCREMENT PRIMARY KEY,
  gallery_name VARCHAR(100) NOT NULL UNIQUE,
  floor_no INT NOT NULL,
  capacity INT NOT NULL,
  climate_controlled TINYINT(1) NOT NULL DEFAULT 1,
  CONSTRAINT chk_gallery_capacity CHECK (capacity > 0)
);

-- ==========================================
-- Q14: Dependent Tables
-- ==========================================
CREATE TABLE Staff (
  staff_id INT AUTO_INCREMENT PRIMARY KEY,
  staff_name VARCHAR(120) NOT NULL,
  email VARCHAR(150) NULL UNIQUE,
  role VARCHAR(30) NOT NULL,
  department_id INT NOT NULL,
  hire_date DATE NOT NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  CONSTRAINT fk_staff_dept FOREIGN KEY (department_id) REFERENCES Departments(department_id)
);

CREATE TABLE Artifacts (
  artifact_id INT AUTO_INCREMENT PRIMARY KEY,
  accession_no VARCHAR(30) NOT NULL UNIQUE,
  title VARCHAR(150) NOT NULL,
  category_id INT NOT NULL,
  department_id INT NOT NULL,
  donor_id INT NULL,
  gallery_id INT NULL,
  origin_country VARCHAR(60) NULL,
  creation_year INT NULL,
  acquisition_date DATE NOT NULL,
  acquisition_value DECIMAL(12,2) NOT NULL,
  condition_status VARCHAR(20) NOT NULL DEFAULT 'Good',
  status VARCHAR(20) NOT NULL DEFAULT 'In Storage',
  CONSTRAINT fk_art_cat FOREIGN KEY (category_id) REFERENCES Artifact_Categories(category_id),
  CONSTRAINT fk_art_dept FOREIGN KEY (department_id) REFERENCES Departments(department_id),
  CONSTRAINT fk_art_donor FOREIGN KEY (donor_id) REFERENCES Donors(donor_id),
  CONSTRAINT fk_art_gal FOREIGN KEY (gallery_id) REFERENCES Galleries(gallery_id),
  CONSTRAINT chk_art_value CHECK (acquisition_value >= 0),
  CONSTRAINT chk_art_cond CHECK (condition_status IN ('Excellent', 'Good', 'Fair', 'Poor', 'Critical')),
  CONSTRAINT chk_art_status CHECK (status IN ('On Display', 'In Storage', 'Under Conservation', 'On Loan'))
);

CREATE TABLE Exhibitions (
  exhibition_id INT AUTO_INCREMENT PRIMARY KEY,
  exhibition_title VARCHAR(150) NOT NULL,
  gallery_id INT NOT NULL,
  curator_id INT NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'Planned',
  CONSTRAINT fk_exh_gal FOREIGN KEY (gallery_id) REFERENCES Galleries(gallery_id),
  CONSTRAINT fk_exh_curator FOREIGN KEY (curator_id) REFERENCES Staff(staff_id),
  CONSTRAINT chk_exh_dates CHECK (end_date >= start_date),
  CONSTRAINT chk_exh_status CHECK (status IN ('Planned', 'Open', 'Closed', 'Cancelled'))
);

CREATE TABLE Exhibition_Artifacts (
  exhibition_id INT NOT NULL,
  artifact_id INT NOT NULL,
  display_order INT NOT NULL,
  PRIMARY KEY (exhibition_id, artifact_id),
  UNIQUE KEY uq_exh_order (exhibition_id, display_order),
  CONSTRAINT fk_ea_exh FOREIGN KEY (exhibition_id) REFERENCES Exhibitions(exhibition_id) ON DELETE CASCADE,
  CONSTRAINT fk_ea_art FOREIGN KEY (artifact_id) REFERENCES Artifacts(artifact_id),
  CONSTRAINT chk_ea_order CHECK (display_order > 0)
);

-- ==========================================
-- Q15: History & Loan Tables
-- ==========================================
CREATE TABLE Condition_Reports (
  report_id INT AUTO_INCREMENT PRIMARY KEY,
  artifact_id INT NOT NULL,
  inspector_id INT NOT NULL,
  report_date DATE NOT NULL,
  condition_rating INT NOT NULL,
  findings VARCHAR(255) NULL,
  CONSTRAINT fk_cr_art FOREIGN KEY (artifact_id) REFERENCES Artifacts(artifact_id),
  CONSTRAINT fk_cr_ins FOREIGN KEY (inspector_id) REFERENCES Staff(staff_id),
  CONSTRAINT chk_cr_rating CHECK (condition_rating BETWEEN 1 AND 5)
);

CREATE TABLE Conservation_Treatments (
  treatment_id INT AUTO_INCREMENT PRIMARY KEY,
  artifact_id INT NOT NULL,
  conservator_id INT NOT NULL,
  treatment_type VARCHAR(50) NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NULL,
  cost DECIMAL(10,2) NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'Planned',
  CONSTRAINT fk_ct_art FOREIGN KEY (artifact_id) REFERENCES Artifacts(artifact_id),
  CONSTRAINT fk_ct_con FOREIGN KEY (conservator_id) REFERENCES Staff(staff_id),
  CONSTRAINT chk_ct_cost CHECK (cost >= 0),
  CONSTRAINT chk_ct_dates CHECK (end_date IS NULL OR end_date >= start_date),
  CONSTRAINT chk_ct_status CHECK (status IN ('Planned', 'In Progress', 'Completed', 'Cancelled'))
);

CREATE TABLE Loans (
  loan_id INT AUTO_INCREMENT PRIMARY KEY,
  artifact_id INT NOT NULL,
  borrower_name VARCHAR(150) NOT NULL,
  loan_start DATE NOT NULL,
  loan_end DATE NOT NULL,
  insurance_value DECIMAL(12,2) NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'Requested',
  CONSTRAINT fk_loan_art FOREIGN KEY (artifact_id) REFERENCES Artifacts(artifact_id),
  CONSTRAINT chk_loan_dates CHECK (loan_end > loan_start),
  CONSTRAINT chk_loan_value CHECK (insurance_value >= 0),
  CONSTRAINT chk_loan_status CHECK (status IN ('Requested', 'Approved', 'Active', 'Returned', 'Cancelled'))
);

-- ==========================================
-- Q18: Parent Data (5 Depts, 6 Categories, 8 Donors, 6 Galleries)
-- ==========================================
INSERT INTO Departments (department_name, location, contact_email) VALUES
('Ancient Art', 'East Wing, Floor 1', 'ancient@museumvault.example'),
('Metalwork and Jewellery', 'North Wing, Floor 1', 'metalwork@museumvault.example'),
('Manuscripts and Paper', 'West Wing, Floor 2', 'manuscripts@museumvault.example'),
('Textiles and Costume', 'South Wing, Floor 2', 'textiles@museumvault.example'),
('Conservation Lab', 'Basement Level B1', 'conservation@museumvault.example');

INSERT INTO Artifact_Categories (category_name, description) VALUES
('Ceramics', 'Pottery, porcelain, terracotta and glazed vessels'),
('Sculpture', 'Stone, wood, terracotta and bronze figurative reliefs'),
('Metalwork', 'Weapons, ritual vessels, jewellery and cast bronzes'),
('Manuscripts', 'Illuminated codices, scrolls, papyri and folios'),
('Textiles', 'Tapestries, carpets, garments and woven fragments'),
('Decorative Arts', 'Glassware, jade carvings and lacquer objects');

INSERT INTO Donors (donor_name, email, city, donor_type) VALUES
('Margaret Ashworth', 'm.ashworth@donors.example', 'London', 'Individual'),
('Ashworth-Lowe Foundation', 'info@ashworthlowe.example', 'Edinburgh', 'Foundation'),
('Kiran Malhotra', 'kiran.m@donors.example', 'Delhi', 'Individual'),
('Silverleaf Textile Trust', 'grants@silverleaf.example', 'Manchester', 'Foundation'),
('Dr. Lena Fischer', 'l.fischer@donors.example', 'Munich', 'Individual'),
('Oxbridge Classical Society', 'secretary@oxbridgeclassics.example', 'Oxford', 'Institution'),
('Vanguard Heritage Institute', 'curatorial@vanguardheritage.example', 'New York', 'Institution'),
('Peter Lindgren', 'p.lindgren@donors.example', 'Stockholm', 'Individual');

INSERT INTO Galleries (gallery_name, floor_no, capacity, climate_controlled) VALUES
('Hall of Antiquity', 1, 25, 1),
('Metalwork Hall', 1, 20, 1),
('Manuscript Room', 2, 15, 1),
('Textile Gallery', 2, 18, 1),
('Asian Art Gallery', 2, 22, 1),
('Atrium Pop-up Space', 1, 12, 0);

-- ==========================================
-- Q19: Staff (14), Artifacts (40), Exhibitions (8), Display Lists (34), Reports (38), Treatments (20), Loans (10)
-- ==========================================
INSERT INTO Staff (staff_name, email, role, department_id, hire_date, is_active) VALUES
('Eleanor Whitfield', 'e.whitfield@museumvault.example', 'Curator', 1, '2016-03-15', 1),
('Rohan Mehta', 'r.mehta@museumvault.example', 'Curator', 4, '2018-07-01', 1),
('Clara Bennett', 'c.bennett@museumvault.example', 'Conservator', 5, '2017-01-20', 1),
('Arjun Nair', 'a.nair@museumvault.example', 'Conservator', 5, '2019-05-10', 1),
('Yuki Tanaka', 'y.tanaka@museumvault.example', 'Conservator', 5, '2020-02-14', 1),
('Priya Deshmukh', 'p.deshmukh@museumvault.example', 'Registrar', 1, '2018-11-05', 1),
('David Morales', 'd.morales@museumvault.example', 'Collections Manager', 2, '2015-09-01', 1),
('Marcus Obi', 'm.obi@museumvault.example', 'Conservator', 5, '2023-06-01', 1),
('Sophia Rossi', 's.rossi@museumvault.example', 'Curator', 2, '2019-08-19', 1),
('Vikram Sethi', 'v.sethi@museumvault.example', 'Curator', 3, '2017-04-12', 1),
('Hannah Lindqvist', 'h.lindqvist@museumvault.example', 'Registrar', 3, '2021-01-15', 1),
('Samuel Boateng', 's.boateng@museumvault.example', 'Collections Manager', 4, '2016-10-30', 1),
('Nadia Al-Mansoor', 'n.almansoor@museumvault.example', 'Registrar', 2, '2022-03-08', 1),
('Thomas Gallagher', 't.gallagher@museumvault.example', 'Collections Manager', 1, '2014-05-22', 0);

INSERT INTO Artifacts (accession_no, title, category_id, department_id, donor_id, gallery_id, origin_country, creation_year, acquisition_date, acquisition_value, condition_status, status) VALUES
('MV-2003-001', 'Attic Black-Figure Vase', 1, 1, 1, 1, 'Greece', -520, '2005-03-14', 85000.00, 'Good', 'On Display'),
('MV-2003-002', 'Canopic Jar of Imsety', 1, 1, NULL, 1, 'Egypt', -700, '2003-06-18', 120000.00, 'Fair', 'On Display'),
('MV-2008-003', 'Bronze Votive Figurine', 3, 2, 2, 2, 'Greece', -600, '2008-04-11', 42000.00, 'Good', 'On Display'),
('MV-2010-004', 'Mughal Miniature Folio', 4, 3, 3, 3, 'India', 1620, '2010-02-11', 60000.00, 'Excellent', 'On Display'),
('MV-2012-005', 'Silk Brocade Sari Panel', 5, 4, 4, 4, 'India', 1850, '2012-05-20', 28000.00, 'Good', 'On Display'),
('MV-2001-006', 'Terracotta Mother Goddess', 2, 1, NULL, 1, 'India', -200, '2001-11-05', 32000.00, 'Poor', 'Under Conservation'),
('MV-2009-007', 'Ming-style Porcelain Vase', 1, 1, 5, NULL, 'China', 1550, '2009-04-23', 150000.00, 'Good', 'In Storage'),
('MV-2015-008', 'Gold Torque Necklace', 3, 2, NULL, 2, 'Ireland', -300, '2015-08-30', 210000.00, 'Excellent', 'On Display'),
('MV-2007-009', 'Egyptian Papyrus Fragment', 4, 3, 1, 3, 'Egypt', -300, '2007-03-12', 45000.00, 'Critical', 'Under Conservation'),
('MV-2011-010', 'Persian Silk Carpet', 5, 4, NULL, 4, 'Iran', 1720, '2011-10-02', 95000.00, 'Fair', 'On Display'),
('MV-2004-011', 'Roman Marble Bust', 2, 1, 6, 1, 'Italy', 120, '2004-07-19', 175000.00, 'Good', 'On Display'),
('MV-2013-012', 'Benin-style Bronze Plaque', 3, 2, NULL, 2, 'Nigeria', 1600, '2013-12-12', 130000.00, 'Good', 'On Display'),
('MV-2006-013', 'Medieval Illuminated Psalter', 4, 3, 2, 3, 'France', 1350, '2006-09-09', 240000.00, 'Poor', 'Under Conservation'),
('MV-2016-014', 'Kashmir Pashmina Shawl', 5, 4, 3, NULL, 'India', 1820, '2016-02-14', 34000.00, 'Good', 'In Storage'),
('MV-2002-015', 'Greek Amphora Fragment', 1, 1, NULL, NULL, 'Greece', -450, '2002-07-07', 8000.00, 'Poor', 'In Storage'),
('MV-2014-016', 'Bronze Age Axe Head', 3, 2, 4, NULL, 'Denmark', -1100, '2014-06-01', 19000.00, 'Fair', 'In Storage'),
('MV-2018-017', 'Sanskrit Palm-Leaf Manuscript', 4, 3, 7, NULL, 'India', 1480, '2018-01-25', 22000.00, 'Critical', 'In Storage'),
('MV-2012-018', 'Coptic Textile Roundel', 5, 4, 5, NULL, 'Egypt', 500, '2012-09-14', 15000.00, 'Poor', 'In Storage'),
('MV-2017-019', 'Jade Bi Disc', 6, 1, NULL, 5, 'China', -250, '2017-05-11', 98000.00, 'Excellent', 'On Display'),
('MV-2019-020', 'Indus Valley Steatite Seal', 2, 1, NULL, 5, 'Pakistan', -2200, '2019-03-03', 65000.00, 'Good', 'On Display'),
('MV-2010-021', 'Etruscan Bronze Mirror', 3, 2, 6, NULL, 'Italy', -400, '2010-11-18', 29000.00, 'Fair', 'In Storage'),
('MV-2014-022', 'Japanese Edo Kimono', 5, 4, NULL, 4, 'Japan', 1790, '2014-09-22', 36000.00, 'Good', 'On Display'),
('MV-2008-023', 'Celadon Tea Bowl', 1, 1, 7, NULL, 'Korea', 1180, '2008-02-29', 41000.00, 'Good', 'In Storage'),
('MV-2016-024', 'Byzantine Silver Cross', 3, 2, 5, NULL, 'Turkey', 950, '2016-07-07', 48000.00, 'Fair', 'On Loan'),
('MV-2020-025', 'Ottoman Iznik Tile', 1, 1, 7, NULL, 'Turkey', 1580, '2020-04-15', 27000.00, 'Excellent', 'On Loan'),
('MV-2011-026', 'Khmer Sandstone Head', 2, 1, 6, NULL, 'Cambodia', 1150, '2011-01-21', 160000.00, 'Good', 'On Loan'),
('MV-2005-027', 'Roman Glass Vase', 6, 1, NULL, 1, 'Italy', 150, '2005-12-03', 23000.00, 'Fair', 'On Display'),
('MV-2019-028', 'Rajasthani Block-Print Cloth', 5, 4, NULL, NULL, 'India', 1890, '2019-09-09', 12000.00, 'Good', 'In Storage'),
('MV-2013-029', 'Tibetan Thangka', 4, 3, 3, NULL, 'Tibet', 1750, '2013-05-05', 88000.00, 'Fair', 'In Storage'),
('MV-2012-030', 'Bronze Ritual Bell', 3, 2, NULL, 2, 'China', -500, '2012-02-02', 57000.00, 'Good', 'On Display'),
('MV-2003-031', 'Greek Terracotta Lekythos', 1, 1, 1, NULL, 'Greece', -480, '2003-10-10', 18000.00, 'Critical', 'Under Conservation'),
('MV-2009-032', 'Gandhara Buddha Relief', 2, 1, NULL, 5, 'Pakistan', 200, '2009-09-19', 110000.00, 'Poor', 'On Display'),
('MV-2015-033', 'Copper Alloy Ewer', 3, 2, 2, NULL, 'Syria', 1220, '2015-04-14', 39000.00, 'Fair', 'In Storage'),
('MV-2017-034', 'Illuminated Quran Folio', 4, 3, NULL, 3, 'Iraq', 1050, '2017-09-27', 125000.00, 'Excellent', 'On Display'),
('MV-2014-035', 'Peruvian Chancay Textile', 5, 4, NULL, NULL, 'Peru', 1300, '2014-02-02', 21000.00, 'Fair', 'In Storage'),
('MV-2018-036', 'Silver Filigree Necklace', 3, 2, NULL, 2, 'Spain', 1780, '2018-08-18', 9000.00, 'Good', 'On Display'),
('MV-2006-037', 'Egyptian Faience Vase', 1, 1, NULL, NULL, 'Egypt', -1000, '2006-06-16', 14000.00, 'Fair', 'In Storage'),
('MV-2008-038', 'Gilded Wooden Funerary Mask', 2, 1, 1, NULL, 'Egypt', -1200, '2008-08-08', 92000.00, 'Fair', 'In Storage'),
('MV-2022-039', 'Wool Tapestry Fragment', 5, 4, 4, 4, 'Belgium', 1520, '2022-12-01', 0.00, 'Good', 'On Display'),
('MV-2021-040', 'Mughal Jade Dagger', 6, 2, NULL, 5, 'India', 1680, '2021-01-10', 185000.00, 'Good', 'On Display');

INSERT INTO Exhibitions (exhibition_title, gallery_id, curator_id, start_date, end_date, status) VALUES
('Ancient Mediterranean Worlds', 1, 1, '2026-09-01', '2027-03-31', 'Open'),
('Threads of the Silk Road', 4, 2, '2026-10-15', '2027-02-28', 'Open'),
('Treasures of South Asia', 5, 2, '2026-11-01', '2027-05-30', 'Open'),
('Sacred Scripts and Illuminations', 3, 10, '2027-04-01', '2027-09-30', 'Planned'),
('Masters of Bronze and Gold', 2, 9, '2027-05-15', '2027-11-15', 'Planned'),
('Ceramics Across Empires', 1, 1, '2025-01-10', '2025-07-30', 'Closed'),
('Textile Traditions', 4, 2, '2025-08-15', '2026-01-31', 'Closed'),
('Courtly Splendour Cancelled Show', 2, 9, '2026-03-01', '2026-06-30', 'Cancelled');

INSERT INTO Exhibition_Artifacts (exhibition_id, artifact_id, display_order) VALUES
(1, 1, 1), (1, 2, 2), (1, 11, 3), (1, 27, 4), (1, 15, 5),
(2, 5, 1), (2, 10, 2), (2, 22, 3), (2, 35, 4), (2, 39, 5),
(3, 19, 1), (3, 20, 2), (3, 32, 3), (3, 40, 4),
(4, 4, 1), (4, 14, 2), (4, 29, 3), (4, 34, 4),
(5, 3, 1), (5, 8, 2), (5, 12, 3), (5, 30, 4), (5, 36, 5),
(6, 1, 1), (6, 2, 2), (6, 7, 3), (6, 23, 4), (6, 25, 5),
(7, 5, 1), (7, 10, 2), (7, 14, 3), (7, 22, 4),
(8, 26, 1), (8, 38, 2);

INSERT INTO Condition_Reports (artifact_id, inspector_id, report_date, condition_rating, findings) VALUES
(1, 6, '2025-05-10', 4, 'Minor rim abrasion, stable glaze'),
(2, 6, '2025-06-12', 3, 'Hairline crack on lid'),
(3, 7, '2025-07-01', 4, 'Even green patina, structurally sound'),
(4, 11, '2025-08-15', 5, 'Pigments bright, no flaking'),
(5, 12, '2025-09-01', 4, 'Gold thread intact'),
(6, 6, '2025-03-10', 2, 'Active salt efflorescence'),
(6, 6, '2026-09-02', 2, 'Base flaking; moved to lab'),
(7, 6, '2025-10-11', 4, 'Clean surface'),
(8, 13, '2025-11-20', 5, 'No dents or stress cracks'),
(9, 11, '2025-04-04', 2, 'Brittle fibres along fold'),
(9, 11, '2026-08-15', 1, 'Severe tearing; urgent backing needed'),
(10, 12, '2025-12-01', 3, 'Old moth damage on border'),
(11, 6, '2026-01-10', 4, 'Surface dust only'),
(12, 7, '2026-01-22', 4, 'Stable bronze alloy'),
(13, 11, '2025-05-19', 2, 'Spine sewing broken'),
(13, 11, '2026-06-30', 2, 'Loose gatherings; treatment required'),
(14, 12, '2026-02-14', 4, 'Stored flat in acid-free box'),
(16, 7, '2026-03-01', 3, 'Localised surface oxidation'),
(17, 11, '2026-02-02', 2, 'Desiccated palm leaves'),
(18, 12, '2024-09-09', 2, 'Fraying warp threads'),
(19, 6, '2026-03-18', 5, 'Polished surface intact'),
(20, 6, '2026-04-01', 4, 'Sharp intaglio carving'),
(21, 13, '2026-04-12', 3, 'Tarnished reflective face'),
(22, 12, '2026-05-03', 4, 'Lining stitches sound'),
(23, 6, '2026-05-19', 4, 'Crazing normal for age'),
(24, 7, '2026-06-02', 3, 'Light tarnish before loan'),
(25, 6, '2026-06-15', 5, 'Glaze intact before loan'),
(26, 6, '2026-07-01', 4, 'Sandstone stable for transit'),
(27, 6, '2026-07-14', 3, 'Iridescent weathering crust'),
(29, 11, '2026-07-28', 3, 'Slight creasing at lower edge'),
(30, 7, '2026-08-05', 4, 'Clapper loop secure'),
(31, 6, '2025-02-11', 2, 'Flaking black slip'),
(31, 6, '2026-09-20', 1, 'Handle detached; critical'),
(32, 6, '2026-04-04', 2, 'Micro-fissures in schist'),
(1, 6, '2026-08-01', 4, 'Re-checked prior to exhibition'),
(4, 11, '2026-08-10', 5, 'Ready for storage rotation'),
(8, 13, '2026-08-22', 5, 'Verified mount fit'),
(11, 6, '2026-08-29', 4, 'Mounted in Hall of Antiquity');

INSERT INTO Conservation_Treatments (artifact_id, conservator_id, treatment_type, start_date, end_date, cost, status) VALUES
(6, 3, 'Structural Repair', '2026-09-10', NULL, 2800.00, 'In Progress'),
(9, 4, 'Fibre Consolidation', '2026-08-20', NULL, 3500.00, 'In Progress'),
(13, 5, 'Binding Repair', '2026-07-05', NULL, 4200.00, 'In Progress'),
(31, 3, 'Cleaning', '2026-09-25', NULL, 1500.00, 'In Progress'),
(1, 3, 'Cleaning', '2023-04-01', '2023-04-20', 1200.00, 'Completed'),
(2, 4, 'Crack Consolidation', '2022-07-01', '2022-08-15', 2600.00, 'Completed'),
(3, 5, 'Patina Stabilisation', '2024-11-15', '2024-12-10', 1800.00, 'Completed'),
(8, 3, 'Surface Cleaning', '2024-03-01', '2024-03-12', 1100.00, 'Completed'),
(7, 4, 'Glaze Retouching', '2023-09-01', '2023-10-07', 4800.00, 'Completed'),
(8, 3, 'Cleaning', '2025-01-10', '2025-01-25', 1100.00, 'Completed'),
(10, 5, 'Moth Damage Repair', '2024-05-01', '2024-06-16', 4500.00, 'Completed'),
(12, 4, 'Corrosion Treatment', '2023-02-10', '2023-03-18', 3200.00, 'Completed'),
(18, 5, 'Fibre Stabilisation', '2024-07-01', '2024-08-12', 2700.00, 'Completed'),
(16, 3, 'Desalination', '2022-10-01', '2022-10-15', 950.00, 'Completed'),
(17, 5, 'Humidity Buffering', '2026-11-20', NULL, 900.00, 'Planned'),
(31, 3, 'Cleaning', '2027-01-10', NULL, 1300.00, 'Planned'),
(16, 4, 'Corrosion Treatment', '2027-02-01', NULL, 2100.00, 'Planned'),
(21, 4, 'Surface Polishing', '2025-06-01', '2025-06-05', 600.00, 'Cancelled'),
(24, 3, 'Structural Repair', '2021-03-01', '2021-04-15', 5200.00, 'Completed'),
(13, 5, 'Pigment Consolidation', '2020-08-01', '2020-10-05', 3900.00, 'Completed');

INSERT INTO Loans (artifact_id, borrower_name, loan_start, loan_end, insurance_value, status) VALUES
(24, 'National Byzantine Museum', '2026-08-01', '2027-02-01', 60000.00, 'Active'),
(25, 'Istanbul Ceramics Institute', '2026-09-15', '2027-03-15', 35000.00, 'Active'),
(26, 'Guimet Asian Art Centre', '2026-10-01', '2027-04-30', 200000.00, 'Active'),
(3, 'British Classical Gallery', '2022-05-01', '2022-11-01', 50000.00, 'Returned'),
(4, 'National Museum New Delhi', '2023-01-15', '2023-07-15', 75000.00, 'Returned'),
(40, 'Victoria & Albert South Asia Wing', '2027-06-01', '2027-12-01', 230000.00, 'Approved'),
(8, 'Dublin National Treasury', '2027-07-01', '2028-01-15', 250000.00, 'Requested'),
(12, 'West African Heritage Museum', '2021-04-01', '2021-10-01', 150000.00, 'Returned'),
(19, 'Shanghai Jade Museum', '2024-02-01', '2024-08-01', 115000.00, 'Returned'),
(30, 'Taipei Palace Gallery', '2025-03-01', '2025-09-01', 70000.00, 'Cancelled');


show tables;
