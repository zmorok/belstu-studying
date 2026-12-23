use Realtor_DB;
go

-- свёртка по месяцам аренды каждого клиента,
-- если у одного несколько аренд в месяце,
-- + нумерация месяцев аренды для каждого клиента, начиная с последнего месяца
with ServiceData as
(
    select
        user_id,
        year(start_date) as y,
        month(start_date) as m,
        sum(amount) as month_sum,
        row_number() over
        (
            partition by user_id
            order by year(start_date) desc, month(start_date) desc
        ) as rn
    from Bookings
    group by
        user_id,
        year(start_date),
        month(start_date)
)
select
    user_id as N'Клиент',
    concat(y, '-', right('0' + cast(m as varchar(2)), 2)) as N'Период',
    month_sum as N'Сумма за аренду'
from ServiceData
where rn <= 6
order by user_id, y desc, m desc;