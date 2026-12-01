-- statut_emprunteur
with cleaned_statut_emprunteur as (
    select
        nullif(upper(trim(cd_statut_emprunteur)), '') as cd_statut_emprunteur,
        nullif(trim(regexp_replace(initcap(lb_statut_emprunteur), '\\s+', ' ')), '') as lb_statut_emprunteur
    from {{source('bronze', 'tb_statut_emprunteur')}}
), validated as (
    select
        *,
        case
            when cd_statut_emprunteur is null then 'missing statut emprunteur code'
            when lb_statut_emprunteur is null then 'missing statut emprunteur description'
        end as validation_error
    from cleaned_statut_emprunteur
)
select
    *,
    row_number() over (
        partition by cd_statut_emprunteur
        order by validation_error nulls first,
        lb_statut_emprunteur nulls last
    ) as rn
from validated
