<# 
FR : Script PowerShell pour copier des dossiers, sous-dossiers et fichiers 
de "source" vers "destination" en utilisant la commande "robocopy" avec sortie de log.

EN : PowerShell script to copy folders, subfolders and files from "source" to "destination" 
using the "robocopy" command with log output.

Maxime DES TOUCHES - Update 2026 | https://github.com/elreviae ------------
#>

# Source et destination sans antislash final (ex: "\\SRV-NAME-01\Shared-Folder" ou "D:\MY-FOLDER\DATA")
$source = "\\SRV-NAME-01\Shared-Folder"
$destination = "\\SRV-NAME-02\Shared-Folder"

# Vérifier que le dossier source est accessible avant de lancer la copie
if (!(Test-Path $source)) {
    Write-Error "Erreur : Le chemin source '$source' est inaccessible. Arrêt du script."
    exit 1
}

# Timestamp pour le nom du fichier
$timeStamp = $(Get-Date -format dd-MM-yyyy-HHmm)

# Chemin fichier de log
$logFile = "$PSScriptRoot\RobocopyLog_$timeStamp.txt"  # $PSScriptRoot pointe vers le répertoire du script

# Créer le dossier de log si nécessaire
if (!(Test-Path (Split-Path $logFile))) {
    New-Item -ItemType Directory -Path (Split-Path $logFile) -Force | Out-Null
}

# Exécuter robocopy avec les options suivantes :
# /E : Copie les sous-répertoires, y compris les vides
# /Z : Utilise le mode de redémarrage pour les copies réseau (reprise en cas d'interruption, sans nécessiter de droits de sauvegarde)
# /R:3 : Nombre de tentatives en cas d'échec (3 tentatives)
# /W:5 : Temps d'attente entre tentatives (5 secondes)
# /LOG: : Spécifie le fichier de log
# /NP : Ne pas afficher la progression (utile pour les logs)

robocopy "$source" "$destination" /E /Z /R:3 /W:5 /LOG:"$logFile" /NP

# Vérification du code de retour Robocopy (>= 8 indique une erreur)
if ($LASTEXITCODE -ge 8) {
    Write-Warning "Copie terminée avec des erreurs (Code : $LASTEXITCODE). Vérifiez le log : $logFile"
    exit $LASTEXITCODE
} else {
    Write-Host "Copie terminée avec succès. Vérifiez le log à l'emplacement : $logFile"
    exit 0
}