{{
	config(
		materialized="incremental",
		unique_key="id",
        post_hook="delete from {{this}} where op = 'D'"
	)
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_zig_devices' -%}

with cte_table as (
    select *
        , row_number() over(
            partition by id
            order by
                dms_timestamp desc
            {%- if is_column_present(source_schema, source_table, 'op') > 0 %}
                , case op
                    when 'D' then 1
                    when 'U' then 2
                    when 'I' then 3
                    else 4
                end asc
            {%- else %}
            {%- endif %}
        ) as rnk
    from {{source(source_schema, source_table)}}
    where 1=1
    {% if is_incremental() %}
        {% if get_start_run_hour() == 0 %}
        and (
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        ) or (
            and partition_0::int = date_part(year, current_date - interval '1 days')
            and partition_1::int = date_part(month, current_date - interval '1 days')
            and partition_2::int = date_part(day, current_date - interval '1 days')
        ) or (
            and partition_0::int = date_part(year, current_date + interval '1 days')
            and partition_1::int = date_part(month, current_date + interval '1 days')
            and partition_2::int = date_part(day, current_date + interval '1 days')
        )
        {% else %}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {% endif %}
    {% endif %}
)
select "date"
	, fingerprint
	, id
	, ip
	, "language"
	, push
	, "type"
	, updatedat
	, "user"
	, employee
	, manager
	, version
	, case "blocked" when 'true' then true else false end as "blocked"
	, case isold when 'true' then true else false end as isold
	, case REGEXP_SUBSTR(split_part(status, ',', 1), '[0-9.:-]+') when '' then null else cast(REGEXP_SUBSTR(split_part(status, ',', 1), '[0-9.:-]+') as datetime) end as status_updatedat
	, split_part(status, ',', 2) as status_status
	, case REGEXP_SUBSTR(split_part(status, ',', 3), '[0-9.:-]+') when '' then null else cast(REGEXP_SUBSTR(split_part(status, ',', 3), '[0-9.:-]+') as datetime) end as status_removed_from_event_at
	, lastactiveat
	, case REGEXP_SUBSTR(split_part(deviceconfig, ',', 1), '[0-9.:-]+') when 'true' then true else false end as deviceconfig_wifi
	, case split_part(deviceconfig, ',', 2) when 'true' then true else false end as deviceconfig_bluetooth
	, case split_part(deviceconfig, ',', 3) when 'true' then true else false end as deviceconfig_offline_mode
	, case split_part(deviceconfig, ',', 4) when 'true' then true else false end as deviceconfig_nfc
	, case split_part(deviceconfig, ',', 5) when 'true' then true else false end as deviceconfig_is_mobile_data_enabled
	, split_part(deviceconfig, ',', 6) as deviceconfig_mobile_data_carrier
	, split_part(deviceconfig, ',', 7) as deviceconfig_mobile_data_type
	, case split_part(deviceconfig, ',', 8) when 'true' then true else false end as deviceconfig_mpos_connected
	, case split_part(deviceconfig, ',', 9) when 'true' then true else false end as deviceconfig_mpos_connected_mac
	, REGEXP_SUBSTR(split_part(deviceconfig, ',', 10), '[0-9.:-]+') as deviceconfig_remaining_battery
	, case REGEXP_SUBSTR(split_part(devicepreferences, ',', 1), '[0-9.:-]+') when 'true' then true else false end as devicepreferences_is_search_by_code_enabled
	, case split_part(devicepreferences, ',', 2) when 'true' then true else false end as devicepreferences_dettach_on_checkout
	, case split_part(devicepreferences, ',', 3) when 'true' then true else false end as devicepreferences_hide_dettach_option
	, case split_part(devicepreferences, ',', 4) when 'true' then true else false end as devicepreferences_hide_payment_mode_voucher
	, case split_part(devicepreferences, ',', 5) when 'true' then true else false end as devicepreferences_is_normal_sell_enabled
	, case split_part(devicepreferences, ',', 6) when 'true' then true else false end as devicepreferences_is_group_sell_enabled
	, case split_part(devicepreferences, ',', 7) when 'true' then true else false end as devicepreferences_is_sell_without_card_enabled
	, case split_part(devicepreferences, ',', 8) when 'true' then true else false end as devicepreferences_print_two_tickets
	, case split_part(devicepreferences, ',', 9) when 'true' then true else false end as devicepreferences_is_storage_transfer_printer_lan_active
	, case split_part(devicepreferences, ',', 10) when 'true' then true else false end as devicepreferences_print_via_bt_for_waiter
	, case split_part(devicepreferences, ',', 11) when 'true' then true else false end as devicepreferences_is_numeric_keyboard_in_obs_enabled
	, case split_part(devicepreferences, ',', 12) when 'true' then true else false end as devicepreferences_register_without_card
	, case split_part(devicepreferences, ',', 13) when 'true' then true else false end as devicepreferences_remove_credit_debit_payment_option
	, case split_part(devicepreferences, ',', 14) when 'true' then true else false end as devicepreferences_is_keyboard_open_enabled
	, case REGEXP_SUBSTR(split_part(devicepreferences, ',', 15), '[0-9.:-]+') when 'true' then true else false end as devicepreferences_is_stock_transfer_enabled
	, json_extract_path_text(platform, 'os', true) as platform_os
	, json_extract_path_text(platform, 'brand', true) as platform_brand
	, json_extract_path_text(platform, 'model', true) as platform_model
	, json_extract_path_text(platform, 'browser', true) as platform_browser
	, json_extract_path_text(platform, 'version', true) as platform_version
	, json_extract_path_text(platform, 'osVersion', true) as platform_os_version
	, json_extract_path_text(platform, 'sdkVersion', true) as platform_sdk_version
	, json_extract_path_text(platform, 'browserVersion', true) as platform_browser_version
    , dms_timestamp
{% if is_column_present(source_schema, source_table, 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
