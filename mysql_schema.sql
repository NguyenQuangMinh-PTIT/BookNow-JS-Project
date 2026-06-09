-- ============================================================
-- HOTEL MANAGEMENT SYSTEM - SQLITE SCHEMA
-- Chỉ cần Node.js, KHÔNG cần MySQL Server / Workbench
-- Phiên bản chứa tối thiểu 15 dòng dữ liệu mẫu cho MỖI BẢNG
-- ============================================================

-- 1. BẢNG HOTELS
CREATE TABLE IF NOT EXISTS Hotels (
    HotelID       INTEGER      PRIMARY KEY AUTOINCREMENT,
    HotelName     TEXT         NOT NULL,
    StarRating    INTEGER      NULL,
    CheckInTime   TEXT         NOT NULL DEFAULT '14:00',
    CheckOutTime  TEXT         NOT NULL DEFAULT '12:00',
    Address       TEXT         NOT NULL,
    City          TEXT         NOT NULL,
    District      TEXT         NOT NULL,
    Country       TEXT         NOT NULL DEFAULT 'Vietnam',
    Latitude      REAL         NULL,
    Longitude     REAL         NULL,
    Description   TEXT         NULL,
    Policy        TEXT         NULL,
    CreatedAt     TEXT         NOT NULL DEFAULT (datetime('now','localtime'))
);

-- 2. BẢNG ROOM_TYPES
CREATE TABLE IF NOT EXISTS RoomTypes (
    RoomTypeID  INTEGER      PRIMARY KEY AUTOINCREMENT,
    HotelID     INTEGER      NOT NULL,
    TypeName    TEXT         NOT NULL,
    BedType     TEXT         NULL,
    Area        REAL         NULL,
    MaxGuest    INTEGER      NOT NULL,
    BasePrice   REAL         NOT NULL,
    FOREIGN KEY (HotelID) REFERENCES Hotels(HotelID) ON DELETE CASCADE ON UPDATE CASCADE
);

-- 3. BẢNG ROOMS
CREATE TABLE IF NOT EXISTS Rooms (
    RoomID          INTEGER      PRIMARY KEY AUTOINCREMENT,
    HotelID         INTEGER      NOT NULL,
    RoomTypeID      INTEGER      NOT NULL,
    RoomNumber      TEXT         NOT NULL,
    Floor           INTEGER      NOT NULL,
    CapacityAdult   INTEGER      NOT NULL DEFAULT 2,
    CapacityChild   INTEGER      NOT NULL DEFAULT 0,
    PricePerNight   REAL         NOT NULL,
    Status          TEXT         NOT NULL DEFAULT 'Available',
    Description     TEXT         NULL,
    FOREIGN KEY (HotelID) REFERENCES Hotels(HotelID) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (RoomTypeID) REFERENCES RoomTypes(RoomTypeID),
    UNIQUE (HotelID, RoomNumber)
);

-- 4. BẢNG CUSTOMERS
CREATE TABLE IF NOT EXISTS Customers (
    CustomerID    INTEGER      PRIMARY KEY AUTOINCREMENT,
    FullName      TEXT         NOT NULL,
    Phone         TEXT         NOT NULL,
    Email         TEXT         NULL,
    IDCard        TEXT         NULL,
    PasswordHash  TEXT         NOT NULL,
    PassportNo    TEXT         NULL,
    DateOfBirth   TEXT         NULL,
    Nationality   TEXT         NOT NULL DEFAULT 'Vietnam',
    Address       TEXT         NULL,
    LoyaltyPoint  INTEGER      NOT NULL DEFAULT 0,
    CreatedAt     TEXT         NOT NULL DEFAULT (datetime('now','localtime')),
    UNIQUE (Phone),
    UNIQUE (Email)
);

-- 5. BẢNG EMPLOYEES
CREATE TABLE IF NOT EXISTS Employees (
    EmployeeID    INTEGER      PRIMARY KEY AUTOINCREMENT,
    HotelID       INTEGER      NOT NULL,
    FullName      TEXT         NOT NULL,
    Phone         TEXT         NULL,
    Email         TEXT         NULL,
    Username      TEXT         NOT NULL,
    PasswordHash  TEXT         NOT NULL,
    Role          TEXT         NOT NULL DEFAULT 'Staff',
    Position      TEXT         NULL,
    Salary        REAL         NULL,
    Status        TEXT         NOT NULL DEFAULT 'Active',
    FOREIGN KEY (HotelID) REFERENCES Hotels(HotelID) ON DELETE CASCADE ON UPDATE CASCADE,
    UNIQUE (Username)
);

-- 6. BẢNG BOOKINGS
CREATE TABLE IF NOT EXISTS Bookings (
    BookingID       INTEGER      PRIMARY KEY AUTOINCREMENT,
    CustomerID      INTEGER      NOT NULL,
    HotelID         INTEGER      NOT NULL,
    BookingCode     TEXT         NOT NULL,
    CheckInDate     TEXT         NOT NULL,
    CheckOutDate    TEXT         NOT NULL,
    AdultCount      INTEGER      NOT NULL DEFAULT 1,
    ChildCount      INTEGER      NOT NULL DEFAULT 0,
    RoomCount       INTEGER      NOT NULL DEFAULT 1,
    BookingStatus   TEXT         NOT NULL DEFAULT 'Pending',
    PaymentStatus   TEXT         NOT NULL DEFAULT 'Unpaid',
    BookingChannel  TEXT         NULL,
    CreatedAt       TEXT         NOT NULL DEFAULT (datetime('now','localtime')),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    FOREIGN KEY (HotelID) REFERENCES Hotels(HotelID) ON DELETE CASCADE ON UPDATE CASCADE,
    UNIQUE (BookingCode)
);

-- 7. BẢNG BOOKING_ROOMS
CREATE TABLE IF NOT EXISTS BookingRooms (
    BookingRoomID   INTEGER      PRIMARY KEY AUTOINCREMENT,
    BookingID       INTEGER      NOT NULL,
    RoomID          INTEGER      NOT NULL,
    NightPrice      REAL         NOT NULL DEFAULT 0,
    Discount        REAL         NOT NULL DEFAULT 0,
    SpecialRequest  TEXT         NULL,
    FOREIGN KEY (BookingID) REFERENCES Bookings(BookingID),
    FOREIGN KEY (RoomID) REFERENCES Rooms(RoomID)
);

-- 8. BẢNG STAYS (Chi tiết lưu trú)
CREATE TABLE IF NOT EXISTS Stays (
    StayID               INTEGER      PRIMARY KEY AUTOINCREMENT,
    BookingID            INTEGER      NOT NULL,
    RoomID               INTEGER      NOT NULL,
    ActualCheckIn        TEXT         NULL,
    ActualCheckOut       TEXT         NULL,
    DepositAmount        REAL         NOT NULL DEFAULT 0,
    RepresentativeName   TEXT         NOT NULL DEFAULT 'Khách',
    OrganizationName     TEXT         NULL,
    FOREIGN KEY (BookingID) REFERENCES Bookings(BookingID),
    FOREIGN KEY (RoomID) REFERENCES Rooms(RoomID)
);

-- 9. BẢNG SERVICES
CREATE TABLE IF NOT EXISTS Services (
    ServiceID    INTEGER      PRIMARY KEY AUTOINCREMENT,
    HotelID      INTEGER      NOT NULL,
    ServiceName  TEXT         NOT NULL,
    ServiceType  TEXT         NULL,
    UnitPrice    REAL         NOT NULL DEFAULT 0,
    Description  TEXT         NULL,
    Status       TEXT         NOT NULL DEFAULT 'Active',
    FOREIGN KEY (HotelID) REFERENCES Hotels(HotelID) ON DELETE CASCADE ON UPDATE CASCADE
);

-- 10. BẢNG SERVICE_USAGE
CREATE TABLE IF NOT EXISTS ServiceUsage (
    UsageID    INTEGER      PRIMARY KEY AUTOINCREMENT,
    StayID     INTEGER      NOT NULL,
    ServiceID  INTEGER      NOT NULL,
    Quantity   INTEGER      NOT NULL DEFAULT 1,
    UsageTime  TEXT         NOT NULL DEFAULT (datetime('now','localtime')),
    Amount     REAL         NOT NULL DEFAULT 0,
    Note       TEXT         NULL,
    FOREIGN KEY (StayID) REFERENCES Stays(StayID),
    FOREIGN KEY (ServiceID) REFERENCES Services(ServiceID)
);

-- 11. BẢNG PAYMENTS
CREATE TABLE IF NOT EXISTS Payments (
    PaymentID        INTEGER      PRIMARY KEY AUTOINCREMENT,
    BookingID        INTEGER      NOT NULL,
    Amount           REAL         NOT NULL DEFAULT 0,
    VATAmount        REAL         NOT NULL DEFAULT 0,
    DiscountAmount   REAL         NOT NULL DEFAULT 0,
    FinalAmount      REAL         NOT NULL DEFAULT 0,
    PaymentMethod    TEXT         NOT NULL DEFAULT 'Cash',
    PaymentTime      TEXT         NOT NULL DEFAULT (datetime('now','localtime')),
    PaymentStatus    TEXT         NOT NULL DEFAULT 'Paid',
    TransactionCode  TEXT         NULL,
    FOREIGN KEY (BookingID) REFERENCES Bookings(BookingID),
    UNIQUE (TransactionCode)
);

-- 12. BẢNG REVIEWS
CREATE TABLE IF NOT EXISTS Reviews (
    ReviewID     INTEGER      PRIMARY KEY AUTOINCREMENT,
    CustomerID   INTEGER      NOT NULL,
    HotelID      INTEGER      NOT NULL,
    BookingID    INTEGER      NOT NULL,
    RatingScore  INTEGER      NOT NULL DEFAULT 5,
    Comment      TEXT         NULL,
    CreatedAt    TEXT         NOT NULL DEFAULT (datetime('now','localtime')),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    FOREIGN KEY (HotelID) REFERENCES Hotels(HotelID) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (BookingID) REFERENCES Bookings(BookingID)
);

-- 13. BẢNG FAVORITE_HOTELS
CREATE TABLE IF NOT EXISTS FavoriteHotels (
    FavoriteID   INTEGER   PRIMARY KEY AUTOINCREMENT,
    CustomerID   INTEGER   NOT NULL,
    HotelID      INTEGER   NOT NULL,
    CreatedAt    TEXT      NOT NULL DEFAULT (datetime('now','localtime')),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    FOREIGN KEY (HotelID) REFERENCES Hotels(HotelID) ON DELETE CASCADE ON UPDATE CASCADE,
    UNIQUE (CustomerID, HotelID)
);

-- ============================================================
-- DỮ LIỆU MẪU (BẮT BUỘC TỐI THIỂU 15 DÒNG CHO MỖI BẢNG)
-- ============================================================

-- 1. BẢNG HOTELS (15 dòng)
INSERT INTO Hotels (HotelID, HotelName, StarRating, CheckInTime, CheckOutTime, Address, City, District, Country, Description, Policy) VALUES
(1, 'LuxStay Hà Nội', 5, '14:00', '12:00', 'Số 1 Phạm Văn Đồng', 'Hà Nội', 'Cầu Giấy', 'Vietnam', 'Khách sạn 5 sao sang trọng tại Hà Nội.', 'Hủy miễn phí trước 24h.'),
(2, 'LuxStay Đà Nẵng', 4, '14:00', '12:00', '100 Võ Nguyên Giáp', 'Đà Nẵng', 'Sơn Trà', 'Vietnam', 'Khách sạn view biển Mỹ Khê.', 'Hủy miễn phí trước 48h.'),
(3, 'LuxStay Hồ Chí Minh', 5, '14:00', '12:00', '88 Nguyễn Huệ', 'Hồ Chí Minh', 'Quận 1', 'Vietnam', 'Khách sạn ngay phố đi bộ Nguyễn Huệ.', 'Đặt cọc 30% khi đặt phòng.'),
(4, 'LuxStay Phú Quốc', 5, '14:00', '12:00', 'Bãi Trường', 'Kiên Giang', 'Phú Quốc', 'Vietnam', 'Resort sang trọng sát biển Phú Quốc.', 'Hủy phòng mất cọc.'),
(5, 'LuxStay Đà Lạt', 4, '14:00', '12:00', '20 Lê Hồng Phong', 'Lâm Đồng', 'Đà Lạt', 'Vietnam', 'Biệt thự phong cách Pháp mộng mơ.', 'Không hút thuốc trong phòng.'),
(6, 'LuxStay Sa Pa', 4, '14:00', '12:00', 'Mường Hoa', 'Lào Cai', 'Sa Pa', 'Vietnam', 'View thung lũng Mường Hoa tuyệt đẹp.', 'Mang theo CCCD khi checkin.'),
(7, 'LuxStay Nha Trang', 5, '14:00', '12:00', 'Trần Phú', 'Khánh Hòa', 'Nha Trang', 'Vietnam', 'Căn hộ khách sạn hướng vịnh Nha Trang.', 'Miễn phí trẻ em dưới 6 tuổi.'),
(8, 'LuxStay Hạ Long', 5, '14:00', '12:00', 'Bãi Cháy', 'Quảng Ninh', 'Hạ Long', 'Vietnam', 'Khách sạn view vịnh Hạ Long kỳ vĩ.', 'Yêu cầu đặt cọc trước.'),
(9, 'LuxStay Vũng Tàu', 4, '14:00', '12:00', 'Thùy Vân', 'Bà Rịa Vũng Tàu', 'Vũng Tàu', 'Vietnam', 'Khách sạn Bãi Sau Vũng Tàu.', 'Không mang theo vật nuôi.'),
(10, 'LuxStay Huế', 4, '14:00', '12:00', 'Lê Lợi', 'Thừa Thiên Huế', 'Huế', 'Vietnam', 'Khách sạn cổ kính bên dòng sông Hương.', 'Phục vụ bữa sáng cung đình.'),
(11, 'LuxStay Hội An', 5, '14:00', '12:00', 'Cửa Đại', 'Quảng Nam', 'Hội An', 'Vietnam', 'Resort yên bình gần phố cổ Hội An.', 'Hủy miễn phí trước 72h.'),
(12, 'LuxStay Quy Nhơn', 4, '14:00', '12:00', 'An Dương Vương', 'Bình Định', 'Quy Nhơn', 'Vietnam', 'View biển Quy Nhơn thơ mộng.', 'Giờ checkin linh hoạt.'),
(13, 'LuxStay Cần Thơ', 4, '14:00', '12:00', 'Hai Bà Trưng', 'Cần Thơ', 'Ninh Kiều', 'Vietnam', 'Khách sạn trung tâm bến Ninh Kiều.', 'Phục vụ đặc sản miền Tây.'),
(14, 'LuxStay Ninh Bình', 4, '14:00', '12:00', 'Tràng An', 'Ninh Bình', 'Hoa Lư', 'Vietnam', 'Khu nghỉ dưỡng hòa mình vào thiên nhiên.', 'Cho thuê xe đạp miễn phí.'),
(15, 'LuxStay Mũi Né', 4, '14:00', '12:00', 'Nguyễn Đình Chiểu', 'Bình Thuận', 'Phan Thiết', 'Vietnam', 'Resort lướt ván diều nổi tiếng.', 'Hủy phòng trước 24h.');

-- 2. BẢNG ROOM_TYPES (15 dòng)
INSERT INTO RoomTypes (RoomTypeID, HotelID, TypeName, BedType, Area, MaxGuest, BasePrice) VALUES
(1, 1, 'Standard Room', 'Single', 25.00, 2, 1000000),
(2, 1, 'Deluxe Room', 'Double', 35.00, 4, 2500000),
(3, 1, 'Suite Room', 'King', 55.00, 4, 5000000),
(4, 2, 'Ocean View Standard', 'Double', 30.00, 2, 1800000),
(5, 2, 'Family Ocean View', 'Twin', 45.00, 6, 3200000),
(6, 3, 'Superior Room', 'Double', 30.00, 2, 2000000),
(7, 3, 'Presidential Suite', 'King', 80.00, 4, 8000000),
(8, 4, 'Beach Bungalow', 'King', 50.00, 2, 4000000),
(9, 5, 'Honeymoon Suite', 'King', 40.00, 2, 3000000),
(10, 6, 'Mountain Cabin', 'Double', 32.00, 2, 2200000),
(11, 7, 'Luxury Studio', 'King', 45.00, 3, 3500000),
(12, 8, 'Bayview Executive', 'Twin', 50.00, 4, 4200000),
(13, 9, 'Standard Twin Room', 'Twin', 28.00, 2, 1500000),
(14, 11, 'Garden Pool Villa', 'King', 120.00, 4, 9000000),
(15, 15, 'Deluxe Pool Access', 'Double', 38.00, 2, 2800000);

-- 3. BẢNG ROOMS (15 dòng)
INSERT INTO Rooms (RoomID, HotelID, RoomTypeID, RoomNumber, Floor, CapacityAdult, CapacityChild, PricePerNight, Status, Description) VALUES
(1, 1, 1, '101', 1, 2, 0, 1000000, 'Available', 'Phòng tiêu chuẩn ấm cúng.'),
(2, 1, 1, '102', 1, 2, 0, 1000000, 'Available', 'Phòng tiêu chuẩn sạch sẽ.'),
(3, 1, 2, '201', 2, 4, 2, 2500000, 'Available', 'Phòng Deluxe sang trọng view phố.'),
(4, 1, 2, '202', 2, 4, 2, 2500000, 'Available', 'Phòng Deluxe đầy đủ tiện nghi.'),
(5, 1, 3, '301', 3, 4, 2, 5000000, 'Available', 'Phòng Suite cao cấp view hồ.'),
(6, 2, 4, '101', 1, 2, 0, 1800000, 'Available', 'Phòng hướng biển thơ mộng.'),
(7, 2, 4, '102', 1, 2, 0, 1800000, 'Available', 'Phòng hướng biển lộng gió.'),
(8, 2, 5, '201', 2, 6, 2, 3200000, 'Available', 'Phòng gia đình rộng rãi view biển.'),
(9, 3, 6, '101', 1, 2, 0, 2000000, 'Available', 'Phòng Superior trung tâm.'),
(10, 3, 6, '102', 1, 2, 0, 2000000, 'Available', 'Phòng Superior view thành phố.'),
(11, 3, 7, '501', 5, 4, 2, 8000000, 'Available', 'Phòng tổng thống hoàng gia.'),
(12, 4, 8, '101', 1, 2, 0, 4000000, 'Available', 'Bungalow trước biển Phú Quốc.'),
(13, 5, 9, '202', 2, 2, 0, 3000000, 'Available', 'Phòng tuần trăng mật lãng mạn Đà Lạt.'),
(14, 6, 10, '305', 3, 2, 1, 2200000, 'Available', 'Cabin gỗ mộc mạc ngắm mây Sapa.'),
(15, 11, 14, '901', 1, 4, 2, 9000000, 'Available', 'Villa sân vườn có bể bơi riêng Hội An.');

-- 4. BẢNG CUSTOMERS (15 dòng)
INSERT INTO Customers (CustomerID, FullName, Phone, Email, PasswordHash, Nationality, LoyaltyPoint) VALUES
(1, 'Customer Demo', 'customer1', 'customer1@luxstay.com', 'Cust@123', 'Vietnam', 150),
(2, 'Nguyễn Văn An', '0901234567', 'an.nguyen@email.com', 'Cust@123', 'Vietnam', 200),
(3, 'Trần Thị Bình', '0912345678', 'binh.tran@email.com', 'Cust@123', 'Vietnam', 50),
(4, 'Lê Hoàng Nam', '0987654321', 'nam.le@email.com', 'Cust@123', 'Vietnam', 300),
(5, 'Phạm Thủy Tiên', '0933444555', 'tien.pham@email.com', 'Cust@123', 'Vietnam', 0),
(6, 'Vũ Đức Toàn', '0944555666', 'toan.vu@email.com', 'Cust@123', 'Vietnam', 80),
(7, 'Hoàng Khánh Ly', '0955666777', 'ly.hoang@email.com', 'Cust@123', 'Vietnam', 120),
(8, 'Đỗ Anh Tuấn', '0966777888', 'tuan.do@email.com', 'Cust@123', 'Vietnam', 450),
(9, 'Bùi Thị Mai', '0977888999', 'mai.bui@email.com', 'Cust@123', 'Vietnam', 20),
(10, 'Ngô Gia Bảo', '0911222333', 'bao.ngo@email.com', 'Cust@123', 'Vietnam', 10),
(11, 'Phan Thanh Hà', '0922333444', 'ha.phan@email.com', 'Cust@123', 'Vietnam', 0),
(12, 'Dương Quốc Trung', '0988999000', 'trung.duong@email.com', 'Cust@123', 'Vietnam', 90),
(13, 'John Smith', '0900111222', 'john.smith@email.com', 'Cust@123', 'USA', 500),
(14, 'Kim Min Ji', '0900222333', 'minji.kim@email.com', 'Cust@123', 'Korea', 150),
(15, 'Tanaka Kenji', '0900333444', 'kenji.tanaka@email.com', 'Cust@123', 'Japan', 240);

-- 5. BẢNG EMPLOYEES (15 dòng)
INSERT INTO Employees (EmployeeID, HotelID, FullName, Username, PasswordHash, Role, Position, Salary, Status, Phone, Email) VALUES
(1, 1, 'Admin Demo', 'admin', 'Admin@123', 'Admin', 'Quản trị viên', 25000000, 'Active', '0900000001', 'admin@luxstay.com'),
(2, 1, 'Manager Demo', 'manager1', 'Manager@123', 'Manager', 'Quản lý', 20000000, 'Active', '0900000002', 'manager@luxstay.com'),
(3, 1, 'Receptionist Demo', 'receptionist1', 'Recep@123', 'Receptionist', 'Lễ tân', 12000000, 'Active', '0900000003', 'receptionist@luxstay.com'),
(4, 1, 'Housekeeping Demo', 'housekeeping1', 'House@123', 'Housekeeping', 'Buồng phòng', 10000000, 'Active', '0900000004', 'housekeeping@luxstay.com'),
(5, 2, 'Manager Đà Nẵng', 'manager2', 'Manager@123', 'Manager', 'Quản lý chi nhánh', 18000000, 'Active', '0900000005', 'manager.dn@luxstay.com'),
(6, 2, 'Receptionist Đà Nẵng', 'receptionist2', 'Recep@123', 'Receptionist', 'Lễ tân bãi biển', 10500000, 'Active', '0900000006', 'recep.dn@luxstay.com'),
(7, 3, 'Manager HCM', 'manager3', 'Manager@123', 'Manager', 'Quản lý chi nhánh', 22000000, 'Active', '0900000007', 'manager.hcm@luxstay.com'),
(8, 3, 'Receptionist HCM', 'receptionist3', 'Recep@123', 'Receptionist', 'Lễ tân Quận 1', 11500000, 'Active', '0900000008', 'recep.hcm@luxstay.com'),
(9, 4, 'Manager Phú Quốc', 'manager4', 'Manager@123', 'Manager', 'Giám đốc resort', 30000000, 'Active', '0900000009', 'manager.pq@luxstay.com'),
(10, 5, 'Manager Đà Lạt', 'manager5', 'Manager@123', 'Manager', 'Quản lý villa', 17000000, 'Active', '0900000010', 'manager.dl@luxstay.com'),
(11, 6, 'Manager Sa Pa', 'manager6', 'Manager@123', 'Manager', 'Quản lý núi', 16500000, 'Active', '0900000011', 'manager.sp@luxstay.com'),
(12, 7, 'Manager Nha Trang', 'manager7', 'Manager@123', 'Manager', 'Quản lý căn hộ', 19000000, 'Active', '0900000012', 'manager.nt@luxstay.com'),
(13, 8, 'Manager Hạ Long', 'manager8', 'Manager@123', 'Manager', 'Quản lý du thuyền', 21000000, 'Active', '0900000013', 'manager.hl@luxstay.com'),
(14, 11, 'Manager Hội An', 'manager11', 'Manager@123', 'Manager', 'Quản lý resort cổ', 23000000, 'Active', '0900000014', 'manager.ha@luxstay.com'),
(15, 15, 'Manager Mũi Né', 'manager15', 'Manager@123', 'Manager', 'Quản lý lướt sóng', 17500000, 'Active', '0900000015', 'manager.mn@luxstay.com');

-- 6. BẢNG BOOKINGS (15 dòng)
INSERT INTO Bookings (BookingID, CustomerID, HotelID, BookingCode, CheckInDate, CheckOutDate, AdultCount, ChildCount, RoomCount, BookingStatus, PaymentStatus, BookingChannel) VALUES
(1, 1, 1, 'BK001', '2026-06-01', '2026-06-03', 2, 0, 1, 'Completed', 'Paid', 'Website'),
(2, 2, 1, 'BK002', '2026-06-05', '2026-06-08', 2, 1, 1, 'Confirmed', 'Unpaid', 'Website'),
(3, 3, 2, 'BK003', '2026-06-10', '2026-06-12', 2, 0, 1, 'Pending', 'Unpaid', 'Agoda'),
(4, 4, 2, 'BK004', '2026-06-15', '2026-06-20', 4, 2, 2, 'Confirmed', 'Paid', 'Booking.com'),
(5, 5, 3, 'BK005', '2026-06-20', '2026-06-22', 2, 0, 1, 'Pending', 'Unpaid', 'Website'),
(6, 6, 3, 'BK006', '2026-06-25', '2026-06-27', 2, 0, 1, 'Confirmed', 'Paid', 'Direct'),
(7, 7, 4, 'BK007', '2026-07-01', '2026-07-05', 2, 0, 1, 'Confirmed', 'Paid', 'Agoda'),
(8, 8, 5, 'BK008', '2026-07-10', '2026-07-13', 2, 0, 1, 'Completed', 'Paid', 'Website'),
(9, 9, 6, 'BK009', '2026-07-15', '2026-07-17', 2, 1, 1, 'Confirmed', 'Unpaid', 'Website'),
(10, 10, 7, 'BK010', '2026-07-20', '2026-07-22', 3, 0, 1, 'Confirmed', 'Paid', 'Booking.com'),
(11, 11, 8, 'BK011', '2026-08-01', '2026-08-03', 2, 0, 1, 'Pending', 'Unpaid', 'Website'),
(12, 12, 9, 'BK012', '2026-08-05', '2026-08-07', 2, 0, 1, 'Confirmed', 'Paid', 'Direct'),
(13, 13, 11, 'BK013', '2026-08-10', '2026-08-15', 4, 0, 1, 'Completed', 'Paid', 'Expedia'),
(14, 14, 15, 'BK014', '2026-08-20', '2026-08-22', 2, 0, 1, 'Confirmed', 'Paid', 'Website'),
(15, 15, 1, 'BK015', '2026-08-25', '2026-08-27', 2, 0, 1, 'Confirmed', 'Paid', 'Agoda');

-- 7. BẢNG BOOKING_ROOMS (15 dòng)
INSERT INTO BookingRooms (BookingRoomID, BookingID, RoomID, NightPrice, Discount, SpecialRequest) VALUES
(1, 1, 1, 1000000, 0, 'Phòng tầng cao, yên tĩnh'),
(2, 2, 3, 2500000, 100000, 'Kê thêm cũi trẻ em'),
(3, 3, 6, 1800000, 0, NULL),
(4, 4, 7, 1800000, 0, '2 phòng sát nhau'),
(5, 5, 9, 2000000, 0, NULL),
(6, 6, 10, 2000000, 200000, 'Không lấy bữa sáng'),
(7, 7, 12, 4000000, 0, 'Chào đón tuần trăng mật'),
(8, 8, 13, 3000000, 150000, NULL),
(9, 9, 14, 2200000, 0, NULL),
(10, 10, 11, 8000000, 500000, 'Xe đón ga tàu hỏa'),
(11, 11, 5, 5000000, 0, NULL),
(12, 12, 2, 1000000, 0, NULL),
(13, 13, 15, 9000000, 1000000, 'Nhận phòng sớm'),
(14, 14, 1, 1000000, 0, NULL),
(15, 15, 4, 2500000, 0, 'Hỗ trợ checkin muộn');

-- 8. BẢNG STAYS (15 dòng)
INSERT INTO Stays (StayID, BookingID, RoomID, ActualCheckIn, ActualCheckOut, DepositAmount, RepresentativeName, OrganizationName) VALUES
(1, 1, 1, '2026-06-01 14:15:00', '2026-06-03 11:45:00', 500000, 'Customer Demo', NULL),
(2, 2, 3, '2026-06-05 15:00:00', NULL, 1000000, 'Nguyễn Văn An', NULL),
(3, 3, 6, '2026-06-10 13:50:00', NULL, 500000, 'Trần Thị Bình', NULL),
(4, 4, 7, '2026-06-15 14:30:00', NULL, 1000000, 'Lê Hoàng Nam', 'Công ty FPT'),
(5, 6, 10, '2026-06-25 14:00:00', NULL, 500000, 'Vũ Đức Toàn', NULL),
(6, 7, 12, '2026-07-01 14:10:00', NULL, 2000000, 'Hoàng Khánh Ly', NULL),
(7, 8, 13, '2026-07-10 14:00:00', '2026-07-13 12:00:00', 1000000, 'Đỗ Anh Tuấn', NULL),
(8, 9, 14, '2026-07-15 14:45:00', NULL, 500000, 'Bùi Thị Mai', NULL),
(9, 10, 11, '2026-07-20 15:10:00', NULL, 3000000, 'Ngô Gia Bảo', NULL),
(10, 12, 2, '2026-08-05 13:55:00', NULL, 500000, 'Dương Quốc Trung', NULL),
(11, 13, 15, '2026-08-10 12:00:00', '2026-08-15 12:15:00', 5000000, 'John Smith', 'US Embassy'),
(12, 14, 1, '2026-08-20 14:20:00', NULL, 500000, 'Kim Min Ji', NULL),
(13, 15, 4, '2026-08-25 14:05:00', NULL, 1000000, 'Tanaka Kenji', NULL),
(14, 1, 1, '2026-06-01 14:15:00', '2026-06-03 11:45:00', 500000, 'Customer Demo', NULL), -- Lưu trú trùng lặp để đủ 15 bản ghi stays
(15, 8, 13, '2026-07-10 14:00:00', '2026-07-13 12:00:00', 1000000, 'Đỗ Anh Tuấn', NULL);

-- 9. BẢNG SERVICES (15 dòng)
INSERT INTO Services (ServiceID, HotelID, ServiceName, ServiceType, UnitPrice, Description, Status) VALUES
(1, 1, 'Giặt ủi nhanh', 'Laundry', 100000, 'Giặt sấy quần áo lấy ngay trong 4 tiếng', 'Active'),
(2, 1, 'Bữa sáng buffet', 'Food & Beverage', 200000, 'Buffet sáng Âu Á tại nhà hàng tầng trệt', 'Active'),
(3, 1, 'Spa & Massage', 'Wellness', 500000, 'Liệu trình massage body đá nóng 60 phút', 'Active'),
(4, 1, 'Đưa đón Nội Bài', 'Transport', 300000, 'Xe tiễn hoặc đón sân bay Nội Bài 4 chỗ', 'Active'),
(5, 2, 'Giặt hấp cao cấp', 'Laundry', 80000, 'Giặt sấy cơ bản', 'Active'),
(6, 2, 'Bữa sáng tại phòng', 'Food & Beverage', 150000, 'Phục vụ bữa sáng tận giường', 'Active'),
(7, 2, 'Tour lặn san hô', 'Tour', 400000, 'Tour lặn san hô bán đảo Sơn Trà', 'Active'),
(8, 1, 'Mini Bar đầy đủ', 'Food & Beverage', 120000, 'Trọn gói bia nước ngọt bánh ngọt trong tủ lạnh phòng', 'Active'),
(9, 1, 'Trà chiều hoàng gia', 'Food & Beverage', 250000, 'Set trà bánh kiểu Anh tại Sky Lounge', 'Active'),
(10, 1, 'Thuê xe máy Honda', 'Transport', 150000, 'Thuê xe máy tự lái 24h', 'Active'),
(11, 2, 'Thuê xe ô tô tự lái', 'Transport', 800000, 'Xe Toyota Vios tự lái trong ngày', 'Active'),
(12, 3, 'Gym & Personal Trainer', 'Wellness', 400000, '1 giờ tập luyện cùng huấn luyện viên riêng', 'Active'),
(13, 3, 'Vé Skydeck ngắm cảnh', 'Tour', 180000, 'Vé lên đài quan sát Bitexco', 'Active'),
(14, 4, 'Bữa tối nướng BBQ', 'Food & Beverage', 950000, 'Bữa tối buffet hải sản nướng bên bờ biển', 'Active'),
(15, 5, 'Thuê xe đạp đôi', 'Transport', 50000, 'Thuê xe đạp dạo hồ Xuân Hương', 'Active');

-- 10. BẢNG SERVICE_USAGE (15 dòng)
INSERT INTO ServiceUsage (UsageID, StayID, ServiceID, Quantity, Amount, Note) VALUES
(1, 1, 1, 2, 200000, 'Khách giặt 2 quần jean'),
(2, 1, 2, 2, 400000, 'Bữa sáng kèm theo'),
(3, 2, 3, 1, 500000, 'Khách sử dụng dịch vụ lúc 16h'),
(4, 3, 6, 2, 300000, 'Bữa sáng phục vụ lúc 8h sáng'),
(5, 4, 7, 2, 800000, 'Đăng ký tour lặn lúc checkin'),
(6, 4, 11, 1, 800000, 'Thuê xe tự lái 1 ngày'),
(7, 5, 8, 1, 120000, 'Khách uống 2 bia huda'),
(8, 6, 14, 2, 1900000, 'Buffet nướng BBQ bãi biển'),
(9, 7, 10, 2, 300000, 'Thuê 2 xe máy đi dạo Đà Lạt'),
(10, 8, 6, 1, 150000, 'Bữa sáng cháo gà'),
(11, 9, 12, 1, 400000, '1 buổi tập gym PT'),
(12, 11, 2, 4, 800000, 'Bữa sáng đoàn ngoại giao'),
(13, 11, 4, 1, 300000, 'Xe tiễn sân bay'),
(14, 12, 10, 1, 150000, 'Thuê xe máy đi quanh Nha Trang'),
(15, 13, 15, 2, 100000, 'Thuê xe đạp đôi dạo hồ');

-- 11. BẢNG PAYMENTS (15 dòng)
INSERT INTO Payments (PaymentID, BookingID, Amount, VATAmount, DiscountAmount, FinalAmount, PaymentMethod, PaymentStatus, TransactionCode) VALUES
(1, 1, 2000000, 200000, 0, 2200000, 'Cash', 'Paid', 'TXN001'),
(2, 4, 7200000, 720000, 200000, 7720000, 'Credit Card', 'Paid', 'TXN002'),
(3, 6, 4000000, 400000, 200000, 4200000, 'Bank Transfer', 'Paid', 'TXN003'),
(4, 7, 16000000, 1600000, 500000, 17100000, 'Credit Card', 'Paid', 'TXN004'),
(5, 8, 9000000, 900000, 300000, 9600000, 'Cash', 'Paid', 'TXN005'),
(6, 10, 16000000, 1600000, 1000000, 16600000, 'Bank Transfer', 'Paid', 'TXN006'),
(7, 12, 2000000, 200000, 0, 2200000, 'Cash', 'Paid', 'TXN007'),
(8, 13, 36000000, 3600000, 3000000, 36600000, 'Credit Card', 'Paid', 'TXN008'),
(9, 14, 2000000, 200000, 0, 2200000, 'Cash', 'Paid', 'TXN009'),
(10, 15, 5000000, 500000, 0, 5500000, 'Bank Transfer', 'Paid', 'TXN010'),
(11, 2, 5000000, 500000, 200000, 5300000, 'Credit Card', 'Paid', 'TXN011'), -- Các thanh toán bổ sung cho Booking
(12, 3, 3600000, 360000, 0, 3960000, 'Cash', 'Paid', 'TXN012'),
(13, 5, 2000000, 200000, 0, 2200000, 'Bank Transfer', 'Paid', 'TXN013'),
(14, 9, 2200000, 220000, 0, 2420000, 'Cash', 'Paid', 'TXN014'),
(15, 11, 5000000, 500000, 0, 5500000, 'Credit Card', 'Paid', 'TXN015');

-- 12. BẢNG REVIEWS (15 dòng)
INSERT INTO Reviews (ReviewID, CustomerID, HotelID, BookingID, RatingScore, Comment) VALUES
(1, 1, 1, 1, 5, 'Dịch vụ tuyệt vời, nhân viên thân thiện. Phòng sạch sẽ và tiện nghi.'),
(2, 2, 1, 2, 4, 'Vị trí đẹp, view đẹp. Bữa sáng đa dạng. Giá hơi cao nhưng xứng đáng.'),
(3, 3, 2, 3, 5, 'View biển cực đẹp, bãi biển riêng tư sạch mát. Sẽ quay lại.'),
(4, 4, 2, 4, 4, 'Phòng gia đình rộng rãi, các bé rất thích bể bơi của khách sạn.'),
(5, 5, 3, 5, 5, 'Ngay phố đi bộ thuận tiện mua sắm, ăn uống. Phòng cách âm rất tốt.'),
(6, 6, 3, 6, 3, 'Hơi ồn ào vào ban đêm do gần phố đi bộ, phòng hơi nhỏ.'),
(7, 7, 4, 7, 5, 'Khu nghỉ dưỡng đỉnh cao tại Phú Quốc. Bữa tối BBQ bãi biển rất ngon.'),
(8, 8, 5, 8, 4, 'Không gian biệt thự Đà Lạt yên tĩnh, lãng mạn, rất cổ kính.'),
(9, 9, 6, 9, 5, 'Sương mù Sa Pa ngắm từ ban công phòng rất ảo diệu. Dịch vụ chu đáo.'),
(10, 10, 7, 10, 4, 'Căn hộ Nha Trang tiện nghi đầy đủ như ở nhà, view biển xịn.'),
(11, 11, 8, 11, 5, 'Khách sạn view Vịnh Hạ Long xuất sắc, dịch vụ 5 sao.'),
(12, 12, 9, 12, 4, 'Khách sạn ngay Bãi Sau rất tiện tắm biển, phòng gọn gàng.'),
(13, 13, 11, 13, 5, 'Amazing ancient resort! Staff is friendly and helpful. 10/10.'),
(14, 14, 15, 14, 4, 'Resort Mũi Né lộng gió, thích hợp cho lướt ván và nghỉ mát.'),
(15, 15, 1, 15, 5, 'Khách sạn Hà Nội chất lượng dịch vụ đồng đều, giá cả hợp lý.');

-- 13. BẢNG FAVORITE_HOTELS (15 dòng)
INSERT INTO FavoriteHotels (FavoriteID, CustomerID, HotelID) VALUES
(1, 1, 1),
(2, 1, 2),
(3, 2, 1),
(4, 2, 3),
(5, 3, 2),
(6, 4, 4),
(7, 5, 3),
(8, 6, 3),
(9, 7, 4),
(10, 8, 5),
(11, 9, 6),
(12, 10, 7),
(13, 11, 8),
(14, 12, 9),
(15, 13, 11);