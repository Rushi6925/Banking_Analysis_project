
--  Checking DATA 

select 'customers' as table_name , Count(*) from customers 
union 
select 'loan' ,count(*) from loans
union 
select 'branches'  , count (*) from branches 
union 
select 'accounts' , count(*) from accounts
union 
select 'transactions' ,count(*) from transactions ;

-- All DATA is correct 

-- Banking Analytics – Business Questions

 -- 1. Customer Analysis

-- 1. How many customers does the bank currently have?

select
	count(*) as total_customers 
from customers  as c ;
-- 2. How many new customers were acquired each year?

select
	extract (year from signup_date) as year ,
	count(*) as Total_customers
from customers 
group by year;

-- 3. Which cities contribute the highest number of customers?

select 
	city,
	count(*) as total_customers 
from customers 
group by city 
order by total_customers desc;

-- 4. What percentage of customers belong to each customer segment (Retail, Premium, Small Business)?

select 
	customer_segment,
	count(*) as seg_customer,
	ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage
from customers 
group by customer_segment;

-- 5. Which age group has the highest number of customers?

SELECT
    CASE
        WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, date_of_birth)) BETWEEN 18 AND 25 THEN '18-25'
        WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, date_of_birth)) BETWEEN 26 AND 35 THEN '26-35'
        WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, date_of_birth)) BETWEEN 36 AND 45 THEN '36-45'
        WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, date_of_birth)) BETWEEN 46 AND 60 THEN '46-60'
        ELSE 'Above 60'
    END AS age_group,
    COUNT(*) AS total_customers
FROM customers
GROUP BY age_group
ORDER BY total_customers DESC
LIMIT 1;

-- 6. How many customers have multiple bank accounts?

with  cte_customer_acc as(
select
	 count(acc.customer_id) as total_acc
from customers as c 
join accounts as acc
	on c.customer_id = acc.customer_id 
group by acc.customer_id 
having count(acc.customer_id) >= 2 
)
select
	count(*) as total
from cte_customer_acc 
where  total_acc >= 2 ;

-- 7. Which customers have never opened an account?
select
	c.customer_id 
from customers as c
left join  accounts as acc
	on c.customer_id = acc.customer_id 
where acc.customer_id is null ;

-- 8. What is the average number of accounts per customer?

SELECT
    ROUND(
        COUNT(acc.account_id)::NUMERIC /
        COUNT(DISTINCT c.customer_id),
        2
    ) AS avg_accounts_per_customer
FROM customers AS c
LEFT JOIN accounts AS acc
    ON c.customer_id = acc.customer_id;

-- 9. Which customer segments have the highest average account balance?

SELECT
    c.customer_segment,
    ROUND(AVG(acc.current_balance), 2) AS avg_account_balance
FROM accounts AS acc
JOIN customers AS c
    ON acc.customer_id = c.customer_id
GROUP BY c.customer_segment
ORDER BY avg_account_balance DESC;

-- 10. Which customers have been with the bank for more than 5 years?

SELECT
    c.customer_id,
    c.signup_date,
    AGE(CURRENT_DATE, c.signup_date) AS customer_tenure
FROM customers AS c
WHERE c.signup_date <= CURRENT_DATE - INTERVAL '5 years';

-- 2. Account Analysis

-- 1. How many accounts does the bank have?
select distinct 
	count(*) as total_account 
from accounts ;


-- 2. What is the distribution of accounts by account type?

select
	account_type ,
	count (*) as total
from accounts 
group by account_type ;
-- 3. How many accounts are Active, Dormant and Closed?

select
	account_status  ,
	count (*) as total
from accounts 
group by account_status  ;

-- 4. Which account type has the highest total balance?

select 
	account_type,
	sum(current_balance) as total_balance
from accounts 
group by account_type 
order by total_balance desc 
limit 1 ;


-- 5. Which branches manage the highest number of accounts?

select
	b.branch_id,
	b.branch_name,
	count(acc.account_id) as total_acc
from accounts as acc 
join branches as b 
	on acc.branch_id = b.branch_id 
group by b.branch_id,
		b.branch_name
order by total_acc desc 
limit 1 ;


-- 6. What is the average account balance by account type?


select
	account_type,
 	avg(current_balance)  as avg_balance
from accounts 
group by account_type; 


-- 7. Which customers maintain the highest account balances?

select
	c.customer_id,
	CONCAT(c.first_name,' ',c.last_name) as customer_name,
	sum(current_balance) as total_balance
from customers as c
join accounts as acc
	on c.customer_id =  acc.customer_id 
group by c.customer_id,
		customer_name
order by total_balance desc ;

-- 8. Which branches have the lowest average account balance?

select
	b.branch_name,
	avg(acc.current_balance) as avg_balance 
from  accounts  as acc
join branches as b 
	on b.branch_id = acc.branch_id
group by b.branch_id
order by avg_balance asc
limit 1 ;

-- 9. How many accounts were opened each year?

select
	count(account_id) as total_accounts,
	extract(year from  open_date) as years 
from accounts 
group by years
order by years asc ;

-- 10. What percentage of total account balances comes from Savings accounts?

SELECT
    ROUND(
        SUM(CASE WHEN account_type = 'Savings'
            THEN current_balance ELSE 0 END) * 100.0 / SUM(current_balance), 2 ) AS savings_percentage
FROM accounts;
	


-- 3. Transaction Analysis

-- 1. What is the total transaction value?

select
	sum(amount) as  total_amount 
from transactions ;
	
-- 2. What is the total value of successful transactions?

select
	sum(amount) as total_amount 
from  transactions 
where transaction_status ='Successful';

-- 3. What percentage of transactions failed?

select
	  ROUND(COUNT(*) FILTER (WHERE Transaction_status = 'Failed') * 100.0 / COUNT(*),2)
from  transactions ;

-- 4. Which transaction channels are most frequently used?

select
	transaction_channel,
	count(transaction_channel) as total
from  transactions 
group by transaction_channel 
order by  total desc 
limit 1 ;

-- 5. Which transaction types generate the highest transaction value?

select 
	transaction_type,
	sum(amount) as total 
from  transactions 
group by transaction_type 
order by total desc
limit 1 ;

-- 6. What is the monthly transaction volume?

select 
	count(amount) as total_count,
	date_trunc('month' , transaction_date) as months
from transactions
group by months ;

-- 7. Which month recorded the highest transaction value?
select 
	count(amount) as total_count,
	date_trunc('month' , transaction_date) as months
from transactions
group by months 
order by months desc 
limit 1 ; 

-- 8. What is the average transaction amount by channel?

select 
	transaction_channel,
	avg(amount) as avg_amount 
from transactions 
group by transaction_channel;

-- 9. Which customers perform the highest number of transactions?

select
	c.customer_id,
	count(*) as total_transactions 
from transactions  as t 
join accounts as acc
	on t.account_id = acc.account_id 
join customers as c 
	on acc.customer_id = c.customer_id
group by c.customer_id 
order by total_transactions desc 
limit 1 ;

-- 10. Which customers have the highest successful transaction value? 

select
	c.customer_id,
	sum(t.amount)  as total
from customers as c 
join  accounts as ac
	on c.customer_id = ac.customer_id
join transactions as t 
	on ac.account_id = t.account_id 
where  transaction_status = 'Successful'
group by c.customer_id
order by total desc ;


-- 4. Branch Performance Analysis

-- 1. How many branches does the bank operate in each city?

select
	city,
	count(branch_id) as total_branch
from branches 
group by city ;
	
-- 2. Which are the top 10 branches by total account balance?

select
	b.branch_id,
	b.branch_name,
	sum(ac.current_balance) as total_balance 
from branches as b 
join accounts as ac 
	on b.branch_id = ac.branch_id
group by b.branch_id,
		b.branch_name
order by total_balance desc 
limit 10 ;

-- 3. Which branches have the highest number of customers?

select
	b.branch_id,
	b.branch_name,
	count(distinct c.customer_id) as total_customers
from customers as c 
join accounts as ac 
	on c.customer_id = ac.customer_id
join branches  as b 
	on ac.branch_id = b.branch_id 
group by b.branch_id,
		b.branch_name
order by total_customers desc 
limit 1 ;
	
-- 4. Which branches generate the highest successful transaction value?

select	
	b.branch_id,
	b.branch_name,
	sum(amount)  filter (where transaction_status = 'Successful') as highest_values
from transactions as t 
join accounts as ac 
	on t.account_id = ac.account_id 
join branches as b
	on ac.branch_id = b.branch_id
group by b.branch_id,
		b.branch_name
order by highest_values desc ;


-- 5. Which branches have the highest average account balance?

select
	b.branch_id,
	b.branch_name,
	avg(current_balance) as avg_balance
from branches as b
join accounts as ac 
	on b.branch_id = ac .branch_id
group by b.branch_id,
		b.branch_name
order by avg_balance desc ;

-- 6. Which branches have the highest transaction failure rate?

select
	b.branch_id,
	b.branch_name,
	count(*) as total_transactions ,
	count(*) filter(where transaction_status = 'Failed') as failed_transactions,
	Round(count(*) filter(where transaction_status = 'Failed') * 100.0 / count(*) , 2 ) as rate 
from branches as b 
join accounts as ac 
	on b.branch_id = ac.branch_id 
join transactions as t 
	on ac.account_id  = t.account_id 
group by b.branch_id,
		b.branch_name
order by rate desc  ;

-- 7. Which branches have the highest number of dormant accounts?

select
	b.branch_id,
	b.branch_name,
	ac.account_status ,
	count(*)  as total
from accounts as ac 
join branches as b
	on ac.branch_id = b.branch_id
group by b.branch_id,
		b.branch_name,
		ac.account_status
having ac.account_status = 'Dormant'
order by total desc ; 


-- 8. Rank branches by transaction value within each city.

select
	b.branch_id ,
	b.branch_name,
	b.city,
	sum(amount) as total ,
	Rank() over(partition by city order by sum(amount) desc  )
from branches  as b 
join accounts as ac 
	on b.branch_id = ac.branch_id 
join transactions as t 
	on ac.account_id = t.account_id 
group by b.branch_id ,
		b.branch_name ,
		b.city ;
		
-- 9. Which branches perform below the bank-wide average?
with cte_avg as (
select
	b.branch_id,
	b.branch_name,
	sum(t.amount) as total_value
from branches as b 
join accounts as ac 
	on b.branch_id = ac.branch_id 
join  transactions as t 
	on ac.account_id = t.account_id 
group by b.branch_id ,
		b.branch_name
)
select
	branch_id,
	branch_name,
	total_value
from cte_avg  
where total_value <  (select avg(total_value) from cte_avg ) ;

-- 10. Which branches have a high customer count but low average account balance?

select
	 b.branch_id,
	 b.branch_name,
	 count(distinct c.customer_id) as total_customers,
	 round (avg(ac.current_balance), 2 )as balance 
from customers as c
join accounts as ac 
	on c.customer_id = ac.customer_id
join  branches as b 
	on ac.branch_id = b.branch_id 
group by b.branch_id,
		b.branch_name
order by total_customers desc , balance asc ;


-- 5. Loan Analysis

-- 1. How many loans has the bank issued?

select
	count(distinct loan_id) as total_loans 
from loans ; 

-- 2. What is the total loan principal amount?

select
	sum(principal_amount) as total
from loans ;

-- 3. What is the distribution of loans by loan type?
select
	loan_type,
	count(loan_id) as total
from loans 
group by loan_type ;
	
-- 4. How many loans are Active, Closed and Defaulted?

select
	loan_status ,
	count(loan_id) as total
from loans 
group  by loan_status ;

-- 5. Which loan type has the highest total principal?

select
	loan_type,
	sum(principal_amount) as total
from loans
group by loan_type 
order by total desc 
limit 1 ;
	
-- 6. What is the average loan amount by loan type?

select
	loan_type ,
	avg(principal_amount) as avg_amount 
from loans 
group by loan_type ;

-- 7. Which branches have the highest loan exposure?

select
	b.branch_id,
	b.branch_name,
	sum(principal_amount ) as total_amount
from branches as b
join loans as l 
	on b.branch_id = l.branch_id 
group by b.branch_id,
	b.branch_name ;
	

-- 8. Which customers have multiple loans?

select
	c.customer_id,
	count(l.loan_id) as total_loans 
from customers as c 
join loans as l
	on c.customer_id  = l.customer_id 
group by c.customer_id 
having count(l.loan_id) >= 2 ;


-- 9. Which customers have active loans and high account balances?
with cte_active as (
select 
	c.customer_id,
	concat(c.first_name,' ',last_name)  as customer_name,
	l.loan_status,
	ac.current_balance
from customers as c
join loans as l
	on c.customer_id = l.customer_id 
join  accounts as ac 
	on c.customer_id = ac.customer_id 
where loan_status = 'Active'

), cte_high_balance as (
select
	c.customer_id,
	avg(current_balance) as avg_balance 
from customers as c 
join accounts as ac 
	on c.customer_id = ac.customer_id 
group by c.customer_id
		
), cte_total_avg as (

select 
	avg(current_balance) as total_Avg_balance
from accounts 
)
select
	*
from cte_active as ac
join cte_high_balance  as hb
	on ac.customer_id = hb.customer_id
cross join cte_total_avg as ta
where hb.avg_balance > ta.total_Avg_balance 
order by hb.avg_balance desc ;

-- 10. What percentage of loans are defaulted?

select
	count(loan_id) as total,
	count(loan_id) filter(where loan_status = 'Defaulted')  as defaulted,
	Round(count(loan_id) filter(where loan_status = 'Defaulted') * 100.0 / count(loan_id) ,2) as precentage 
from loans 










