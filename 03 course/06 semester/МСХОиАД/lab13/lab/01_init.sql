CREATE DATABASE RealtorCube;
GO

USE RealtorCube;
GO

CREATE TABLE DimCity (
    CityKey INT IDENTITY(1,1) PRIMARY KEY,
    CityName NVARCHAR(100) NOT NULL
);

CREATE TABLE DimType (
    TypeKey INT IDENTITY(1,1) PRIMARY KEY,
    TypeName NVARCHAR(100) NOT NULL
);

CREATE TABLE DimDate (
    DateKey INT PRIMARY KEY,
    FullDate DATE NOT NULL,
    [Year] INT NOT NULL,
    [Month] INT NOT NULL,
    MonthName NVARCHAR(20) NOT NULL
);

CREATE TABLE FactServices (
    ServiceKey INT IDENTITY(1,1) PRIMARY KEY,
    CityKey INT NOT NULL,
    TypeKey INT NOT NULL,
    DateKey INT NOT NULL,
    PriceValue DECIMAL(18,2) NOT NULL,
    ServiceCount INT NOT NULL DEFAULT 1,

    CONSTRAINT FK_FactServices_DimCity FOREIGN KEY (CityKey) REFERENCES DimCity(CityKey),
    CONSTRAINT FK_FactServices_DimType FOREIGN KEY (TypeKey) REFERENCES DimType(TypeKey),
    CONSTRAINT FK_FactServices_DimDate FOREIGN KEY (DateKey) REFERENCES DimDate(DateKey)
);


INSERT INTO DimCity (CityName)
VALUES (N'Минск'), (N'Гомель'), (N'Брест');

INSERT INTO DimType (TypeName)
VALUES (N'Аренда'), (N'Продажа'), (N'Оценка');

INSERT INTO DimDate (DateKey, FullDate, [Year], [Month], MonthName)
VALUES
(20260101, '2026-01-01', 2026, 1, N'Январь'),
(20260201, '2026-02-01', 2026, 2, N'Февраль'),
(20260301, '2026-03-01', 2026, 3, N'Март');

INSERT INTO FactServices (CityKey, TypeKey, DateKey, PriceValue, ServiceCount)
VALUES
(1, 1, 20260101, 100, 1),
(1, 2, 20260101, 500, 1),
(1, 3, 20260201, 250, 1),
(2, 1, 20260201, 120, 1),
(2, 2, 20260301, 450, 1),
(3, 1, 20260301, 90, 1),
(3, 3, 20260301, 300, 1);

COMMIT;