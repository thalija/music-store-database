-- Group 18: Ahmed Thalij & Richard Phan
-- Data Manipulation Queries

-- ====================
-- CUSTOMERS
-- ====================

-- Get all customers
SELECT * FROM Customers;

-- Add a new customer
INSERT INTO Customers (firstName, lastName, phoneNumber, email)
VALUES (:firstName, :lastName, :phoneNumber, :email);

-- Update customer info
UPDATE Customers 
SET firstName = :firstName, lastName = :lastName, phoneNumber = :phoneNumber, email = :email
WHERE customerId = :customerId;

-- Delete a customer
DELETE FROM Customers WHERE customerId = :customerId;

-- ====================
-- EMPLOYEES
-- ====================

-- Get all employees
SELECT * FROM Employees;

-- Add a new employee
INSERT INTO Employees (firstName, lastName, position)
VALUES (:firstName, :lastName, :position);

-- Update employee info
UPDATE Employees 
SET firstName = :firstName, lastName = :lastName, position = :position
WHERE employeeId = :employeeId;

-- Delete an employee
DELETE FROM Employees WHERE employeeId = :employeeId;

-- ====================
-- ITEM TYPES
-- ====================

-- Get all item types
SELECT * FROM ItemTypes;

-- Add a new item type
INSERT INTO ItemTypes (typeName, typeDescription)
VALUES (:typeName, :typeDescription);

-- ====================
-- ITEMS
-- ====================

-- Get all items with their type name
SELECT Items.itemId, Items.itemName, Items.itemPrice, ItemTypes.typeName 
FROM Items 
JOIN ItemTypes ON Items.itemTypeId = ItemTypes.itemTypeId;

-- Add a new item
INSERT INTO Items (itemTypeId, itemName, itemPrice)
VALUES (:itemTypeId, :itemName, :itemPrice);

-- Update item info
UPDATE Items 
SET itemTypeId = :itemTypeId, itemName = :itemName, itemPrice = :itemPrice
WHERE itemId = :itemId;

-- Delete an item
DELETE FROM Items WHERE itemId = :itemId;

-- ====================
-- PURCHASES
-- ====================

-- Get all purchases with customer and employee info
SELECT Purchases.purchaseId, Customers.firstName AS customerFirstName, Customers.lastName AS customerLastName,
       Employees.firstName AS employeeFirstName, Employees.lastName AS employeeLastName,
       Purchases.purchaseDate, Purchases.creditCardNumb, Purchases.creditCardExp,
       Purchases.costOfSale, Purchases.purchaseType
FROM Purchases
JOIN Customers ON Purchases.customerId = Customers.customerId
LEFT JOIN Employees ON Purchases.employeeId = Employees.employeeId;

-- Add a new purchase
INSERT INTO Purchases (customerId, employeeId, purchaseDate, creditCardNumb, creditCardExp, costOfSale, purchaseType)
VALUES (:customerId, :employeeId, :purchaseDate, :creditCardNumb, :creditCardExp, :costOfSale, :purchaseType);

-- Update purchase info
UPDATE Purchases 
SET customerId = :customerId, employeeId = :employeeId, purchaseDate = :purchaseDate,
    creditCardNumb = :creditCardNumb, creditCardExp = :creditCardExp, costOfSale = :costOfSale, 
    purchaseType = :purchaseType
WHERE purchaseId = :purchaseId;

-- Delete a purchase (automatically deletes related PurchaseItems via CASCADE)
DELETE FROM Purchases WHERE purchaseId = :purchaseId;

-- ====================
-- PURCHASE ITEMS
-- ====================

-- Get items in a purchase
SELECT PurchaseItems.purchaseItemId, Items.itemName, PurchaseItems.itemQuantity, 
       PurchaseItems.itemPrice, PurchaseItems.itemTotalPrice
FROM PurchaseItems
JOIN Items ON PurchaseItems.itemId = Items.itemId
WHERE PurchaseItems.purchaseId = :purchaseId;

-- Add a new purchase item
INSERT INTO PurchaseItems (purchaseId, itemId, itemQuantity, itemPrice, itemTotalPrice)
VALUES (:purchaseId, :itemId, :itemQuantity, :itemPrice, :itemTotalPrice);

-- Update purchase item
UPDATE PurchaseItems
SET itemId = :itemId, itemQuantity = :itemQuantity, itemPrice = :itemPrice, itemTotalPrice = :itemTotalPrice
WHERE purchaseItemId = :purchaseItemId;

-- Delete a purchase item
DELETE FROM PurchaseItems WHERE purchaseItemId = :purchaseItemId;