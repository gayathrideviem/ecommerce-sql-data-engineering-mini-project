# E-Commerce Order & Customer Data Management System

**Data Engineering | SQL Mini Project | MySQL 8.0+**

## Project overview

An e-commerce business needs reliable customer, product, order, payment, and delivery records to support operational checks and reporting. This SQL mini project models those records in a relational MySQL database and demonstrates data insertion, validation, transformations, analytics, and troubleshooting.

**Project objectives**
- Design six related tables with primary and foreign keys.
- Load sample data and identify common data-quality problems.
- Produce customer, order, product, and sales reports using SQL.
- Apply advanced SQL features to operational scenarios.

## Technology and SQL concepts

- **Database:** MySQL (MySQL 8.0+ recommended for CTEs and window functions)
- **Language:** SQL
- **Concepts:** relational modeling, PK/FK constraints, joins, aggregations, subqueries, CTEs, recursive CTEs, window functions, CASE, stored procedures, triggers, transactions, indexes, and EXPLAIN.
- **Suggested SQL client:** MySQL Workbench or a compatible MySQL client.

## Database architecture

The database is named `ecomm_db` and contains these six tables:

| Table | Purpose | Relationship |
| --- | --- | --- |
| `Customers` | Customer profile and registration | One customer to many orders |
| `Products` | Product catalog and inventory | One product to many order items |
| `Orders` | Order header, status, and total | References customers |
| `Order_Items` | Products and quantities on each order | References orders and products |
| `Payments` | Payment mode, date, and status | References orders |
| `Delivery` | Delivery date and status | References orders |

### Entity relationship diagram

![E-Commerce ER diagram](docs/ER_Diagram.png)

[Open full-size ER diagram](docs/ER_Diagram.png)

## Repository layout

```text
README.md
sql/
  01_SCHEMA.sql
  02_DATA_INSERTION.sql
  03_DATA_CLEANING.sql
  04_SQL_TRANSFORMATIONS.sql
  05_ADVANCED_SQL.sql
  06_DATA_ENGINEERING_SCENARIOS.sql
docs/
  ER_Diagram.png
  Data Engineer - SQL Mini Project.pdf
  SQL1_project.docx
screenshots/
  Task3/  (6 screenshots)
  Task4/  (8 screenshots)
  Task5/  (10 screenshots)
  Task6/  (8 screenshots)
```

## Task-wise implementation and outputs

### Task 1: Database design

**SQL:** [`01_SCHEMA.sql`](sql/01_SCHEMA.sql)

Create `ecomm_db` and six tables with primary keys, foreign keys, data types, and selected `NOT NULL`, `DEFAULT`, and `CHECK` constraints. The ER diagram above documents the relationships.

### Task 2: Data insertion

**SQL:** [`02_DATA_INSERTION.sql`](sql/02_DATA_INSERTION.sql)

Populate the database with example customer, product, order, order-item, payment, and delivery records for testing and analytics. Some test data deliberately represents invalid or inconsistent conditions.

**Execution caution:** The supplied script contains `DROP TABLE Delivery;` before an `INSERT INTO Delivery`, which will fail unless the table is recreated or the drop is removed. Review the script before executing it. No Task 1 or Task 2 screenshots were supplied in the output document.

### Task 3: Data cleaning and validation

**SQL:** [`03_DATA_CLEANING.sql`](sql/03_DATA_CLEANING.sql)

Find duplicate emails, orphan orders, missing payments, negative inventory, mismatched order totals, and missing customer email addresses.

#### Output screenshots (Task 3)

**Duplicate customer emails**

![Task 3: Duplicate customer emails](screenshots/Task3/Task3_01.png)

**Orders without valid customers**

![Task 3: Orders without valid customers](screenshots/Task3/Task3_02.png)

**Orders missing payment details**

![Task 3: Orders missing payment details](screenshots/Task3/Task3_03.png)

**Products with negative stock**

![Task 3: Products with negative stock](screenshots/Task3/Task3_04.png)

**Orders with incorrect totals**

![Task 3: Orders with incorrect totals](screenshots/Task3/Task3_05.png)

**Customers missing email addresses**

![Task 3: Customers missing email addresses](screenshots/Task3/Task3_06.png)

### Task 4: SQL transformations and reporting

**SQL:** [`04_SQL_TRANSFORMATIONS.sql`](sql/04_SQL_TRANSFORMATIONS.sql)

Aggregate order totals, segment customers by spend, calculate monthly sales, rank best-selling products, report product revenue, and analyze order activity.

#### Output screenshots (Task 4)

**Customer total order amount**

![Task 4: Customer total order amount](screenshots/Task4/Task4_01.png)

**Customer purchase-value categories**

![Task 4: Customer purchase-value categories](screenshots/Task4/Task4_02.png)

**Monthly sales**

![Task 4: Monthly sales](screenshots/Task4/Task4_03.png)

**Top-selling products**

![Task 4: Top-selling products](screenshots/Task4/Task4_04.png)

**Product-wise revenue**

![Task 4: Product-wise revenue](screenshots/Task4/Task4_05.png)

**Customers without orders**

![Task 4: Customers without orders](screenshots/Task4/Task4_06.png)

**Customers with more than three orders**

![Task 4: Customers with more than three orders](screenshots/Task4/Task4_07.png)

**Average order value**

![Task 4: Average order value](screenshots/Task4/Task4_08.png)

### Task 5: Advanced SQL

**SQL:** [`05_ADVANCED_SQL.sql`](sql/05_ADVANCED_SQL.sql)

Demonstrate CTEs, recursive date sequences, window ranking, CASE expressions, stored procedures, triggers, transactions, indexes, and EXPLAIN.

#### Output screenshots (Task 5)

**Customer purchase summary CTE**

![Task 5: Customer purchase summary CTE](screenshots/Task5/Task5_01.png)

**Recursive date sequence**

![Task 5: Recursive date sequence](screenshots/Task5/Task5_02.png)

**Product revenue ranking**

![Task 5: Product revenue ranking](screenshots/Task5/Task5_03.png)

**CASE order categorization**

![Task 5: CASE order categorization](screenshots/Task5/Task5_04.png)

**Advanced SQL output 5**

![Task 5: Advanced SQL output 5](screenshots/Task5/Task5_05.png)

**Advanced SQL output 6**

![Task 5: Advanced SQL output 6](screenshots/Task5/Task5_06.png)

**Advanced SQL output 7**

![Task 5: Advanced SQL output 7](screenshots/Task5/Task5_07.png)

**Advanced SQL output 8**

![Task 5: Advanced SQL output 8](screenshots/Task5/Task5_08.png)

**Advanced SQL output 9**

![Task 5: Advanced SQL output 9](screenshots/Task5/Task5_09.png)

**Advanced SQL output 10**

![Task 5: Advanced SQL output 10](screenshots/Task5/Task5_10.png)

### Task 6: Data engineering scenarios

**SQL:** [`06_DATA_ENGINEERING_SCENARIOS.sql`](sql/06_DATA_ENGINEERING_SCENARIOS.sql)

Investigate failed payments, refund conditions, negative stock, total mismatches, duplicate emails, delayed deliveries, missing order items, and consistency checks.

#### Output screenshots (Task 6)

**Failed payments**

![Task 6: Failed payments](screenshots/Task6/Task6_01.png)

**Cancelled orders and refund records**

![Task 6: Cancelled orders and refund records](screenshots/Task6/Task6_02.png)

**Negative stock**

![Task 6: Negative stock](screenshots/Task6/Task6_03.png)

**Order total mismatches**

![Task 6: Order total mismatches](screenshots/Task6/Task6_04.png)

**Duplicate customer emails**

![Task 6: Duplicate customer emails](screenshots/Task6/Task6_05.png)

**Delayed deliveries**

![Task 6: Delayed deliveries](screenshots/Task6/Task6_06.png)

**Orders missing items**

![Task 6: Orders missing items](screenshots/Task6/Task6_07.png)

**Incomplete transactions and consistency**

![Task 6: Incomplete transactions and consistency](screenshots/Task6/Task6_08.png)

## Key accomplishments

- Designed a six-table e-commerce relational schema with explicit relationships and constraints.
- Prepared SQL scripts covering schema setup, sample data, validation, reporting, advanced queries, and incident-style troubleshooting.
- Built reporting queries for customer spend, monthly sales, product revenue, and average order value.
- Demonstrated data-quality checks for duplicate emails, missing records, negative stock, and order-total mismatches.
- Documented the original SQL outputs with **32 screenshots** extracted from the submitted Word document, organized by task.
- Included a visual ER diagram and linked SQL source files for GitHub navigation.

## Learning outcomes

Through this project, the practical learning areas include:

1. Translating business requirements into a normalized relational schema.
2. Understanding referential integrity and common data-quality failure modes.
3. Writing joins, aggregates, subqueries, CTEs, and window-function reports.
4. Using stored procedures, triggers, and transactions for database operations.
5. Investigating operational anomalies such as payment failures and delayed deliveries.
6. Exploring query optimization using indexes and `EXPLAIN`.
7. Organizing reproducible project artifacts and evidence in a GitHub repository.

## Running the SQL

1. Use MySQL 8.0+ and create a test database environment.
2. Review and execute [`01_SCHEMA.sql`](sql/01_SCHEMA.sql) first.
3. **Review and correct the known delivery-table drop issue** in [`02_DATA_INSERTION.sql`](sql/02_DATA_INSERTION.sql) before loading records. Some data is intentionally inconsistent for validation demonstrations.
4. Run Tasks 3 and 4 selectively to inspect validation and reporting outputs.
5. Run Tasks 5 and 6 section by section: procedures, triggers, `UPDATE`, `ALTER TABLE`, and transactions can change schema or data.

**Verification note:** This repository preserves the supplied SQL files as-is. Their full end-to-end execution has not been independently verified, and the screenshots are evidence from the provided output document, not newly executed results.

## Original project documents

- [Project requirements (PDF)](docs/Data%20Engineer%20-%20SQL%20Mini%20Project.pdf)
- [Submitted output document (Word)](docs/SQL1_project.docx)
- [ER diagram (PNG)](docs/ER_Diagram.png)
