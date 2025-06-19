-- Citation for the following stored procedure:
-- Date: 06/08/2025
-- Adapted from: 
-- Source URL:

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