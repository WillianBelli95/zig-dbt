

{{
    config(
            enabled=true
          )
}}

with cte_juncao_normalizacao as (
select 
		distinct
		case when rfd_zig_locations.name like '%-%' then trim(initcap(split_part(translate(rfd_zig_locations.name, 'áàâãäåāăąÁÂÃÄÅĀĂĄçÇèéêëēĕėęěĒĔĖĘĚìíîïìĩīĭÌÍÎÏÌĨĪĬóôõöōŏőÒÓÔÕÖŌŎŐùúûüũūŭůÙÚÛÜŨŪŬŮ', 'aaaaaaaaaAAAAAAAAAcceeeeeeeeeEEEEEiiiiiiiiIIIIIIIIoooooooOOOOOOOOuuuuuuuuUUUUUUUU'), '-', 1))) end as Cidade, 
		case when rfd_zig_locations.name like '%-%' then trim(upper(split_part(rfd_zig_locations.name, '-', 2))) end as "UF/Provincia",
		case when rfd_countries.name = 'Brasil' then 'Brazil' else initcap(translate(rfd_countries.name, 'áàâãäåāăąÁÂÃÄÅĀĂĄçÇèéêëēĕėęěĒĔĖĘĚìíîïìĩīĭÌÍÎÏÌĨĪĬóôõöōŏőÒÓÔÕÖŌŎŐùúûüũūŭůÙÚÛÜŨŪŬŮ', 'aaaaaaaaaAAAAAAAAAcceeeeeeeeeEEEEEiiiiiiiiIIIIIIIIoooooooOOOOOOOOuuuuuuuuUUUUUUUU')) end as Pais,
		case when rfd_countries.currency in ('Brasil', 'Brazil') then 'BRL' 
		     when rfd_countries.currency = 'Mexico' then 'MXN'
			 else trim(rfd_countries.currency) end as Moeda,
		clientes.place_id as place_id
from
		{{ref('rfd_zig_locations')}}
inner join
		{{ref('rfd_countries')}}
on		
		rfd_zig_locations.countryid = rfd_countries.id
inner join 
		{{ref('rfd_places')}}
on
		rfd_zig_locations.id = rfd_places.ziglocationid 
inner join 		
		{{ref('clientes')}}
on
		rfd_places.id = clientes.place_id  
union  all
select 
		distinct
		trim(initcap(translate(municipioevento,'áàâãäåāăąÁÂÃÄÅĀĂĄçÇèéêëēĕėęěĒĔĖÉĘĚìíîïìĩīĭÌÍÎÏÌĨĪĬóôõöōŏőÒÓÔÕÖŌŎŐùúûüũūŭůÙÚÛÜŨŪŬŮ', 'aaaaaaaaaAAAAAAAAAcceeeeeeeeeeEEEEEiiiiiiiiIIIIIIIIoooooooOOOOOOOOuuuuuuuuUUUUUUUU'))) as Cidade,
		case when municipioevento like 'RIO%JAN%' then 'RJ' 
		     when trim(upper(ufevento)) = 'RN' then 'RJ'
		     when municipioevento like '%Guadalajara%' then 'JALISCO'
			 else trim(upper(ufevento)) end as "UF/Provincia",
		case when paisevento = 'Brasil' then 'Brazil' else initcap(translate(paisevento,'áàâãäåāăąÁÂÃÄÅĀĂĄçÇèéêëēĕėęěĒĔĖĘĚìíîïìĩīĭÌÍÎÏÌĨĪĬóôõöōŏőÒÓÔÕÖŌŎŐùúûüũūŭůÙÚÛÜŨŪŬŮ', 'aaaaaaaaaAAAAAAAAAcceeeeeeeeeEEEEEiiiiiiiiIIIIIIIIoooooooOOOOOOOOuuuuuuuuUUUUUUUU')) end as Pais,
		case when paisevento in ('Brasil', 'Brazil') or paisevento = 'Samoa Americana' and cidade = 'Brasilia' then 'BRL' 
			 when paisevento = 'Mexico' then 'MXN'	
			 else trim(fin_net_contratos.codmoeda) end as Moeda,
		clientes.place_id
from 
		{{ref('fin_net_contratos')}} 
left join
		{{ref('clientes')}} 
on
		fin_net_contratos.codevento = clientes.place_id
order by
		cidade
)
,

cte_normalizacao as (
select  distinct
		case when cidade = 'Agua Claras' then 'Aguas Claras'
			 when cidade IN ('Ar', 'Arcaju') then 'Aracaju'
			 when cidade = 'Aracju' then 'Aracaju'
			 when cidade = 'Arraia Da Ajuda' then 'Arraial D''Ajuda'
			 when cidade = 'Belem Do Para' then 'Belem'
			 when cidade = 'Belo Horinzonte'  then 'Belo Horizonte'
			 when cidade = 'Blumenau' then 'SC'
			 when cidade in ('Brasiia', 'Brasiilia', 'Brasili', 'Braslia') then 'Brasilia'
			 when cidade = 'Capao Da Conoa' then 'Capao Da Canoa'
			 when cidade = 'Cancun Quinatana Roo' and pais = 'Mexico' then 'Cancun'
			 when cidade = 'Caraiva - Porto Seguro' then 'Caraiva'
			 when cidade = 'Chapeci' then 'Chapeco'
			 when cidade = 'Cidade Do Mexio' then 'Cidade Do Mexico'
			 when cidade = 'Conceiaao Do Araguaia' then 'Conceicao do Araguaia'
			 when cidade = 'Coritiba' then 'Curitiba'
			 when cidade = 'Dianapolis' then 'Dianopolis'
			 when cidade in ('Feira De Sanrana', 'Feita De Santana') then 'Feira De Santana'
			 when cidade in ('Florianipolis', 'Florianopolis/Sc') then 'Florianopolis'
			 when cidade in ('Gdl', 'Gld', 'Guadalajara Jal') and pais = 'Mexico' then 'Guadalajara'
			 when cidade in ('Goainia', 'Goiania - Sao Luiz', 'Goianiaa', 'Goias') then 'Goiania'
			 when cidade = 'Jf' then 'Juiz De Fora'
			 when cidade in ('Lauro De Freiats', 'Lauro De Fritas') then 'Lauro De Freitas'
			 when cidade = 'Maceii' then 'Maceio'
			 when cidade = 'Manauas' then 'Manaus'
			 when cidade = 'Monterrey Nuevo Leon' and pais = 'Mexico' then 'Monterrey'
			 when cidade = 'Petripolis' then 'Petropolis'
			 when cidade = 'Poaos De Caldas' then 'Pocos De Caldas'
			 when cidade = 'Recifer' then 'Recife'
			 when cidade in ('Rio De Janeiroe', 'Rio De Janeiroff', 'Rio De Janeito', 'Rio De Janiero', 'Riode Janeiro', 'Rio  De Janeiro') then 'Rio De Janeiro'
			 when cidade = 'Riviera' then 'Riviera De Sao Lourenco'
			 when cidade in ('Slvador','Salvadoor') then 'Salvador'
			 when cidade = 'Sao Bernardo' then 'Sao Bernardo Do Campo'
			 when cidade = 'Sao Caetano' then 'Sao Caetano Do Sul'
			 when cidade in ('Sao Paulo - Sp', 'Sao Paulo Expo', 'Sap Paulo', 'Slvador') then 'Sao Paulo'
			else cidade end cidade,
			
		case when cidade in ('Aracaju','Aracju') then 'SE'
		     when cidade = 'Belem' then 'PA'
		     when cidade = 'Belo Horizonte' then 'MG'
			 when cidade = 'Florianopolis' then 'SC'
			 when cidade = 'Fortaleza' then 'CE'
			 when cidade in ('Gdl', 'Gld', 'Guadalajara Jal') then 'JALISCO'
			 when cidade = 'Goiania' then 'GO'
			 when cidade = 'Gramado' then 'RS'
			 when cidade like '%Guadalajara%' then 'JALISCO'
			 when cidade = 'Lisboa' then 'PT' 
			 when cidade = 'Rio de Janeiro' then 'RJ'
			 when cidade in ('Salvador', 'Slvador') then 'BA'
			 when cidade = 'Sao Paulo' then 'SP'
		else "uf/provincia" end as "uf/provincia",
		
		case when cidade = 'Brasilia' and pais = 'Samoa Americana' then 'Brazil' 
			 when cidade like '%Guadalajara%' then 'Mexico'
			 when cidade = 'Recife' then 'Brazil'
			 when cidade = 'Sao Paulo' and pais = 'Portugal' then 'Brazil'
			 else pais end pais,
		case when pais = 'Mexico' or cidade like '%Guadalajara%' then 'MXN' 
			 when pais = 'Portugal' and cidade <> 'Sao Paulo' then 'EUR'
			 when pais = 'Uruguai' then 'UYU'
			 when pais = 'Costa Rica' then 'CRC'
			 when pais = 'Franca' then 'EUR'
			 when cidade = 'Recife' then 'BRL'
			 when pais = 'Brazil' then 'BRL'
			 when cidade = 'Sao Paulo' then 'BRL'
		     else moeda end as moeda,
		     place_id
from 
		cte_juncao_normalizacao 
left join
		{{ref('data_csv_ibge_cidades')}} 
on
		cte_juncao_normalizacao.cidade = initcap(data_csv_ibge_cidades.nm_municipio)
where 
		cidade not in ('Aramaaan', 'Bh', 'Ou', 'Outro', 'Outros', 'Rio2c - Bacalhau', 'SC')
order by  
		cidade
)

select 
		md5(cidade || "uf/provincia" || pais || moeda || place_id) as id,
		cidade,
		"uf/provincia",
		pais,
		moeda,
		place_id
from 
		cte_normalizacao
order by
		cidade,
		place_id
		