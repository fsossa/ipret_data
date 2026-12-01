-- type_emprunteur
with cleaned_type_emprunteur as (
    select
        nullif(upper(trim(cd_type_emprunteur)), '') as cd_type_emprunteur,
        nullif(trim(regexp_replace(initcap(lb_type_emprunteur), '\\s+', ' ')), '') as lb_type_emprunteur
    from {{source('bronze', 'tb_type_emprunteur')}}
), validated as (
    select
        *,
        case
            when cd_type_emprunteur is null then 'missing type emprunteur code'
            when lb_type_emprunteur is null then 'missing type emprunteur description'
        end as validation_error
    from cleaned_type_emprunteur
)
select
    *,
    row_number() over (
        partition by cd_type_emprunteur
        order by validation_error nulls first,
        lb_type_emprunteur nulls last
    ) as rn
from validated
