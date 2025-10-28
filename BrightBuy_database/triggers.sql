DELIMITER $$

-- Trigger: prevent_negative_stock
-- Table: Variant
-- Purpose: Ensure stock never goes below zero
CREATE TRIGGER prevent_negative_stock
BEFORE UPDATE ON Variant
FOR EACH ROW
BEGIN
    IF NEW.StockQuantity < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Stock cannot be negative';
    END IF;
END$$


-- Trigger: oi_before_insert_set_prices
-- Table: Order_Item
-- Purpose: Default UnitPrice from Variant and compute SubTotal before insert
CREATE TRIGGER oi_before_insert_set_prices
BEFORE INSERT ON Order_Item
FOR EACH ROW
BEGIN
    DECLARE v_price DECIMAL(10,2);

    IF NEW.UnitPrice IS NULL THEN
        SELECT Variant_Price INTO v_price FROM Variant WHERE VariantID = NEW.VariantID;
        SET NEW.UnitPrice = IFNULL(v_price, 0);
    END IF;

    SET NEW.Quantity = IFNULL(NEW.Quantity, 0);
    SET NEW.SubTotal = NEW.Quantity * IFNULL(NEW.UnitPrice, 0);
END$$


-- Trigger: oi_before_update_set_prices
-- Table: Order_Item
-- Purpose: Recompute SubTotal on updates; keep UnitPrice if provided
CREATE TRIGGER oi_before_update_set_prices
BEFORE UPDATE ON Order_Item
FOR EACH ROW
BEGIN
    SET NEW.Quantity = IFNULL(NEW.Quantity, 0);
    SET NEW.UnitPrice = IFNULL(NEW.UnitPrice, 0);
    SET NEW.SubTotal = NEW.Quantity * NEW.UnitPrice;
END$$


-- Trigger: oi_after_insert_decrement_stock
-- Table: Order_Item
-- Purpose: Decrement Variant stock after order item insert
CREATE TRIGGER oi_after_insert_decrement_stock
AFTER INSERT ON Order_Item
FOR EACH ROW
BEGIN
    UPDATE Variant
    SET StockQuantity = StockQuantity - NEW.Quantity
    WHERE VariantID = NEW.VariantID;
END$$


-- Trigger: oi_after_update_adjust_stock
-- Table: Order_Item
-- Purpose: Adjust Variant stock by quantity delta after order item update
CREATE TRIGGER oi_after_update_adjust_stock
AFTER UPDATE ON Order_Item
FOR EACH ROW
BEGIN
    UPDATE Variant
    SET StockQuantity = StockQuantity - (NEW.Quantity - OLD.Quantity)
    WHERE VariantID = NEW.VariantID;
END$$


-- Trigger: oi_after_delete_restore_stock
-- Table: Order_Item
-- Purpose: Restore Variant stock after order item delete
CREATE TRIGGER oi_after_delete_restore_stock
AFTER DELETE ON Order_Item
FOR EACH ROW
BEGIN
    UPDATE Variant
    SET StockQuantity = StockQuantity + OLD.Quantity
    WHERE VariantID = OLD.VariantID;
END$$


-- Trigger: order_total_after_insert
-- Table: Order_Item
-- Purpose: Recalculate Customer_Order.TotalAmount after an item is inserted
CREATE TRIGGER order_total_after_insert
AFTER INSERT ON Order_Item
FOR EACH ROW
BEGIN
    UPDATE Customer_Order co
    SET co.TotalAmount = (
        SELECT IFNULL(SUM(SubTotal), 0) FROM Order_Item WHERE OrderID = NEW.OrderID
    )
    WHERE co.OrderID = NEW.OrderID;
END$$


-- Trigger: order_total_after_update
-- Table: Order_Item
-- Purpose: Recalculate Customer_Order.TotalAmount after an item is updated
CREATE TRIGGER order_total_after_update
AFTER UPDATE ON Order_Item
FOR EACH ROW
BEGIN
    UPDATE Customer_Order co
    SET co.TotalAmount = (
        SELECT IFNULL(SUM(SubTotal), 0) FROM Order_Item WHERE OrderID = NEW.OrderID
    )
    WHERE co.OrderID = NEW.OrderID;
END$$


-- Trigger: order_total_after_delete
-- Table: Order_Item
-- Purpose: Recalculate Customer_Order.TotalAmount after an item is deleted
CREATE TRIGGER order_total_after_delete
AFTER DELETE ON Order_Item
FOR EACH ROW
BEGIN
    UPDATE Customer_Order co
    SET co.TotalAmount = (
        SELECT IFNULL(SUM(SubTotal), 0) FROM Order_Item WHERE OrderID = OLD.OrderID
    )
    WHERE co.OrderID = OLD.OrderID;
END$$


-- Trigger: audit_totalamount_update
-- Table: Customer_Order
-- Purpose: Log TotalAmount changes to AuditLog
CREATE TRIGGER audit_totalamount_update
BEFORE UPDATE ON Customer_Order
FOR EACH ROW
BEGIN
    IF IFNULL(OLD.TotalAmount, 0) <> IFNULL(NEW.TotalAmount, 0) THEN
        INSERT INTO AuditLog (UserID, TableName, Column_Name, Action, OldValue, NewValue)
        VALUES (NEW.UserID, 'Customer_Order', 'TotalAmount', 'UPDATE', IFNULL(OLD.TotalAmount, 0), IFNULL(NEW.TotalAmount, 0));
    END IF;
END$$

DELIMITER ;
