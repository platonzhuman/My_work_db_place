select s.ID, s.sizeid, s.portionrate,
       cs.ID as base_id, cs.ShortName as base_name,
       cs.GroupID as group_id, g.Description as group_name
from size s
join bm_classifierSizes cs on cs.ID = s.BaseSizeID
join bm_classifierSizesGroup g on g.ID = cs.GroupID
where s.ID in (select SizeID from product)
order by s.ID;

select concat('update dim_ranges set base_external_id = ', cs.ID,
              ', base_name = ''', cs.ShortName, '''',
              ', base_group_id = ', cs.GroupID,
              ', base_group_name = ''', g.Description, '''',
              ', is_actual = true where external_id = ', s.ID, ';') as sql
from size s
join bm_classifierSizes cs on cs.ID = s.BaseSizeID
join bm_classifierSizesGroup g on g.ID = cs.GroupID
where s.ID in (select SizeID from product)
order by s.ID;

select concat('insert into dim_ranges(external_id, name, factor, base_external_id, base_name, base_group_id, base_group_name, is_actual) values (',
              s.ID, ', ''', s.sizeid, ''', ', s.portionrate, ', ',
              cs.ID, ', ''', cs.ShortName, ''', ', cs.GroupID, ', ''', g.Description, ''', true);') as sql
from size s
join bm_classifierSizes cs on cs.ID = s.BaseSizeID
join bm_classifierSizesGroup g on g.ID = cs.GroupID
where s.ID in (select SizeID from product)
order by s.ID;
