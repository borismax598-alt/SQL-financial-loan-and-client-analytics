SELECT *
FROM financial.loan;

select
	extract(YEAR FROM date) as loan_year,
	extract(QUARTER FROM date) as loan_quater,
	extract(MONTH FROM date) as loan_month,

	sum(amount) as total_loans,
    avg(amount) as average_loans,
    count(*) as number_of_loans

FROM financial.loan   
group by loan_year, loan_quater, loan_month WITH ROLLUP;

/*
Dotaz analyzuje půjčky podle časových období, 
Extrahuje rok, čtvrtletí a měsíc z data půjčky 
a pro každou kombinaci vypočítá celkovou výši půjček (součet), průměrnou výši půjčky a počet poskytnutých půjček. 
Klauzule WITH ROLLUP vytváří mezisoučty a celkové součty pro různé úrovně seskupení (celkový součet za rok, za čtvrtletí i celkově).
*/

/* 
This query analyzes loans by time periods. 
It extracts the year, quarter, and month from the loan date and calculates the total loan amount (sum), 
average loan amount, and number of loans issued for each combination. 
The WITH ROLLUP clause creates subtotals and grand totals for different grouping levels (totals by year, by quarter, and overall).

*/

WITH cte as (
	select
		account_id,
        count(loan_id) as number_loans,
        sum(amount) as amount_loans,
        avg(amount) as average_amount
	from financial.loan
    group by account_id
)
select *,
	ROW_NUMBER() OVER (ORDER BY number_loans DESC) as rank_number_loans,
	ROW_NUMBER() OVER (ORDER BY amount_loans DESC) as rank_amount_loans
FROM cte;

/*
Analýza účtů podle půjček s rankingem
CTE vypočítá počet, součet a průměr půjček na účet.
Window funkce ROW_NUMBER() přiřadí ranking podle počtu a výše půjček.
*/

/*
Account Analysis by Loans with Ranking
CTE calculates count, sum and average of loans per account.
ROW_NUMBER() window function assigns ranking by loan count and amount.
*/


SELECT
		c.gender,
        2024 - extract(YEAR FROM birth_date) as age,
        sum(l.amount) as loans_amount,
        count(l.amount) as loans_count
FROM
        financial.loan as l
    INNER JOIN
        financial.account a using (account_id)
    INNER JOIN
        financial.disp as d using (account_id)
    INNER JOIN
        financial.client as c using (client_id)
WHERE l.status IN ('A', 'C')
GROUP BY c.gender, age;

/*
Analýza půjček podle pohlaví a věku klientů
Spojuje loan -> account -> disp -> client
Vypočítá věk, součet a počet půjček pro aktivní úvěry (status A/C)
Seskupení podle gender a age
*/

/*
Loan Analysis by Client Gender and Age
Joins loan -> account -> disp -> client
Calculates age, loan sum and count for active loans (status A/C)
Grouped by gender and age
*/





WITH tmp_analysis AS (
    SELECT
        c.gender as gender,
        2024 - extract(YEAR FROM birth_date) as age,
        sum(l.amount) as loans_amount,
        count(l.amount) as loans_count
    FROM
        financial.loan as l
        INNER JOIN financial.account a USING (account_id)
        INNER JOIN financial.disp as d USING (account_id)
        INNER JOIN financial.client as c USING (client_id)
    WHERE l.status IN ('A', 'C')
    GROUP BY gender, age
)
SELECT
    gender,
    AVG(age) as avg_age
FROM tmp_analysis
GROUP BY gender;
;

/*
Analýza půjček s průměrným věkem podle pohlaví
CTE tmp_analysis: spojuje tabulky, vypočítá věk, součet a počet půjček (aktivní úvěry A/C)
Hlavní dotaz: vypočítá průměrný věk pro každé pohlaví
*/

/*
Loan Analysis with Average Age by Gender
CTE tmp_analysis: joins tables, calculates age, loan sum and count (active loans A/C)
Main query: calculates average age for each gender
*/

select 
		A2 as area,
        count(amount) as pay_loan,
        sum(amount) as amount_loan
from financial.client as c
inner join financial.district as d using (district_id)
inner join financial.disp as di using (client_id)
inner join financial.account as a using (account_id)
inner join financial.loan as l using (account_id)
where TRUE
	AND status in ('A', 'C')
    AND di.type = 'OWNER'
group by area
order by  pay_loan desc, amount_loan desc;

/*
Analýza půjček podle geografických oblastí
Spojuje client -> district -> disp -> account -> loan
Vypočítá počet a součet půjček pro každou oblast (A2)
Filtr: aktivní půjčky (A/C), vlastník = OWNER
Řazení podle počtu a výše půjček (DESC)
*/
/*
Loan Analysis by Geographic Areas
Joins client -> district -> disp -> account -> loan
Calculates loan count and sum for each area (A2)
Filter: active loans (A/C), owner = OWNER
Sorted by loan count and amount (DESC)
*/



with cte as(
select 
		A2 as district,
        count(distinct c.client_id) as client_amount,
        sum(amount) as loans_amount,
        count(amount) as count_loans
from financial.client as c
inner join financial.district as d using (district_id)
inner join financial.disp as di using (client_id)
inner join financial.account as a using (account_id)
inner join financial.loan as l using (account_id)
WHERE TRUE
AND status in ('A', 'C')
AND di.type = 'OWNER'
group by A2
)
select *,
round(count_loans * 100 / sum(count_loans) over(), 2) as share
from cte
group by district;

/*
Analýza půjček podle okresů s procentuálním podílem
CTE: spojuje tabulky, počítá unikátní klienty, součet a počet půjček (aktivní, OWNER)
Hlavní dotaz: vypočítá procentuální podíl počtu půjček každého okresu (ROUND, 2 des. místa)
*/

/*
Loan Analysis by Districts with Percentage Share
CTE: joins tables, counts unique clients, loan sum and count (active, OWNER)
Main query: calculates percentage share of loan count per district (ROUND, 2 decimals)
*/




with cte as(
SELECT 
    c.client_id as client,
    l.amount as client_amount,
    l.payments as client_payments,
    l.amount - l.payments as account_balance,
    count(l.loan_id) as number_loans,
    2026 - extract(YEAR from c.birth_date ) as age
FROM financial.loan as l
INNER JOIN financial.account a USING (account_id)
INNER JOIN financial.disp as d USING (account_id)
INNER JOIN financial.client as c USING (client_id)
GROUP BY client
)
select *
from cte
where account_balance > 1000;

/*
Analýza klientů s vysokým zůstatkem na účtu
CTE: spojuje tabulky, vypočítá výši půjčky, splátky, zůstatek (amount-payments), počet půjček a věk
Hlavní dotaz: filtruje klienty se zůstatkem > 1000
*/

/*
Client Analysis with High Account Balance
CTE: joins tables, calculates loan amount, payments, balance (amount-payments), loan count and age
Main query: filters clients with balance > 1000
*/

select 
	client_id as clientt,
    card_id as card,
    issued as card_issued,
    A3 AS District,
    DATE_ADD(issued, INTERVAL 3 YEAR) as expiration_date
from financial.client as c
inner join financial.district as d using (district_id)
inner join financial.disp as di using (client_id)
inner join financial.account as a using (account_id)
inner join financial.loan as l using (account_id)
inner join financial.card as ca using (disp_id)
WHERE issued <= '1998-12-31'
AND issued + INTERVAL 3 YEAR <= CURDATE() + INTERVAL 7 DAY

/*
Analýza expirace kreditních karet klientů
Spojuje client -> district -> disp -> account -> loan -> card
Vypočítá datum expirace (vydání + 3 roky)
Filtr: karty vydané do 31.12.1998, expirující do 7 dnů od dneška
*/

/*
Credit Card Expiration Analysis
Joins client -> district -> disp -> account -> loan -> card
Calculates expiration date (issue date + 3 years)
Filter: cards issued by 31.12.1998, expiring within 7 days from today
*/



    















        











    
