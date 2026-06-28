Get All Customers:

DELIMITER $$

CREATE PROCEDURE GetAllCustomers()
BEGIN

SELECT *
FROM Customers
ORDER BY customer_id;

END $$

DELIMITER ;

Get Customer By ID:

DELIMITER $$

CREATE PROCEDURE GetCustomerByID(
IN p_customer_id INT
)
BEGIN

SELECT *
FROM Customers
WHERE customer_id=p_customer_id;

END $$

DELIMITER ;

Get Account By Number:

DELIMITER $$

CREATE PROCEDURE GetAccountByNumber(
IN p_account_number VARCHAR(25)
)
BEGIN

SELECT *
FROM Accounts
WHERE account_number=p_account_number;

END $$

DELIMITER ;

Get Transactions By Account:
DELIMITER $$

CREATE PROCEDURE GetTransactionsByAccount(
IN p_account_id INT
)
BEGIN

SELECT *
FROM Transactions
WHERE account_id=p_account_id
ORDER BY transaction_date DESC;

END $$

DELIMITER ;

Get Total Balance:
DELIMITER $$

CREATE PROCEDURE GetTotalBankBalance()
BEGIN

SELECT
SUM(balance) AS total_bank_balance
FROM Accounts;

END $$

DELIMITER ;