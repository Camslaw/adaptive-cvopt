-- keep planner stats fresh
ANALYZE trips;

-- exact AVG(total amount) by payment type
CREATE OR REPLACE VIEW exact_avg_by_payment AS
SELECT payment_type, AVG(total_amount) AS exact_avg
FROM trips
GROUP BY payment_type;

-- exact SUM(fare amount) by passenger count
CREATE OR REPLACE VIEW exact_sum_by_passenger AS
SELECT passenger_count, SUM(fare_amount) AS exact_sum
FROM trips
GROUP BY passenger_count;

-- exact AVG by payment type
SELECT payment_type, exact_avg
FROM exact_avg_by_payment
ORDER BY payment_type;

-- exact SUM by passenger count
SELECT passenger_count, exact_sum
FROM exact_sum_by_passenger
ORDER BY passenger_count;
