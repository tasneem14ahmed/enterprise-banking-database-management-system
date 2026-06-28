Total Transactions:
DELIMITER $$

CREATE FUNCTION GetTotalTransactions()

RETURNS INT

DETERMINISTIC

BEGIN

DECLARE total INT;

SELECT COUNT(*)
INTO total
FROM Transactions;

RETURN total;

END$$

DELIMITER ;


Total Customers:
DELIMITER $$

CREATE FUNCTION GetTotalCustomers()

RETURNS INT

DETERMINISTIC

BEGIN

DECLARE total INT;

SELECT COUNT(*)
INTO total
FROM Customers;

RETURN total;

END$$

DELIMITER ;

Total Accounts:
DELIMITER $$

CREATE FUNCTION GetTotalAccounts()

RETURNS INT

DETERMINISTIC

BEGIN

DECLARE total INT;

SELECT COUNT(*)
INTO total
FROM Accounts;

RETURN total;

END$$

DELIMITER ;

Total Balance:
DELIMITER $$

CREATE FUNCTION GetTotalBalance()

RETURNS DECIMAL(15,2)

DETERMINISTIC

BEGIN

DECLARE total DECIMAL(15,2);

SELECT SUM(balance)
INTO total
FROM Accounts;

RETURN total;

END$$

DELIMITER ;


Customer Accounts Count:
DELIMITER $$

CREATE FUNCTION GetCustomerAccounts(
p_customer_id INT
)

RETURNS INT

DETERMINISTIC

BEGIN

DECLARE total INT;

SELECT COUNT(*)
INTO total
FROM Accounts
WHERE customer_id=p_customer_id;

RETURN total;

END$$

DELIMITER ;