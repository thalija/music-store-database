-- Citation for use of AI Tools:
-- Date: 05/27/2025
-- Summary of prompts used in MS Copilot to generate PL/SQL
-- write a stored procedure for the music schema[music db schema here]called sp_DeleteItem which takes a item ID and deletes an item from the PurchaseItems table and then delete the item from the Items table. Put these queries inside of a transaction and if either query fails rollback. 
-- If successful return "Item deleted" otherwise return "Error! Item not deleted." Write tests to verify the SP functioned correctly. 
-- Then I asked to handle the case if the item is not in the PurchaseItems table
-- Source URL: https://m365.cloud.microsoft/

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
