#!/usr/bin/env bash
# À lancer depuis la racine du projet : bash demo-local/lancer.sh
set -e
dc="docker compose -f demo-local/compose.yml"
run="$dc exec -T php8-service"

$dc up -d --build

echo "== 1/4 Dépendances PHP =="
$run composer install --no-interaction

echo "== 2/4 Icônes gratuites (la version Pro est payante) =="
$run sed -i 's#fontawesome-pro#fontawesome-free#g' package.json assets/js/app.js assets/js/pages/borne.js

echo "== 3/4 Interface (CSS / JavaScript) =="
$run yarn install
$run yarn build

echo "== 4/4 Base de données =="
if ! $run php bin/console doctrine:schema:update --force; then
  echo "La base de démo est trop ancienne : on repart des données de test."
  $run php bin/console doctrine:schema:drop --force --full-database
  $run php bin/console doctrine:schema:create
  $run php bin/console doctrine:fixtures:load -n
fi
# Mot de passe "test" pour tous les comptes (démo locale uniquement)
$run sh -c 'H=$(php -r "echo password_hash(\"test\", PASSWORD_BCRYPT);"); for t in personnel etudiant; do php bin/console dbal:run-sql "UPDATE $t SET password = \"$H\"" || true; done'
$run sh -c 'mkdir -p var public/upload && chmod -R 777 var public/upload'

echo
echo "Terminé : ouvrez http://localhost:8080  (compte : superAdmin / test)"
echo "Un compte étudiant :"
$run php bin/console dbal:run-sql "SELECT username FROM etudiant LIMIT 1" || true
