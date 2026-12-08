with
   cte_source as
   (
      select
         s.CompanyID as company_external_id,
         year(v.TicketDate) as [year],
         month(v.TicketDate) as [month],
         v.PaymentTypeID as payment_external_id,
         CAST(sum(v.amount) as decimal(18, 2)) as amount,
         count(distinct v.TicketNumber) as ticket_count
      from [dbo].[vw_SalesTicketInfo] as v
      inner join [dbo].[storages] as s
         on s.ID = v.StorageID
      where
         v.PreviewGroupType = 'POS'
         and v.status = 0
      group by
         s.CompanyID, year(v.TicketDate), month(v.TicketDate), v.PaymentTypeID
   )
select
   ' insert into fact_sales (company_id, period_id, payment_type_id, amount, ticket_count) values (' +
   '(select id from dim_companies where external_id = ' + CAST(company_external_id as varchar(max)) + '),' +
   '(select id from dim_periods where year = ' + CAST([year] as varchar(max)) + ' and month = ' + CAST([month] as varchar(max)) + '),' +
   '(select id from dim_payment_types where external_id = ' + CAST(payment_external_id as varchar(max)) + '),' +
   CAST(amount as varchar(max)) + ',' +
   CAST(ticket_count as varchar(max)) + ');'
from cte_source
order by
   [year], [month], payment_external_id;
