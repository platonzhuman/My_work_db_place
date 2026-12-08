-- продажи по годам и кварталам
select p.year, p.quarter,
	sum(case when t.external_id = 211 then f.amount else 0 end) as cash_amount,
	sum(case when t.external_id = 216 then f.amount else 0 end) as cashless_amount,
	sum(case when t.external_id not in (211, 216) then f.amount else 0 end) as other_amount,
	sum(f.ticket_count) as ticket_count
from fact_sales as f
inner join dim_periods as p on p.id = f.period_id
inner join dim_payment_types as t on t.id = f.payment_type_id
group by p.year, p.quarter
order by p.year, p.quarter;


-- сравнение месяцев
with cte_sales as
(
	select p.year, p.month,
		sum(case when t.external_id = 211 then f.amount else 0 end) as cash_amount,
		sum(case when t.external_id = 216 then f.amount else 0 end) as cashless_amount
	from fact_sales as f
	inner join dim_periods as p on p.id = f.period_id
	inner join dim_payment_types as t on t.id = f.payment_type_id
	where p.year in (2021, 2022)
	group by p.year, p.month
),
cte_months as
(
	select generate_series(1, 12) as month
)
select
	2021 as prev_year, m.month as prev_month,
	2022 as cur_year, m.month as cur_month,
	coalesce(prev.cash_amount, 0) as prev_cash_amount,
	coalesce(prev.cashless_amount, 0) as prev_cashless_amount,
	coalesce(cur.cash_amount, 0) as cur_cash_amount,
	coalesce(cur.cashless_amount, 0) as cur_cashless_amount
from cte_months as m
left join cte_sales as prev on prev.year = 2021 and prev.month = m.month
left join cte_sales as cur on cur.year = 2022 and cur.month = m.month
order by
	m.month;
