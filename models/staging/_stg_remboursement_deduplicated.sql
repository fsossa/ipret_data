-- remboursement
with normalized_remboursement as (
    select *, replace(replace(trim(dt_remboursement), '/', '-'), '.', '-') as date_text
    from {{source('bronze', 'tb_remboursement')}}
), cleaned_remboursement as (
    select
        nullif(trim(id_remboursement), '') as id_remboursement,
        case
            when regexp_like(date_text, '[0-9]{4}-[0-9]{2}-[0-9]{2}')
                then try_to_date(date_text, 'YYYY-MM-DD')
            when regexp_like(date_text, '[0-9]{2}-[0-9]{2}-[0-9]{4}')
                then try_to_date(date_text, 'DD-MM-YYYY')
            when regexp_like(date_text, '[0-9]{2}-[0-9]{2}-[0-9]{2}')
                then try_to_date(left(date_text, 6) || '20' || right(date_text, 2), 'DD-MM-YYYY')
        end as dt_remboursement,
        -- Un euro Windows-1252 lu en ISO-8859-15 devient U+0080.
        try_to_decimal(
            replace(regexp_replace(replace(mt_rembourse, chr(128), '€'), '[[:space:]€]+', ''), ',', '.'),
            16, 2
        ) as mt_rembourse,
        try_to_decimal(
            replace(regexp_replace(replace(mt_capital_paye, chr(128), '€'), '[[:space:]€]+', ''), ',', '.'),
            16, 2
        ) as mt_capital_paye,
        try_to_decimal(
            replace(regexp_replace(replace(mt_interet_paye, chr(128), '€'), '[[:space:]€]+', ''), ',', '.'),
            16, 2
        ) as mt_interet_paye,
        nullif(upper(trim(cd_mode_remboursement)), '') as cd_mode_remboursement,
        nullif(trim(id_pret), '') as id_pret
    from normalized_remboursement
), validated as (
    select
        *,
        case
            when id_remboursement      is null then 'missing repayment id'
            when dt_remboursement      is null then 'missing or invalid repayment date'
            when mt_rembourse          is null then 'missing or invalid repayment amount'
            when mt_capital_paye       is null then 'missing or invalid paid principal'
            when mt_interet_paye       is null then 'missing or invalid paid interest'
            when cd_mode_remboursement is null then 'missing repayment method code'
            when id_pret               is null then 'missing loan id'
        end as validation_error
    from cleaned_remboursement
)
select
    *,
    row_number() over (
        partition by id_remboursement
        order by validation_error nulls first,
        dt_remboursement nulls last,
        mt_rembourse nulls last,
        mt_capital_paye nulls last,
        mt_interet_paye nulls last,
        cd_mode_remboursement nulls last,
        id_pret nulls last
    ) as rn
from validated
