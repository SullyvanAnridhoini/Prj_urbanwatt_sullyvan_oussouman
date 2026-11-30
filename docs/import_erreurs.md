
## Anomalies observées (sans impact sur l'import)
- Certains codes ne suivent pas le format des premières lignes : bornes `BR-TOU-00488` au lieu de `BR-TOU-01`, stations `ST-BOR-002`, `ST-BOR-003`... Les codes restent uniques, donc les contraintes UNIQUE sont respectées.
- Aucune session annulée ou interrompue n'a de paiement (217 300 paiements pour 217 300 sessions terminées).
- `paiements.montant_eur` est égal à `sessions_recharge.cout_eur` sur tous les paiements.
