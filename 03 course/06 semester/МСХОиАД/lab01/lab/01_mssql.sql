use Realtor_DB;
go

-- ====== роли ======
create table Roles (
    role_id          int not null constraint PK_Roles_role_id primary key identity(1,1),
    name             nvarchar(100) not null
);

-- ====== пользователи ======
create table Users (
    user_id          int not null constraint PK_Users_user_id primary key identity(1,1),
    role_id          int not null constraint FK_Users_role_id foreign key references Roles(role_id),
    email            nvarchar(320) not null constraint UQ_Users_email unique,
    phone            nvarchar(32) NULL,
    password         nvarchar(255) not null,
    fullname         nvarchar(200) not null,
    status           tinyint not null constraint DF_Users_status default(1)
                                      constraint CK_Users_status check (status in (1, 2, 3)),  -- 1=активный, 2=заблокирован, 3=удалён
    created_at       datetime2(3) not null constraint DF_Users_created_at default (SYSUTCDATETIME()),
    updated_at       datetime2(3) null
);


-- ====== города ======
create table Cities (
    city_id          int not null constraint PK_Cities_city_id primary key identity(1,1),
    name             nvarchar(120) not null constraint UQ_Cities_name unique
);

-- ====== районы городов ======
create table Districts (
    district_id       int not null constraint PK_Districts_district_id primary key identity(1,1),
    city_id           int not null constraint FK_Districts_city_id foreign key references Cities(city_id),
    name              nvarchar(120) not null
);

-- ====== тип жилья ======
create table Types (
    type_id           int not null constraint PK_Types_type_id primary key identity(1,1),
    name              nvarchar(80) not null constraint UQ_Types_name unique
);

-- ====== особенности жилья ======
create table Features (
    feature_id        int not null constraint PK_Features_feature_id primary key identity(1,1),
    name              nvarchar(120) not null constraint UQ_Features_name unique
);


-- ====== жильё ======
create table Houses (
    house_id       int not null constraint PK_Houses_house_id primary key identity(1,1),
    owner_id       int not null constraint FK_Houses_owner_id foreign key references Users(user_id),
    city_id        int not null constraint FK_Houses_city_id foreign key references Cities(city_id),
    district_id    int null constraint FK_Houses_district_id foreign key references Districts(district_id),
    type_id        int not null constraint FK_Houses_type_id foreign key references Types(type_id),

    title            nvarchar(200) not null,
    description      nvarchar(MAX) NULL,
    house_rules      nvarchar(MAX) NULL,

    rooms            tinyint null,
    bedrooms         tinyint null,
    bathrooms        tinyint null,
    area             decimal(7,2) null,

    pets_allowed      bit not null constraint DF_Houses_pets_allowed default (0),
    smoking_allowed   bit not null constraint DF_Houses_smoking_allowed default (0),

    type_of_rental   tinyint not null constraint DF_Houses_type_of_rental default (1)
                                      constraint CK_Houses_type_of_rental check (type_of_rental in (1,2)), -- 1=посуточно, 2=помесячно

    price 			 decimal(12,2) not null,
    deposit          decimal(12,2) not null constraint DF_Houses_deposit default (0),
    constraint CK_Houses_price_deposit_non_negative check (price >= 0 and deposit >= 0),

    status           tinyint not null constraint DF_Houses_status default (1)
                                      constraint CK_Houses_status check (status between 1 and 5), -- 1=черновик, 2=на модерации, 3=активно, 4=отклонено, 5=в архиве
    created_at       datetime2(3) not null constraint DF_Houses_created_at default (SYSUTCDATETIME()),
    updated_at       datetime2(3) null,
);

create table HousesPhotos (
    photo_id         bigint not null constraint PK_Houses_Photos_photo_id primary key identity(1,1),
    house_id         int not null constraint FK_Houses_Photos_house_id foreign key references Houses(house_id),
    url              nvarchar(1000) not null,
    created_at       datetime2(3) not null constraint DF_Houses_Photos_created_at default (SYSUTCDATETIME())
);

create table HouseFeatures (
    house_feature_id    int not null constraint PK_HouseFeatures_house_feature_id primary key identity(1,1),
    house_id            int not null constraint FK_HouseFeatures_house_id foreign key references Houses(house_id),
    feature_id          int not null constraint FK_HouseFeatures_feature_id foreign key references Features(feature_id),
    created_at  datetime2(3) not null constraint DF_HouseFeatures_created_at default (SYSUTCDATETIME()),
);


-- ====== избранное арендатора ======
create table Favorites (
    user_id          int not null constraint FK_Favorites_user_id foreign key references Users(user_id),
    house_id         int not null constraint FK_Favorites_house_id foreign key references Houses(house_id),
    created_at       datetime2(3) not null constraint DF_Favorites_created_at default (SYSUTCDATETIME()),
    constraint PK_Favorites primary key (user_id, house_id)
);

-- ====== уведомления пользователя ======
create table Notifications (
    notification_id   int not null constraint PK_Notifications_notification_id primary key identity(1,1),
    user_id           int not null constraint FK_Notifications_user_id foreign key references Users(user_id),
    type              nvarchar(60) not null,  -- booking_status/payment_due/ticket_update/...
    title             nvarchar(200) not null,
    text              nvarchar(MAX) NULL,
    is_read           bit not null constraint DF_Notifications_is_read default (0),
    created_at        datetime2(3) not null constraint DF_Notifications_created_at default (SYSUTCDATETIME())
);

-- ====== бронь ======
create table Bookings (
    booking_id        int not null constraint PK_Bookings_booking_id primary key identity(1,1),
    house_id          int not null constraint FK_Bookings_house_id foreign key references Houses(house_id),
    user_id           int not null constraint FK_Bookings_user_id foreign key references Users(user_id), -- арендатор

    status            tinyint not null constraint DF_Bookings_status default (1)
                                       constraint CK_Bookings_booking_status check (status between 1 and 6), 
                                       -- 1=ожидает решения, 2=принято, 3=отклонено, 4=отменено, 5=активная аренда, 6=завершено

    start_date        date not null,
    end_date          date not null,
    constraint CK_Bookings_booking_dates check (start_date < end_date),
    
    guests_count      tinyint not null constraint DF_Bookings_guests_count default (1),

    currency            char(3) not null constraint DF_Bookings_currency default ('BYN'),
    amount              decimal(12,2) null,
    deposit             decimal(12,2) null,

    created_at        datetime2(3) not null constraint DF_Bookings_created_at default (SYSUTCDATETIME()),
    accepted_at       datetime2(3) null,
    cancelled_at      datetime2(3) null,
    completed_at      datetime2(3) null,
);

-- ====== договоры ======
create table Contracts (
    contract_id       int not null constraint PK_Contracts_contract_id primary key identity(1,1),
    booking_id        int not null constraint FK_Contracts_booking_id foreign key references Bookings(booking_id)
                                   constraint UQ_Contracts_booking_id unique,

    contract_number   nvarchar(50) not null constraint UQ_Contracts_contract_number unique,
    url               nvarchar(1000) null,

    signed_by_user    datetime2(3) null,
    signed_by_owner   datetime2(3) null,

    created_at        datetime2(3) not null constraint DF_Contracts_created_at default (SYSUTCDATETIME()),
);

-- ====== счета арендатора ======
create table Invoices (
    invoice_id        int not null constraint PK_Invoices_invoice_id primary key identity(1,1),
    booking_id        int not null constraint FK_Invoices_booking_id foreign key references Bookings(booking_id),
    invoice_number    nvarchar(50) not null constraint UQ_Invoices_invoice_number unique,
    status            tinyint not null constraint DF_Invoices_status default (1)
                                       constraint CK_Invoices_invoice_status check (status between 1 and 5),
                                       -- 1=выставлен, 2=оплачен, 3=аннулирован, 4=частично оплачен, 5=возврат выполнен
    
    description       nvarchar(500) null,

    currency          char(3) not null constraint DF_Invoices_currency default ('BYN')
                                       constraint CK_Invoices_currency check (currency in ('BYN', 'RYB', 'USD', 'EUR')),
    amount            decimal(12,2) not null constraint Ck_Invoices_amount check (amount >= 0),
    created_at        datetime2(3) not null constraint DF_Invoices_created_at default (SYSUTCDATETIME()),
    deadline          datetime2(3) null
);

-- ====== платежи арендатора ======
create table Payments (
    payment_id        int not null constraint PK_Payments_payment_id primary key identity(1,1),
    invoice_id        int not null constraint FK_Payments_invoice_id foreign key references Invoices(invoice_id),
    status            tinyint not null constraint DF_Payments_status default (1)
                                       constraint CK_Payments_status check (status between 1 and 4),
                                       -- 1=ожидает оплаты, 2=успешно, 3=ошибка, 4=возврат выполнен

    payment_type      nvarchar(40) not null check (payment_type in ('card', 'bank', 'cash')),
    currency          char(3) not null constraint DF_Payments_currency default ('BYN')
                                       constraint CK_Payments_currency check (currency in ('BYN', 'RYB', 'USD', 'EUR')),
    amount            decimal(12,2) not null constraint CK_Payments_amount check (amount >= 0),

    created_at        datetime2(3) not null constraint DF_Payments_created_at default (SYSUTCDATETIME()),
    paid_at           datetime2(3) null
);

-- ====== выплаты арендодателям ======
create table OwnerPayouts (
    payout_id         int not null constraint PK_OwnerPayouts_payout_id primary key identity(1,1),
    booking_id        int not null constraint FK_OwnerPayouts_booking_id foreign key references Bookings(booking_id)
                                   constraint UQ_OwnerPayouts_booking_id unique,

    status            tinyint not null constraint DF_OwnerPayouts_status default (1)
                                       constraint CK_OwnerPayouts_status check (status in (1,2,3)), -- 1=Planned, 2=Paid, 3=Cancelled
    
    currency          char(3) not null constraint DF_OwnerPayouts_currency default ('BYN')
                                       constraint CK_OwnerPayouts_currency check (currency in ('BYN', 'RYB', 'USD', 'EUR')),
    amount            decimal(12,2) not null constraint CK_OwnerPayouts_amount check (amount >= 0),
    planned_at        datetime2(3) not null constraint DF_OwnerPayouts_planned_at default (SYSUTCDATETIME()),
    paid_at           datetime2(3) null
);

-- ====== отзывы ======
create table Reviews (
    review_id         int not null constraint PK_Reviews_review_id primary key identity(1,1),
    booking_id        int not null constraint FK_Reviews_booking_id foreign key references Bookings(booking_id)
                                   constraint UQ_Reviews_booking_id unique,
    rating            tinyint not null check (rating between 1 and 5),
    text              nvarchar(2000) null,
    created_at        datetime2(3) not null constraint DF_Reviews_created_at default (SYSUTCDATETIME())
);

-- ====== тикет в поддержку ======
create table SupportTickets (
    ticket_id         int not null constraint PK_SupportTickets_ticket_id primary key identity(1,1),
    
    author_id         int not null constraint FK_SupportTickets_author_id foreign key references Users(user_id),
    solver_id         int null constraint FK_SupportTickets_solver_id foreign key references Users(user_id),
    booking_id        int null constraint FK_SupportTickets_booking_id foreign key references Bookings(booking_id),
    house_id          int null constraint FK_SupportTickets_house_id foreign key references Houses(house_id),

    status            tinyint not null constraint DF_SupportTicketsf_status default (1)
                                       constraint CK_SupportTickets_status check (status between 1 and 3),
                                       --  1=открыт, 2=в работе, 3=закрыт

    title             nvarchar(200) not null,
    created_at        datetime2(3) not null constraint DF_SupportTickets_created_at default (SYSUTCDATETIME()),
    closed_at         datetime2(3) NULL,
);

-- ====== сообщения тикета ======
create table TicketMessages (
    message_id        int not null constraint PK_TicketMessages_message_id primary key identity(1,1),
    ticket_id         int not null constraint FK_TicketMessages_ticket_id foreign key references SupportTickets(ticket_id),
    
    author_id         int not null constraint FK_TicketMessages_author_id foreign key references Users(user_id),
    text              nvarchar(MAX) not null,
    created_at        datetime2(3) not null constraint DF_TicketMessages_created_at default (SYSUTCDATETIME())
);

-- ====== вложенния тикета ======
create table TicketAttachments (
    attachment_id     bigint not null constraint PK_TicketAttachments_attachment_id primary key identity(1,1),
    message_id        int not null constraint FK_TicketAttachments_message_id foreign key references TicketMessages(message_id),
    url               nvarchar(1000) not null,
    filename          nvarchar(260) null,
    type              nvarchar(100) null
);

-- ====== логирование действий ======
create table AuditLog (
    audit_id          int not null constraint PL_AuditLog_audit_id primary key identity(1,1),
    user_id           int null constraint FK_AuditLog_user_id foreign key references Users(user_id),
    action            nvarchar(120) not null,
    object_type       nvarchar(80) not null, -- user/house/booking/...
    object_id         int null,
    created_at        datetime2(3) not null constraint DF_AuditLog_created_at default (SYSUTCDATETIME()),
    ip                nvarchar(64) null,
    browser           nvarchar(400) null,
    data              nvarchar(MAX) null
);