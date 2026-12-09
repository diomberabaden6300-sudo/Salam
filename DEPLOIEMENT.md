# Publication Afdal Boutique

Vercel : preset Vite ; commande `npm run build` ; dossier de sortie `dist`.
Si le dépôt contient le dossier parent `afdal-boutique`, le définir comme Root Directory ; sinon utiliser `.`.

Variables Vercel requises pour le cloud : `VITE_SUPABASE_URL` et `VITE_SUPABASE_ANON_KEY`.
Elles proviennent du projet Supabase. Ne jamais publier une clé `service_role`.

Base de données : exécuter `supabase/schema.sql` dans Supabase SQL Editor, créer le premier utilisateur Auth puis son profil propriétaire selon `README.md`.

Le projet doit passer `npm run build` après installation des dépendances. Le service cloud nécessite la configuration Supabase.
