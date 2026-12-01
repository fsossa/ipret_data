-- statut_pret
{{config(alias='dim_statut_pret')}}
select
    id_dim_statut_pret,
    cd_statut_pret,
    lb_statut_pret
from {{ref('dim_statut_pret')}}
