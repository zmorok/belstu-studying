use master;
go

exec sp_configure 'show advanced options', 1;
reconfigure;

exec sp_configure 'clr enabled', 1;
reconfigure;

exec sp_configure 'clr strict security', 0;
reconfigure;
go

alter database Realtor_DB set trustworthy on;
go

-- теперь загрузка сборки Database1.dll
-- в докер надо копировать файл Database1.dll в папку /var/opt/mssql/clr/

use Realtor_DB;
go

create assembly RealtorCLR
from '/var/opt/mssql/clr/Database1.dll'
with permission_set = safe;
go

-- функция
CREATE AGGREGATE dbo.avg_clr (@value FLOAT)
RETURNS FLOAT
EXTERNAL NAME RealtorCLR.[avg_clr];
GO

-- пользовательский тип
CREATE TYPE dbo.passport_clr
EXTERNAL NAME RealtorCLR.passport_clr;
GO

-- показ агрегата
DECLARE @t TABLE (x FLOAT);
INSERT INTO @t VALUES (10), (20), (35), (40), (100);

SELECT dbo.avg_clr(x) AS avg_without_min_max
FROM @t;
GO

-- показ пользовательского типа
CREATE TABLE dbo.UsersDemoCLR
(
    user_id      INT NOT NULL,
    role_id      INT NOT NULL,
    email        NVARCHAR(320) NOT NULL,
    phone        NVARCHAR(32) NULL,
    password     NVARCHAR(255) NOT NULL,
    fullname     NVARCHAR(200) NOT NULL,
    status       TINYINT NOT NULL,
    created_at   DATETIME2(3) NOT NULL,
    updated_at   DATETIME2(3) NULL,
    passport     dbo.passport_clr NULL
);
GO

INSERT INTO dbo.UsersDemoCLR
(
    user_id,
    role_id,
    email,
    phone,
    password,
    fullname,
    status,
    created_at,
    updated_at,
    passport
)
VALUES
(
    1,
    1,
    N'ivanov@example.com',
    N'+375291111111',
    N'pass123',
    N'Иванов Иван Иванович',
    1,
    SYSUTCDATETIME(),
    NULL,
    CONVERT(dbo.passport_clr, N'MP|1234567|MVD Minsk|2018-05-14|AB1234567C001PB1|Belarus')
),
(
    2,
    2,
    N'petrova@example.com',
    N'+375292222222',
    N'pass456',
    N'Петрова Анна Сергеевна',
    1,
    SYSUTCDATETIME(),
    NULL,
    CONVERT(dbo.passport_clr, N'HB|7654321|Ovd Grodno|2020-09-01|KH1234567A111BB1|Belarus')
),
(
    3,
    1,
    N'sidorov@example.com',
    N'+375293333333',
    N'pass789',
    N'Сидоров Пётр Алексеевич',
    2,
    SYSUTCDATETIME(),
    NULL,
    CONVERT(dbo.passport_clr, N'PP|1112223|MVD Brest|2017-12-20|MP9876543C777CC2|Belarus')
);
GO

SELECT
    user_id,
    role_id,
    email,
    phone,
    password,
    fullname,
    status,
    created_at,
    updated_at,
    passport.ToString() AS passport_data
FROM dbo.UsersDemoCLR;
GO

DROP TABLE dbo.UsersDemoCLR;
GO