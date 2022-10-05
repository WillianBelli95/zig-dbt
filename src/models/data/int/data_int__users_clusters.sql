select id as user_id
	,name
	,cpf
	,email
	,phone
	,gender
	,birthdate::date
	,datediff(day, birthdate ,current_date)/365 as age_today
	,case when age_today <= 18 then 'Até 18'
		 when age_today <= 24 then '18-24'
		 when age_today <= 30 then '25-30'
		 when age_today <= 40 then '30-40'
		 when age_today <= 60 then '40-60'
		 when age_today > 60 then '60 ou mais'
		 else 'Sem info'
		 end as age_cluster
           	,case when age_cluster = 'Até 18' then 1
		 when age_cluster = '18-24' then 2
		 when age_cluster = '25-30' then 3
		 when age_cluster = '30-40' then 4
		 when age_cluster = '40-60' then 5
		 when age_cluster = '60 ou mais' then 6
		 else 7 
		 end as classification

from {{ref('rfd_users')}}