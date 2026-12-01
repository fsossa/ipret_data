-- calendar
{{config(alias='dim_calendar')}}
with dates_activite as (
    select dt_pret as dt from {{ref('fact_pret')}}
    union all
    select dt_remboursement as dt from {{ref('fact_remboursement')}}
), bornes as (
    select min(dt) as date_min, max(dt) as date_max
    from dates_activite
)
select
    c.id_dim_calendar,
    c.dt_calendar,
    c.nb_jour,
    c.lb_jour,
    c.nb_mois,
    c.lb_mois,
    c.nb_trimestre,
    c.nb_semestre,
    c.nb_annee,
    date_trunc('month', c.dt_calendar) as dt_debut_mois
from {{ref('dim_calendar')}} as c
    inner join bornes as b
        on c.dt_calendar between b.date_min and b.date_max
