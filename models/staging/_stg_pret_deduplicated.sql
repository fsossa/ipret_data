-- pret
with normalized_pret as (
    select *, replace(replace(trim(dt_pret), '/', '-'), '.', '-') as date_text
    from {{source('bronze', 'tb_pret')}}
), cleaned_pret as (
    select
        nullif(trim(id_pret), '') as id_pret,
        case
            when regexp_like(date_text, '[0-9]{4}-[0-9]{2}-[0-9]{2}')
                then try_to_date(date_text, 'YYYY-MM-DD')
            when regexp_like(date_text, '[0-9]{2}-[0-9]{2}-[0-9]{4}')
                then try_to_date(date_text, 'DD-MM-YYYY')
            when regexp_like(date_text, '[0-9]{2}-[0-9]{2}-[0-9]{2}')
                then try_to_date(left(date_text, 6) || '20' || right(date_text, 2), 'DD-MM-YYYY')
        end as dt_pret,
        -- Un euro Windows-1252 lu en ISO-8859-15 devient U+0080.
        try_to_decimal(
            replace(regexp_replace(replace(mt_pret, chr(128), '€'), '[[:space:]€]+', ''), ',', '.'),
            16, 2
        ) as mt_pret,
        try_to_number(trim(nb_duree_remboursement), 10, 0) as nb_duree_remboursement,
        try_to_decimal(replace(regexp_replace(tx_interet_pret, '[[:space:]%]+', ''), ',', '.'), 8, 2) as tx_interet_pret,
        nullif(upper(trim(cd_type_pret)), '') as cd_type_pret,
        nullif(trim(id_emprunteur), '') as id_emprunteur,
        nullif(upper(trim(cd_statut_pret)), '') as cd_statut_pret,
        nullif(upper(trim(cd_periodicite_remboursement)), '') as cd_periodicite_remboursement
    from normalized_pret
), validated as (
    select
        *,
        case
            when id_pret                      is null then 'missing loan id'
            when dt_pret                      is null then 'missing or invalid loan date'
            when mt_pret                      is null then 'missing or invalid loan amount'
            when nb_duree_remboursement       is null then 'missing or invalid repayment duration'
            when tx_interet_pret              is null then 'missing or invalid interest rate'
            when cd_type_pret                 is null then 'missing loan type code'
            when id_emprunteur                is null then 'missing borrower id'
            when cd_statut_pret               is null then 'missing loan status code'
            when cd_periodicite_remboursement is null then 'missing repayment frequency code'
        end as validation_error
    from cleaned_pret
)
select
    *,
    row_number() over (
        partition by id_pret
        order by validation_error nulls first,
        dt_pret nulls last,
        mt_pret nulls last,
        nb_duree_remboursement nulls last,
        tx_interet_pret nulls last,
        cd_type_pret nulls last,
        id_emprunteur nulls last,
        cd_statut_pret nulls last,
        cd_periodicite_remboursement nulls last
    ) as rn
from validated
