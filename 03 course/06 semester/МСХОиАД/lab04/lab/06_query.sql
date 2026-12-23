use Realtor_DB;
go

with ServiceData as
(
-- свёртка по типам жилья для каждого клиента
-- нумерация типов жилья для каждого клиента, начиная с самого популярного
    select
        b.user_id,
        t.name as type_name,
        count(*) as service_count,
        row_number() over
        (
            partition by b.user_id
            order by count(*) desc
        ) as rn
    from Bookings b
    join Houses h on h.house_id = b.house_id
    join Types t on t.type_id = h.type_id
    group by b.user_id, t.name
)
select
    user_id as N'Клиент',
    type_name as N'Тип жилья',
    service_count as N'Количество услуг'
from ServiceData
where rn < 4
order by user_id;