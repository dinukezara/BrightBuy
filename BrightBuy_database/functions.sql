DELIMITER $$

-- Function: get_estimated_delivery
-- Purpose: Estimate delivery days based on city type and variant stock
CREATE FUNCTION get_estimated_delivery(
    variant_id INT,
    city_type VARCHAR(20)
)
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE delivery_days INT;
    DECLARE stock_qty INT;

    -- Base delivery days based on city (treat NULL as 'Other')
    IF city_type = 'Main' THEN
        SET delivery_days = 5;
    ELSE
        SET delivery_days = 7;
    END IF;

    -- Check variant availability
    SELECT StockQuantity INTO stock_qty 
    FROM Variant 
    WHERE VariantID = variant_id;

    SET stock_qty = IFNULL(stock_qty, 0);

    IF stock_qty <= 0 THEN
        SET delivery_days = delivery_days + 3;
    END IF;

    RETURN delivery_days;
END$$


-- Function: calculate_item_total
-- Purpose: Calculate total price for an order item with NULL safety
CREATE FUNCTION calculate_item_total(
    quantity INT,
    variant_price DECIMAL(10,2)
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    RETURN COALESCE(quantity, 0) * COALESCE(variant_price, 0);
END$$


-- Function: is_variant_available
-- Purpose: Check stock availability for a variant (true if stock > 0)
CREATE FUNCTION is_variant_available(
    variant_id INT
)
RETURNS BOOLEAN
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE qty INT;

    SELECT StockQuantity 
    INTO qty 
    FROM Variant 
    WHERE VariantID = variant_id;

    RETURN IFNULL(qty, 0) > 0;
END$$


-- Function: get_category_orders
-- Purpose: Category-wise count of order items
CREATE FUNCTION get_category_orders(
    cat_id INT
)
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE total INT;

    IF cat_id IS NULL THEN
        RETURN 0;
    END IF;

    SELECT COUNT(*) 
    INTO total
    FROM Order_Item oi
    JOIN Variant v ON oi.VariantID = v.VariantID
    JOIN Product p ON v.ProductID = p.ProductID
    WHERE p.CategoryID = cat_id;

    RETURN IFNULL(total, 0);
END$$


-- Procedure: sp_get_quarterly_sales_report
-- Purpose: Output total sales and orders per quarter for the input year
CREATE PROCEDURE sp_get_quarterly_sales_report(
    IN year_input INT
)
BEGIN
    SELECT 
        CONCAT('Q', QUARTER(OrderDate)) AS QuarterName,
        IFNULL(SUM(TotalAmount), 0) AS TotalSales,
        COUNT(OrderID) AS TotalOrders
    FROM Customer_Order
    WHERE YEAR(OrderDate) = year_input
    GROUP BY QUARTER(OrderDate)
    ORDER BY QUARTER(OrderDate);
END$$


-- Function: get_top_selling_product
-- Purpose: Return top selling product name between two dates
CREATE FUNCTION get_top_selling_product(
    start_date DATE,
    end_date DATE
)
RETURNS VARCHAR(255)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE top_product VARCHAR(255);

    SELECT p.ProductName
    INTO top_product
    FROM Customer_Order o
    JOIN Order_Item oi ON o.OrderID = oi.OrderID
    JOIN Variant v ON oi.VariantID = v.VariantID
    JOIN Product p ON v.ProductID = p.ProductID
    WHERE o.OrderDate BETWEEN start_date AND end_date
    GROUP BY p.ProductID, p.ProductName
    ORDER BY SUM(oi.Quantity) DESC
    LIMIT 1;

    RETURN IFNULL(top_product, '');
END$$


-- Function: get_customer_total_spent
-- Purpose: Total amount spent by a given user across orders
CREATE FUNCTION get_customer_total_spent(customer_id INT)
RETURNS DECIMAL(10,2)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE total DECIMAL(10,2);

    IF customer_id IS NULL THEN
        RETURN 0.00;
    END IF;

    SELECT IFNULL(SUM(TotalAmount), 0)
    INTO total
    FROM Customer_Order
    WHERE UserID = customer_id;

    RETURN IFNULL(total, 0);
END$$


DELIMITER ;
