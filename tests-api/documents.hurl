# Document existant et emprunté au démarrage (Les Misérables)
GET {{base}}/api/documents/L-00001
HTTP 200
[Asserts]
header "Content-Type" contains "application/json"
jsonpath "$.code" == "L-00001"
jsonpath "$.titre" == "Les Misérables"
jsonpath "$.type" == "LIVRE"
jsonpath "$.disponible" == false

# Document disponible au démarrage et jamais emprunté par les autres tests
GET {{base}}/api/documents/V-00001
HTTP 200
[Asserts]
jsonpath "$.titre" == "Le Voyage de Chihiro"
jsonpath "$.disponible" == true

# Document inconnu
GET {{base}}/api/documents/X-99999
HTTP 404
[Asserts]
header "Content-Type" contains "application/json"
jsonpath "$.erreur" isString

# Recherche par titre
GET {{base}}/api/documents
[QueryStringParams]
titre: Misérables
HTTP 200
[Asserts]
header "Content-Type" contains "application/json"
jsonpath "$[?(@.code == 'L-00001')].code" == "L-00001"

# Recherche insensible à la casse et aux accents
GET {{base}}/api/documents
[QueryStringParams]
titre: MISERABLES
HTTP 200
[Asserts]
jsonpath "$[?(@.code == 'L-00001')].code" == "L-00001"

# Recherche sans résultat : liste vide, pas une erreur
GET {{base}}/api/documents
[QueryStringParams]
titre: zzzzqqqq
HTTP 200
[Asserts]
jsonpath "$" count == 0

# Au plus 20 résultats (le catalogue contient ~100 000 documents générés)
GET {{base}}/api/documents
[QueryStringParams]
titre: jardin
HTTP 200
[Asserts]
jsonpath "$" count <= 20

# Titre trop court
GET {{base}}/api/documents
[QueryStringParams]
titre: ab
HTTP 400
[Asserts]
header "Content-Type" contains "application/json"
jsonpath "$.erreur" isString

# Performance : moins de 300 ms
GET {{base}}/api/documents
[QueryStringParams]
titre: jardin
HTTP 200
[Asserts]
duration < 300

# CORS : le portail de la ville est autorisé
GET {{base}}/api/documents/L-00001
Origin: https://portail.ville-les-tilleuls.example
HTTP 200
[Asserts]
header "Access-Control-Allow-Origin" == "https://portail.ville-les-tilleuls.example"

# CORS : un autre site n'est pas autorisé
GET {{base}}/api/documents/L-00001
Origin: https://site-quelconque.example
HTTP 200
[Asserts]
header "Access-Control-Allow-Origin" not exists

# Performance : un titre absent du catalogue répond en moins de 300 ms
GET {{base}}/api/documents
[QueryStringParams]
titre: germinal
HTTP 200
[Asserts]
jsonpath "$" count == 0
duration < 300