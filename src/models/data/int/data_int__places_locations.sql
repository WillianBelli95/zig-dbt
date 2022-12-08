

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
		trim(upper(clientes.polo)) as Polo,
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
		case when municipioevento like 'RIO%JAN%' then 'RJ' 
			 when trim(upper(ufevento)) = 'RJ' and clientes.polo is null then 'RJ'
			 when trim(upper(ufevento)) = 'RN' then 'RJ'
			 when municipioevento like '%Guadalajara%' then 'JALISCO'
			 else trim(upper(clientes.polo)) end as Polo,
		case when paisevento = 'Brasil' then 'Brazil' else initcap(translate(paisevento,'áàâãäåāăąÁÂÃÄÅĀĂĄçÇèéêëēĕėęěĒĔĖĘĚìíîïìĩīĭÌÍÎÏÌĨĪĬóôõöōŏőÒÓÔÕÖŌŎŐùúûüũūŭůÙÚÛÜŨŪŬŮ', 'aaaaaaaaaAAAAAAAAAcceeeeeeeeeEEEEEiiiiiiiiIIIIIIIIoooooooOOOOOOOOuuuuuuuuUUUUUUUU')) end as Pais,
		case when paisevento in ('Brasil', 'Brazil') or paisevento = 'Samoa Americana' and cidade = 'Brasilia' then 'BRL' 
			 when paisevento = 'Mexico' then 'MXN'	
			 else trim(clientes.country_currence) end as Moeda,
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
			 when cidade IN ('Ar', 'Arcaju') and polo = 'SE' then 'Aracaju'
			 when cidade = 'Aracju' and polo = 'BA' then 'Aracaju'
			 when cidade = 'Arraia Da Ajuda' then 'Arraial D''Ajuda'
			 when cidade = 'Belem Do Para' then 'Belem'
			 when cidade = 'Belo Horinzonte' and polo = 'MG' then 'Belo Horizonte'
			 when cidade = 'Blumenau' and polo = 'SP' then 'SC'
			 when cidade in ('Brasiia', 'Brasiilia', 'Brasili', 'Braslia') and polo = 'DF' then 'Brasilia'
			 when cidade = 'Capao Da Conoa' and polo = 'RS' then 'Capao Da Canoa'
			 when cidade = 'Cancun Quinatana Roo' and pais = 'Mexico' then 'Cancun'
			 when cidade = 'Caraiva - Porto Seguro' then 'Caraiva'
			 when cidade = 'Chapeci' then 'Chapeco'
			 when cidade = 'Cidade Do Mexio' then 'Cidade Do Mexico'
			 when cidade = 'Conceiaao Do Araguaia' then 'Conceicao do Araguaia'
			 when cidade = 'Coritiba' and polo = 'PR' then 'Curitiba'
			 when cidade = 'Dianapolis' and polo = 'TO' then 'Dianopolis'
			 when cidade in ('Feira De Sanrana', 'Feita De Santana') then 'Feira De Santana'
			 when cidade in ('Florianipolis', 'Florianopolis/Sc') then 'Florianopolis'
			 when cidade in ('Gdl', 'Gld', 'Guadalajara Jal') and pais = 'Mexico' then 'Guadalajara'
			 when cidade in ('Goainia', 'Goiania - Sao Luiz', 'Goianiaa', 'Goias') and polo = 'GO' then 'Goiania'
			 when cidade = 'Jf' and polo = 'MG' then 'Juiz De Fora'
			 when cidade in ('Lauro De Freiats', 'Lauro De Fritas') then 'Lauro De Freitas'
			 when cidade = 'Maceii' and polo = 'AL' then 'Maceio'
			 when cidade = 'Manauas' and polo = 'AM' then 'Manaus'
			 when cidade = 'Monterrey Nuevo Leon' and pais = 'Mexico' then 'Monterrey'
			 when cidade = 'Petripolis' and polo = 'RJ' then 'Petropolis'
			 when cidade = 'Poaos De Caldas' and polo = 'MG' then 'Pocos De Caldas'
			 when cidade = 'Recifer' and polo = 'PE' then 'Recife'
			 when cidade in ('Rio De Janeiroe', 'Rio De Janeiroff', 'Rio De Janeito', 'Rio De Janiero', 'Riode Janeiro', 'Rio  De Janeiro') and polo = 'RJ' then 'Rio De Janeiro'
			 when cidade = 'Riviera' and polo = 'SP' then 'Riviera De Sao Lourenco'
			 when cidade in ('Slvador','Salvadoor') and polo = 'BA' then 'Salvador'
			 when cidade = 'Sao Bernardo' and polo = 'SP' then 'Sao Bernardo Do Campo'
			 when cidade = 'Sao Caetano' and polo = 'SP' then 'Sao Caetano Do Sul'
			 when cidade in ('Sao Paulo - Sp', 'Sao Paulo Expo', 'Sap Paulo', 'Slvador') and polo = 'SP' then 'Sao Paulo'
			else cidade end cidade,
			
		case when cidade in ('Aracaju','Aracju') and polo in ('AC','BA') then 'SE'
		     when cidade = 'Belem' and polo = 'SP' then 'PA'
		     when cidade = 'Belo Horizonte' and polo in ('AL', 'SP') then 'MG'
			 when cidade = 'Florianopolis' and polo = 'SP' then 'SC'
			 when cidade = 'Fortaleza' and polo = 'BA' then 'CE'
			 when cidade in ('Gdl', 'Gld', 'Guadalajara Jal') then 'JALISCO'
			 when cidade = 'Goiania' and polo = 'DF' then 'GO'
			 when cidade = 'Gramado' and polo = 'SC' then 'RS'
			 when cidade like '%Guadalajara%' then 'JALISCO'
			 when cidade = 'Lisboa' and polo = 'OU' then 'PT' 
			 when cidade = 'Rio de Janeiro' then 'RJ'
			 when cidade in ('Salvador', 'Slvador') and polo = 'SE' then 'BA'
			 when cidade = 'Sao Paulo' and polo = 'SC' then 'SP'
			 when cidade = 'Sao Paulo' and polo = 'OU' then 'SP'
		else "uf/provincia" end as "uf/provincia",
		
		case when cidade in ('Aracaju','Aracju') and polo in ('AC','BA') then 'SE'
		     when cidade = 'Belem' and polo = 'SP' then 'PA'
		     when cidade = 'Belo Horizonte' and polo in ('AL', 'SP') then 'MG'
			 when cidade = 'Florianopolis' and polo = 'SP' then 'SC'
			 when cidade = 'Fortaleza' and polo = 'BA' then 'CE'
			 when cidade in ('Gdl', 'Gld', 'Guadalajara Jal') then 'JALISCO'
			 when cidade = 'Goiania' and polo = 'DF' then 'GO'
			 when cidade = 'Gramado' and polo = 'SC' then 'RS'
			 when cidade like '%Guadalajara%' then 'JALISCO'
			 when cidade = 'Lisboa' and polo = 'OU' then 'PT' 
			 when cidade = 'Ribeirao Preto' then 'SP'
			 when cidade = 'Rio de Janeiro' and polo is null then 'RJ'
			 when cidade = 'Salvador' and polo = 'SE' then 'BA'
			 when cidade = 'Sao Paulo' and polo = 'SC' then 'SP'
			 when cidade = 'Sao Paulo' and polo = 'OU' then 'SP'
			 when cidade = 'Sao Paulo' and polo is null then 'SP'
		else polo end as polo,
		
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
			 when cidade = 'Sao Paulo' and polo = 'OU' then 'BRL'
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
		md5(cidade || "uf/provincia" || polo || pais || moeda ) as id,
		*
from 
		cte_normalizacao
order by
		cidade,
		place_id
		