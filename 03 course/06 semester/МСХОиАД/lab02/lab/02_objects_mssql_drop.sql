use Realtor_DB;
go

-- TRIGGERS
drop trigger dbo.tr_Users_Audit;
drop trigger dbo.tr_Houses_Audit;
drop trigger dbo.tr_Bookings_Audit;
go

-- VIEWS
drop view dbo.vw_UserUnreadNotifications;
drop view dbo.vw_HousesPublic;
drop view dbo.vw_HouseFeatures;
drop view dbo.vw_BookingSummary;
go

-- INDEXES
drop index UX_Districts_city_name on dbo.Districts;
drop index UX_HouseFeatures_house_feature on dbo.HouseFeatures;

drop index IX_Users_role_id on dbo.Users;

drop index IX_Districts_city_id on dbo.Districts;

drop index IX_Houses_owner_id on dbo.Houses;
drop index IX_Houses_city_id on dbo.Houses;
drop index IX_Houses_district_id on dbo.Houses;
drop index IX_Houses_type_id on dbo.Houses;
drop index IX_Houses_search on dbo.Houses;

drop index IX_HousesPhotos_house_id on dbo.HousesPhotos;

drop index IX_HouseFeatures_feature_id on dbo.HouseFeatures;

drop index IX_Favorites_house_id on dbo.Favorites;

drop index IX_Notifications_user_id on dbo.Notifications;
drop index IX_Notifications_user_unread on dbo.Notifications;

drop index IX_Bookings_house_id on dbo.Bookings;
drop index IX_Bookings_user_id on dbo.Bookings;

drop index IX_Invoices_booking_id on dbo.Invoices;

drop index IX_Payments_invoice_id on dbo.Payments;

drop index IX_Contracts_booking_id on dbo.Contracts;

drop index IX_OwnerPayouts_booking_id on dbo.OwnerPayouts;

drop index IX_Reviews_booking_id on dbo.Reviews;

drop index IX_SupportTickets_author_id on dbo.SupportTickets;
drop index IX_SupportTickets_solver_id on dbo.SupportTickets;
drop index IX_SupportTickets_booking_id on dbo.SupportTickets;
drop index IX_SupportTickets_house_id on dbo.SupportTickets;
drop index IX_SupportTickets_queue on dbo.SupportTickets;

drop index IX_TicketMessages_ticket_id on dbo.TicketMessages;
drop index IX_TicketMessages_author_id on dbo.TicketMessages;
drop index IX_TicketMessages_ticket_created on dbo.TicketMessages;

drop index IX_TicketAttachments_message_id on dbo.TicketAttachments;

drop index IX_AuditLog_user_id on dbo.AuditLog;
go