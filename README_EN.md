# Financial Analysis - SQL Queries

Collection of SQL queries for analyzing loans, clients, and geographic distribution from a financial database.

## 📋 Contents

This project contains the following analyses:

### 1. **Loan Analysis by Time Periods**
- Extracts year, quarter, and month from loan date
- Calculates total amount, average, and count of loans
- Uses `WITH ROLLUP` for subtotals and grand totals

### 2. **Account Ranking by Loans**
- Count, sum, and average of loans per account
- Ranking using `ROW_NUMBER()` window function
- Sorted by loan count and amount

### 3. **Loan Analysis by Client Gender and Age**
- Joins tables: `loan` → `account` → `disp` → `client`
- Calculates client age (based on year 2024)
- Filters active loans (status A/C)
- Grouped by gender and age

### 4. **Average Age by Gender**
- CTE for basic analysis
- Calculates average age for each gender
- Focuses on active loans

### 5. **Loan Analysis by Geographic Areas**
- Joins client → district → disp → account → loan
- Count and sum of loans per area (A2)
- Filter: active loans, account owners (OWNER)
- Sorted by count and amount

### 6. **Percentage Share of Loans by Districts**
- CTE with distinct client count and loan statistics
- Window function for percentage calculation
- Rounded to 2 decimal places

### 7. **Clients with High Account Balance**
- Calculates account balance (loan amount - payments)
- Filters clients with balance > 1000 CZK
- Includes age and loan count

### 8. **Credit Card Expiration Analysis**
- Joins all relevant tables
- Calculates expiration date (issue date + 3 years)
- Filter: cards issued by 31.12.1998, expiring within 7 days

## 🛠️ Technologies

- **Database:** MySQL
- **Techniques:**
  - Common Table Expressions (CTE)
  - Window Functions (ROW_NUMBER, OVER)
  - INNER JOIN operations
  - Aggregate functions (SUM, AVG, COUNT)
  - GROUP BY with ROLLUP
  - Date manipulation (EXTRACT, DATE_ADD)

## 📊 Database Schema

The project works with the following schema:

```
financial.loan          - Loan information
financial.account       - Bank accounts
financial.client        - Client data
financial.district      - Geographic districts
financial.disp          - Client-account relationship
financial.card          - Credit cards
```

## 🚀 Getting Started

1. Connect to a MySQL database with the `financial` schema
2. Copy SQL queries from the script
3. Execute individual queries in MySQL Workbench, DataGrip, or any SQL client

## 💡 Usage Examples

### Get average age of clients by gender:
```sql
WITH tmp_analysis AS (
    SELECT c.gender, 2024 - EXTRACT(YEAR FROM birth_date) as age, ...
)
SELECT gender, AVG(age) as avg_age FROM tmp_analysis GROUP BY gender;
```

### Find districts with the highest share of loans:
```sql
WITH cte AS (
    SELECT A2 as district, COUNT(amount) as count_loans, ...
)
SELECT *, ROUND(count_loans * 100 / SUM(count_loans) OVER(), 2) as share FROM cte;
```

## 📝 Notes

- All queries are optimized for MySQL syntax
- Age is calculated using years 2024/2026
- Filtering on active loans (status 'A' or 'C')
- Common use of `USING` clause for JOINs on matching columns
- Includes both English and Czech comments in query code

## 📧 Contact

For questions or modifications, contact me.



---

**Last updated:** February 2026

Missing: link to the database I was using.
https://relational.fel.cvut.cz/dataset/Financial
