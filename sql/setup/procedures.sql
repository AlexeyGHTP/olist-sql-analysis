-- Представления уже заполнены при создании. Обновляем их после изменения данных.
CREATE OR REPLACE PROCEDURE public.refresh_olist_reports()
LANGUAGE plpgsql
AS $$
BEGIN
    REFRESH MATERIALIZED VIEW CONCURRENTLY public.mv_cohort_retention;
    REFRESH MATERIALIZED VIEW CONCURRENTLY public.mv_revenue_anomalies;
    REFRESH MATERIALIZED VIEW CONCURRENTLY public.mv_delivery_score;
    REFRESH MATERIALIZED VIEW CONCURRENTLY public.mv_delivery_low_score_category;
    REFRESH MATERIALIZED VIEW CONCURRENTLY public.mv_abc_xyz;
    REFRESH MATERIALIZED VIEW CONCURRENTLY public.mv_product_pairs;
    REFRESH MATERIALIZED VIEW CONCURRENTLY public.mv_product_pairs_top_ten;
    REFRESH MATERIALIZED VIEW CONCURRENTLY public.mv_delivery_time_dest;
    REFRESH MATERIALIZED VIEW CONCURRENTLY public.mv_lorenz;
END;
$$;

-- Обе даты включены. В выручку входит только стоимость товаров.
CREATE OR REPLACE PROCEDURE public.sales_summary(
    IN p_start date,
    IN p_end date,
    INOUT order_count bigint DEFAULT NULL,
    INOUT revenue numeric DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_start IS NULL OR p_end IS NULL OR p_start > p_end THEN
        RAISE EXCEPTION 'Укажите обе даты. Начало периода должно быть не позже конца.'
            USING ERRCODE = '22023';
    END IF;

    -- В одном заказе может быть несколько товарных позиций.
    SELECT COUNT(DISTINCT o.order_id), COALESCE(SUM(i.price), 0)
    INTO order_count, revenue
    FROM public.orders o
    JOIN public.order_items i ON i.order_id = o.order_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
      AND o.order_purchase_timestamp >= p_start
      AND o.order_purchase_timestamp < p_end + 1;
END;
$$;
