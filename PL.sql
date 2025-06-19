-- Citation for the following stored procedures:
-- Date: 05/31/2025
-- Adapted from: 
-- Source URL: https://canvas.oregonstate.edu/courses/1999601/pages/exploration-implementing-cud-operations-in-your-app?module_item_id=25352968

-- #############################
-- DELETE Customer
-- #############################
DROP PROCEDURE IF EXISTS sp_DeleteCustomer;

DELIMITER //
CREATE PROCEDURE sp_DeleteCustomer(IN p_id INT)
BEGIN
    DECLARE error_message VARCHAR(255); 

    -- error handling
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        -- Roll back the transaction on any error
        ROLLBACK;
        -- Propogate the custom error message to the caller
        RESIGNAL;
    END;

    START TRANSACTION;
        -- Deleting corresponding rows from Customers table
        DELETE FROM Customers WHERE CustomerId = p_id;

        -- ROW_COUNT() returns the number of rows affected by the preceding statement.
        IF ROW_COUNT() = 0 THEN
            set error_message = CONCAT('No matching record found in Customers for id: ', p_id);
            -- Trigger custom error, invoke EXIT HANDLER
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = error_message;
        END IF;

    COMMIT;

END //
DELIMITER ;

-- #############################
-- DELETE Employee
-- #############################
DROP PROCEDURE IF EXISTS sp_DeleteEmployee;

DELIMITER //
CREATE PROCEDURE sp_DeleteEmployee(IN p_id INT)
BEGIN
    DECLARE error_message VARCHAR(255); 

    -- error handling
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        -- Roll back the transaction on any error
        ROLLBACK;
        -- Propogate the custom error message to the caller
        RESIGNAL;
    END;

    START TRANSACTION;
        -- Deleting corresponding rows from Customers table
        DELETE FROM Employees WHERE EmployeeId = p_id;

        -- ROW_COUNT() returns the number of rows affected by the preceding statement.
        IF ROW_COUNT() = 0 THEN
            set error_message = CONCAT('No matching record found in Employees for id: ', p_id);
            -- Trigger custom error, invoke EXIT HANDLER
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = error_message;
        END IF;

    COMMIT;

END //
DELIMITER ;

-- #############################
-- DELETE Item
-- #############################
DROP PROCEDURE IF EXISTS sp_DeleteItem;

DELIMITER //

CREATE PROCEDURE sp_DeleteItem(IN in_itemId INT)
BEGIN
    DECLARE item_exists INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Error! Item not deleted.' AS result;
    END;

    START TRANSACTION;

    -- Check if itemId exists in PurchaseItems
    SELECT COUNT(*) INTO item_exists FROM PurchaseItems WHERE itemId = in_itemId;

    IF item_exists = 0 THEN
        ROLLBACK;
        SELECT 'Error! Item not deleted.' AS result;
    ELSE
        -- Proceed with deletion
        DELETE FROM PurchaseItems WHERE itemId = in_itemId;
        DELETE FROM Items WHERE itemId = in_itemId;
        COMMIT;
        SELECT 'Item deleted' AS result;
    END IF;
END //

DELIMITER ;

-- #############################
-- CREATE Customer
-- #############################
DROP PROCEDURE IF EXISTS sp_CreateCustomer;

DELIMITER //
CREATE PROCEDURE sp_CreateCustomer(
    IN p_fname VARCHAR(255), 
    IN p_lname VARCHAR(255), 
    IN p_phoneNumber VARCHAR(20), 
    IN p_email VARCHAR(255),
    OUT p_id INT)
BEGIN
    INSERT INTO Customers (firstName, lastName, phoneNumber, email) 
    VALUES (p_fname, p_lname, p_phoneNumber, p_email);

    -- Store the ID of the last inserted row
    SELECT LAST_INSERT_ID() into p_id;
    -- Display the ID of the last inserted person.
    SELECT LAST_INSERT_ID() AS 'new_id';

END //
DELIMITER ;

-- #############################
-- UPDATE Customer
-- #############################
DROP PROCEDURE IF EXISTS sp_UpdateCustomer;

DELIMITER //
CREATE PROCEDURE sp_UpdateCustomer(IN p_id INT, IN p_fname VARCHAR(255), IN p_lname VARCHAR(255), IN p_phoneNumber VARCHAR(20), IN p_email VARCHAR(255))

BEGIN
    UPDATE Customers SET firstName=p_fname, lastName=p_lname, phoneNumber = p_phoneNumber, email = p_email WHERE customerId = p_id; 
END //
DELIMITER ;

-- #############################
-- UPDATE Employee
-- #############################
DROP PROCEDURE IF EXISTS sp_UpdateEmployee;

DELIMITER //
CREATE PROCEDURE sp_UpdateEmployee(IN p_id INT, IN p_fname VARCHAR(255), IN p_lname VARCHAR(255), IN p_position VARCHAR(255))

BEGIN
    UPDATE Employees SET firstName=p_fname, lastName=p_lname, position = p_position WHERE employeeId = p_id; 
END //
DELIMITER ;

-- #############################
-- UPDATE Item
-- #############################
DROP PROCEDURE IF EXISTS sp_UpdateItem;

DELIMITER //
CREATE PROCEDURE sp_UpdateItem(IN p_id INT, IN p_type_id INT, IN p_name VARCHAR(255), IN p_price DECIMAL)

BEGIN
    UPDATE Items SET itemTypeId=p_type_id, itemName=p_name, itemPrice = p_price WHERE itemId = p_id; 
END //
DELIMITER ;

-- #############################
-- CREATE PurchaseItem
-- #############################
DROP PROCEDURE IF EXISTS sp_CreatePurchaseItem;

DELIMITER //
CREATE PROCEDURE sp_CreatePurchaseItem(
    IN p_purchaseId INT,
    IN p_itemId INT,
    IN p_itemQuantity INT,
    IN p_itemPrice DECIMAL(10,2),
    IN p_itemTotalPrice DECIMAL(10,2),
    OUT p_id INT)
BEGIN
    INSERT INTO PurchaseItems (purchaseId, itemId, itemQuantity, itemPrice, itemTotalPrice)
    VALUES (p_purchaseId, p_itemId, p_itemQuantity, p_itemPrice, p_itemTotalPrice);

    SELECT LAST_INSERT_ID() INTO p_id;
    SELECT LAST_INSERT_ID() AS 'new_id';
END //
DELIMITER ;


-- #############################
-- DELETE PurchaseItem
-- #############################
DROP PROCEDURE IF EXISTS sp_DeletePurchaseItem;

DELIMITER //
CREATE PROCEDURE sp_DeletePurchaseItem(IN p_purchaseItemId INT)
BEGIN
    DECLARE error_message VARCHAR(255);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
        DELETE FROM PurchaseItems WHERE purchaseItemId = p_purchaseItemId;

        IF ROW_COUNT() = 0 THEN
            SET error_message = CONCAT('No matching PurchaseItem found for id: ', p_purchaseItemId);
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = error_message;
        END IF;
    COMMIT;
END //
DELIMITER ;


-- #############################
-- UPDATE PurchaseItem
-- #############################
DROP PROCEDURE IF EXISTS sp_UpdatePurchaseItem;

DELIMITER //
CREATE PROCEDURE sp_UpdatePurchaseItem(
    IN p_purchaseItemId INT,
    IN p_purchaseId INT,
    IN p_itemId INT,
    IN p_itemQuantity INT,
    IN p_itemPrice DECIMAL(10,2),
    IN p_itemTotalPrice DECIMAL(10,2))
BEGIN
    UPDATE PurchaseItems
    SET purchaseId = p_purchaseId,
        itemId = p_itemId,
        itemQuantity = p_itemQuantity,
        itemPrice = p_itemPrice,
        itemTotalPrice = p_itemTotalPrice
    WHERE purchaseItemId = p_purchaseItemId;
END //
DELIMITER ;

