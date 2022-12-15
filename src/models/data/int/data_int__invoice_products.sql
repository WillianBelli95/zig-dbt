with cte_numbers as (
	select row_number() over(order by 1) as num
	from pg_catalog.pg_operator a
	cross join pg_catalog.pg_operator b
	limit 100
)
, cte_table_xml as (
select
		id as invoiceid
		--, xml
		, placeid
		, eventid
		, fn.extract_xml_content(replace(xml, 'xmlns="http://www.portalfiscal.inf.br/nfe"', ''), 'NFe/infNFe/det/prod/xProd') as product_name
		, fn.extract_xml_content(replace(xml, 'xmlns="http://www.portalfiscal.inf.br/nfe"', ''), 'NFe/infNFe/det/prod/vProd') as product_value
		, fn.extract_xml_content(replace(xml, 'xmlns="http://www.portalfiscal.inf.br/nfe"', ''), 'NFe/infNFe/det/imposto/vTotTrib') as total_tribute
		,    case
	    when mode = 'nfce' AND xml <> null AND xml ilike '%infNFe%' then TRIM(LEADING '0' FROM substr(split_part(xml, '<infNFe Id="', 2), 29, 9)::TEXT)
        WHEN mode = 'nfce' AND xml <> NULL AND xml ilike '%chNFe%' then TRIM(LEADING '0' FROM substr(split_part(xml, '<chNFe>', 2), 26, 9)::TEXT)
        ELSE null
    END as "numero",
    CASE
        WHEN mode = 'nfce' AND xml <> NULL AND xml ilike '%infNFe%' THEN TRIM(LEADING '0' FROM substr(split_part(xml, '<infNFe Id="', 2), 26, 3)::TEXT)
	    WHEN mode = 'nfce' AND xml <> NULL AND xml ilike '%chNFe%' THEN TRIM(LEADING '0' FROM substr(split_part(xml, '<chNFe>', 2), 23, 3)::TEXT)
	    ELSE null
	END as "serie"
	from {{ref('rfd_invoices')}}
	where id in (
		'0000011a5c61c183ecfd8425b940ceb5988d16fcd8fe'
	,   '00002ee67df98fd8bc116addef5c7a989aeec54d29ea'
	--, '0000401dfc2bf818ca696da9e314162f45ef6c1352e7'
	)
)
select
		placeid,
		eventid,
		invoiceid,
	initcap (trim(split_part(product_name, ',', cte_numbers.num::int))) as product_name,
	nullif(trim(split_part(product_value, ',', cte_numbers.num::int)), '')::float as product_value,
	nullif(trim(split_part(total_tribute, ',', cte_numbers.num::int)), '')::float as total_tribute
from cte_table_xml
cross join cte_numbers
where 1=1
	and cte_numbers.num <= get_array_length(split_to_array(product_name, ','))
	