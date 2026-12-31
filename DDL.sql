
DROP PROCEDURE IF EXISTS sp_load_musicdb;

DELIMITER //

CREATE PROCEDURE sp_load_musicdb()
BEGIN
    -- The app reuses connections, so restore the settings if anything fails
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET FOREIGN_KEY_CHECKS = 1;
        RESIGNAL;
    END;

    -- Disable foreign key checks while the tables are rebuilt
    SET FOREIGN_KEY_CHECKS = 0;

	-- =============================
	-- Drop Tables in Reverse Dependency Order
	-- =============================
    DROP TABLE IF EXISTS PurchaseItems;
    DROP TABLE IF EXISTS Purchases;
    DROP TABLE IF EXISTS Items;
    DROP TABLE IF EXISTS ItemTypes;
    DROP TABLE IF EXISTS Employees;
    DROP TABLE IF EXISTS Customers;

	-- =============================
	-- Create Tables
	-- =============================
    
    -- Customers table: stores customer information
    CREATE TABLE Customers (
        customerId INT AUTO_INCREMENT NOT NULL,
        firstName VARCHAR(35) NOT NULL,
        lastName VARCHAR(35) NOT NULL,
        phoneNumber VARCHAR(15) NOT NULL,
        email VARCHAR(254) NULL,
        PRIMARY KEY (customerId)
    );

	-- Employees table: stores employee information
    CREATE TABLE Employees (
        employeeId INT AUTO_INCREMENT NOT NULL,
        firstName VARCHAR(35) NOT NULL,
        lastName VARCHAR(35) NOT NULL,
        position VARCHAR(35) NOT NULL,
        PRIMARY KEY (employeeId)
    );

	-- Purchases table: stores purchase transactions
    CREATE TABLE Purchases (
        purchaseId INT AUTO_INCREMENT NOT NULL,
        customerId INT NOT NULL,
        employeeId INT NULL,
        purchaseDate DATE NOT NULL,
        creditCardNumb VARCHAR(19) NOT NULL,
        creditCardExp DATE NOT NULL,
        costOfSale DECIMAL(10, 2) NOT NULL,
        purchaseType TINYTEXT NOT NULL,
        PRIMARY KEY (purchaseId),
        FOREIGN KEY (customerId) REFERENCES Customers(customerId)
            ON DELETE CASCADE ON UPDATE CASCADE,
        FOREIGN KEY (employeeId) REFERENCES Employees(employeeId)
            ON DELETE SET NULL ON UPDATE CASCADE
    );
    
	-- ItemTypes table: categorizes different types of items
    CREATE TABLE ItemTypes (
        itemTypeId INT AUTO_INCREMENT NOT NULL,
        typeName VARCHAR(35) NOT NULL,
        typeDescription TEXT NULL,
        PRIMARY KEY (itemTypeId)
    );

	-- Items table: individual products available for sale
    CREATE TABLE Items (
        itemId INT AUTO_INCREMENT NOT NULL,
        itemTypeId INT NOT NULL,
        itemName VARCHAR(35) NOT NULL,
        itemPrice DECIMAL(10, 2) NOT NULL,
        PRIMARY KEY (itemId),
        FOREIGN KEY (itemTypeId) REFERENCES ItemTypes(itemTypeId)
            ON DELETE CASCADE ON UPDATE CASCADE
    );

	-- PurchaseItems table: links purchases to items and quantities
    CREATE TABLE PurchaseItems (
        purchaseItemId INT AUTO_INCREMENT NOT NULL,
        purchaseId INT NOT NULL,
        itemId INT NOT NULL,
        itemQuantity INT NOT NULL,
        itemPrice DECIMAL(10, 2) NOT NULL,
        itemTotalPrice DECIMAL(10, 2) NOT NULL,
        PRIMARY KEY (purchaseItemId),
        FOREIGN KEY (purchaseId) REFERENCES Purchases(purchaseId)
            ON DELETE CASCADE ON UPDATE CASCADE,
        FOREIGN KEY (itemId) REFERENCES Items(itemId)
            ON DELETE CASCADE ON UPDATE CASCADE
    );

	-- =============================
	-- Insert Initial Data
	-- =============================
    START TRANSACTION;

    INSERT INTO Customers (firstName, lastName, phoneNumber, email)
    VALUES ('Adam', 'Smith', '206-123-1357', 'adam@example.com'),
           ('Sameer', 'Kin', '206-123-2468', 'sameer@example.com'),
           ('Tara', 'Mike', '206-123-1234', 'tara@example.com'),
           ('Mark', 'Tem', '206-123-5678', 'mark@example.com');

    INSERT INTO Employees (firstName, lastName, position)
    VALUES ('Ahmed', 'Thalij', 'salesman'),
           ('Kim', 'Join', 'salesman'),
           ('Frank', 'Fern', 'salesman'),
           ('Richard', 'Phan', 'team leader');

    INSERT INTO ItemTypes (typeName, typeDescription)
    VALUES ('Guitar', 'rhythm'),
           ('Drums', 'beat and rhythm'),
           ('Mic','amplify sound');

    INSERT INTO Items (itemTypeId, itemName, itemPrice)
    VALUES ((SELECT itemTypeId FROM ItemTypes WHERE typeName = 'Guitar'),'Electric Guitars', 1000),
           ((SELECT itemTypeId FROM ItemTypes WHERE typeName = 'Guitar'),'Bass Guitars', 1000),
           ((SELECT itemTypeId FROM ItemTypes WHERE typeName = 'Drums'),'Electronic Drum Kits', 1500),
           ((SELECT itemTypeId FROM ItemTypes WHERE typeName = 'Drums'),'Snare Drums', 500),
           ((SELECT itemTypeId FROM ItemTypes WHERE typeName = 'Drums'),'Bass Drums', 600),
           ((SELECT itemTypeId FROM ItemTypes WHERE typeName = 'Mic'),'Dynamic Microphones', 300),
           ((SELECT itemTypeId FROM ItemTypes WHERE typeName = 'Mic'),'USB Microphones', 250);

    INSERT INTO Purchases (customerId, employeeId, purchaseDate, creditCardNumb, creditCardExp, costOfSale, purchaseType)
    VALUES ((SELECT customerId FROM Customers WHERE firstName = 'Adam' AND lastName = 'Smith'), 
            (SELECT employeeId FROM Employees WHERE firstName = 'Ahmed' AND lastName = 'Thalij'),'2025-01-20', '1234567803', '2027-05-18', 4200, 'on-site'),
           ((SELECT customerId FROM Customers WHERE firstName = 'Sameer' AND lastName = 'Kin'), 
            NULL,'2025-01-21', '9876543210', '2026-06-13', 1000, 'online'),
           ((SELECT customerId FROM Customers WHERE firstName = 'Tara' AND lastName = 'Mike'), 
            NULL,'2025-02-22', '7652765543', '2027-09-23', 2250, 'online'),   
           ((SELECT customerId FROM Customers WHERE firstName = 'Mark' AND lastName = 'Tem'), 
            (SELECT employeeId FROM Employees WHERE firstName = 'Frank' AND lastName = 'Fern'),'2025-03-29', '4234932887', '2025-12-20', 3500, 'on-site');

    INSERT INTO PurchaseItems (purchaseId, itemId, itemQuantity, itemPrice, itemTotalPrice)
    VALUES ((SELECT purchaseId FROM Purchases WHERE creditCardNumb = '1234567803'),
            (SELECT itemId FROM Items WHERE itemName = 'Electric Guitars'), 1, 1000, 1000),
           ((SELECT purchaseId FROM Purchases WHERE creditCardNumb = '1234567803'),
            (SELECT itemId FROM Items WHERE itemName = 'Snare Drums'), 2, 500, 1000),
           ((SELECT purchaseId FROM Purchases WHERE creditCardNumb = '1234567803'),
            (SELECT itemId FROM Items WHERE itemName = 'Dynamic Microphones'), 4, 300, 1200),
           ((SELECT purchaseId FROM Purchases WHERE creditCardNumb = '1234567803'),
            (SELECT itemId FROM Items WHERE itemName = 'Bass Guitars'), 1, 1000, 1000),
           ((SELECT purchaseId FROM Purchases WHERE creditCardNumb = '7652765543'),
            (SELECT itemId FROM Items WHERE itemName = 'Snare Drums'), 3, 500, 1500),
           ((SELECT purchaseId FROM Purchases WHERE creditCardNumb = '7652765543'),
            (SELECT itemId FROM Items WHERE itemName = 'USB Microphones'), 3, 250, 750),
           ((SELECT purchaseId FROM Purchases WHERE creditCardNumb = '9876543210'),
            (SELECT itemId FROM Items WHERE itemName = 'Electric Guitars'), 1, 1000, 1000),
           ((SELECT purchaseId FROM Purchases WHERE creditCardNumb = '4234932887'),
            (SELECT itemId FROM Items WHERE itemName = 'Bass Guitars'), 3, 1000, 3000),
           ((SELECT purchaseId FROM Purchases WHERE creditCardNumb = '4234932887'),
            (SELECT itemId FROM Items WHERE itemName = 'Snare Drums'), 1, 500, 500);

    -- Commit and re-enable foreign key checks
    COMMIT;
    SET FOREIGN_KEY_CHECKS = 1;
END //

DELIMITER ;
