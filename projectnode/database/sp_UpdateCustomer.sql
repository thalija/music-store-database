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