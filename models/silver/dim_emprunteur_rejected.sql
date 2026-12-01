-- emprunteur
with join_detail as (
    select
        e.*,
        t.id_dim_type_emprunteur,
        s.id_dim_statut_emprunteur,
        case
            when t.id_dim_type_emprunteur is null then 'unknown borrower type'
            when s.id_dim_statut_emprunteur is null then 'unknown borrower status'
        end as rejected_raison
    from {{ref('snap_emprunteur')}} as e
        left outer join {{ref('dim_type_emprunteur')}} as t
            on e.cd_type_emprunteur = t.cd_type_emprunteur
        left outer join {{ref('dim_statut_emprunteur')}} as s
            on e.cd_statut_emprunteur = s.cd_statut_emprunteur
)

select
    id_emprunteur,
    lb_civilite_emprunteur,
    lb_nom_emprunteur,
    lb_prenom_emprunteur,
    dt_naissance_emprunteur,
    lb_email_emprunteur,
    cd_postal_emprunteur,
    cd_type_emprunteur,
    cd_statut_emprunteur,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    rejected_raison
from join_detail
where rejected_raison is not null
