-- Banking Analytics Project PostgreSQL

CREATE DATABASE banking_analytics;

DROP TABLE IF EXISTS transactions, loans, accounts, customers, branches CASCADE;

CREATE TABLE branches (
    branch_id INTEGER PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(50) NOT NULL,
    opened_date DATE NOT NULL
);

CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    date_of_birth  DATE NOT NULL,
    gender VARCHAR(10) NOT NULL CHECK (gender IN ('Female','Male','Other')),
    city VARCHAR(50) NOT NULL,
    state VARCHAR(50) NOT NULL,
    signup_date DATE NOT NULL,
    customer_segment VARCHAR(30) NOT NULL
);

CREATE TABLE accounts (
    account_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    branch_id INTEGER NOT NULL REFERENCES branches(branch_id),
    account_type VARCHAR(30) NOT NULL,
    open_date DATE NOT NULL,
    account_status  VARCHAR(20) NOT NULL CHECK (account_status IN ('Active','Dormant','Closed')),
    current_balance NUMERIC(14,2) NOT NULL CHECK (current_balance >= 0)
);

CREATE TABLE loans (
    loan_id INTEGER PRIMARY KEY,
    customer_id  INTEGER NOT NULL REFERENCES customers(customer_id),
    branch_id INTEGER NOT NULL REFERENCES branches(branch_id),
    loan_type  VARCHAR(30) NOT NULL,
    principal_amount NUMERIC(14,2) NOT NULL CHECK (principal_amount > 0),
    interest_rate   NUMERIC(5,2) NOT NULL CHECK (interest_rate > 0),
    start_date  DATE NOT NULL,
    loan_status VARCHAR(20) NOT NULL CHECK (loan_status IN ('Active','Closed','Defaulted'))
);

CREATE TABLE transactions (
    transaction_id  INTEGER PRIMARY KEY,
    account_id INTEGER NOT NULL REFERENCES accounts(account_id),
    transaction_date DATE NOT NULL,
    transaction_type VARCHAR(30) NOT NULL,
    amount NUMERIC(14,2) NOT NULL CHECK (amount > 0),
    transaction_channel VARCHAR(30) NOT NULL,
    transaction_status VARCHAR(20) NOT NULL CHECK (transaction_status IN ('Successful','Failed','Pending')),
    description VARCHAR(120)
);

