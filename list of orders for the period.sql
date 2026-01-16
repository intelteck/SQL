--list of orders for the period and count delivery_days !  
SELECT 
    p.ID AS order_id,
	DATE_FORMAT(p.post_date, '%d-%m-%Y') AS order_date,
	
    -- Customer
    MAX(CASE WHEN pm.meta_key = '_billing_first_name' THEN pm.meta_value END) AS first_name,
    MAX(CASE WHEN pm.meta_key = '_billing_last_name' THEN pm.meta_value END) AS last_name,
    MAX(CASE WHEN pm.meta_key = '_billing_email' THEN pm.meta_value END) AS email,

    -- Total order amount
    MAX(CASE WHEN pm.meta_key = '_order_total' THEN pm.meta_value END) AS order_total,

    -- Total quantity
    (
        SELECT SUM(meta_qty.meta_value)
        FROM wpum_woocommerce_order_itemmeta meta_qty
        INNER JOIN wpum_woocommerce_order_items items
            ON items.order_item_id = meta_qty.order_item_id
        WHERE items.order_id = p.ID
          AND meta_qty.meta_key = '_qty'
    ) AS total_qty,

    -- Dates by status (dd-mm-yy)
    CASE WHEN p.post_status = 'wc-on-hold' THEN DATE_FORMAT(p.post_date,'%d-%m-%Y') ELSE NULL END AS on_hold_date,
    CASE WHEN p.post_status = 'wc-processing' THEN DATE_FORMAT(p.post_date,'%d-%m-%Y') ELSE NULL END AS processing_date,
    MAX(CASE WHEN pm.meta_key = '_completed_date' THEN DATE_FORMAT(pm.meta_value,'%d-%m-%Y') ELSE NULL END) AS delivered_date,

    -- Delivery days = difference between start date (on-hold or processing) and delivered date
    CASE 
        WHEN MAX(CASE WHEN pm.meta_key = '_completed_date' THEN pm.meta_value END) IS NOT NULL THEN
            DATEDIFF(
                MAX(CASE WHEN pm.meta_key = '_completed_date' THEN pm.meta_value END),
                p.post_date
            )
        ELSE NULL
    END AS delivery_days,

    -- Order status
    p.post_status AS order_status

FROM wpum_posts p
LEFT JOIN wpum_postmeta pm ON pm.post_id = p.ID

WHERE p.post_type = 'shop_order'
  AND p.post_status IN ('wc-on-hold','wc-processing','wc-completed','wc-delivered')
  AND p.post_date BETWEEN '2024-01-01' AND '2025-12-31'

GROUP BY p.ID
ORDER BY p.post_date ASC;
------------------------------------------------------------------------------------------------------------------------------
