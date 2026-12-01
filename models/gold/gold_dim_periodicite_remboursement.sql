-- periodicite_remboursement
{{config(alias='dim_periodicite_remboursement')}}
select
    id_dim_periodicite_remboursement,
    cd_periodicite_remboursement,
    lb_periodicite_remboursement
from {{ref('dim_periodicite_remboursement')}}
