SELECT 
    o.order_id,
    o.order_purchase_timestamp,
    
    COALESCE(t.product_category_name_english, p.product_category_name) as product_category,
    p.product_weight_g,
    oi.freight_value,
    
    -- Location Info
    c.customer_state,
    s.seller_state,
    
    -- Calculate "Days to Delivery" (Actual)
    ROUND(julianday(o.order_delivered_customer_date) - julianday(o.order_purchase_timestamp), 2) as actual_shipping_days,

    -- Calculate "Days Estimated" (Promised)
    ROUND(julianday(o.order_estimated_delivery_date) - julianday(o.order_purchase_timestamp), 2) as estimated_shipping_days,

    -- Target Variable: 1 if Late, 0 if On Time
    CASE 
        WHEN julianday(o.order_estimated_delivery_date) < julianday(o.order_delivered_customer_date) THEN 1 
        ELSE 0 
    END as is_late

FROM olist_orders_dataset o
JOIN olist_order_items_dataset oi ON o.order_id = oi.order_id
JOIN olist_products_dataset p ON oi.product_id = p.product_id
JOIN olist_sellers_dataset s ON oi.seller_id = s.seller_id
JOIN olist_customers_dataset c ON o.customer_id = c.customer_id
LEFT JOIN product_category_name_translation t ON p.product_category_name = t.product_category_name
WHERE 
    o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL;