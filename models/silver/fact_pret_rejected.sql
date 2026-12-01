-- pret (fact table)
with join_detail as (
    select
        p.*,
        e.id_dim_emprunteur,
        t.id_dim_type_pret,
        s.id_dim_statut_pret,
        pr.id_dim_periodicite_remboursement,
        c.id_dim_calendar,
        case
            when e.id_dim_emprunteur is null then 'unknown or rejected borrower'
            when t.id_dim_type_pret is null then 'unknown loan type'
            when s.id_dim_statut_pret is null then 'unknown loan status'
            when pr.id_dim_periodicite_remboursement is null then 'unknown repayment frequency'
            when c.id_dim_calendar is null then 'unknown loan date'
        end as rejected_raison
    from {{ref('stg_pret')}} as p
        left outer join {{ref('dim_emprunteur')}} as e
            on p.id_emprunteur = e.id_emprunteur
            and (p.dt_pret < e.valid_to or e.valid_to is null)
        left outer join {{ref('dim_type_pret')}} as t
            on p.cd_type_pret = t.cd_type_pret
        left outer join {{ref('dim_statut_pret')}} as s
            on p.cd_statut_pret = s.cd_statut_pret
        left outer join {{ref('dim_periodicite_remboursement')}} as pr
            on p.cd_periodicite_remboursement = pr.cd_periodicite_remboursement
        left outer join {{ref('dim_calendar')}} as c
            on p.dt_pret = c.dt_calendar
    qualify row_number() over (
        partition by p.id_pret
        order by e.valid_from, e.id_dim_emprunteur
    ) = 1
)

select
    id_pret,
    dt_pret,
    mt_pret,
    nb_duree_remboursement,
    tx_interet_pret,
    cd_type_pret,
    id_emprunteur,
    cd_statut_pret,
    cd_periodicite_remboursement,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    rejected_raison
from join_detail
where rejected_raison is not null
