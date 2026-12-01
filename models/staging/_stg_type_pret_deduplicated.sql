-- type_pret
with cleaned_type_pret as (
    select
        nullif(upper(trim(cd_type_pret)), '') as cd_type_pret,
        nullif(trim(regexp_replace(initcap(lb_type_pret), '\\s+', ' ')), '') as lb_type_pret
    from {{source('bronze', 'tb_type_pret')}}
), validated as (
    select
        *,
        case
            when cd_type_pret is null then 'missing type pret code'
            when lb_type_pret is null then 'missing type pret description'
        end as validation_error
    from cleaned_type_pret
)
select
    *,
    row_number() over (
        partition by cd_type_pret
        order by validation_error nulls first,
        lb_type_pret nulls last
    ) as rn
from validated
