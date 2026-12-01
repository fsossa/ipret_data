-- statut_pret
with cleaned_statut_pret as (
    select
        nullif(upper(trim(cd_statut_pret)), '') as cd_statut_pret,
        nullif(trim(regexp_replace(initcap(lb_statut_pret), '\\s+', ' ')), '') as lb_statut_pret
    from {{source('bronze', 'tb_statut_pret')}}
), validated as (
    select
        *,
        case
            when cd_statut_pret is null then 'missing statut pret code'
            when lb_statut_pret is null then 'missing statut pret description'
        end as validation_error
    from cleaned_statut_pret
)
select
    *,
    row_number() over (
        partition by cd_statut_pret
        order by validation_error nulls first,
        lb_statut_pret nulls last
    ) as rn
from validated
