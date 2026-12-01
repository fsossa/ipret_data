-- calendar
with dates_activite as (
    select dt_pret as dt from {{ref('stg_pret')}}
    union all
    select dt_remboursement as dt from {{ref('stg_remboursement')}}
), bornes as (
    select min(dt) as premier_jour, max(dt) as dernier_jour
    from dates_activite
), jours as (
    select dateadd(day, jours.value::integer, bornes.premier_jour) as dt_calendar
    from bornes,
        lateral flatten(input => array_generate_range(0, datediff(day, premier_jour, dernier_jour) + 1)) as jours
)
select
    to_number(to_char(dt_calendar, 'YYYYMMDD')) as id_dim_calendar,
    dt_calendar,
    day(dt_calendar) as nb_jour,
    decode(dayofweekiso(dt_calendar), 1, 'Lundi', 2, 'Mardi', 3, 'Mercredi',
        4, 'Jeudi', 5, 'Vendredi', 6, 'Samedi', 7, 'Dimanche') as lb_jour,
    month(dt_calendar) as nb_mois,
    decode(month(dt_calendar), 1, 'Janvier', 2, 'Février', 3, 'Mars',
        4, 'Avril', 5, 'Mai', 6, 'Juin', 7, 'Juillet', 8, 'Août',
        9, 'Septembre', 10, 'Octobre', 11, 'Novembre', 12, 'Décembre') as lb_mois,
    quarter(dt_calendar) as nb_trimestre,
    iff(month(dt_calendar) <= 6, 1, 2) as nb_semestre,
    year(dt_calendar) as nb_annee
from jours
