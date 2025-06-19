-- Citation for the following stored procedure:
-- Date: 06/08/2025
-- Adapted from: 
-- Source URL:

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