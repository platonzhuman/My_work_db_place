
select DATEADD from bm_StorageOperations
GROUP BY [DateAdd]

with
   cte_source as
   (
      select
         convert(int, convert(varchar(6), d.Period, 112)) as time_code,
         so.VendorID as vendor_external_id,
         d.CompanyID as company_external_id,
         so.StorageID as storage_external_id,
         so.ProductID as product_external_id,
         p.CategoryID as group_external_id,
         so.RangeID as range_external_id,
         CAST(sum(so.Count) as decimal(18, 4)) as quantity,
         CAST(sum(so.Amount) as decimal(18, 2)) as amount
      from [dbo].[bm_StorageOperations] as so
      inner join [dbo].[bm_JournalBarnetDocs] as d
         on d.ID = so.DocumentID
      inner join [dbo].[vendors] as v
         on v.ID = so.VendorID
      inner join [dbo].[product] as p
         on p.ID = so.ProductID
      where
         so.VendorID <> 0
         and d.IsUse = 1
         and d.Period >= '2020-01-01'
         and d.Period <  '2024-01-01'
      group by
         convert(int, convert(varchar(6), d.Period, 112)), so.VendorID, d.CompanyID, so.StorageID, so.ProductID, p.CategoryID, so.RangeID)
select
   ' insert into fact_table (nom_id, izmer_id, group_id, vendor_id, company_id, storage_id, county, amount, time_code) values (' +
   '(select min(id) from dim_products   where external_id = ' + CAST(product_external_id as varchar(max)) + '),' +
   '(select min(id) from dim_ranges     where external_id = ' + CAST(range_external_id   as varchar(max)) + '),' +
   '(select min(id) from dim_categories where external_id = ' + CAST(group_external_id   as varchar(max)) + '),' +
   '(select min(id) from dim_vendors    where external_id = ' + CAST(vendor_external_id  as varchar(max)) + '),' +
   '(select min(id) from dim_companies  where external_id = ' + CAST(company_external_id as varchar(max)) + '),' +
   '(select min(id) from dim_storages   where external_id = ' + CAST(storage_external_id as varchar(max)) + '),' +
   CAST(quantity as varchar(max)) + ',' +
   CAST(amount   as varchar(max)) + ',' +
   CAST(time_code as varchar(max)) + ');'
from cte_source
order by
   time_code,
   vendor_external_id,
   company_external_id,
   storage_external_id,
   product_external_id,
   group_external_id,
   range_external_id;