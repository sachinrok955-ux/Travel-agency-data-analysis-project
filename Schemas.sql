-- Travel Agency Business Analysis Project

-- Import Rules
-- 1st import to bookings
-- 2nd import to revenue_cost
-- 3rd import to payment_refunds


CREATE TABLE bookings (
    booking_id        INT PRIMARY KEY,
    buyer_id          INT,
    supplier_id       INT,
    from_airport      VARCHAR(10),
    to_airport        VARCHAR(10),
    journey_type      VARCHAR(30),     
    pax               INT,
    booking_date      DATE,
    travel_date       DATE,
    booking_status    VARCHAR(20),   
    channel_of_booking VARCHAR(30)    
);


CREATE TABLE revenue_cost (
    booking_id     INT PRIMARY KEY,
    buyer_id       INT,
	cost_price     DECIMAL(10,2),
    markup         DECIMAL(10,2),
    selling_price  DECIMAL(10,2),
    cashback       DECIMAL(10,2),
    coupon_redeem  DECIMAL(10,2)
);


CREATE TABLE payments_refunds (
    booking_id     INT PRIMARY KEY,
    payment_method VARCHAR(30),     
    refund_status  VARCHAR(10),     
    refund_amount  DECIMAL(10,2)
);

-- END of SCHEMAS



