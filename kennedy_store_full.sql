/* =============================================================
   KENEDY_STORE — FILE SQL TỔNG HỢP HOÀN CHỈNH
   Gộp từ: Kenedy.sql (schema gốc) + seed data (role/admin/category/
   product) + các migration đã làm sau này (NOTIFICATION, SUPPORT_TICKET
   Reply, FLASH_SALE, ACCOUNT ResetToken).
   Chạy được TỪ ĐẦU trên 1 SQL Server chưa có gì (tự tạo database,
   tự tạo bảng, tự seed dữ liệu, tự chạy hết các migration).
   Toàn bộ đều dùng IF NOT EXISTS nên chạy lại nhiều lần không lỗi.
============================================================= */

-- =============================================================
-- PHẦN 1: TẠO DATABASE
-- =============================================================
USE [master]
GO
IF NOT EXISTS (SELECT 1 FROM sys.databases WHERE name = 'KENEDY_STORE')
BEGIN
    CREATE DATABASE [KENEDY_STORE]
     CONTAINMENT = NONE
     ON  PRIMARY
    ( NAME = N'KENEDY_STORE', FILENAME = N'C:\Program Files\Microsoft SQL Server\MSSQL16.MSSQLSERVER\MSSQL\DATA\KENEDY_STORE.mdf' , SIZE = 8192KB , MAXSIZE = UNLIMITED, FILEGROWTH = 65536KB )
     LOG ON
    ( NAME = N'KENEDY_STORE_log', FILENAME = N'C:\Program Files\Microsoft SQL Server\MSSQL16.MSSQLSERVER\MSSQL\DATA\KENEDY_STORE_log.ldf' , SIZE = 8192KB , MAXSIZE = 2048GB , FILEGROWTH = 65536KB )
     WITH CATALOG_COLLATION = DATABASE_DEFAULT, LEDGER = OFF;
END
GO
ALTER DATABASE [KENEDY_STORE] SET COMPATIBILITY_LEVEL = 160
GO
IF (1 = FULLTEXTSERVICEPROPERTY('IsFullTextInstalled'))
begin
EXEC [KENEDY_STORE].[dbo].[sp_fulltext_database] @action = 'enable'
end
GO
ALTER DATABASE [KENEDY_STORE] SET ANSI_NULL_DEFAULT OFF
GO
ALTER DATABASE [KENEDY_STORE] SET ANSI_NULLS OFF
GO
ALTER DATABASE [KENEDY_STORE] SET ANSI_PADDING OFF
GO
ALTER DATABASE [KENEDY_STORE] SET ANSI_WARNINGS OFF
GO
ALTER DATABASE [KENEDY_STORE] SET ARITHABORT OFF
GO
ALTER DATABASE [KENEDY_STORE] SET AUTO_CLOSE OFF
GO
ALTER DATABASE [KENEDY_STORE] SET AUTO_SHRINK OFF
GO
ALTER DATABASE [KENEDY_STORE] SET AUTO_UPDATE_STATISTICS ON
GO
ALTER DATABASE [KENEDY_STORE] SET CURSOR_CLOSE_ON_COMMIT OFF
GO
ALTER DATABASE [KENEDY_STORE] SET CURSOR_DEFAULT  GLOBAL
GO
ALTER DATABASE [KENEDY_STORE] SET CONCAT_NULL_YIELDS_NULL OFF
GO
ALTER DATABASE [KENEDY_STORE] SET NUMERIC_ROUNDABORT OFF
GO
ALTER DATABASE [KENEDY_STORE] SET QUOTED_IDENTIFIER OFF
GO
ALTER DATABASE [KENEDY_STORE] SET RECURSIVE_TRIGGERS OFF
GO
ALTER DATABASE [KENEDY_STORE] SET  ENABLE_BROKER
GO
ALTER DATABASE [KENEDY_STORE] SET AUTO_UPDATE_STATISTICS_ASYNC OFF
GO
ALTER DATABASE [KENEDY_STORE] SET DATE_CORRELATION_OPTIMIZATION OFF
GO
ALTER DATABASE [KENEDY_STORE] SET TRUSTWORTHY OFF
GO
ALTER DATABASE [KENEDY_STORE] SET ALLOW_SNAPSHOT_ISOLATION OFF
GO
ALTER DATABASE [KENEDY_STORE] SET PARAMETERIZATION SIMPLE
GO
ALTER DATABASE [KENEDY_STORE] SET READ_COMMITTED_SNAPSHOT OFF
GO
ALTER DATABASE [KENEDY_STORE] SET HONOR_BROKER_PRIORITY OFF
GO
ALTER DATABASE [KENEDY_STORE] SET RECOVERY FULL
GO
ALTER DATABASE [KENEDY_STORE] SET  MULTI_USER
GO
ALTER DATABASE [KENEDY_STORE] SET PAGE_VERIFY CHECKSUM
GO
ALTER DATABASE [KENEDY_STORE] SET DB_CHAINING OFF
GO
ALTER DATABASE [KENEDY_STORE] SET FILESTREAM( NON_TRANSACTED_ACCESS = OFF )
GO
ALTER DATABASE [KENEDY_STORE] SET TARGET_RECOVERY_TIME = 60 SECONDS
GO
ALTER DATABASE [KENEDY_STORE] SET DELAYED_DURABILITY = DISABLED
GO
ALTER DATABASE [KENEDY_STORE] SET ACCELERATED_DATABASE_RECOVERY = OFF
GO
EXEC sys.sp_db_vardecimal_storage_format N'KENEDY_STORE', N'ON'
GO
ALTER DATABASE [KENEDY_STORE] SET QUERY_STORE = ON
GO
ALTER DATABASE [KENEDY_STORE] SET QUERY_STORE (OPERATION_MODE = READ_WRITE, CLEANUP_POLICY = (STALE_QUERY_THRESHOLD_DAYS = 30), DATA_FLUSH_INTERVAL_SECONDS = 900, INTERVAL_LENGTH_MINUTES = 60, MAX_STORAGE_SIZE_MB = 1000, QUERY_CAPTURE_MODE = AUTO, SIZE_BASED_CLEANUP_MODE = AUTO, MAX_PLANS_PER_QUERY = 200, WAIT_STATS_CAPTURE_MODE = ON)
GO

USE [KENEDY_STORE]
GO

-- =============================================================
-- PHẦN 2: TẠO BẢNG GỐC (schema ban đầu, chỉ tạo nếu chưa có)
-- =============================================================
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'ACCOUNT')
BEGIN
    CREATE TABLE [dbo].[ACCOUNT](
        [AccountID] [int] IDENTITY(1,1) NOT NULL,
        [FullName] [nvarchar](100) NOT NULL,
        [Email] [varchar](100) NOT NULL,
        [PasswordHash] [varchar](255) NULL,
        [Phone] [varchar](20) NULL,
        [Address] [nvarchar](255) NULL,
        [DateOfBirth] [date] NULL,
        [Status] [varchar](20) NULL,
        [RoleID] [int] NOT NULL,
    PRIMARY KEY CLUSTERED ([AccountID] ASC),
    UNIQUE NONCLUSTERED ([Email] ASC)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'ATTENDANCE')
BEGIN
    CREATE TABLE [dbo].[ATTENDANCE](
        [AttendanceID] [int] IDENTITY(1,1) NOT NULL,
        [EmployeeID] [int] NOT NULL,
        [CheckInTime] [datetime] NULL,
        [CheckOutTime] [datetime] NULL,
        [WorkDate] [date] NULL,
    PRIMARY KEY CLUSTERED ([AttendanceID] ASC)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'CART')
BEGIN
    CREATE TABLE [dbo].[CART](
        [CartID] [int] IDENTITY(1,1) NOT NULL,
        [CustomerID] [int] NOT NULL,
    PRIMARY KEY CLUSTERED ([CartID] ASC)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'CART_DETAIL')
BEGIN
    CREATE TABLE [dbo].[CART_DETAIL](
        [CartID] [int] NOT NULL,
        [ProductID] [int] NOT NULL,
        [Quantity] [int] NOT NULL,
    PRIMARY KEY CLUSTERED ([CartID] ASC, [ProductID] ASC)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'CATEGORY')
BEGIN
    CREATE TABLE [dbo].[CATEGORY](
        [CategoryID] [int] IDENTITY(1,1) NOT NULL,
        [CategoryName] [nvarchar](100) NOT NULL,
    PRIMARY KEY CLUSTERED ([CategoryID] ASC)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'COUPON')
BEGIN
    CREATE TABLE [dbo].[COUPON](
        [CouponID] [int] IDENTITY(1,1) NOT NULL,
        [CouponCode] [varchar](50) NULL,
        [DiscountPercent] [decimal](5, 2) NULL,
        [StartDate] [datetime] NULL,
        [EndDate] [datetime] NULL,
        [Status] [varchar](20) NULL,
    PRIMARY KEY CLUSTERED ([CouponID] ASC),
    UNIQUE NONCLUSTERED ([CouponCode] ASC)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'NOTIFICATION')
BEGIN
    CREATE TABLE [dbo].[NOTIFICATION](
        [NotificationID] [int] IDENTITY(1,1) NOT NULL,
        [Title] [nvarchar](200) NULL,
        [Content] [nvarchar](max) NULL,
        [CreatedDate] [datetime] NULL,
    PRIMARY KEY CLUSTERED ([NotificationID] ASC)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'ORDERS')
BEGIN
    CREATE TABLE [dbo].[ORDERS](
        [OrderID] [int] IDENTITY(1,1) NOT NULL,
        [CustomerID] [int] NOT NULL,
        [CouponID] [int] NULL,
        [OrderDate] [datetime] NULL,
        [ShippingAddress] [nvarchar](255) NULL,
        [TotalAmount] [decimal](18, 2) NULL,
        [OrderStatus] [varchar](30) NULL,
    PRIMARY KEY CLUSTERED ([OrderID] ASC)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'ORDER_DETAIL')
BEGIN
    CREATE TABLE [dbo].[ORDER_DETAIL](
        [OrderID] [int] NOT NULL,
        [ProductID] [int] NOT NULL,
        [Quantity] [int] NOT NULL,
        [UnitPrice] [decimal](18, 2) NOT NULL,
    PRIMARY KEY CLUSTERED ([OrderID] ASC, [ProductID] ASC)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'PAYMENT')
BEGIN
    CREATE TABLE [dbo].[PAYMENT](
        [PaymentID] [int] IDENTITY(1,1) NOT NULL,
        [OrderID] [int] NOT NULL,
        [PaymentMethod] [varchar](50) NULL,
        [PaymentDate] [datetime] NULL,
        [Amount] [decimal](18, 2) NULL,
        [Status] [varchar](30) NULL,
    PRIMARY KEY CLUSTERED ([PaymentID] ASC)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'PRODUCT')
BEGIN
    CREATE TABLE [dbo].[PRODUCT](
        [ProductID] [int] IDENTITY(1,1) NOT NULL,
        [ProductName] [nvarchar](200) NOT NULL,
        [Description] [nvarchar](max) NULL,
        [Price] [decimal](18, 2) NOT NULL,
        [Quantity] [int] NULL,
        [ImageURL] [varchar](500) NULL,
        [Status] [varchar](30) NULL,
        [CategoryID] [int] NOT NULL,
    PRIMARY KEY CLUSTERED ([ProductID] ASC)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'PRODUCT_REVIEW')
BEGIN
    CREATE TABLE [dbo].[PRODUCT_REVIEW](
        [ReviewID] [int] IDENTITY(1,1) NOT NULL,
        [ProductID] [int] NOT NULL,
        [CustomerID] [int] NOT NULL,
        [Rating] [int] NULL,
        [Comment] [nvarchar](1000) NULL,
        [ReviewDate] [datetime] NULL,
    PRIMARY KEY CLUSTERED ([ReviewID] ASC)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'PROMOTION_POSTER')
BEGIN
    CREATE TABLE [dbo].[PROMOTION_POSTER](
        [PosterID] [int] IDENTITY(1,1) NOT NULL,
        [Title] [nvarchar](200) NULL,
        [ImageURL] [varchar](500) NULL,
        [StartDate] [datetime] NULL,
        [EndDate] [datetime] NULL,
        [Status] [varchar](20) NULL,
    PRIMARY KEY CLUSTERED ([PosterID] ASC)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'ROLE_ACCOUNT')
BEGIN
    CREATE TABLE [dbo].[ROLE_ACCOUNT](
        [RoleID] [int] IDENTITY(1,1) NOT NULL,
        [RoleName] [nvarchar](50) NOT NULL,
    PRIMARY KEY CLUSTERED ([RoleID] ASC)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'SHOP_REVIEW')
BEGIN
    CREATE TABLE [dbo].[SHOP_REVIEW](
        [ReviewID] [int] IDENTITY(1,1) NOT NULL,
        [CustomerID] [int] NOT NULL,
        [Rating] [int] NULL,
        [Comment] [nvarchar](1000) NULL,
        [ReviewDate] [datetime] NULL,
    PRIMARY KEY CLUSTERED ([ReviewID] ASC)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'SUPPORT_TICKET')
BEGIN
    CREATE TABLE [dbo].[SUPPORT_TICKET](
        [TicketID] [int] IDENTITY(1,1) NOT NULL,
        [CustomerID] [int] NOT NULL,
        [EmployeeID] [int] NULL,
        [Title] [nvarchar](200) NULL,
        [Content] [nvarchar](max) NULL,
        [Status] [varchar](30) NULL,
        [CreatedDate] [datetime] NULL,
    PRIMARY KEY CLUSTERED ([TicketID] ASC)
    );
END
GO

-- =============================================================
-- PHẦN 3: DEFAULT CONSTRAINTS
-- =============================================================
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE name = 'DF_ACCOUNT_STATUS')
    ALTER TABLE [dbo].[ACCOUNT] ADD CONSTRAINT DF_ACCOUNT_STATUS DEFAULT ('ACTIVE') FOR [Status];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE name = 'DF_NOTIFICATION_CREATEDDATE')
    ALTER TABLE [dbo].[NOTIFICATION] ADD CONSTRAINT DF_NOTIFICATION_CREATEDDATE DEFAULT (getdate()) FOR [CreatedDate];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE name = 'DF_ORDERS_ORDERDATE')
    ALTER TABLE [dbo].[ORDERS] ADD CONSTRAINT DF_ORDERS_ORDERDATE DEFAULT (getdate()) FOR [OrderDate];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE name = 'DF_PRODUCT_QUANTITY')
    ALTER TABLE [dbo].[PRODUCT] ADD CONSTRAINT DF_PRODUCT_QUANTITY DEFAULT ((0)) FOR [Quantity];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE name = 'DF_PRODUCT_STATUS')
    ALTER TABLE [dbo].[PRODUCT] ADD CONSTRAINT DF_PRODUCT_STATUS DEFAULT ('ACTIVE') FOR [Status];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE name = 'DF_PRODUCTREVIEW_DATE')
    ALTER TABLE [dbo].[PRODUCT_REVIEW] ADD CONSTRAINT DF_PRODUCTREVIEW_DATE DEFAULT (getdate()) FOR [ReviewDate];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE name = 'DF_SHOPREVIEW_DATE')
    ALTER TABLE [dbo].[SHOP_REVIEW] ADD CONSTRAINT DF_SHOPREVIEW_DATE DEFAULT (getdate()) FOR [ReviewDate];
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints WHERE name = 'DF_TICKET_CREATEDDATE')
    ALTER TABLE [dbo].[SUPPORT_TICKET] ADD CONSTRAINT DF_TICKET_CREATEDDATE DEFAULT (getdate()) FOR [CreatedDate];
GO

-- =============================================================
-- PHẦN 4: FOREIGN KEY CONSTRAINTS
-- =============================================================
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_ACCOUNT_ROLE')
    ALTER TABLE [dbo].[ACCOUNT] WITH CHECK ADD CONSTRAINT FK_ACCOUNT_ROLE FOREIGN KEY([RoleID]) REFERENCES [dbo].[ROLE_ACCOUNT] ([RoleID]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_ATTENDANCE_EMPLOYEE')
    ALTER TABLE [dbo].[ATTENDANCE] WITH CHECK ADD CONSTRAINT FK_ATTENDANCE_EMPLOYEE FOREIGN KEY([EmployeeID]) REFERENCES [dbo].[ACCOUNT] ([AccountID]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_CART_ACCOUNT')
    ALTER TABLE [dbo].[CART] WITH CHECK ADD CONSTRAINT FK_CART_ACCOUNT FOREIGN KEY([CustomerID]) REFERENCES [dbo].[ACCOUNT] ([AccountID]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_CARTDETAIL_CART')
    ALTER TABLE [dbo].[CART_DETAIL] WITH CHECK ADD CONSTRAINT FK_CARTDETAIL_CART FOREIGN KEY([CartID]) REFERENCES [dbo].[CART] ([CartID]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_CARTDETAIL_PRODUCT')
    ALTER TABLE [dbo].[CART_DETAIL] WITH CHECK ADD CONSTRAINT FK_CARTDETAIL_PRODUCT FOREIGN KEY([ProductID]) REFERENCES [dbo].[PRODUCT] ([ProductID]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_ORDERDETAIL_ORDER')
    ALTER TABLE [dbo].[ORDER_DETAIL] WITH CHECK ADD CONSTRAINT FK_ORDERDETAIL_ORDER FOREIGN KEY([OrderID]) REFERENCES [dbo].[ORDERS] ([OrderID]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_ORDERDETAIL_PRODUCT')
    ALTER TABLE [dbo].[ORDER_DETAIL] WITH CHECK ADD CONSTRAINT FK_ORDERDETAIL_PRODUCT FOREIGN KEY([ProductID]) REFERENCES [dbo].[PRODUCT] ([ProductID]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_ORDER_COUPON')
    ALTER TABLE [dbo].[ORDERS] WITH CHECK ADD CONSTRAINT FK_ORDER_COUPON FOREIGN KEY([CouponID]) REFERENCES [dbo].[COUPON] ([CouponID]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_ORDER_CUSTOMER')
    ALTER TABLE [dbo].[ORDERS] WITH CHECK ADD CONSTRAINT FK_ORDER_CUSTOMER FOREIGN KEY([CustomerID]) REFERENCES [dbo].[ACCOUNT] ([AccountID]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_PAYMENT_ORDER')
    ALTER TABLE [dbo].[PAYMENT] WITH CHECK ADD CONSTRAINT FK_PAYMENT_ORDER FOREIGN KEY([OrderID]) REFERENCES [dbo].[ORDERS] ([OrderID]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_PRODUCT_CATEGORY')
    ALTER TABLE [dbo].[PRODUCT] WITH CHECK ADD CONSTRAINT FK_PRODUCT_CATEGORY FOREIGN KEY([CategoryID]) REFERENCES [dbo].[CATEGORY] ([CategoryID]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_REVIEW_CUSTOMER')
    ALTER TABLE [dbo].[PRODUCT_REVIEW] WITH CHECK ADD CONSTRAINT FK_REVIEW_CUSTOMER FOREIGN KEY([CustomerID]) REFERENCES [dbo].[ACCOUNT] ([AccountID]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_REVIEW_PRODUCT')
    ALTER TABLE [dbo].[PRODUCT_REVIEW] WITH CHECK ADD CONSTRAINT FK_REVIEW_PRODUCT FOREIGN KEY([ProductID]) REFERENCES [dbo].[PRODUCT] ([ProductID]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_SHOPREVIEW_CUSTOMER')
    ALTER TABLE [dbo].[SHOP_REVIEW] WITH CHECK ADD CONSTRAINT FK_SHOPREVIEW_CUSTOMER FOREIGN KEY([CustomerID]) REFERENCES [dbo].[ACCOUNT] ([AccountID]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_TICKET_CUSTOMER')
    ALTER TABLE [dbo].[SUPPORT_TICKET] WITH CHECK ADD CONSTRAINT FK_TICKET_CUSTOMER FOREIGN KEY([CustomerID]) REFERENCES [dbo].[ACCOUNT] ([AccountID]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_TICKET_EMPLOYEE')
    ALTER TABLE [dbo].[SUPPORT_TICKET] WITH CHECK ADD CONSTRAINT FK_TICKET_EMPLOYEE FOREIGN KEY([EmployeeID]) REFERENCES [dbo].[ACCOUNT] ([AccountID]);
GO

-- =============================================================
-- PHẦN 5: SEED DỮ LIỆU BAN ĐẦU (role, cột avatar, admin, category, product)
-- =============================================================

-- 5.1 Vai trò — RoleID PHẢI đúng thứ tự 1=Admin, 2=Nhân viên, 3=Khách hàng vì code hard-code
IF NOT EXISTS (SELECT 1 FROM [dbo].[ROLE_ACCOUNT])
BEGIN
    INSERT INTO [dbo].[ROLE_ACCOUNT] (RoleName) VALUES
    (N'Admin'),
    (N'Nhân viên'),
    (N'Khách hàng');
END
GO

-- 5.2 Cột Avatar cho tính năng đổi ảnh đại diện
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'ACCOUNT' AND COLUMN_NAME = 'AvatarURL'
)
BEGIN
    ALTER TABLE [dbo].[ACCOUNT] ADD AvatarURL VARCHAR(500) NULL;
END
GO

-- 5.3 Tài khoản Admin đầu tiên (mật khẩu lưu dạng thường, không mã hoá — đúng cách LoginServlet hiện tại so sánh)
IF NOT EXISTS (SELECT 1 FROM [dbo].[ACCOUNT] WHERE Email = 'admin@kennedystore.vn')
BEGIN
    INSERT INTO [dbo].[ACCOUNT]
        (FullName, Email, PasswordHash, Phone, Address, DateOfBirth, Status, RoleID)
    VALUES
        (N'Quản trị viên', 'admin@kennedystore.vn', 'Admin@123', '0900000000', N'', NULL, 'ACTIVE', 1);
END
GO

-- 5.4 Danh mục — thứ tự insert quyết định CategoryID: 1=Dụng cụ học tập, 2=Mỹ thuật, 3=Tài liệu học tập, 4=Thiết bị chuyên dụng
IF NOT EXISTS (SELECT 1 FROM [dbo].[CATEGORY])
BEGIN
    INSERT INTO [dbo].[CATEGORY] (CategoryName) VALUES
    (N'Dụng cụ học tập'),
    (N'Mỹ thuật'),
    (N'Tài liệu học tập'),
    (N'Thiết bị chuyên dụng');
END
GO

-- 5.5 Sản phẩm mẫu
IF NOT EXISTS (SELECT 1 FROM [dbo].[PRODUCT])
BEGIN
    INSERT INTO [dbo].[PRODUCT]
        (ProductName, Description, Price, Quantity, ImageURL, Status, CategoryID)
    VALUES
    -- ===== Dụng cụ học tập (CategoryID = 1) =====
    (N'Bộ bút bi Thiên Long TL-027 (hộp 10 cây)',
     N'Bút bi mực xanh, ngòi 0.5mm, viết êm tay, phù hợp học sinh - sinh viên.',
     45000, 150, '/assets/img/products/but-bi-thien-long.jpg', 'ACTIVE', 1),

    (N'Vở kẻ ngang Campus 200 trang (lốc 5 quyển)',
     N'Giấy trắng mịn, định lượng 70gsm, chống lem mực, đóng gáy chắc chắn.',
     62000, 200, '/assets/img/products/vo-campus.jpg', 'ACTIVE', 1),

    (N'Balo học sinh chống gù M-Tour',
     N'Chất liệu vải chống thấm, đệm lưng thoáng khí, có ngăn đựng laptop 15.6 inch.',
     359000, 60, '/assets/img/products/balo-mtour.jpg', 'ACTIVE', 1),

    -- ===== Mỹ thuật (CategoryID = 2) =====
    (N'Bộ màu nước Reeves 24 màu',
     N'Màu nước gốc nước an toàn, lên màu tươi, kèm cọ vẽ và bảng pha màu mini.',
     189000, 80, '/assets/img/products/mau-nuoc-reeves.jpg', 'ACTIVE', 2),

    (N'Sổ vẽ ký họa Croquis 100 trang',
     N'Giấy dày 120gsm phù hợp vẽ chì, vẽ bút mực, bìa cứng chống cong vênh.',
     75000, 100, '/assets/img/products/so-croquis.jpg', 'ACTIVE', 2),

    (N'Bộ bút chì màu Staedtler 36 màu',
     N'Lõi chì mềm mịn, độ bền màu cao, hộp thiếc tiện bảo quản và mang theo.',
     320000, 45, '/assets/img/products/but-chi-mau-staedtler.jpg', 'ACTIVE', 2),

    -- ===== Tài liệu học tập (CategoryID = 3) =====
    (N'Combo bộ tài liệu luyện thi IELTS Full 4 kỹ năng',
     N'Trọn bộ tài liệu Listening - Speaking - Reading - Writing kèm đáp án chi tiết, cập nhật format mới nhất.',
     149000, 500, '/assets/img/products/tai-lieu-ielts.jpg', 'ACTIVE', 3),

    (N'Bộ đề luyện thi vào lớp 10 môn Toán - Văn - Anh',
     N'Tổng hợp đề thi các trường chuyên trên cả nước 5 năm gần nhất, có lời giải chi tiết.',
     99000, 500, '/assets/img/products/de-luyen-lop10.jpg', 'ACTIVE', 3),

    (N'Trọn bộ giáo trình tin học văn phòng Word - Excel - PowerPoint',
     N'Học từ cơ bản đến nâng cao, có video hướng dẫn thực hành kèm file bài tập mẫu.',
     129000, 500, '/assets/img/products/office-learning.jpg', 'ACTIVE', 3),

    (N'Bộ sách phát triển tư duy cho bé 2-5 tuổi',
     N'Tổng hợp sách tô màu, làm quen chữ cái - số đếm, hình ảnh minh họa sinh động.',
     89000, 300, '/assets/img/products/sach-be-2-5-tuoi.jpg', 'ACTIVE', 3),

    -- ===== Thiết bị chuyên dụng (CategoryID = 4) =====
    (N'Máy tính cầm tay Casio FX-580VN X',
     N'Hỗ trợ đầy đủ các phép tính THPT - Đại học, màn hình hiển thị tự nhiên Natural Display.',
     450000, 70, '/assets/img/products/casio-fx580.jpg', 'ACTIVE', 4),

    (N'Đèn học chống cận LED cảm ứng',
     N'3 chế độ ánh sáng, chỉnh độ sáng bằng cảm ứng, tiết kiệm điện, bảo vệ mắt.',
     259000, 40, '/assets/img/products/den-hoc-led.jpg', 'ACTIVE', 4);
END
GO

-- =============================================================
-- PHẦN 6: MIGRATION — NOTIFICATION (thông báo 2 chiều Admin/NV <-> Khách)
-- =============================================================
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'NOTIFICATION' AND COLUMN_NAME = 'RecipientID'
)
BEGIN
    ALTER TABLE [dbo].[NOTIFICATION] ADD RecipientID INT NULL;
END
GO

IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'NOTIFICATION' AND COLUMN_NAME = 'IsRead'
)
BEGIN
    ALTER TABLE [dbo].[NOTIFICATION] ADD IsRead BIT NOT NULL DEFAULT(0);
END
GO

IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'NOTIFICATION' AND COLUMN_NAME = 'RelatedOrderID'
)
BEGIN
    ALTER TABLE [dbo].[NOTIFICATION] ADD RelatedOrderID INT NULL;
END
GO

IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'NOTIFICATION' AND COLUMN_NAME = 'Type'
)
BEGIN
    ALTER TABLE [dbo].[NOTIFICATION] ADD Type VARCHAR(30) NULL;
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_NOTIFICATION_RECIPIENT')
BEGIN
    ALTER TABLE [dbo].[NOTIFICATION]
        ADD CONSTRAINT FK_NOTIFICATION_RECIPIENT FOREIGN KEY (RecipientID) REFERENCES [dbo].[ACCOUNT](AccountID);
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_NOTIFICATION_ORDER')
BEGIN
    ALTER TABLE [dbo].[NOTIFICATION]
        ADD CONSTRAINT FK_NOTIFICATION_ORDER FOREIGN KEY (RelatedOrderID) REFERENCES [dbo].[ORDERS](OrderID);
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_NOTIFICATION_RECIPIENT_CREATED')
BEGIN
    CREATE INDEX IX_NOTIFICATION_RECIPIENT_CREATED
        ON [dbo].[NOTIFICATION] (RecipientID, CreatedDate DESC);
END
GO

-- =============================================================
-- PHẦN 7: MIGRATION — SUPPORT_TICKET (nhân viên/admin trả lời ticket)
-- =============================================================
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'SUPPORT_TICKET' AND COLUMN_NAME = 'Reply'
)
BEGIN
    ALTER TABLE [dbo].[SUPPORT_TICKET] ADD Reply NVARCHAR(MAX) NULL;
END
GO

IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'SUPPORT_TICKET' AND COLUMN_NAME = 'RepliedDate'
)
BEGIN
    ALTER TABLE [dbo].[SUPPORT_TICKET] ADD RepliedDate DATETIME NULL;
END
GO

-- =============================================================
-- PHẦN 8: MIGRATION — FLASH SALE (khối khuyến mãi trang chủ)
-- Bảng MỚI, tách biệt hoàn toàn với PROMOTION_POSTER (banner carousel).
-- =============================================================
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'FLASH_SALE')
BEGIN
    CREATE TABLE [dbo].[FLASH_SALE](
        [FlashSaleID] INT IDENTITY(1,1) NOT NULL,
        [Title] NVARCHAR(200) NOT NULL,
        [Status] VARCHAR(20) NOT NULL DEFAULT ('ACTIVE'),
        PRIMARY KEY CLUSTERED ([FlashSaleID] ASC)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'FLASH_SALE_ITEM')
BEGIN
    CREATE TABLE [dbo].[FLASH_SALE_ITEM](
        [ItemID] INT IDENTITY(1,1) NOT NULL,
        [FlashSaleID] INT NOT NULL,
        [ProductID] INT NOT NULL,
        [DiscountPercent] DECIMAL(5,2) NOT NULL,
        [DisplayOrder] INT NOT NULL DEFAULT (0),
        PRIMARY KEY CLUSTERED ([ItemID] ASC),
        CONSTRAINT FK_FSITEM_SALE FOREIGN KEY ([FlashSaleID]) REFERENCES [dbo].[FLASH_SALE]([FlashSaleID]) ON DELETE CASCADE,
        CONSTRAINT FK_FSITEM_PRODUCT FOREIGN KEY ([ProductID]) REFERENCES [dbo].[PRODUCT]([ProductID]),
        CONSTRAINT UQ_FSITEM_SALE_PRODUCT UNIQUE ([FlashSaleID], [ProductID]),
        CONSTRAINT CK_FSITEM_DISCOUNT CHECK ([DiscountPercent] > 0 AND [DiscountPercent] <= 90)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM [dbo].[FLASH_SALE])
BEGIN
    INSERT INTO [dbo].[FLASH_SALE] (Title, Status) VALUES (N'Mùa tựu trường - Deal siêu sướng!', 'ACTIVE');
END
GO

-- =============================================================
-- PHẦN 9: MIGRATION — QUÊN MẬT KHẨU (reset token)
-- =============================================================
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'ACCOUNT' AND COLUMN_NAME = 'ResetToken'
)
BEGIN
    ALTER TABLE [dbo].[ACCOUNT] ADD ResetToken VARCHAR(100) NULL;
END
GO

IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'ACCOUNT' AND COLUMN_NAME = 'ResetTokenExpiry'
)
BEGIN
    ALTER TABLE [dbo].[ACCOUNT] ADD ResetTokenExpiry DATETIME NULL;
END
GO

-- =============================================================
-- PHẦN 10: KIỂM TRA LẠI TOÀN BỘ SAU KHI CHẠY
-- =============================================================
SELECT RoleID, RoleName FROM ROLE_ACCOUNT ORDER BY RoleID;

SELECT AccountID, Email, PasswordHash, Status, RoleID, AvatarURL, ResetToken, ResetTokenExpiry
FROM ACCOUNT
WHERE Email = 'admin@kennedystore.vn';

SELECT CategoryID, CategoryName FROM CATEGORY ORDER BY CategoryID;

SELECT ProductID, ProductName, Price, CategoryID, Status FROM PRODUCT ORDER BY CategoryID, ProductID;

SELECT COLUMN_NAME, DATA_TYPE, IS_NULLABLE FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'NOTIFICATION';

SELECT COLUMN_NAME, DATA_TYPE, IS_NULLABLE FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'SUPPORT_TICKET';

SELECT * FROM FLASH_SALE;

USE [master]
GO
ALTER DATABASE [KENEDY_STORE] SET  READ_WRITE
GO
