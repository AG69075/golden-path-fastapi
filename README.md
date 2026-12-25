# golden-path-fastapi

Modèle d'API FastAPI du Golden Path : tests, scans, image durcie et signée.

```bash
make test    # analyse et tests, dans Docker
make build
make up      # http://127.0.0.1:8080
make smoke
make scan    # secrets, dépendances, image
make lock    # après avoir modifié requirements*.in
```

Les routes sont dans `app/main.py`. `GET /` doit continuer à répondre 200.

## Limites une fois en ligne

- Pas d'accès à internet, disque en lecture seule, 128 Mo de mémoire.
- Le routeur retire les en-têtes `Authorization` et `Cookie` : pas de connexion par jeton ou session.
- `/docs` est désactivé ; la description de l'API est sur `/openapi.json`.
