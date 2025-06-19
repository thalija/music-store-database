-- Citation for the following stored procedure:
-- Date: 06/08/2025
-- Adapted from: 
-- Source URL:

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

