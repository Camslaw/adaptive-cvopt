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
