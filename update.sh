#!/bin/bash
 
reponame="$(git config --get remote.origin.url | rev | cut -d/ -f1 | rev | cut -d. -f1)"
cd /workspaces/$reponame/
 
git pull
git add .
git commit -m "update"
git push