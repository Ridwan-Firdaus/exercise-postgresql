DROP TABLE room;
DROP TABLE room_type;
DROP TABLE amenity;
DROP TABLE customer;
DROP TABLE reservation;
DROP TABLE reservation_room;
DROP TABLE payment;

-- Overview
-- PacHotel adalah sebuah hotel bintang 5 di Kota Yogyakarta yang menyediakan tiga pilihan kamar 
-- yaitu: Premier, Deluxe, dan Executive Room dengan berbagai pilihan jenis ranjang sesuai kebutuhan customer. 

-- Creating Table

CREATE TABLE room (
	room_id SERIAL PRIMARY KEY,
	room_type_id integer,
	room_floor integer,
	availability boolean DEFAULT TRUE
);

SELECT * FROM room;

CREATE TABLE room_type (
	room_type_id SERIAL PRIMARY KEY,
	name_type varchar(20) NOT NULL UNIQUE,
	max_occupacy integer,
	price numeric,
	description text
);

SELECT * FROM room_type;

CREATE TABLE amenity (
	amenity_id SERIAL PRIMARY KEY,
	room_type integer,
	bed_type varchar(20),
	size varchar(25),
	air_conditioner boolean DEFAULT TRUE,
	refrigerator boolean DEFAULT TRUE,
	microwave boolean DEFAULT TRUE,
	coffe_machine boolean DEFAULT TRUE,
	television boolean DEFAULT TRUE,
	jacuzzi boolean DEFAULT TRUE
);

SELECT * FROM amenity;

CREATE TABLE customer (
	customer_id SERIAL PRIMARY KEY,
	first_name varchar(100) NOT NULL,
	last_name varchar(100),
	email varchar(100) UNIQUE NOT NULL,
	phone varchar(100),
	UNIQUE(first_name, last_name)
);

SELECT * FROM customer;

CREATE TABLE reservation (
	reservation_id SERIAL PRIMARY KEY,
	customer_id integer,
	reservation_date timestamp,
	start_date timestamp,
	end_date timestamp,
	total_price numeric
);

SELECT * FROM reservation;

CREATE TABLE reservation_room (
	reservation_room_id SERIAL PRIMARY KEY,
	reservation_id integer NOT NULL,
	room_id integer NOT NULL,
	UNIQUE(reservation_id, room_id)
);

SELECT * FROM reservation_room;

CREATE TABLE payment (
	payment_id SERIAL PRIMARY KEY,
	reservation_id integer UNIQUE NOT NULL,
	provider varchar(100),
	account_number varchar(100),
	payment_status varchar(20),
	payment_date timestamp,
	expire_date timestamp
);

SELECT * FROM payment;

SELECT 
	table_name,
	column_name,
	data_type,
	is_nullable
FROM
	information_schema.columns
WHERE
	table_name = 'room' or
	table_name = 'room_type' or
	table_name = 'amenity' or
	table_name = 'customer' or
	table_name = 'reservation' or
	table_name = 'reservation_room' or
	table_name = 'payment'
ORDER BY table_name ;

-- Inserting Data

-- Cara 1 Database -> Table -> klik kanan -> Import/Export Data

-- Cara 2 Import Query
COPY room (room_id, room_type_id, room_floor, availability)
FROM 'C:\Users\RIDWAN\Downloads\pachotel-dummy-dataset\room-data.csv'
DELIMITER ','
CSV HEADER;

SELECT * FROM room;

COPY room_type (name_type, max_occupacy, price, description)
FROM 'C:\Users\RIDWAN\Downloads\pachotel-dummy-dataset\room_type-data.csv'
DELIMITER ','
CSV HEADER;

SELECT * FROM room_type;

COPY amenity (room_type, bed_type, size, air_conditioner, refrigerator, microwave, coffe_machine, television, jacuzzi)
FROM 'C:\Users\RIDWAN\Downloads\pachotel-dummy-dataset\amenity.csv'
DELIMITER ','
CSV HEADER;

SELECT * FROM amenity;

COPY customer (first_name, last_name, email, phone)
FROM 'C:\Users\RIDWAN\Downloads\pachotel-dummy-dataset\customer-pachotel-data.csv'
DELIMITER ','
CSV HEADER;

SELECT * FROM customer;

COPY reservation (reservation_id, customer_id, reservation_date, start_date, end_date, total_price)
FROM 'C:\Users\RIDWAN\Downloads\pachotel-dummy-dataset\reservation.csv'
DELIMITER ','
CSV HEADER;

SELECT * FROM reservation;

COPY reservation_room (reservation_id, room_id)
FROM 'C:\Users\RIDWAN\Downloads\pachotel-dummy-dataset\reservation_room.csv'
DELIMITER ','
CSV HEADER;

SELECT * FROM reservation_room;

COPY payment (payment_id, reservation_id, provider, account_number, payment_status, payment_date, expire_date)
FROM 'C:\Users\RIDWAN\Downloads\pachotel-dummy-dataset\payment.csv'
DELIMITER ','
CSV HEADER;

SELECT * FROM payment;

-- Cara 3 Import Manual
INSERT INTO room (room_id, room_type_id, room_floor, availability) 
VALUES 
(101, 1, 2, TRUE),
(102, 1, 2, TRUE),
(103, 1, 2, TRUE),
(104, 1, 2, FALSE),
(105, 1, 2, TRUE),
(106, 1, 2, TRUE),
(107, 1, 2, TRUE),
(108, 1, 2, TRUE),
(109, 1, 2, TRUE),
(110, 1, 2, TRUE),
(201, 1, 3, TRUE),
(202, 1, 3, FALSE),
(203, 1, 3, TRUE),
(204, 1, 3, TRUE),
(205, 1, 3, TRUE),
(206, 2, 3, TRUE),
(207, 2, 3, TRUE),
(208, 2, 3, TRUE),
(209, 2, 3, FALSE),
(210, 2, 3, TRUE)
;

SELECT * FROM room;

INSERT INTO room_type (name_type, max_occupacy, price, description)
VALUES
('Premier', 2, 720000, 'Premier Rooms include the amenities you will need for a comfortable stay, such as an LED TV with international and local channels, comfortable beds and pillows with 100% cotton bed sheets and duvet, individual room AC, and a soothing rain shower. Coffee & tea making facilities are provided, No charge to Minibar Service, Super fast WiFi internet access is available throughout the hotel for you to enjoy.'),
('Deluxe', 2, 987000, 'Deluxe Premier Room offering a city view has a larger living area fitted with a seating area and writing desk. The rooms are convenient for any discerning  traveller who desires sufficient space for doing business.'),
('Executive', 2, 1450000, 'Spacious room suite features a foyer leading to a sitting area furnished with a sofa, coffee table, and writing desk. From the windows, the guests has an option to enjoy view of calm city streets or relaxing swimming pool. The bathroom is completed with a walk-in closet and bathtub. The guests stay include complimentary high speed Wi-Fi')
;

SELECT * FROM room_type;

INSERT INTO amenity (room_type, bed_type, size, air_conditioner, refrigerator, microwave, coffe_machine, television, jacuzzi)
VALUES 
(1, 'Twin', '6x4 m', TRUE , TRUE, TRUE, FALSE, TRUE, FALSE),
(2, 'Queen', '7x4 m', TRUE , TRUE, TRUE, TRUE, TRUE, FALSE),
(3, 'King', '10x5 m', TRUE , TRUE, TRUE, TRUE, TRUE, TRUE)
;

SELECT * FROM amenity;

INSERT INTO customer (first_name, last_name, email, phone)
VALUES
('Budi', 'Gunawan', 'budi123@mail.com', '0812345678'),
('Amalia', 'Ayu Hidayah', 'amel.hidayah@mail.com', NULL),
('Ayu', 'Ningtias Putri', 'ayuputri@mail.com', '0822345678'),
('Muhammad Abdi', 'Najat', 'abdi98@yaho.com', '0819999678'),
('Rayhan', 'Malik Prakasa', 'malik234@mail.com', NULL),
('Shania', 'Maulidah Hasanah', 'shania.mh@mail.com', NULL)
;

SELECT * FROM customer;

INSERT INTO reservation (reservation_id, customer_id, reservation_date, start_date, end_date, total_price)
VALUES
(1400020317, 2, '2017-09-08 07:00:00+03', '2017-09-10 12:00:00+03', '2017-09-12 13:00:00+03', 1974000),
(1400051317, 3, '2017-10-10 09:00:00+03', '2017-10-22 12:00:00+03', '2017-10-24 13:00:00+03', 3948000),
(1400021317, 1, '2017-10-20 11:00:00+03', '2017-11-01 12:00:00+03', '2017-11-04 13:00:00+03', 2160000),
(1400051917, 5, '2017-11-07 13:00:00+03', '2017-11-17 12:00:00+03', '2017-11-18 13:00:00+03', 1440000)
;

SELECT * FROM reservation;

INSERT INTO reservation_room (reservation_id, room_id)
VALUES
(1400020317, 206),
(1400051317, 207),
(1400051317, 208),
(1400021317, 109),
(1400051917, 102),
(1400051917, 103)
;

SELECT * FROM reservation_room;

INSERT INTO payment (payment_id, reservation_id, provider, account_number, payment_status, payment_date, expire_date)
VALUES
(290807, 1400020317, 'BNI', '09085567', 'Success', '2017-09-08 12:00:00+03', '2017-09-09 12:00:00+03'),
(310107, 1400051317, 'BCA', '11276912987' , 'Success', '2017-10-10 12:00:00+03', '2017-10-11 12:00:00+03'),
(320207, 1400021317, 'BNI', '09085567', 'Success', '2017-10-20 12:00:00+03', '2017-10-21 12:00:00+03'),
(330307, 1400051917, 'BNI', '09085567', 'Failed', NULL, '2017-11-18 12:00:00+03')
;

SELECT * FROM payment;
