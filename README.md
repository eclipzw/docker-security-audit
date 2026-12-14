# Docker Security Audit

J'ai créé ce script PowerShell pour apprendre à automatiser certains contrôles de sécurité sur des conteneurs Docker.

## Fonctionnement

Le script récupère la configuration des conteneurs actifs avec Docker Inspect et analyse plusieurs éléments :

- Utilisateur configuré
- Mode privilégié
- Limite de mémoire
- Ports publiés
- Montage du socket Docker
- Système de fichiers en lecture seule

Les résultats sont affichés dans le terminal et enregistrés au format CSV et JSON.

## Utilisation

Docker doit être installé et démarré.

    powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\audit.ps1

## Tests

J'ai testé le script sur mes conteneurs Docker en local.

J'ai également ajouté 12 tests automatisés pour vérifier les différents contrôles.

    powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\tests\test-audit.ps1

## Ce que j'ai appris

Ce projet m'a permis de pratiquer le scripting PowerShell, la manipulation de données JSON et la sécurité des conteneurs.

Le script vérifie certaines configurations de Docker. Il ne s'agit pas d'un scanner de vulnérabilités.
