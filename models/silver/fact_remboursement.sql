-- remboursement (fact table)
with join_detail as (
    select
        r.id_remboursement,
        r.dt_remboursement,
        r.id_pret,
        c.id_dim_calendar,
        p.id_dim_calendar as id_dim_calendar_pret,
        p.id_dim_emprunteur,
        p.id_dim_type_pret,
        p.id_dim_statut_pret,
        p.id_dim_periodicite_remboursement,
        m.id_dim_mode_remboursement,
        r.mt_rembourse,
        r.mt_capital_paye,
        r.mt_interet_paye
    from {{ref('stg_remboursement')}} r
        inner join {{ref('fact_pret')}} p
            on r.id_pret = p.id_pret
        left outer join {{ref('dim_mode_remboursement')}} m
            on r.cd_mode_remboursement = m.cd_mode_remboursement
        left outer join {{ref('dim_calendar')}} c
            on r.dt_remboursement = c.dt_calendar
)

select
    id_remboursement,
    dt_remboursement,
    id_pret,
    id_dim_calendar,
    id_dim_calendar_pret,
    id_dim_emprunteur,
    id_dim_type_pret,
    id_dim_statut_pret,
    id_dim_periodicite_remboursement,
    id_dim_mode_remboursement,
    mt_rembourse,
    mt_capital_paye,
    mt_interet_paye
from join_detail
where id_dim_calendar is not null
    and id_dim_mode_remboursement is not null
