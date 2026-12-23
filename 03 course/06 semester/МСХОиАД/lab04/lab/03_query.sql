use Realtor_DB;
go

declare @n int = 1;

with ServiceData as (
    SELECT
        ROW_NUMBER() OVER (ORDER BY created_at DESC, booking_id DESC) AS RowNum,
        booking_id,
        house_id,
        user_id,
        status,
        start_date,
        end_date,
        amount,
        created_at
    FROM Bookings
)
select * from ServiceData
where RowNum between (@n - 1) * 20 + 1 and @n * 20;