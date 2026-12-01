-- fact_pret
{{config(alias='fact_pret')}}
select
    id_pret,
    dt_pret,
    id_dim_calendar,
    id_dim_emprunteur,
    id_dim_type_pret,
    id_dim_statut_pret,
    id_dim_periodicite_remboursement,
    mt_pret,
    nb_duree_remboursement,
    tx_interet_pret
from {{ref('fact_pret')}}
