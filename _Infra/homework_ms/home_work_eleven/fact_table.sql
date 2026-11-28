do $$
begin
	begin
		drop table if exists fact_table cascade;
		drop sequence if exists seq_fact_table;
		raise notice 'старое удалено';
	end;
	commit;

	begin
		create sequence seq_fact_table;

		create table fact_table
		(
			id bigint primary key default nextval('seq_fact_table'),
			nom_id bigint not null,
			izmer_id bigint not null,
			group_id bigint not null,
			vendor_id bigint not null,
			county numeric(18,4) not null,
			amount numeric(18,2) not null,
			date_add timestamp not null,
			time_code integer not null
		);
		comment on table fact_table is 'закупки';
		raise notice 'создана таблица';
	end;
	commit;
	
	begin
		alter table fact_table add constraint fk_fact_table_product foreign key (nom_id)    references dim_products(id);
		alter table fact_table add constraint fk_fact_table_unit    foreign key (izmer_id)  references dim_ranges(id);
		alter table fact_table add constraint fk_fact_table_group   foreign key (group_id)  references dim_categories(id);
		alter table fact_table add constraint fk_fact_table_vendor  foreign key (vendor_id) references dim_vendors(id);
		raise notice 'связи с ресурсами добавлены';
	end;
	commit;
end $$;
