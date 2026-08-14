CREATE TABLE Airlines (
	airline_id INT PRIMARY KEY,
	airline_code VARCHAR(10) NOT NULL,
	airline_name VARCHAR(100) NOT NULL,
	country VARCHAR(50) NOT NULL,
	headquarters VARCHAR(100) NOT NULL,
	contact_number VARCHAR(20) NOT NULL,
	email VARCHAR(100) NOT NULL,
	status VARCHAR(20) NOT NULL
);

CREATE TABLE Aircraft (
	aircraft_id INT PRIMARY KEY,
	tail_number VARCHAR(20) NOT NULL UNIQUE,
	airtype_id INT NOT NULL,
	airline_id INT NOT NULL,
	manufacture_year DATE NOT NULL,
	status VARCHAR(20) NOT NULL,
	last_maintenance_date DATE,
	CONSTRAINT fk_aircraft_type
		FOREIGN KEY (airtype_id) REFERENCES Aircraft_Type (airtype_id) 
		ON DELETE RESTRICT
		ON UPDATE CASCADE,
	CONSTRAINT fk_aircraft_airline
		FOREIGN KEY (airline_id) REFERENCES Airlines (airline_id)
		ON UPDATE CASCADE 
		ON DELETE RESTRICT
);

CREATE TABLE Aircraft_Type (
	airtype_id INT PRIMARY KEY,
	manufacturer VARCHAR(50) NOT NULL,
	model_name VARCHAR(50) NOT NULL,
	seat_capacity INT NOT NULL,
	cargo_capacity DECIMAL(10,2) NOT NULL,
	size_category VARCHAR(20) NOT NULL,
	max_range_km INT NOT NULL
);

CREATE TABLE Flights (
    flight_id SERIAL PRIMARY KEY,
    flight_number VARCHAR(15) NOT NULL UNIQUE,
    airline_id INT NOT NULL,
    origin_airport_id INT NOT NULL,
    destination_airport_id INT NOT NULL,
    flight_type VARCHAR(20) NOT NULL,
    service_type VARCHAR(20) NOT NULL,
    CONSTRAINT fk_flights_airline
        FOREIGN KEY (airline_id) REFERENCES Airlines(airline_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_flights_origin
        FOREIGN KEY (origin_airport_id) REFERENCES Airports(airport_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_flights_destination
        FOREIGN KEY (destination_airport_id) REFERENCES Airports(airport_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_flight_route 
        CHECK (origin_airport_id <> destination_airport_id)
);

CREATE TABLE Airports (
	airport_id INT PRIMARY KEY,
	airport_name VARCHAR(100) NOT NULL,
	city VARCHAR(50) NOT NULL,
	country VARCHAR(50) NOT NULL,
	timezone VARCHAR(50) NOT NULL
);

CREATE TABLE Flight_Status (
	status_id INT PRIMARY KEY,
	status_name VARCHAR(30) NOT NULL,
	description VARCHAR(255) NOT NULL
);

CREATE TABLE Flight_Schedule (
	schedule_id INT PRIMARY KEY,
	flight_id INT NOT NULL,
	aircraft_id INT NOT NULL,
	status_id INT NOT NULL,
	schedule_departure TIMESTAMP NOT NULL,
	actual_departure TIMESTAMP,
	scheduled_arrival TIMESTAMP NOT NULL,
	actual_arrival TIMESTAMP,
	departure_timezone VARCHAR(50),
	arrival_timezone VARCHAR(50),
	created_at TIMESTAMP,
	CONSTRAINT fk_schedule_flight
		FOREIGN KEY (flight_id) REFERENCES Flights (flight_id)
		ON UPDATE CASCADE
		ON DELETE RESTRICT,
	CONSTRAINT fk_schedule_aircraft
		FOREIGN KEY (aircraft_id) REFERENCES Aircraft (aircraft_id)
		ON UPDATE CASCADE 
		ON DELETE RESTRICT,
	CONSTRAINT fk_schedule_status
		FOREIGN KEY (status_id) REFERENCES Flight_Status (status_id)
		ON UPDATE CASCADE
		ON DELETE RESTRICT
);
	
CREATE TABLE Gates (
	gate_id INT PRIMARY KEY,
	gate_code VARCHAR(10) NOT NULL,
	terminal_code VARCHAR(10) NOT NULL,
	gate_status VARCHAR	(20) NOT NULL,
	capacity INT NOT NULL
);

CREATE TABLE Gate_Assignment (
    schedule_id INT,
    gate_id INT,
    assigned_time TIMESTAMP NOT NULL,
    released_time TIMESTAMP,
    
    -- Composite Primary Key
    CONSTRAINT pk_gate_assignment PRIMARY KEY (schedule_id, gate_id),
    
    -- Referential Integrity Constraints
    CONSTRAINT fk_gate_assignment_schedule 
        FOREIGN KEY (schedule_id) REFERENCES Flight_Schedule(schedule_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
        
    CONSTRAINT fk_gate_assignment_gate 
        FOREIGN KEY (gate_id) REFERENCES Gates(gate_id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE
);

CREATE TABLE Runways (
	runway_id INT PRIMARY KEY,
	runway_code VARCHAR(10) NOT NULL,
	runway_status VARCHAR(20) NOT NULL,
	length_meters INT NOT NULL,
	max_aircraft_size VARCHAR(20) NOT NULL
);

CREATE TABLE Runway_Operations (
	operation_id INT PRIMARY KEY,
	schedule_id INT NOT NULL,
	runway_id INT NOT NULL,
	operation_type VARCHAR(20) NOT NULL,
	operation_time TIMESTAMP NOT NULL,
	
	CONSTRAINT fk_operation_schedule
		FOREIGN KEY (schedule_id) REFERENCES Flight_Schedule (schedule_id)
		ON UPDATE CASCADE 
		ON DELETE RESTRICT,

	CONSTRAINT fk_operation_runway
		FOREIGN KEY (runway_id) REFERENCES Runways (runway_id)
		ON UPDATE CASCADE
		ON DELETE RESTRICT
);

CREATE TABLE Fueling (
	fueling_id INT PRIMARY KEY,
	schedule_id INT NOT NULL,
	fuel_quantity_liters DECIMAL(10,2) NOT NULL,
	fuel_truck_id VARCHAR(20) NOT NULL,
	start_time TIMESTAMP NOT NULL,
	end_time TIMESTAMP,
	operator_name VARCHAR(100),

	CONSTRAINT fk_fueling_schedule
		FOREIGN KEY (schedule_id) REFERENCES Flight_Schedule (schedule_id)
		ON UPDATE CASCADE
		ON DELETE RESTRICT
);

CREATE TABLE Ground_Operations (
	ground_operation_id INT PRIMARY KEY,
	schedule_id INT NOT NULL,
	operation_type VARCHAR(50) NOT NULL,
	start_time TIMESTAMP NOT NULL,
	end_time TIMESTAMP,
	status VARCHAR(20),

	CONSTRAINT fk_ground_schedule 
		FOREIGN KEY (schedule_id) REFERENCES Flight_Schedule (schedule_id)
		ON UPDATE CASCADE 
		ON DELETE RESTRICT
);

CREATE TABLE Delay_Types (
	delay_type_id INT PRIMARY KEY,
	delay_name VARCHAR(50) NOT NULL,
	description VARCHAR(255) NOT NULL
);

CREATE TABLE Delays (
	delay_id INT PRIMARY KEY,
	schedule_id INT NOT NULL,
	delay_type_id INT NOT NULL,
	delay_minutes INT NOT NULL,
	remarks VARCHAR(255) 
);

CREATE TABLE Crew_Assignment (
	schedule_id INT NOT NULL,
	employee_id INT NOT NULL,
	crew_role VARCHAR(50),

	CONSTRAINT pk_crew_assignment PRIMARY KEY (schedule_id, employee_id),

	CONSTRAINT fk_crew_schedule 
		FOREIGN KEY (schedule_id) REFERENCES Flight_Schedule (schedule_id)
		ON UPDATE CASCADE
		ON DELETE CASCADE,

	CONSTRAINT fk_crew_employee
		FOREIGN KEY (employee_id) REFERENCES Employees (employee_id)
		ON UPDATE CASCADE
		ON DELETE CASCADE
);

CREATE TABLE Employees (
	employee_id INT PRIMARY KEY,
	first_name VARCHAR(50) NOT NULL,
	last_name VARCHAR(50) NOT NULL,
	emp_position VARCHAR(50) NOT NULL,
	license_no VARCHAR(30) NOT NULL,
	phone_no VARCHAR(20) NOT NULL,
	emp_email VARCHAR(100) NOT NULL,
	hire_date DATE NOT NULL,
	emp_status VARCHAR(20) NOT NULL
);

CREATE TABLE Cancellations (
	cancellation_id INT PRIMARY KEY,
	schedule_id INT NOT NULL,
	cancel_reason VARCHAR(255) NOT NULL,
	date_cancelled DATE NOT NULL,
	approved_by VARCHAR(100) NOT NULL,

	CONSTRAINT fk_cancel_schedule 
		FOREIGN KEY (schedule_id) REFERENCES Flight_Schedule (schedule_id) 
		ON UPDATE CASCADE
		ON DELETE RESTRICT
);

CREATE TABLE Transport_Bus (
	bus_id INT PRIMARY KEY,
	bus_plate_no VARCHAR(20) NOT NULL,
	bus_capacity INT NOT NULL,
	bus_status VARCHAR(20)
);

CREATE TABLE Bus_Assignment (
	schedule_id INT NOT NULL,
	bus_id INT NOT NULL,
	transport_time TIMESTAMP NOT NULL,
	route_description VARCHAR(255),

	CONSTRAINT pk_bus_assignment PRIMARY KEY (schedule_id, bus_id),

	CONSTRAINT fk_bus_schedule 
		FOREIGN KEY (schedule_id) REFERENCES Flight_Schedule (schedule_id)
		ON UPDATE CASCADE
		ON DELETE CASCADE,

	CONSTRAINT fk_bus_transport
		FOREIGN KEY (bus_id) REFERENCES Transport_Bus (bus_id)
		ON UPDATE CASCADE
		ON DELETE CASCADE
);

CREATE TABLE Passengers (
	passenger_id INT PRIMARY KEY,
	passport_no VARCHAR(20) NOT NULL,
	first_name VARCHAR(50) NOT NULL,
	last_name VARCHAR(50) NOT NULL,
	gender CHAR(1) NOT NULL,
	age INT NOT NULL,
	nationality VARCHAR(50) NOT NULL,
	phone_no VARCHAR(20) NOT NULL,
	email VARCHAR(100) NOT NULL
);

CREATE TABLE Bookings (
	booking_id INT PRIMARY KEY,
	passenger_id INT NOT NULL,
	flight_id INT NOT NULL,
	booking_date TIMESTAMP NOT NULL,
	booking_status VARCHAR(20) NOT NULL,
	fare_amount DECIMAL(10,2) NOT NULL,

	CONSTRAINT fk_booking_passengers
		FOREIGN KEY (passenger_id) REFERENCES Passengers (passenger_id)
		ON UPDATE CASCADE 
		ON DELETE RESTRICT,

	CONSTRAINT fk_booking_flights 
		FOREIGN KEY (flight_id) REFERENCES Flights (flight_id)
		ON UPDATE CASCADE
		ON DELETE RESTRICT
);

CREATE TABLE Baggage (
	bag_id INT PRIMARY KEY,
	passenger_id INT NOT NULL,
	booking_id INT NOT NULL,
	tag_number VARCHAR(30) NOT NULL,
	weight DECIMAL(5,2) NOT NULL,
	bag_status VARCHAR(20) NOT NULL,

	CONSTRAINT fk_baggage_passenger 
		FOREIGN KEY (passenger_id) REFERENCES Passengers (passenger_id)
		ON UPDATE CASCADE 
		ON DELETE RESTRICT,

	CONSTRAINT fk_baggage_booking 
		FOREIGN KEY (booking_id) REFERENCES Bookings (booking_id) 
		ON UPDATE CASCADE
		ON DELETE RESTRICT
);

CREATE TABLE Maintenance (
	maintenance_id INT PRIMARY KEY,
	aircraft_id INT NOT NULL,
	maintenance_type VARCHAR(50) NOT NULL,
	start_date TIMESTAMP NOT NULL,
	end_date TIMESTAMP,
	maintenance_status VARCHAR(20) NOT NULL,
	main_remarks VARCHAR(255) NOT NULL,

	CONSTRAINT fk_maintenance_aircraft 
		FOREIGN KEY (aircraft_id) REFERENCES Aircraft (aircraft_id)
		ON UPDATE CASCADE
		ON DELETE RESTRICT
);
