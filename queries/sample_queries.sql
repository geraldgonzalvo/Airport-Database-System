-- Flight Operations Overview
-- Which flights are scheduled, operated by which airline and aircraft, and using which airports

SELECT
    f.flight_number,
    a.airline_name,
    ao.aiport_name AS origin_airport,
    ad.aiport_name AS destination_airport,
    ac.tail_number,
    fs.schedule_departure,
    fs.scheduled_arrival,
    st.status_name
FROM Flights f
INNER JOIN Airlines a
    ON f.airline_id = a.airline_id
INNER JOIN Airports ao
    ON f.origin_airport_id = ao.airport_id
INNER JOIN Airports ad
    ON f.destination_airport_id = ad.airport_id
INNER JOIN Flight_Schedule fs
    ON f.flight_id = fs.flight_id
INNER JOIN Aircraft ac
    ON fs.aircraft_id = ac.aircraft_id
INNER JOIN Flight_Status st
    ON fs.status_id = st.status_id
ORDER BY fs.schedule_departure;

-- Airline Flight Performance
-- What airlines operate the most flights

SELECT
    a.airline_name,
    COUNT(f.flight_id) AS total_flights
FROM Airlines a
INNER JOIN Flights f
    ON a.airline_id = f.airline_id
GROUP BY a.airline_id, a.airline_name
HAVING COUNT(f.flight_id) >= 10
ORDER BY total_flights DESC;

-- Flights With Above-Average Fare
-- Bookings that have a fare above the average fare for all flights

SELECT
    b.booking_id,
    p.first_name,
    p.last_name,
    b.flight_id,
    b.fare_amount
FROM Bookings b
INNER JOIN Passengers p
    ON b.passenger_id = p.passenger_id
WHERE b.fare_amount > (
    SELECT AVG(fare_amount)
    FROM Bookings
)
ORDER BY b.fare_amount DESC;

-- Flights That Experienced Delays
-- Scheduled flights that experienced delays

SELECT
    fs.schedule_id,
    f.flight_number,
    a.airline_name,
    fs.scheduled_departure
FROM Flight_Schedule fs
INNER JOIN Flights f
    ON fs.flight_id = f.flight_id
INNER JOIN Airlines a
    ON f.airline_id = a.airline_id
WHERE EXISTS (
    SELECT 1
    FROM Delays d
    WHERE d.schedule_id = fs.schedule_id
)
ORDER BY fs.scheduled_departure;

-- Most Used Runways
-- Runways that have been used the most for takeoffs and landings

SELECT
    r.runway_code,
    r.length_meters,
    COUNT(ro.operation_id) AS total_operations,
    SUM(
        CASE
            WHEN ro.operation_type = 'Takeoff' THEN 1
            ELSE 0
        END
    ) AS total_takeoffs,
    SUM(
        CASE
            WHEN ro.operation_type = 'Landing' THEN 1
            ELSE 0
        END
    ) AS total_landings
FROM Runways r
INNER JOIN Runway_Operations ro
    ON r.runway_id = ro.runway_id
GROUP BY
    r.runway_id,
    r.runway_code,
    r.length_meters
HAVING COUNT(ro.operation_id) > 5
ORDER BY total_operations DESC;

-- Cancellation Analysis
-- Airlines that have the highest number of flight cancellations

SELECT
    a.airline_name,
    COUNT(c.cancellation_id) AS total_cancellations,
    COUNT(DISTINCT fs.schedule_id) AS affected_schedules
FROM Airlines a
INNER JOIN Flights f
    ON a.airline_id = f.airline_id
INNER JOIN Flight_Schedule fs
    ON f.flight_id = fs.flight_id
INNER JOIN Cancellations c
    ON fs.schedule_id = c.schedule_id
GROUP BY a.airline_id, a.airline_name
HAVING COUNT(c.cancellation_id) >= 3
ORDER BY total_cancellations DESC;

-- Crew Workload Analysis
-- The employees who have been assigned to the most flights in a given period

SELECT
    e.employee_id,
    e.first_name,
    e.last_name,
    e.emp_position,
    COUNT(ca.schedule_id) AS assigned_flights
FROM Employees e
INNER JOIN Crew_Assignment ca
    ON e.employee_id = ca.employee_id
INNER JOIN Flight_Schedule fs
    ON ca.schedule_id = fs.schedule_id
GROUP BY
    e.employee_id,
    e.first_name,
    e.last_name,
    e.emp_position
HAVING COUNT(ca.schedule_id) >= 5
ORDER BY assigned_flights DESC;