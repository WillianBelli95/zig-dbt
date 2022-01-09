{{
	config(
        enabled=false
	)
}}

select * from {{source('spectrum','lnd_get_file_type_5')}}