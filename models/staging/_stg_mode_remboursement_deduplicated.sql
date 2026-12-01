-- mode_remboursement
with cleaned_mode_remboursement as (
    select
        nullif(upper(trim(cd_mode_remboursement)), '') as cd_mode_remboursement,
        nullif(trim(regexp_replace(initcap(lb_mode_remboursement), '\\s+', ' ')), '') as lb_mode_remboursement
    from {{source('bronze', 'tb_mode_remboursement')}}
), validated as (
    select
        *,
        case
            when cd_mode_remboursement is null then 'missing mode remboursement code'
            when lb_mode_remboursement is null then 'missing mode remboursement description'
        end as validation_error
    from cleaned_mode_remboursement
)
select
    *,
    row_number() over (
        partition by cd_mode_remboursement
        order by validation_error nulls first,
        lb_mode_remboursement nulls last
    ) as rn
from validated
