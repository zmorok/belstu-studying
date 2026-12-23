use Realtor_DB;
go




-- ПРЕДСТАВЛЕНИЯ
-- непрочитанные уведомления пользователя
create or alter view vw_UserUnreadNotifications
as
select
    n.notification_id,
    n.user_id,
    n.type,
    n.title,
    n.text,
    n.created_at
from Notifications n
where n.is_read = 0;
go

-- публичная карточка жилья
create or alter view vw_HousesPublic
as
select
    h.house_id,
    h.title,
    h.price,
    h.deposit,
    h.type_of_rental,
    h.rooms,
    h.bedrooms,
    h.bathrooms,
    h.area,
    h.pets_allowed,
    h.smoking_allowed,
    h.status,
    h.created_at,

    c.city_id,
    c.name as city_name,

    d.district_id,
    d.name as district_name,

    t.type_id,
    t.name as type_name,

    u.user_id as owner_id,
    u.fullname as owner_name
from Houses h
join Cities c on c.city_id = h.city_id
left join Districts d on d.district_id = h.district_id
join Types t on t.type_id = h.type_id
join Users u on u.user_id = h.owner_id;
go

-- вывод фич жилья в виде строки
create or alter view vw_HouseFeatures
as
select
    hf.house_id,
    string_agg(f.name, N', ') within group (order by f.name) as features
from HouseFeatures hf
join Features f on f.feature_id = hf.feature_id
group by hf.house_id;
go

-- сводка бронирований
create or alter view vw_BookingSummary
as
select
    b.booking_id,
    b.status,
    b.start_date,
    b.end_date,
    b.guests_count,
    b.currency,
    b.amount,
    b.deposit,
    b.created_at,
    b.accepted_at,
    b.cancelled_at,
    b.completed_at,

    b.user_id as tenant_id,
    tu.fullname as tenant_name,
    tu.email as tenant_email,

    b.house_id,
    h.title as house_title,
    h.owner_id,
    ou.fullname as owner_name,

    c.name as city_name,
    d.name as district_name
from Bookings b
join Users tu on tu.user_id = b.user_id
join Houses h on h.house_id = b.house_id
join Users ou on ou.user_id = h.owner_id
join Cities c on c.city_id = h.city_id
left join Districts d on d.district_id = h.district_id;
go




-- ИНДЕКСЫ
-- район уникален внутри города
create unique index UX_Districts_city_name on Districts(city_id, name);
go

-- запрет дублей фич
create unique index UX_HouseFeatures_house_feature on HouseFeatures(house_id, feature_id);
go

-- на внешние ключи
create index IX_Users_role_id on Users(role_id);
create index IX_Districts_city_id on Districts(city_id);
create index IX_Houses_owner_id on Houses(owner_id);
create index IX_Houses_city_id on Houses(city_id);
create index IX_Houses_district_id on Houses(district_id);
create index IX_Houses_type_id on Houses(type_id);
create index IX_HousesPhotos_house_id on HousesPhotos(house_id);
create index IX_HouseFeatures_feature_id on HouseFeatures(feature_id);
create index IX_Favorites_house_id on Favorites(house_id);
create index IX_Notifications_user_id on Notifications(user_id);
create index IX_Bookings_house_id on Bookings(house_id);
create index IX_Bookings_user_id on Bookings(user_id);
create index IX_Invoices_booking_id on Invoices(booking_id);
create index IX_Payments_invoice_id on Payments(invoice_id);
create index IX_Contracts_booking_id on Contracts(booking_id);
create index IX_OwnerPayouts_booking_id on OwnerPayouts(booking_id);
create index IX_Reviews_booking_id on Reviews(booking_id);
create index IX_SupportTickets_author_id on SupportTickets(author_id);
create index IX_SupportTickets_solver_id on SupportTickets(solver_id);
create index IX_SupportTickets_booking_id on SupportTickets(booking_id);
create index IX_SupportTickets_house_id on SupportTickets(house_id);
create index IX_TicketMessages_ticket_id on TicketMessages(ticket_id);
create index IX_TicketMessages_author_id on TicketMessages(author_id);
create index IX_TicketAttachments_message_id on TicketAttachments(message_id);
create index IX_AuditLog_user_id on AuditLog(user_id);
go

-- быстрый просмотр жилья
create index IX_Houses_search
on Houses(status, city_id, district_id, type_id, type_of_rental, price)
include (title, rooms, bedrooms, bathrooms, area, pets_allowed, smoking_allowed, created_at);
go

-- уведомления: непрочитанные сверху
create index IX_Notifications_user_unread
on Notifications(user_id, is_read, created_at desc)
include (type, title);
go

-- тикеты
create index IX_SupportTickets_queue
on SupportTickets(status, created_at desc)
include (author_id, solver_id, booking_id, house_id, title, closed_at);
go

-- сообщения тикета
create index IX_TicketMessages_ticket_created
on TicketMessages(ticket_id, created_at)
include (author_id);
go




-- ТРИГГЕР
create or alter trigger tr_Users_Audit
on Users
after insert, update, delete
as
begin
    set nocount on;

    declare @actor_id int = try_convert(int, session_context(N'user_id'));
    declare @ip nvarchar(64) = try_convert(nvarchar(64), session_context(N'ip'));
    declare @browser nvarchar(400) = try_convert(nvarchar(400), session_context(N'browser'));

    insert AuditLog(user_id, action, object_type, object_id, ip, browser, data)
    select
        @actor_id,
        case 
            when i.user_id is not null and d.user_id is null then N'INSERT'
            when i.user_id is not null and d.user_id is not null then N'UPDATE'
            when i.user_id is null and d.user_id is not null then N'DELETE'
        end,
        N'user',
        coalesce(i.user_id, d.user_id),
        @ip,
        @browser,
        concat(
            N'{"deleted":', coalesce(json_query(( 
                select d.user_id, d.role_id, d.email, d.phone, d.fullname, d.status, d.created_at, d.updated_at 
                for json path, without_array_wrapper
                )),
                N'null'
            ),
            N',"inserted":', coalesce(json_query((
                select i.user_id, i.role_id, i.email, i.phone, i.fullname, i.status, i.created_at, i.updated_at
                for json path, without_array_wrapper
                )),
                N'null'
            ),N'}')
        as data
    from inserted i
    full join deleted d on d.user_id = i.user_id;
end
go

create or alter trigger tr_Houses_Audit
on Houses
after insert, update, delete
as
begin
    set nocount on;

    declare @actor_id int = try_convert(int, session_context(N'user_id'));
    declare @ip nvarchar(64) = try_convert(nvarchar(64), session_context(N'ip'));
    declare @browser nvarchar(400) = try_convert(nvarchar(400), session_context(N'browser'));

    insert AuditLog(user_id, action, object_type, object_id, ip, browser, data)
    select
        @actor_id,
        case 
            when i.house_id is not null and d.house_id is null then N'INSERT'
            when i.house_id is not null and d.house_id is not null then N'UPDATE'
            when i.house_id is null and d.house_id is not null then N'DELETE'
        end as action,
        N'house' as object_type,
        coalesce(i.house_id, d.house_id) as object_id,
        @ip,
        @browser,
        concat(
            N'{"deleted":',
            coalesce(json_query((select d.* for json path, without_array_wrapper)),N'null'),
            N',"inserted":',
            coalesce(json_query((select i.* for json path, without_array_wrapper)),N'null'),
            N'}'
        ) as data
    from inserted i
    full join deleted d on d.house_id = i.house_id;
end
go

create or alter trigger tr_Bookings_Audit
on Bookings
after insert, update, delete
as
begin
    set nocount on;

    declare @actor_id int = try_convert(int, session_context(N'user_id'));
    declare @ip nvarchar(64) = try_convert(nvarchar(64), session_context(N'ip'));
    declare @browser nvarchar(400) = try_convert(nvarchar(400), session_context(N'browser'));

    insert AuditLog(user_id, action, object_type, object_id, ip, browser, data)
    select
        @actor_id,
        case 
            when i.booking_id is not null and d.booking_id is null then N'INSERT'
            when i.booking_id is not null and d.booking_id is not null then N'UPDATE'
            when i.booking_id is null and d.booking_id is not null then N'DELETE'
        end as action,
        N'booking' as object_type,
        coalesce(i.booking_id, d.booking_id) as object_id,
        @ip,
        @browser,
        concat(
            N'{"deleted":',
            coalesce(json_query((select d.* for json path, without_array_wrapper)), N'null'),
            N',"inserted":',
            coalesce(json_query((select i.* for json path, without_array_wrapper)), N'null'),
            N'}'
        ) as data
    from inserted i
    full join deleted d on d.booking_id = i.booking_id;
end
go