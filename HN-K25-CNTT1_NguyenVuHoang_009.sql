DROP DATABASE IF EXISTS hackathon;
CREATE DATABASE hackathon;
USE hackathon;
-- TẠO BẢNG

-- BẢNG Passengers
CREATE TABLE Passengers (
	passenger_id VARCHAR(5) PRIMARY KEY NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15) NOT NULL UNIQUE
);

-- BẢNG Airlines
CREATE TABLE Airlines (
	airline_id VARCHAR(5) PRIMARY KEY NOT NULL,
    airline_name VARCHAR(100) NOT NULL UNIQUE
);

-- BẢNG Flights
CREATE TABLE Flights (
	flight_id VARCHAR(5) PRIMARY KEY NOT NULL,
    route_name VARCHAR(100) NOT NULL UNIQUE,
    airline_id VARCHAR(5) NOT NULL ,
    ticket_price DECIMAL(10,2) NOT NULL,
    available_seats INT NOT NULL,
    FOREIGN KEY (airline_id) REFERENCES Airlines(airline_id) ON DELETE CASCADE
);

-- BẢNG Bookings
CREATE TABLE Bookings (
	booking_id INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    passenger_id VARCHAR(5) NOT NULL,
    flight_id VARCHAR(5) NOT NULL ,
	status ENUM('Booked', 'Boarded', 'Cancelled') NOT NULL,
    booking_date DATE NOT NULL,
    FOREIGN KEY (passenger_id) REFERENCES Passengers(passenger_id),
    FOREIGN KEY (flight_id) REFERENCES Flights(flight_id)
);

-- THÊM DỮ LIỆU VÀO BẢNG
-- Passengers
INSERT INTO Passengers VALUES
('P01','Trần Văn Bình','binh.tv@gmail.com','0981111111'),
('P02','Lê Thị Hoa','hoa.lt@gmail.com','0982222222'),
('P03','Nguyễn Trọng Tuấn','tuan.nt@gmail.com','0983333333'),
('P04','Hoàng Minh Châu','chau.hm@gmail.com','0984444444'),
('P05','Đinh Kiều Oanh','oanh.dk@gmail.com','0985555555');


-- Airlines
INSERT INTO Airlines VALUES
('A01','Vietnam Airlines'),
('A02','VietJet Air'),
('A03','Bamboo Airways'),
('A04','Pacific Airlines');

-- Flights
INSERT INTO Flights VALUES
('F01','HN-HCM','A01','2500000.00','50'),
('F02','HN-DN','A01','1500000.00','30'),
('F03','HCM-DN','A02','1200000.00','40'),
('F04','HN-PQ','A03','3000000.00','20'),
('F05','HCM-DL','A04','1000000.00','15');

-- Bookings
INSERT INTO Bookings (passenger_id,flight_id,status,booking_date)
VALUES
('P01','F01','Booked','2025-10-01'),
('P02','F03','Boarded','2025-10-02'),
('P01','F02','Boarded','2025-10-03'),
('P04','F05','Cancelled','2025-10-04'),
('P05','F01','Booked','2025-10-05');

SELECT * FROM Passengers;
SELECT * FROM Flights ;
SELECT * FROM Bookings;

-- 3. Chuyến bay 'HN-PQ' vừa được tăng cường tàu bay lớn hơn 
-- hãy tăng available_seats thêm 10 ghế và tăng ticket_price lên 5%.
UPDATE Flights
SET available_seats = available_seats + 10,
	ticket_price = ticket_price * 1.05
WHERE route_name = 'HN-PQ';

-- 4.Cập nhật số điện thoại của hành khách có passenger_id = 'P03' thành '0999999999'
UPDATE Passengers
SET phone = '0999999999'
WHERE passenger_id = 'P03';

-- 5. Xóa tất cả các bản ghi đặt vé trong bảng Bookings có trạng thái là 'Cancelled' 
-- và được đặt trước ngày '2025-10-03'.
DELETE FROM Bookings
WHERE status ='Cancelled'
AND booking_date < '2025-10-03';

-- PHẦN II:
-- 6. Liệt kê các chuyến bay gồm flight_id, route_name, ticket_price có
--  giá vé từ 1,200,000 đến 2,500,000 và đang có available_seats > 0. 
SELECT flight_id, route_name, ticket_price 
FROM Flights 
WHERE ticket_price BETWEEN 1200000 AND 2500000
AND available_seats > 0;

-- 7.Lấy thông tin full_name, email của những hành khách có họ là 'Trần'
SELECT full_name, email
FROM Passengers 
WHERE full_Name LIKE 'Tran%';

-- 8.Hiển thị danh sách các vé đã đặt gồm booking_id, passenger_id, booking_date.
--  Sắp xếp theo bookingdate giảm dần
SELECT booking_id, passenger_id, booking_date 
FROM Bookings
ORDER BY booking_date DESC;

-- 9.Lấy ra 3 chuyến bay có giá vé (ticket_price) đắt nhất trong hệ thống
SELECT * FROM Flights
ORDER BY ticket_price DESC
LIMIT 3;

-- 10. Hiển thị danh sách route_name, available_seats từ bảng Flights,
-- bỏ qua 2 chuyến bay đầu tiên và lấy 2 chuyến bay tiếp theo (Phân trang).
SELECT route_name, available_seats
FROM Flights 
LIMIT 2 OFFSET 2;

-- PHẦN III:
-- 11.Hiển thị danh sách gồm: booking_id, full_name (của hành khách), route_name (của chuyến bay) và booking_date.
-- Chỉ lấy những vé đang có trạng thái 'Booked'.
SELECT 
    b.booking_id, 
    p.full_name AS passenger_name, 
    f.route_name AS flight_name, 
    b.booking_date
FROM Bookings b
JOIN Passengers p ON b.passenger_id = p.passenger_id
JOIN Flights f ON b.flight_id = f.flight_id
WHERE b.status = 'Booked';


-- 12. Liệt kê tất cả các Hãng hàng không (Airlines) và tên chặng bay (route_name) thuộc hãng đó. 
-- Hiển thị cả những hãng chưa có chuyến bay nào khai thác.
SELECT 
    a.airline_name, 
    f.route_name
FROM Airlines a
LEFT JOIN Flights f ON a.airline_id = f.airline_id;


-- 13. Tính tổng số lượt đặt vé theo từng trạng thái (status). Kết quả gồm hai cột: status và Total_Bookings.
SELECT 
    status, 
    COUNT(*) AS tong_ve
FROM Bookings
GROUP BY status;


-- 14. Thống kê số lượng vé mà mỗi hành khách đã đặt. Chỉ hiển thị tên hành khách (full_name) có từ 2 lượt đặt vé trở lên.
SELECT 
    p.full_name, 
    COUNT(b.booking_id) AS tong_ve
FROM Passengers p
JOIN Bookings b ON p.passenger_id = b.passenger_id
GROUP BY p.passenger_id, p.full_name
HAVING COUNT(b.booking_id) >= 2;


-- 15. Lấy thông tin chi tiết các chuyến bay (flight_id, route_name, ticket_price) có giá vé nhỏ hơn giá vé trung bình của tất cả các chuyến bay.
SELECT 
    flight_id, 
    route_name, 
    ticket_price
FROM Flights
WHERE ticket_price < (
    SELECT AVG(ticket_price) FROM Flights
);

-- 16. Hiển thị full_name và phone của những hành khách đã từng đặt vé cho chuyến bay có tên chặng là 'HN-HCM'.






