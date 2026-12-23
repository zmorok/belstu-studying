use Realtor_DB;
go

with ServiceData as
(
    select
        b.booking_id,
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
    where h.type_of_rental = 1 and b.status in (5, 6)
)
select
    case
        when grouping(y) = 0 and grouping(m) = 0 then N'Месяц'  -- строка "месяц" не был свёрнут в общий итог
        when grouping(y) = 0 and grouping(q) = 0 then N'Квартал' -- по аналогии для каждого типа
        when grouping(y) = 0 and grouping(hlf) = 0 then N'Полугодие'
        when grouping(y) = 0 then N'Год'
    end as N'Тип периода',

    case
        when grouping(y) = 0 and grouping(m) = 0 then concat(y, N'-', right('00' + cast(m as varchar(2)), 2))
        when grouping(y) = 0 and grouping(q) = 0  then concat(y, N' Q', q)
        when grouping(y) = 0 and grouping(hlf) = 0 then concat(y, N' H', hlf)
        when grouping(y) = 0 then cast(y as nvarchar(4))
    end as N'Значение',

    count(*) as N'Количество услуг',
    sum(amount) as N'Стоимость'
from ServiceData
group by grouping sets
((y, m), (y, q), (y, hlf), y)
order by y, m, q, hlf;