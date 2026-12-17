
# MuseumVault - Museum Artifact Management Database

## Project Overview

MuseumVault is a MySQL-based database management system designed to organize and manage museum collections, artifacts, exhibitions, donors, staff, conservation activities, and artifact loans.

The project demonstrates relational database design, SQL queries, constraints, data manipulation, joins, subqueries, views, and database operations using a structured museum management dataset.

## Database

- **DBMS:** MySQL
- **Database Name:** `museumvault_db`
- **Project Type:** DBMS Academic Project

## Features

- Department and gallery management
- Artifact category and collection management
- Donor information and artifact acquisition records
- Staff and department relationships
- Exhibition scheduling and artifact display management
- Artifact condition reports and inspection history
- Conservation treatment tracking
- Artifact loan and insurance management
- SQL views for catalogues, treatments, and exhibitions
- Data retrieval using joins, aggregate functions, subqueries, and set operations
- Database schema modification and integrity constraints

## Project Files

| File | Description |
|------|-------------|
| `01_schema_and_data.sql` | Creates the database, tables, relationships, constraints, and sample records |
| `02_sql_tasks.sql` | Contains SQL queries and tasks demonstrating database concepts and operations |
| `.gitignore` | Excludes unnecessary temporary, IDE, and environment files |

## Technologies Used

- MySQL
- SQL
- Relational Database Management System (RDBMS)

## Setup and Execution

### Prerequisites

- MySQL Server
- MySQL Workbench or MySQL Command Line Client

### Step 1: Clone the Repository

```bash
git clone <YOUR_REPOSITORY_URL>
cd <YOUR_REPOSITORY_NAME>
```

### Step 2: Create the Database and Load Sample Data

Run the first SQL file:

```bash
mysql -u root -p < 01_schema_and_data.sql
```

### Step 3: Execute SQL Tasks

Run the second SQL file:

```bash
mysql -u root -p museumvault_db < 02_sql_tasks.sql
```

Alternatively, open both SQL files in MySQL Workbench and execute them in the specified order.

## Database Structure

The project contains the following relational tables:

- Departments
- Artifact_Categories
- Donors
- Galleries
- Staff
- Artifacts
- Exhibitions
- Exhibition_Artifacts
- Condition_Reports
- Conservation_Treatments
- Loans

The database uses primary keys, foreign keys, unique constraints, and check constraints to maintain data integrity.

## Learning Outcomes

This project demonstrates practical implementation of:

- Database schema creation
- Relational table design
- Primary and foreign key constraints
- DDL and DML operations
- Filtering, sorting, and aggregation
- GROUP BY and HAVING
- INNER, LEFT, and RIGHT JOIN
- Subqueries and correlated queries
- UNION, INTERSECT, and EXCEPT
- Views and view modification
- Referential integrity and data validation

## Academic Project

Developed as part of the Database Management Systems (DBMS) coursework.

## Contributors

- Risika Panwar
- Jasmine Taneja
- Aman Thakur
- Prikshit Sharma

## Instructor

Anmol Saxena
