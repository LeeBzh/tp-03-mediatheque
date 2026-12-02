# Réserver un document actuellement emprunté
POST {{base}}/api/reservations
Content-Type: application/json
{ "adherent": "A-0002", "document": "L-00001" }
HTTP 201
[Asserts]
header "Content-Type" contains "application/json"
jsonpath "$.adherent" == "A-0002"
jsonpath "$.document" == "L-00001"
jsonpath "$.statut" == "EN_ATTENTE"
jsonpath "$.dateReservation" matches /^\d{4}-\d{2}-\d{2}$/
jsonpath "$.dateLimiteRetrait" == null

# La réservation apparaît dans la liste de l'adhérent
GET {{base}}/api/adherents/A-0002/reservations
HTTP 200
[Asserts]
header "Content-Type" contains "application/json"
jsonpath "$[?(@.document == 'L-00001')].statut" == "EN_ATTENTE"
jsonpath "$[?(@.document == 'L-00001')].statut" == "EN_ATTENTE"

# Déjà réservé par cet adhérent
POST {{base}}/api/reservations
Content-Type: application/json
{ "adherent": "A-0002", "document": "L-00001" }
HTTP 409
[Asserts]
jsonpath "$.erreur" isString

# Document disponible en rayon : on emprunte, on ne réserve pas
POST {{base}}/api/reservations
Content-Type: application/json
{ "adherent": "A-0003", "document": "V-00001" }
HTTP 409
[Asserts]
header "Content-Type" contains "application/json"
jsonpath "$.erreur" isString

# Adhérent inconnu
POST {{base}}/api/reservations
Content-Type: application/json
{ "adherent": "A-9999", "document": "L-00001" }
HTTP 404
[Asserts]
jsonpath "$.erreur" isString

# Document inconnu
POST {{base}}/api/reservations
Content-Type: application/json
{ "adherent": "A-0002", "document": "X-99999" }
HTTP 404
[Asserts]
jsonpath "$.erreur" isString

# Liste des réservations d'un adhérent inconnu
GET {{base}}/api/adherents/A-9999/reservations
HTTP 404
[Asserts]
header "Content-Type" contains "application/json"
jsonpath "$.erreur" isString

# Adhérent connu sans réservation : liste vide
GET {{base}}/api/adherents/E-0001/reservations
HTTP 200
[Asserts]
jsonpath "$" count == 0