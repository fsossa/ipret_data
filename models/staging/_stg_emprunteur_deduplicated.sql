-- emprunteur
with cleaned_emprunteur as (
    select
        nullif(trim(id_emprunteur), '') as id_emprunteur,
        case
            when upper(trim(lb_civilite_emprunteur)) in ('-', 'N/A', 'NULL') then null
            else nullif(trim(lb_civilite_emprunteur), '')
        end as lb_civilite_emprunteur,
        nullif(trim(regexp_replace(initcap(lb_nom_emprunteur), '\\s+', ' ')), '') as lb_nom_emprunteur,
        nullif(trim(regexp_replace(initcap(lb_prenom_emprunteur), '\\s+', ' ')), '') as lb_prenom_emprunteur,
        try_to_date(trim(dt_naissance_emprunteur), 'DD/MM/YYYY') as dt_naissance_emprunteur,
        case
            when upper(trim(lb_email_emprunteur)) in ('-', 'N/A', 'NULL') then null
            else nullif(trim(lb_email_emprunteur), '')
        end as lb_email_emprunteur,
        case
            when upper(trim(cd_postal_emprunteur)) in ('-', 'N/A', 'NULL') then null
            else nullif(trim(cd_postal_emprunteur), '')
        end as cd_postal_emprunteur,
        nullif(upper(trim(cd_type_emprunteur)), '') as cd_type_emprunteur,
        nullif(upper(trim(cd_statut_emprunteur)), '') as cd_statut_emprunteur
    from {{source('bronze', 'tb_emprunteur')}}
), validated as (
    select
        *,
        case
            when id_emprunteur           is null then 'missing borrower id'
            when lb_nom_emprunteur       is null then 'missing borrower last name'
            when lb_prenom_emprunteur    is null then 'missing borrower first name'
            when dt_naissance_emprunteur is null then 'missing or invalid birth date'
            when cd_type_emprunteur      is null then 'missing borrower type code'
            when cd_statut_emprunteur    is null then 'missing borrower status code'
        end as validation_error
    from cleaned_emprunteur
)
select
    *,
    row_number() over (
        partition by id_emprunteur
        order by validation_error nulls first,
        lb_civilite_emprunteur nulls last,
        lb_nom_emprunteur nulls last,
        lb_prenom_emprunteur nulls last,
        dt_naissance_emprunteur nulls last,
        lb_email_emprunteur nulls last,
        cd_postal_emprunteur nulls last,
        cd_type_emprunteur nulls last,
        cd_statut_emprunteur nulls last
    ) as rn
from validated
