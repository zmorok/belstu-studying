use Realtor_DB;
go

with Duplicates as
(
    select
        booking_id,
        house_id,
        user_id,
        start_date,
        end_date,
        amount,
        status,
        created_at,
        row_number() over
        (
            -- разбитие строк на группы с одинаковыми атрибутами
            partition by house_id, user_id, start_date, end_date, amount, status
            order by booking_id
        ) as duplicate_id
    from Bookings
)
delete from Duplicates
where duplicate_id > 1;