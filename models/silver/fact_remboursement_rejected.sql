-- remboursement (fact table)
with join_detail as (
    select
        r.*,
        p.id_dim_emprunteur,
        m.id_dim_mode_remboursement,
        c.id_dim_calendar,
        case
            when p.id_pret is null then 'unknown or rejected loan'
            when m.id_dim_mode_remboursement is null then 'unknown repayment method'
            when c.id_dim_calendar is null then 'unknown repayment date'
        end as rejected_raison
    from {{ref('stg_remboursement')}} as r
        left outer join {{ref('fact_pret')}} as p
            on r.id_pret = p.id_pret
        left outer join {{ref('dim_mode_remboursement')}} as m
            on r.cd_mode_remboursement = m.cd_mode_remboursement
        left outer join {{ref('dim_calendar')}} as c
            on r.dt_remboursement = c.dt_calendar
)

select
    id_remboursement,
    dt_remboursement,
    mt_rembourse,
    mt_capital_paye,
    mt_interet_paye,
    cd_mode_remboursement,
    id_pret,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    rejected_raison
from join_detail
where rejected_raison is not null
