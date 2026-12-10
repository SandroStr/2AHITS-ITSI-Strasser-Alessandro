#!/usr/bin/env bash
 
name="Alessandro Strasser"
reponame="$(git config --get remote.origin.url | rev | cut -d/ -f1 | rev | cut -d. -f1)"
 
cd /workspaces/$reponame/3AHITS_ITSE
 
#Berichtname
bericht=$(date +"%Y%m%d")
 
if [[ -f $bericht.md ]]; then
    echo "file already exists"
    exit -1
fi
 
 
#Bericht
cat << EOF > $bericht.md
# Arbeitsbericht
 
- Name: $name
- Fach: ITSE
- Gruppe: 2
- Datum: $(date +"%d.%m.%Y")
- Klasse: 3AHITS
- Aufgaben: $1
- Source: $2
EOF
