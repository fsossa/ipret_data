{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}

-- list rejected file_zone_geographique
select
    {{dbt_utils.generate_surrogate_key(['code_commune_postal', 'postal_commune_name', 'code_postal', 'full_commune_name', 'code_department', 'department_name', 'code_region', 'region_name', 'rn'])}} as rejection_id,
    code_commune_postal,
    postal_commune_name,
    code_postal,
    full_commune_name,
    code_department,
    department_name,
    code_region,
    region_name,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when code_commune_postal is null then 'missing commune code'
        when postal_commune_name is null then 'missing postal commune name'
        when code_postal is null         then 'missing postal code'
        when full_commune_name is null   then 'missing full commune name'
        when code_department is null     then 'missing department code'
        when department_name is null     then 'missing department name'
        when code_region is null         then 'missing region code'
        when region_name is null         then 'missing region name'
        when rn > 1                      then 'duplicate key'
    end as rejected_raison
from {{ref('_stg_file_zone_geographique_deduplicated')}}
where rn > 1
    or code_commune_postal is null
    or postal_commune_name is null
    or code_postal is null
    or full_commune_name is null
    or code_department is null
    or department_name is null
    or code_region is null
    or region_name is null
