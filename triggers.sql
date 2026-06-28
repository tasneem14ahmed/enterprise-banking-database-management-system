DELIMITER $$

CREATE TRIGGER trg_validate_transaction_amount
BEFORE INSERT ON Transactions
FOR EACH ROW
BEGIN

IF NEW.amount <= 0 THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT='Transaction amount must be greater than zero';

END IF;

END$$

DELIMITER ;




DELIMITER $$

CREATE TRIGGER trg_deposit_balance
AFTER INSERT ON Transactions
FOR EACH ROW
BEGIN

IF NEW.transaction_type='Deposit' THEN

UPDATE Accounts
SET balance=balance+NEW.amount
WHERE account_id=NEW.account_id;

END IF;

END$$

DELIMITER ;


DELIMITER $$

CREATE TRIGGER trg_withdraw_balance
AFTER INSERT ON Transactions
FOR EACH ROW
BEGIN

IF NEW.transaction_type='Withdrawal' THEN

UPDATE Accounts
SET balance=balance-NEW.amount
WHERE account_id=NEW.account_id;

END IF;

END$$

DELIMITER ;


DELIMITER $$

CREATE TRIGGER trg_check_balance
BEFORE INSERT ON Transactions
FOR EACH ROW
BEGIN

DECLARE current_balance DECIMAL(15,2);

IF NEW.transaction_type='Withdrawal' THEN

SELECT balance
INTO current_balance
FROM Accounts
WHERE account_id=NEW.account_id;

IF current_balance < NEW.amount THEN

SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT='Insufficient balance';

END IF;

END IF;

END$$

DELIMITER ;