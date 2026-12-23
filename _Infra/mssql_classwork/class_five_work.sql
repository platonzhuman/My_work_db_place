select * from fact_sales

explain analyze 
select * from fact_sales_details
where product_id = 823
-- Execution Time: 0.514 ms
-- Execution Time: 0.455 ms
-- Execution Time: 0.470 ms

create index ix_fact_sales_details_product_id
on fact_sales_details(product_id)

drop index ix_fact_sales_details_product_id

with d as (
    select period_id as pid, sum(amount) as s
    from fact_sales_details
    group by 1
),
t as (
    select period_id as pid, sum(amount) as s
    from fact_sales
    group by 1
)
select coalesce(d.pid, t.pid) as pid,
       coalesce(d.s, 0) as d_sum,
       coalesce(t.s, 0) as t_sum,
       coalesce(t.s, 0) - coalesce(d.s, 0) as diff
from d
full join t using (pid)
order by 1;



-- /----------------------------------------------
-- 1
explain analyze
select product_id, sum(quantity) as qty
from fact_sales_details
group by 1
order by 2 desc
limit 1;

create index if not exists ix_fsd_product_id
on fact_sales_details(product_id);


-- 2
explain analyze
select product_id, sum(amount) / nullif(sum(quantity), 0) as price
from fact_sales_details
group by 1
order by 2 desc
limit 1;

create index if not exists ix_fsd_product_id
on fact_sales_details(product_id);


-- 3
explain analyze
select product_id, sum(amount) / nullif(sum(quantity), 0) as price
from fact_sales_details
group by 1
order by 2 asc
limit 1;

create index if not exists ix_fsd_product_id
on fact_sales_details(product_id);


-- 4
explain analyze
select payment_type_id, sum(ticket_count) as cnt
from fact_sales
group by 1
order by 2 desc
limit 1;

create index if not exists ix_fs_payment_type_id
on fact_sales(payment_type_id);


-- 5
explain analyze
select period_id, sum(quantity) as qty
from fact_sales_details
group by 1
order by 2 desc
limit 1;

create index if not exists ix_fsd_period_id
on fact_sales_details(period_id);

