-- periodicite_remboursement
with cleaned_periodicite_remboursement as (
    select
        nullif(upper(trim(cd_periodicite_remboursement)), '') as cd_periodicite_remboursement,
        nullif(trim(regexp_replace(initcap(lb_periodicite_remboursement), '\\s+', ' ')), '') as lb_periodicite_remboursement
    from {{source('bronze', 'tb_periodicite_remboursement')}}
), validated as (
    select
        *,
        case
            when cd_periodicite_remboursement is null then 'missing periodicite remboursement code'
            when lb_periodicite_remboursement is null then 'missing periodicite remboursement description'
        end as validation_error
    from cleaned_periodicite_remboursement
)
select
    *,
    row_number() over (
        partition by cd_periodicite_remboursement
        order by validation_error nulls first,
        lb_periodicite_remboursement nulls last
    ) as rn
from validated
