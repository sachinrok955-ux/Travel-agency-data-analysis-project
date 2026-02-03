-- Travel Agency Business Analysis Project

SELECT * FROM bookings;
SELECT * FROM payment_refund;
SELECT * FROM revenue_cost;

-- Reports & Data Analysis


-- Q.1 
--  Total Bookings Analysis
--  How many total bookings were made across different cities and travel types??

SELECT
    from_airport AS city,
    journey_type,
    COUNT(booking_id) AS total_bookings
FROM bookings
GROUP BY from_airport, journey_type
ORDER BY from_airport, journey_type;


-- -- Q.2
-- Total Revenue & Profitability
-- What is the total revenue generated, and how does selling price compare with cost price across cities?

SELECT
    b.from_airport AS city,
    round(SUM(r.selling_price),0) AS total_revenue,
    round(SUM(r.cost_price),0) AS total_cost,
    round(SUM(r.selling_price) - SUM(r.cost_price),0) as total_profit
FROM bookings as b
JOIN revenue_cost as r
    ON b.booking_id = r.booking_id
GROUP BY b.from_airport
ORDER BY total_revenue DESC;



-- Q.3
-- Customer Distribution
-- How many unique customers are there in each city?


Select from_airport as city,
   count(distinct buyer_id) as customer
from bookings
group by 1
order by 2 desc;


-- Q.4
-- Average Revenue per Customery
-- What is the average sales amount per customer in each city?


Select 
   from_airport as city,
   round(sum(selling_price)/count(distinct b.buyer_id),2) as average_sales_per_customer
from bookings as b
join revenue_cost as rc
on b.booking_id = rc.booking_id
where booking_status = 'confirmed'
group by 1
order by 2 desc;


-- -- Q.5
-- Journey Type Performance
-- Which journey types (One-way, Round-trip, International, Domestic) generate the highest revenue?


Select journey_type,
  ROUND(sum(selling_price),0) AS TOTAL_REVENUE
from bookings as b
join revenue_cost as rc
on b.booking_id = rc.booking_id
group by 1;


-- -- Q6
-- Top Routes & Airports
-- What are the most frequently booked routes (from_airport  to_airport)?

SELECT from_airport,
       to_airport,
       count(buyer_id)
  FROM BOOKINGS
  group by 1, 2
  order by 3 desc
  limit 10;


-- Q.7
-- *Payment Method Analysis
-- Which payment methods are most commonly used by customers?


select payment_method,
  count(pr.booking_id) as total_transaction,
  round(sum(selling_price),0) as total_revenue
from payments_refunds as pr
join revenue_cost as rc
on pr.booking_id = rc.booking_id
group by 1
order by 2 desc;



-- -- Q.8
-- Refund & Cancellation Analysis
-- What percentage of bookings are refunded or cancelled, and how much revenue is impacted?

SELECT
    COUNT(DISTINCT b.booking_id) AS total_bookings,

    COUNT(DISTINCT CASE
        WHEN b.booking_status = 'cancelled'
          OR pr.refund_status = 'yes'
        THEN b.booking_id
    END) AS refunded_or_cancelled_bookings,

    ROUND(
        COUNT(DISTINCT CASE
            WHEN b.booking_status = 'cancelled'
              OR pr.refund_status = 'yes'
            THEN b.booking_id
        END) * 100.0 / COUNT(DISTINCT b.booking_id),
        2
    ) AS refund_cancel_percentage,

    SUM(
        CASE
            WHEN b.booking_status = 'cancelled'
              OR pr.refund_status = 'yes'
            THEN COALESCE(pr.refund_amount, rc.selling_price)
            ELSE 0
        END
    ) AS revenue_impacted
FROM bookings as b
LEFT JOIN payments_refunds as pr
       ON b.booking_id = pr.booking_id
LEFT JOIN revenue_cost as rc
       ON b.booking_id = rc.booking_id;


-- Q.9
-- Monthly Booking & Revenue Growth
-- Calculate quartly growth in bookings and revenue.

SELECT
    DATE_TRUNC('quarter', b.booking_date)::date AS quarter,
    COUNT(DISTINCT b.booking_id) AS total_bookings,
    SUM(rc.selling_price) AS total_revenue
FROM bookings b
LEFT JOIN revenue_cost rc
    ON b.booking_id = rc.booking_id
WHERE LOWER(b.booking_status) <> 'failed'
GROUP BY 1
ORDER BY 1
LIMIT 4;



-- Q.10
-- Market Potential Analysis
-- Identify the top 3 cities based on: Total revenue, Total customers, Booking volume, Average sales per customer



WITH city_metrics AS (
    SELECT
        b.from_airport AS city,
        COUNT(DISTINCT b.booking_id) AS total_bookings,
        COUNT(DISTINCT b.buyer_id) AS total_customers,
        SUM(rc.selling_price) AS total_revenue,
        ROUND(
            SUM(rc.selling_price) / COUNT(DISTINCT b.buyer_id),
            2
        ) AS avg_sales_per_customer
    FROM bookings b
    LEFT JOIN revenue_cost rc
        ON b.booking_id = rc.booking_id
    WHERE LOWER(b.booking_status) <> 'failed'
    GROUP BY b.from_airport
)
SELECT
    city,
    total_revenue,
    total_customers,
    total_bookings,
    avg_sales_per_customer
FROM city_metrics
ORDER BY total_revenue DESC
LIMIT 3;

---Q.11. 
---**Seasonality & Demand Trend Analysis**  
---Which months experience the highest travel demand based on passenger volume?  

SELECT
    EXTRACT(YEAR FROM travel_date) AS year,
    TRIM(TO_CHAR(travel_date, 'Month')) AS month_name,
    EXTRACT(MONTH FROM travel_date) AS month_number,
    SUM(pax) AS total_passengers
FROM bookings
WHERE LOWER(booking_status) <> 'failed'
GROUP BY
    EXTRACT(YEAR FROM travel_date),
    TRIM(TO_CHAR(travel_date, 'Month')),
    EXTRACT(MONTH FROM travel_date)
ORDER BY total_passengers DESC;

---Q.12. 
---**Passenger Group Behavior & Cancellation Analysis**  
---How does booking frequency by passenger count (pax) compare between confirmed and cancelled bookings?

WITH pax_frequency AS (
    SELECT
        pax,
        COUNT(*) AS total_bookings
    FROM bookings
    WHERE LOWER(booking_status) <> 'failed'
    GROUP BY pax
),
cancelled_pax AS (
    SELECT
        pax,
        COUNT(*) AS cancelled_bookings
    FROM bookings
    WHERE LOWER(booking_status) = 'cancelled'
    GROUP BY pax
)
SELECT
    pf.pax,
    pf.total_bookings,
    COALESCE(cp.cancelled_bookings, 0) AS cancelled_bookings
FROM pax_frequency pf
LEFT JOIN cancelled_pax cp
    ON pf.pax = cp.pax
ORDER BY pf.total_bookings DESC;

/*
-- ## Recommendations
-- Based on the analysis, the top three cities for business focus or expansion are:

**City 1: Delhi**  
1. Highest total number of customers.
2. Strong revenue contribution across multiple journey types.
3. High repeat booking potential.

**City 2: Pune**  
1. Highest average revenue per customer.  
2. Strong presence of international travel bookings.  
3. Lower refund ratio compared to other metro cities.

**City 3: Jaipur**  
1. Consistent month-over-month growth.  
2. High usage of digital payment channels.  
3. Balanced mix of domestic and international travelers.



