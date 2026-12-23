drop trigger tr_Users_Audit;
drop trigger tr_Houses_Audit;
drop trigger tr_Bookings_Audit;

drop view vw_UserUnreadNotifications;
drop view vw_HousesPublic;
drop view vw_HouseFeatures;
drop view vw_BookingSummary;

drop index UX_Districts_city_name;
drop index UX_HouseFeatures_house_feature;

drop index IX_Users_role_id;
drop index IX_Districts_city_id;
drop index IX_Houses_owner_id;
drop index IX_Houses_city_id;
drop index IX_Houses_district_id;
drop index IX_Houses_type_id;
drop index IX_HousesPhotos_house_id;
drop index IX_HouseFeatures_feature_id;
drop index IX_Favorites_house_id;
drop index IX_Notifications_user_id;
drop index IX_Bookings_house_id;
drop index IX_Bookings_user_id;
drop index IX_Invoices_booking_id;
drop index IX_Payments_invoice_id;
drop index IX_SupportTickets_author_id;
drop index IX_SupportTickets_solver_id;
drop index IX_SupportTickets_booking_id;
drop index IX_SupportTickets_house_id;
drop index IX_TicketMessages_ticket_id;
drop index IX_TicketMessages_author_id;
drop index IX_TicketAttachments_message_id;
drop index IX_AuditLog_user_id;

drop index IX_Houses_search;
drop index IX_Notifications_user_unread;
drop index IX_SupportTickets_queue;
drop index IX_TicketMessages_ticket_created;