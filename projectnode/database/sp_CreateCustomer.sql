-- Citation for the following stored procedure:
-- Date: 05/28/2025
-- Adapted from: 
-- Source URL: https://canvas.oregonstate.edu/courses/1999601/pages/exploration-implementing-cud-operations-in-your-app?module_item_id=25352968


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
