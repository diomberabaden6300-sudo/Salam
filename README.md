# AFDAL BOUTIQUE — application de gestion commerciale

Starter technique PWA React + TypeScript avec base locale IndexedDB, file d'attente hors ligne et backend Supabase. Habillage bleu marine et or. Le même build web peut être empaqueté pour Android avec Capacitor.

## Fonctions présentes dans ce starter
- Tableau de bord simple et indicateur de connexion.
- Catalogue, ajout de produits et inventaire local.
- Enregistrement local des ventes et décrémentation du stock local.
- File d'attente des produits et ventes à synchroniser, avec identifiants stables pour éviter le rejeu en double.
- Authentification Supabase et rôles `owner`, `cashier`, `seller`.
- Finances réservées au propriétaire via l'interface et les politiques RLS SQL.
- PWA installable avec manifeste, service worker et icônes.
- Configuration Capacitor pour générer le projet Android natif.

## Prérequis
- Node.js 20+
- Un projet Supabase
- Pour Android : Android Studio, Android SDK et Java requis par la version de Capacitor choisie

## Installation locale
```bash
npm install
cp .env.example .env
```
Renseigner dans `.env` :
- `VITE_SUPABASE_URL`
- `VITE_SUPABASE_ANON_KEY` (clé publique anon/publishable uniquement)

Ne jamais mettre la clé `service_role` dans le navigateur ou l'application Android.

## Initialiser Supabase
1. Créer un projet Supabase.
2. Exécuter `supabase/schema.sql` dans SQL Editor.
3. Créer le compte propriétaire dans Authentication > Users.
4. Insérer son profil avec son UUID :
```sql
insert into public.profiles(id, full_name, role)
values ('UUID_DU_PROPRIETAIRE', 'Propriétaire Afdal', 'owner');
```
5. Créer les comptes employés via un processus d'administration sécurisé et leur attribuer `cashier` ou `seller` dans `profiles`.
6. Désactiver l'inscription publique après la création des comptes. N'exposer aucune fonction de création de rôle privilégié au client.

## Lancer en développement
```bash
npm run dev
```

## Construire la version web / PWA
```bash
npm run build
npm run preview
```
Déployer le contenu de `dist/` sur un hébergement HTTPS. L'installation PWA nécessite HTTPS (sauf localhost).

## Générer le projet Android
```bash
npm run android:add       # une seule fois
npm run android:sync      # après chaque modification du web
npm run android:open      # ouvre Android Studio
```
Dans Android Studio, configurer la signature de publication puis générer un APK de test ou un AAB pour distribution. Le projet Android natif n'est pas inclus avant exécution de `android:add` sur une machine équipée de l'environnement Android.

## Limites importantes avant une utilisation réelle
Ce dépôt est une base MVP et non un logiciel comptable certifié ni un service déjà hébergé. Le fonctionnement hors ligne permet de mettre en attente certaines opérations sur l'appareil qui les saisit, mais il faut encore compléter et tester :
- téléchargement initial et synchronisation bidirectionnelle des données multi-appareils ;
- identité hors ligne, expiration de session et règles d'accès sur appareils partagés ;
- réception de stock et résolution des conflits entre plusieurs appareils ;
- caisse, paiements (espèces/mobile money), clients, fournisseurs, crédits et remboursements ;
- factures numérotées, exports, journal d'audit, sauvegardes et restauration ;
- gestion sécurisée des employés (invitation/réinitialisation) et tests RLS automatisés.

Les opérations en attente doivent être vérifiées après reconnexion. Ne pas utiliser le prototype pour les écritures comptables définitives avant tests de bout en bout et sauvegardes.
