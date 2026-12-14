# Docker Security Audit

Script PowerShell permettant de récupérer et d'analyser la configuration des conteneurs Docker actifs.

## Contrôles effectués

- Utilisateur configuré
- Mode privilégié
- Limite de mémoire
- Ports publiés
- Montage du socket Docker
- Système de fichiers

## Exécution

    powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\audit.ps1

Les rapports sont générés au format CSV et JSON.

## Exemple d'audit

J'ai utilisé mes projets Infra Monitor et Terraform Docker Lab pour tester le script.

L'audit a notamment identifié des conteneurs configurés en root et sans limite de mémoire.

J'ai ensuite comparé ces résultats avec un conteneur configuré avec un utilisateur non-root et une limite de mémoire.

[Voir le rapport](docs/demo-audit.csv)

Le script dispose également de 12 tests automatisés.

Il s'agit d'un audit de configuration basique, pas d'un scanner de vulnérabilités.
