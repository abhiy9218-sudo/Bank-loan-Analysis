create table bank_costumer(
     applicant_id  int  not null ,
	 age int not null, 
	 gender varchar(50) not null , 
	 marital_status varchar(50) not null, 
	 annual_income int not null , 
	 loan_amount int not null , 
	 credit_score int not null , 
	 num_dependents int not null, 
	 existing_loans_count int not null, 
	 employment_status varchar(50) not null
);
select * from bank_costumer
copy bank_costumer
FROM 'C:\sonali\loanapproval-selected-columns.csv'
DELIMITER ','
CSV HEADER;

-- TOTAL COSTUMERS FROM bank_costumer 
SELECT COUNT(*) AS Total_Customers
FROM bank_costumer;

-- Average Credit Score is 576.13
SELECT ROUND(AVG(credit_score),2) AS avg_credit_score
FROM bank_costumer;

-- Highest Loan Amount =  49864
SELECT MAX(loan_amount) AS highest_loan
FROM bank_costumer;

-- Lowest Credit Score = 300
SELECT MIN(credit_score) AS lowest_credit_score
FROM bank_costumer;

-- Employment Status Analysis
--"Self-employed"	350
--"Unemployed"	330
--"Employed"	320
SELECT
employment_status,
COUNT(*) AS customers
FROM bank_costumer
GROUP BY employment_status
ORDER BY customers DESC;

-- Marital Status Analysis
--"Married"	355
--"Single"	342
--"Divorced"	303
SELECT
marital_status,
COUNT(*) AS total_customers
FROM bank_costumer
GROUP BY marital_status;

-- Average Income by Employment Status 
--"Unemployed"	84582.08
--"Employed"	80795.96
--"Self-employed"	80589.08
SELECT
employment_status,
ROUND(AVG(annual_income),2) AS avg_income
FROM bank_costumer
GROUP BY employment_status
ORDER BY avg_income DESC;

-- Credit Score Category 
-- Credit Score Category 
--"Good"	192
--"Average"	169
--"Poor"	463
--"Excellent"	176
SELECT
CASE
    WHEN credit_score >= 750 THEN 'Excellent'
    WHEN credit_score >= 650 THEN 'Good'
    WHEN credit_score >= 550 THEN 'Average'
    ELSE 'Poor'
END AS credit_category,
COUNT(*) AS customers
FROM bank_costumer
GROUP BY credit_category
order by customers;

--High Risk Customers
SELECT *
FROM bank_costumer
WHERE credit_score < 550
AND existing_loans_count >= 3;

-- Risk Level Classificatio
SELECT
applicant_id,
credit_score,
existing_loans_count,

CASE
    WHEN credit_score < 500
         AND existing_loans_count >= 3
    THEN 'High Risk'

    WHEN credit_score BETWEEN 500 AND 650
    THEN 'Medium Risk'

    ELSE 'Low Risk'
END AS risk_level

FROM bank_costumer;

-- Count Customers by Risk Level 
--"Low Risk"	579
--"High Risk"	145
--"Medium Risk"	276
SELECT
CASE
    WHEN credit_score < 500
         AND existing_loans_count >= 3
    THEN 'High Risk'

    WHEN credit_score BETWEEN 500 AND 650
    THEN 'Medium Risk'

    ELSE 'Low Risk'
END AS risk_level,

COUNT(*) AS total_customers

FROM bank_costumer

GROUP BY risk_level;

-- Top 10 Risky Customers 
SELECT
applicant_id,
credit_score,
loan_amount,
existing_loans_count,

(850-credit_score) +
(existing_loans_count*50) AS risk_score

FROM bank_costumer

ORDER BY risk_score DESC
LIMIT 10;

-- Age Group Analysis 
--"Senior"	320
--"Young"	207
--"Middle Age"	473
SELECT
CASE
    WHEN age < 30 THEN 'Young'
    WHEN age BETWEEN 30 AND 50 THEN 'Middle Age'
    ELSE 'Senior'
END AS age_group,

COUNT(*) AS total_customers

FROM bank_costumer

GROUP BY age_group;

-- Income Group Analysis 
-- "High Income"	346
-- "Medium Income"	394
-- "Low Income"	260
SELECT
CASE
    WHEN annual_income < 50000 THEN 'Low Income'
    WHEN annual_income BETWEEN 50000 AND 100000 THEN 'Medium Income'
    ELSE 'High Income'
END AS income_group,

COUNT(*) AS total_customers

FROM bank_costumer

GROUP BY income_group; 

-- Top 5 Customers with Highest Loan 

SELECT *
FROM bank_costumer
ORDER BY loan_amount DESC
LIMIT 5;

-- Top 5 Customers with Lowest Credit Score
 SELECT *
FROM bank_costumer
ORDER BY credit_score
LIMIT 5;

-- Average Credit Score by Employment Status
SELECT
employment_status,
ROUND(AVG(credit_score),2)
FROM bank_costumer
GROUP BY employment_status;