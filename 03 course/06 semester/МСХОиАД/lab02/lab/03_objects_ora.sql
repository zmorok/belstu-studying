-- ПРЕДСТАВЛЕНИЯ
create or replace view vw_UserUnreadNotifications as
select
  n.notification_id,
  n.user_id,
  n.type,
  n.title,
  n.text,
  n.created_at
from Notifications n
where n.is_read = 0;

create or replace view vw_HousesPublic as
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

create or replace view vw_HouseFeatures as
select
  hf.house_id,
  listagg(f.name, ', ') within group (order by f.name) as features
from HouseFeatures hf
join Features f on f.feature_id = hf.feature_id
group by hf.house_id;

create or replace view vw_BookingSummary as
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



-- ИНДЕКСЫ
create unique index UX_Districts_city_name on Districts(city_id, name);
create unique index UX_HouseFeatures_house_feature on HouseFeatures(house_id, feature_id);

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
create index IX_SupportTickets_author_id on SupportTickets(author_id);
create index IX_SupportTickets_solver_id on SupportTickets(solver_id);
create index IX_SupportTickets_booking_id on SupportTickets(booking_id);
create index IX_SupportTickets_house_id on SupportTickets(house_id);
create index IX_TicketMessages_ticket_id on TicketMessages(ticket_id);
create index IX_TicketMessages_author_id on TicketMessages(author_id);
create index IX_TicketAttachments_message_id on TicketAttachments(message_id);
create index IX_AuditLog_user_id on AuditLog(user_id);

create index IX_Houses_search on Houses(status, city_id, district_id, type_id, type_of_rental, price);
create index IX_Notifications_user_unread on Notifications(user_id, is_read, created_at desc);
create index IX_SupportTickets_queue on SupportTickets(status, created_at desc);
create index IX_TicketMessages_ticket_created on TicketMessages(ticket_id, created_at);
/



-- ТРИГГЕРЫ
create or replace trigger tr_Users_Audit
after insert or update or delete on Users
for each row
declare
  v_actor_id number := to_number(nullif(sys_context('USERENV','CLIENT_IDENTIFIER'), ''));
  v_ip       varchar2(64) := sys_context('USERENV','IP_ADDRESS');
  v_browser  varchar2(400) := sys_context('USERENV','MODULE');
  v_action   varchar2(10);
  v_obj_id   number;
  v_data     varchar2(4000);
  
  function user_row_json(
    p_user_id number, p_role_id number, p_email varchar2, p_phone varchar2,
    p_fullname varchar2, p_status number, p_created_at timestamp, p_updated_at timestamp
  ) return varchar2 is
  begin
    return json_object(
      'user_id' value p_user_id,
      'role_id' value p_role_id,
      'email' value p_email,
      'phone' value p_phone,
      'fullname' value p_fullname,
      'status' value p_status,
      'created_at' value to_char(p_created_at,'HH24:MI:SS - YYYY-MM-DD'),
      'updated_at' value case when p_updated_at is null then null else to_char(p_updated_at,'HH24:MI:SS - YYYY-MM-DD') end
    );
  end;
begin
  if inserting then
    v_action := 'INSERT'; v_obj_id := :new.user_id;
    v_data := json_object(
      'deleted' value null,
      'inserted' value user_row_json(:new.user_id,:new.role_id,:new.email,:new.phone,:new.fullname,:new.status,:new.created_at,:new.updated_at)
    );
  elsif updating then
    v_action := 'UPDATE'; v_obj_id := :new.user_id;
    v_data := json_object(
      'deleted' value user_row_json(:old.user_id,:old.role_id,:old.email,:old.phone,:old.fullname,:old.status,:old.created_at,:old.updated_at),
      'inserted' value user_row_json(:new.user_id,:new.role_id,:new.email,:new.phone,:new.fullname,:new.status,:new.created_at,:new.updated_at)
    );
  else
    v_action := 'DELETE'; v_obj_id := :old.user_id;
    v_data := json_object(
      'deleted' value user_row_json(:old.user_id,:old.role_id,:old.email,:old.phone,:old.fullname,:old.status,:old.created_at,:old.updated_at),
      'inserted' value null
    );
  end if;

  insert into AuditLog(user_id, action, object_type, object_id, ip, browser, data)
  values (v_actor_id, v_action, 'user', v_obj_id, v_ip, v_browser, v_data);
end;
/

create or replace trigger tr_Houses_Audit
after insert or update or delete on Houses
for each row
declare
  v_actor_id number := to_number(nullif(sys_context('USERENV','CLIENT_IDENTIFIER'), ''));
  v_ip       varchar2(64) := sys_context('USERENV','IP_ADDRESS');
  v_browser  varchar2(400) := sys_context('USERENV','MODULE');
  v_action   varchar2(10);
  v_obj_id   number;
  v_data     varchar2(4000);
  
  function house_row_json(
    p_house_id number, p_owner_id number, p_city_id number, p_district_id number, p_type_id number,
    p_title varchar2,
    p_rooms number, p_bedrooms number, p_bathrooms number, p_area number,
    p_pets_allowed number, p_smoking_allowed number, p_type_of_rental number,
    p_price number, p_deposit number, p_status number,
    p_created_at timestamp, p_updated_at timestamp
  ) return varchar2 is
  begin
    return json_object(
      'house_id' value p_house_id,
      'owner_id' value p_owner_id,
      'city_id' value p_city_id,
      'district_id' value p_district_id,
      'type_id' value p_type_id,
      'title' value p_title,
      'rooms' value p_rooms,
      'bedrooms' value p_bedrooms,
      'bathrooms' value p_bathrooms,
      'area' value p_area,
      'pets_allowed' value p_pets_allowed,
      'smoking_allowed' value p_smoking_allowed,
      'type_of_rental' value p_type_of_rental,
      'price' value p_price,
      'deposit' value p_deposit,
      'status' value p_status,
      'created_at' value to_char(p_created_at,'HH24:MI:SS - YYYY-MM-DD'),
      'updated_at' value case when p_updated_at is null then null else to_char(p_updated_at,'HH24:MI:SS - YYYY-MM-DD') end
    );
  end;
begin
  if inserting then
    v_action := 'INSERT'; v_obj_id := :new.house_id;
    v_data := json_object(
      'deleted' value null,
      'inserted' value house_row_json(
        :new.house_id,:new.owner_id,:new.city_id,:new.district_id,:new.type_id,
        :new.title,
        :new.rooms,:new.bedrooms,:new.bathrooms,:new.area,
        :new.pets_allowed,:new.smoking_allowed,:new.type_of_rental,
        :new.price,:new.deposit,:new.status,
        :new.created_at,:new.updated_at
      )
    );
  elsif updating then
    v_action := 'UPDATE'; v_obj_id := :new.house_id;
    v_data := json_object(
      'deleted' value house_row_json(
        :old.house_id,:old.owner_id,:old.city_id,:old.district_id,:old.type_id,
        :old.title,
        :old.rooms,:old.bedrooms,:old.bathrooms,:old.area,
        :old.pets_allowed,:old.smoking_allowed,:old.type_of_rental,
        :old.price,:old.deposit,:old.status,
        :old.created_at,:old.updated_at
      ),
      'inserted' value house_row_json(
        :new.house_id,:new.owner_id,:new.city_id,:new.district_id,:new.type_id,
        :new.title,
        :new.rooms,:new.bedrooms,:new.bathrooms,:new.area,
        :new.pets_allowed,:new.smoking_allowed,:new.type_of_rental,
        :new.price,:new.deposit,:new.status,
        :new.created_at,:new.updated_at
      )
    );
  else
    v_action := 'DELETE'; v_obj_id := :old.house_id;
    v_data := json_object(
      'deleted' value house_row_json(
        :old.house_id,:old.owner_id,:old.city_id,:old.district_id,:old.type_id,
        :old.title,
        :old.rooms,:old.bedrooms,:old.bathrooms,:old.area,
        :old.pets_allowed,:old.smoking_allowed,:old.type_of_rental,
        :old.price,:old.deposit,:old.status,
        :old.created_at,:old.updated_at
      ),
      'inserted' value null
    );
  end if;

  insert into AuditLog(user_id, action, object_type, object_id, ip, browser, data)
  values (v_actor_id, v_action, 'house', v_obj_id, v_ip, v_browser, v_data);
end;
/

create or replace trigger tr_Bookings_Audit
after insert or update or delete on Bookings
for each row
declare
  v_actor_id number := to_number(nullif(sys_context('USERENV','CLIENT_IDENTIFIER'), ''));
  v_ip       varchar2(64) := sys_context('USERENV','IP_ADDRESS');
  v_browser  varchar2(400) := sys_context('USERENV','MODULE');
  v_action   varchar2(10);
  v_obj_id   number;
  v_data     varchar2(4000);
  
  function booking_row_json(
    p_booking_id number, p_house_id number, p_user_id number, p_status number,
    p_start_date date, p_end_date date, p_guests_count number,
    p_currency char, p_amount number, p_deposit number,
    p_created_at timestamp, p_accepted_at timestamp, p_cancelled_at timestamp, p_completed_at timestamp
  ) return varchar2 is
  begin
    return json_object(
      'booking_id' value p_booking_id,
      'house_id' value p_house_id,
      'user_id' value p_user_id,
      'status' value p_status,
      'start_date' value to_char(p_start_date,'YYYY-MM-DD'),
      'end_date' value to_char(p_end_date,'YYYY-MM-DD'),
      'guests_count' value p_guests_count,
      'currency' value p_currency,
      'amount' value p_amount,
      'deposit' value p_deposit,
      'created_at' value to_char(p_created_at,'HH24:MI:SS - YYYY-MM-DD'),
      'accepted_at' value case when p_accepted_at is null then null else to_char(p_accepted_at,'HH24:MI:SS - YYYY-MM-DD') end,
      'cancelled_at' value case when p_cancelled_at is null then null else to_char(p_cancelled_at,'HH24:MI:SS - YYYY-MM-DD') end,
      'completed_at' value case when p_completed_at is null then null else to_char(p_completed_at,'HH24:MI:SS - YYYY-MM-DD') end
    );
  end;
begin
  if inserting then
    v_action := 'INSERT'; v_obj_id := :new.booking_id;
    v_data := json_object(
      'deleted' value null,
      'inserted' value booking_row_json(
        :new.booking_id,:new.house_id,:new.user_id,:new.status,
        :new.start_date,:new.end_date,:new.guests_count,
        :new.currency,:new.amount,:new.deposit,
        :new.created_at,:new.accepted_at,:new.cancelled_at,:new.completed_at
      )
    );
  elsif updating then
    v_action := 'UPDATE'; v_obj_id := :new.booking_id;
    v_data := json_object(
      'deleted' value booking_row_json(
        :old.booking_id,:old.house_id,:old.user_id,:old.status,
        :old.start_date,:old.end_date,:old.guests_count,
        :old.currency,:old.amount,:old.deposit,
        :old.created_at,:old.accepted_at,:old.cancelled_at,:old.completed_at
      ),
      'inserted' value booking_row_json(
        :new.booking_id,:new.house_id,:new.user_id,:new.status,
        :new.start_date,:new.end_date,:new.guests_count,
        :new.currency,:new.amount,:new.deposit,
        :new.created_at,:new.accepted_at,:new.cancelled_at,:new.completed_at
      )
    );
  else
    v_action := 'DELETE'; v_obj_id := :old.booking_id;
    v_data := json_object(
      'deleted' value booking_row_json(
        :old.booking_id,:old.house_id,:old.user_id,:old.status,
        :old.start_date,:old.end_date,:old.guests_count,
        :old.currency,:old.amount,:old.deposit,
        :old.created_at,:old.accepted_at,:old.cancelled_at,:old.completed_at
      ),
      'inserted' value null
    );
  end if;

  insert into AuditLog(user_id, action, object_type, object_id, ip, browser, data)
  values (v_actor_id, v_action, 'booking', v_obj_id, v_ip, v_browser, v_data);
end;
/