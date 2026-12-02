## MED-304

- 1 utilisateur
```bash
/c/outils/apache-jmeter-5.6.3/bin/jmeter -n -t perf/recherche.jmx -Jutilisateurs=1 -l resultats.jtl -e -o rapport-jmeter
```
- 20 utilisateurs
```bash
/c/outils/apache-jmeter-5.6.3/bin/jmeter -n -t perf/recherche.jmx -Jutilisateurs=20 -l resultats.jtl -e -o rapport-jmeter
```

|nb utilisateurs| P95 avant | debit avant |P95 après | debit après |
|---|---|---|---|---|
|  1|147.25 pct|14.11 transactions/sec|14.95|117.10
|  20|2302.10 pct|16.22 transactions/sec|8|534.76|

### Diagnostic
Le verrou. synchronized sur rechercherParTitre fait passer les recherches l'une après l'autre. C'est ce que montre le débit qui plafonne.
Le calcul répété. sansAccents(document.titre()) est refait pour chacun des 100 000 documents à chaque recherche, ce qui explique les ~70 ms à vide. Chaque recherche tenant le verrou ce temps-là, 20 usagers s'attendent.

Le commit de Yanis corrigeait une ConcurrentModificationException : l'import nocturne appelle ajouter() pendant qu'une recherche parcourt la liste. La correction doit donc continuer à protéger les lectures contre les écritures, sans empêcher les lectures de s'exécuter ensemble.