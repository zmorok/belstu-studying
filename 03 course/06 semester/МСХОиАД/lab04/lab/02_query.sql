use Realtor_DB;
go

with ServiceData as
(
    select
        b.booking_id,
        t.name as type_name,
        b.start_date,
        b.amount,
        year(b.start_date) as y,
        month(b.start_date) as m,
        datepart(quarter, b.start_date) as q,
        case
            when month(b.start_date) between 1 and 6 then 1
            else 2
        end as hlf
    from Bookings b
    join Houses h on h.house_id = b.house_id
    join Types t on t.type_id = h.type_id
    where h.type_of_rental = 1 and b.status in (5, 6)
    and b.start_date between '2026-01-01' and '2026-07-01'  -- от 1 января 2026 года до 1 июля 2026 года
)
select 
    type_name as N'Тип услуги',
    count(*) as N'Количество услуг',
    cast(count(*) * 100.0 / sum(count(*)) over () as decimal(10,2)) as N'Процент от общего количества услуг',
    cast(count(*) * 100.0 / max(count(*)) over () as decimal(10,2)) as N'Процент от общего количества услуг'
from ServiceData
group by type_name;