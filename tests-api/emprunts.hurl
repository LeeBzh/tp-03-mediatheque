# Emprunter un document disponible
POST {{base}}/api/emprunts
{ "adherent": "A-0002", "document": "L-00002" }
HTTP 201
[Asserts]
jsonpath "$.document" == "L-00002"

# Le même document ne peut plus être emprunté (déjà emprunté)
POST {{base}}/api/emprunts
Content-Type: application/json
{ "adherent": "A-0003", "document": "L-00002" }
HTTP 409
[Asserts]
header "Content-Type" contains "application/json"
jsonpath "$.erreur" isString

# Document emprunté dès le démarrage
POST {{base}}/api/emprunts
Content-Type: application/json
{ "adherent": "A-0003", "document": "L-00001" }
HTTP 409
[Asserts]
jsonpath "$.erreur" isString

# Adhérent inconnu
POST {{base}}/api/emprunts
Content-Type: application/json
{ "adherent": "A-9999", "document": "V-00001" }
HTTP 404
[Asserts]
header "Content-Type" contains "application/json"
jsonpath "$.erreur" isString

# Document inconnu
POST {{base}}/api/emprunts
Content-Type: application/json
{ "adherent": "A-0001", "document": "X-99999" }
HTTP 404
[Asserts]
jsonpath "$.erreur" isString

# JSON invalide
POST {{base}}/api/emprunts
Content-Type: application/json
```
{ ceci n'est pas du json
```
HTTP 400
[Asserts]
header "Content-Type" contains "application/json"
jsonpath "$.erreur" isString

# Champ manquant
POST {{base}}/api/emprunts
Content-Type: application/json
{ "adherent": "A-0001" }
HTTP 400
[Asserts]
jsonpath "$.erreur" isString