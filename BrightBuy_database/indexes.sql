-- BrightBuy Database Indexes
-- This file contains all recommended indexes for performance optimization
-- Compatible with existing schema.sql and dml.sql files

USE BrightBuy;

-- =============================================================================
-- PHASE 1: CRITICAL PERFORMANCE INDEXES
-- =============================================================================

-- Product Table Indexes
-- Composite index for product filtering and search
CREATE INDEX idx_product_availability_category ON Product(Availability, CategoryID);

-- Text search indexes for product search functionality
CREATE INDEX idx_product_name ON Product(ProductName);
CREATE INDEX idx_product_brand ON Product(Brand);
CREATE INDEX idx_product_sku ON Product(SKU);

-- Full-text search index for advanced search capabilities
-- Note: Full-text indexes require MyISAM or InnoDB with specific configuration
-- This may need to be adjusted based on your MySQL version and storage engine
CREATE FULLTEXT INDEX idx_product_search ON Product(ProductName, Brand, Description, SKU);

-- User Table Indexes
-- Email index (already has UNIQUE constraint, but explicit index for performance)
CREATE INDEX idx_user_email ON User(Email);

-- Active user filtering
CREATE INDEX idx_user_active ON User(isActive);

-- Role-based queries
CREATE INDEX idx_user_role ON User(Role);

-- Composite index for user management queries
CREATE INDEX idx_user_active_role ON User(isActive, Role);

-- Order Table Indexes
-- User order history queries
CREATE INDEX idx_order_user_date ON Customer_Order(UserID, OrderDate DESC);

-- Order status filtering
CREATE INDEX idx_order_status ON Customer_Order(Status);

-- Composite index for staff order management
CREATE INDEX idx_order_status_date ON Customer_Order(Status, OrderDate DESC);

-- Order total for reporting
CREATE INDEX idx_order_total ON Customer_Order(TotalAmount);

-- =============================================================================
-- PHASE 2: IMPORTANT PERFORMANCE INDEXES
-- =============================================================================

-- Variant Table Indexes
-- Product variant lookups
CREATE INDEX idx_variant_product ON Variant(ProductID);

-- Stock management queries
CREATE INDEX idx_variant_stock ON Variant(StockQuantity);

-- Status filtering
CREATE INDEX idx_variant_status ON Variant(Status);

-- Composite index for inventory management
CREATE INDEX idx_variant_product_status ON Variant(ProductID, Status);

-- Cart Management Indexes
-- User cart queries
CREATE INDEX idx_cart_user_status ON Cart(UserID, Status);

-- Cart item lookups
CREATE INDEX idx_cart_item_cart ON Cart_Item(CartID);

-- Variant cart queries
CREATE INDEX idx_cart_item_variant ON Cart_Item(VariantID);

-- Order Item Indexes
-- Order item lookups
CREATE INDEX idx_order_item_order ON Order_Item(OrderID);

-- Variant order history
CREATE INDEX idx_order_item_variant ON Order_Item(VariantID);

-- =============================================================================
-- PHASE 3: ADMINISTRATIVE PERFORMANCE INDEXES
-- =============================================================================

-- Audit and Logging Indexes
-- Audit log queries
CREATE INDEX idx_audit_user ON AuditLog(UserID);
CREATE INDEX idx_audit_table ON AuditLog(TableName);
CREATE INDEX idx_audit_date ON AuditLog(CreatedAt);

-- Report queries
CREATE INDEX idx_report_type ON Report(Report_Type);
CREATE INDEX idx_report_date ON Report(GeneratedAt);

-- Transaction and Delivery Indexes
-- Transaction queries
CREATE INDEX idx_transaction_order ON Transaction(OrderID);
CREATE INDEX idx_transaction_status ON Transaction(Status);
CREATE INDEX idx_transaction_date ON Transaction(Transaction_Date);

-- Delivery queries
CREATE INDEX idx_delivery_order ON Delivery(Order_ID);
CREATE INDEX idx_delivery_status ON Delivery(Status);

-- =============================================================================
-- ADDITIONAL OPTIMIZATION INDEXES
-- =============================================================================

-- Category Table Indexes (for hierarchical queries)
CREATE INDEX idx_category_parent ON Category(ParentCategoryID);

-- Cart Item timestamps for sorting
CREATE INDEX idx_cart_item_added ON Cart_Item(AddedAt);
CREATE INDEX idx_cart_item_updated ON Cart_Item(UpdatedAt);

-- Variant price range queries
CREATE INDEX idx_variant_price ON Variant(Variant_Price);

-- User creation date for reporting
CREATE INDEX idx_user_created ON User(CreatedAt);

-- Order special instructions for search
CREATE INDEX idx_order_instructions ON Customer_Order(Special_Instructions(50));

-- =============================================================================
-- INDEX VERIFICATION QUERIES
-- =============================================================================

-- Uncomment these queries to verify index creation
-- SELECT 
--     TABLE_NAME,
--     INDEX_NAME,
--     COLUMN_NAME,
--     SEQ_IN_INDEX,
--     CARDINALITY
-- FROM information_schema.STATISTICS 
-- WHERE TABLE_SCHEMA = 'BrightBuy'
-- ORDER BY TABLE_NAME, INDEX_NAME, SEQ_IN_INDEX;

-- =============================================================================
-- NOTES
-- =============================================================================

-- 1. Full-text search index may require MyISAM storage engine or specific MySQL configuration
-- 2. Some indexes may need adjustment based on actual query patterns
-- 3. Monitor index usage with SHOW INDEX FROM table_name;
-- 4. Consider dropping unused indexes to save space
-- 5. Index creation may take time on large datasets - run during maintenance windows
