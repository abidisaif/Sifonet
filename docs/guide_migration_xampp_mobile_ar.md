# Guide de fonctionnement local et de déploiement – Sifonet

> **Note :** Le suffixe `_ar` du nom de ce fichier est conservé pour des raisons de compatibilité avec le chemin historique du projet. Le présent document est rédigé en français.

## 1. Présentation et architecture du projet

Sifonet est une application e-commerce composée de trois éléments principaux :

1. **Application mobile Flutter** : située dans `mobile/`.
2. **API Backend PHP** : située dans `backend/`.
3. **Base de données MySQL/MariaDB** : structure documentée dans `database/schema.sql`.

L'application Flutter ne communique pas directement avec MySQL. Les échanges passent par l'API PHP :

```text
Application Flutter
        |
        v
   API PHP / Apache
        |
        v
    MySQL / MariaDB
```

### 1.1 Organisation du dépôt

```text
Sifonet/
├── mobile/       # Application Flutter
├── backend/      # API PHP et modules fonctionnels
├── database/     # Structure SQL de la base de données
├── docs/         # Documentation du projet
└── tools/        # Outils et scripts auxiliaires
```

### 1.2 Organisation du Backend

Le Backend comprend notamment les modules suivants :

| Module            | Fonctionnalités principales                |
| ----------------- | ------------------------------------------ |
| `auth/`           | Authentification des utilisateurs          |
| `admin/`          | Administration, statistiques et gestion    |
| `delivery/`       | Authentification et gestion des livraisons |
| `items/`          | Consultation et recherche des produits     |
| `categories/`     | Consultation des catégories                |
| `cart/`           | Gestion du panier                          |
| `favorite/`       | Gestion des favoris                        |
| `orders/`         | Commandes et suivi                         |
| `address/`        | Gestion des adresses                       |
| `forgetpassword/` | Réinitialisation des mots de passe         |
| `phpmailer/`      | Envoi de courriers électroniques           |

Le Backend contient également des fichiers PHP à sa racine, notamment `connect.php`, `functions.php`, `home.php`, `notification.php`, `offers.php` et `rating.php`.

## 2. Préparer l'environnement local

### 2.1 Prérequis

L'environnement de développement utilise notamment :

- Flutter et Dart ;
- Android Studio ou Visual Studio Code ;
- PHP et Apache via XAMPP ;
- MySQL ou MariaDB ;
- phpMyAdmin ;
- Git.

### 2.2 Démarrer XAMPP

Démarrer les services suivants depuis le panneau de contrôle XAMPP :

- Apache ;
- MySQL.

Dans l'environnement local actuellement documenté :

- Apache est accessible sur le port `8080` ;
- MySQL est accessible sur le port `3307`.

Ces ports doivent être vérifiés dans la configuration effective de XAMPP avant toute utilisation.

### 2.3 Installer le Backend dans Apache

Le dépôt contient les fichiers PHP dans :

```text
backend/
```

La copie locale utilisée par Apache se trouve dans :

```text
C:\xampp\htdocs\sifonet
```

Le point d'entrée de la connexion à la base de données est :

```text
C:\xampp\htdocs\sifonet\connect.php
```

Le dossier `phpmailer/` doit également être présent dans le Backend local, car il est utilisé pour l'envoi des courriers électroniques.

> La copie locale utilisée par Apache et le dossier `backend/` du dépôt GitHub sont deux emplacements distincts. Lorsqu'une modification du Backend est publiée, vérifier que la copie locale utilisée pour les tests correspond bien à la version testée.

### 2.4 Extensions PHP

Vérifier que les extensions PHP nécessaires sont activées dans le fichier `php.ini`, notamment :

- `pdo_mysql` pour la connexion MySQL ;
- `openssl` pour les connexions SMTP/TLS ;
- `mbstring` si nécessaire à PHPMailer.

Redémarrer Apache après une modification de `php.ini`.

## 3. Préparer la base de données

### 3.1 Créer la base

Ouvrir phpMyAdmin depuis le navigateur :

```text
http://localhost:8080/phpmyadmin
```

Créer une base de données nommée :

```text
cgqrzvyracines
```

Utiliser l'encodage `utf8mb4`.

### 3.2 Importer la structure SQL

Le dépôt contient le fichier :

```text
database/schema.sql
```

Ce fichier contient la structure de la base de données : tables, index, relations et vues.

**Important : ce fichier est un export de structure uniquement. Il ne contient pas les données réelles des utilisateurs, commandes ou autres enregistrements de production.**

Pour l'importer :

1. sélectionner la base `cgqrzvyracines` dans phpMyAdmin ;
2. ouvrir l'onglet **Importer** ;
3. sélectionner `database/schema.sql` ;
4. lancer l'importation ;
5. vérifier la création des tables et des vues.

Les données nécessaires aux tests doivent être créées séparément, avec des comptes et des enregistrements fictifs.

Certaines vues SQL conservent des informations de définition de leur propriétaire (`DEFINER`). En cas d'erreur de privilèges lors de l'importation sur un autre serveur, vérifier les droits du compte MySQL et la compatibilité de la configuration SQL.

Ne pas publier de sauvegarde contenant des données personnelles ou des informations de production.

## 4. Configuration de la connexion PHP à MySQL

Le fichier local `connect.php` utilise actuellement les paramètres suivants :

```php
$dsn = "mysql:host=127.0.0.1;port=3307;dbname=cgqrzvyracines;charset=utf8mb4";
```

Paramètres confirmés dans l'environnement local :

| Paramètre          | Valeur                       |
| ------------------ | ---------------------------- |
| Hôte               | `127.0.0.1`                  |
| Port MySQL         | `3307`                       |
| Base               | `cgqrzvyracines`             |
| Encodage           | `utf8mb4`                    |
| Utilisateur local  | `root`                       |
| Mot de passe local | Selon la configuration XAMPP |

Les identifiants locaux ne doivent pas être considérés comme des identifiants de production.

Pour un hébergement en ligne, utiliser un compte MySQL dédié, un mot de passe robuste et les paramètres fournis par l'hébergeur.

## 5. Configurer l'adresse de l'API dans Flutter

L'adresse de l'API est définie dans trois fichiers du projet Flutter :

```text
mobile/lib/linkapi.dart
mobile/lib/modules/admin/linkapi.dart
mobile/lib/modules/delivery/linkapi.dart
```

La valeur locale actuellement utilisée est :

```text
http://192.168.1.100:8080/sifonet
```

Cette adresse correspond à l'environnement local documenté. L'adresse IP peut changer selon le réseau.

### 5.1 Utiliser un téléphone physique

Sur le PC qui héberge Apache, exécuter :

```powershell
ipconfig
```

Relever l'adresse IPv4 de la carte Wi-Fi ou Ethernet utilisée.

Modifier la constante `server` dans les trois fichiers `linkapi.dart` :

```dart
static const String server = "http://ADRESSE_IPV4:8080/sifonet";
```

Le téléphone et le PC doivent être connectés au même réseau local.

Le pare-feu Windows doit autoriser les connexions entrantes vers Apache sur le réseau privé.

### 5.2 Utiliser l'émulateur Android

Lorsque l'application s'exécute dans l'émulateur Android officiel et que le serveur PHP fonctionne sur le même PC, utiliser :

```text
http://10.0.2.2:8080/sifonet
```

`10.0.2.2` est l'adresse spéciale permettant à l'émulateur Android d'accéder à la machine hôte.

Cette adresse ne doit pas être utilisée sur un téléphone physique.

### 5.3 Cohérence des trois modules

Les trois fichiers `linkapi.dart` doivent pointer vers le même Backend :

- application client ;
- application administration ;
- application livraison.

Les routes PHP et les chemins des images sont construits à partir de la constante de serveur. Il est donc important de conserver une configuration cohérente.

## 6. Configuration Android et HTTP local

En développement, l'API locale utilise HTTP :

```text
http://ADRESSE_IPV4:8080/sifonet
```

Vérifier dans le manifeste Android de `mobile/` les permissions réseau et la configuration autorisant le trafic HTTP en développement.

Pour une version destinée à la production :

- utiliser HTTPS ;
- éviter de conserver une autorisation HTTP globale ;
- limiter les communications non chiffrées aux seuls besoins de développement.

## 7. Configuration facultative d'Ollama

Le projet comprend un module d'intelligence artificielle pouvant utiliser Ollama.

L'adresse locale précédemment documentée est :

```text
http://192.168.1.186:11434
```

Le modèle précédemment utilisé est :

```text
phi3:mini
```

Cette configuration est facultative et doit être vérifiée sur la machine qui héberge réellement Ollama.

Pour utiliser ce service :

1. installer Ollama ;
2. télécharger le modèle requis ;
3. vérifier que le service fonctionne ;
4. configurer l'adresse dans l'écran prévu à cet effet dans l'administration ;
5. tester la connexion.

Depuis un téléphone physique, `localhost` désigne le téléphone lui-même et non le PC hébergeant Ollama.

## 8. Google Maps et clé Directions

Le module de livraison peut utiliser une clé Google Directions au lancement de Flutter.

Exemple :

```powershell
flutter run --dart-define=GOOGLE_DIRECTIONS_API_KEY=VOTRE_CLE
```

Ne jamais remplacer cette valeur fictive par une véritable clé dans un fichier destiné à être publié sur GitHub.

Pour la production, appliquer des restrictions adaptées à l'application Android et aux API Google utilisées.

## 9. Lancer l'application Flutter

Ouvrir un terminal dans le dossier :

```text
Sifonet/mobile
```

Exécuter :

```powershell
flutter clean
flutter pub get
flutter devices
flutter run
```

Pour générer une version Android de production :

```powershell
flutter build apk --release
```

La configuration de publication doit être préparée séparément, notamment pour la signature de l'application.

## 10. Vérifier le fonctionnement de l'API

Avant de tester l'application mobile, vérifier que le serveur Apache répond.

Depuis le PC :

```text
http://localhost:8080/sifonet/
```

Cette adresse permet de vérifier l'accès au répertoire de l'API, mais ne garantit pas que toutes les routes fonctionnent.

Le fichier `test.php` mentionné dans une ancienne version de ce guide n'est pas confirmé dans l'arborescence actuelle du Backend. Ne pas l'utiliser comme test obligatoire.

Pour vérifier une fonctionnalité, utiliser une route existante et appropriée, en évitant les routes qui créent, modifient ou suppriment des données.

### 10.1 Checklist fonctionnelle

- [ ] L'API PHP est accessible depuis le PC.
- [ ] La connexion à MySQL fonctionne.
- [ ] Les catégories et les produits s'affichent.
- [ ] Les images du dossier `upload/` sont accessibles.
- [ ] L'inscription et la connexion fonctionnent.
- [ ] Le panier fonctionne.
- [ ] Le passage d'une commande fonctionne.
- [ ] La connexion administration fonctionne.
- [ ] La connexion livraison fonctionne.
- [ ] Les changements d'état des commandes fonctionnent.
- [ ] L'envoi des e-mails est testé séparément.
- [ ] Les fonctionnalités Google Maps sont testées si elles sont utilisées.
- [ ] Ollama est testé séparément si le module IA est activé.

## 11. Résolution des problèmes fréquents

### 11.1 `Connection refused` ou délai dépassé

Vérifier :

1. Apache est démarré ;
2. le port HTTP est correct ;
3. l'adresse IPv4 du PC est actuelle ;
4. le téléphone et le PC utilisent le même réseau ;
5. le pare-feu Windows autorise Apache ;
6. l'émulateur utilise `10.0.2.2` lorsqu'il communique avec le PC hôte.

### 11.2 Erreur de connexion à la base de données

Vérifier :

- MySQL est démarré ;
- la base `cgqrzvyracines` existe ;
- le fichier `schema.sql` a été importé ;
- le port configuré dans `connect.php` est `3307` dans l'environnement local actuel ;
- l'utilisateur MySQL possède les droits nécessaires ;
- les identifiants correspondent à la configuration locale.

### 11.3 Les images ne s'affichent pas

Vérifier que le dossier suivant existe :

```text
C:\xampp\htdocs\sifonet\upload
```

Vérifier également la présence des sous-dossiers d'images utilisés par l'application, notamment :

```text
categories/
items/
producers/
```

Les chemins d'accès doivent correspondre aux URL construites dans le module Flutter.

### 11.4 Les e-mails ne sont pas envoyés

Le Backend utilise PHPMailer et SMTP.

Le mot de passe SMTP est lu depuis la variable d'environnement :

```text
SIFONET_SMTP_PASS
```

Il faut configurer cette variable dans l'environnement auquel le processus Apache/PHP a accès, puis redémarrer Apache si nécessaire.

Ne pas inscrire le mot de passe SMTP dans le code source ou dans le dépôt Git.

### 11.5 Le module IA ne se connecte pas

Vérifier :

- qu'Ollama est démarré ;
- que le modèle demandé est installé ;
- que l'adresse IP et le port sont corrects ;
- que le service est accessible depuis l'appareil qui effectue la requête.

## 12. Retour vers un hébergement en ligne

Le déploiement en production comprend trois étapes : base de données, Backend PHP et application Flutter.

### 12.1 Base de données distante

Sur l'hébergement :

1. créer une base MySQL ;
2. créer un utilisateur dédié ;
3. attribuer les droits nécessaires ;
4. importer la structure de `database/schema.sql` ;
5. créer ou importer séparément les données initiales nécessaires.

Le fichier `schema.sql` ne constitue pas une sauvegarde complète des données de production.

### 12.2 Backend PHP distant

Déployer le contenu de `backend/` dans le répertoire prévu par l'hébergeur.

Exemple d'URL :

```text
https://api.exemple.com/sifonet
```

Configurer la connexion MySQL avec les paramètres fournis par l'hébergeur.

Avant la mise en production :

- activer HTTPS ;
- ne pas afficher les détails des erreurs SQL aux utilisateurs ;
- protéger les identifiants SMTP ;
- vérifier les permissions des dossiers d'upload ;
- restreindre les origines CORS si nécessaire ;
- sauvegarder la base et les fichiers téléversés ;
- tester les routes de l'API.

### 12.3 Application Flutter

Dans les trois fichiers `linkapi.dart`, remplacer l'adresse locale par l'adresse HTTPS de production :

```dart
static const String server = "https://api.exemple.com/sifonet";
```

Vérifier que les trois modules utilisent la même adresse de production.

Construire ensuite l'application :

```powershell
flutter build apk --release
```

Tester la version publiée sur un appareil extérieur au réseau local.

## 13. Comparaison entre environnement local et production

| Élément       | Environnement local                 | Production                        |
| ------------- | ----------------------------------- | --------------------------------- |
| API           | `http://IP_LOCALE:8080/sifonet`     | `https://api.exemple.com/sifonet` |
| Hôte MySQL    | `127.0.0.1`                         | Hôte de l'hébergeur               |
| Port MySQL    | `3307`                              | Port fourni par l'hébergeur       |
| Base          | `cgqrzvyracines`                    | Base distante                     |
| Protocole API | HTTP pour les tests locaux          | HTTPS                             |
| SMTP          | Compte de test configuré localement | Identifiants protégés             |
| Ollama        | Service local facultatif            | Service sécurisé ou désactivé     |

## 14. Bonnes pratiques pour contribuer au projet

Avant de publier une modification :

1. tester la fonctionnalité concernée ;
2. vérifier les chemins et les URL ;
3. ne pas publier de mots de passe, clés privées ou identifiants ;
4. ne pas publier de données personnelles ou de sauvegardes de production ;
5. conserver les fichiers de configuration locaux hors du dépôt ;
6. documenter les nouvelles routes et fonctionnalités ;
7. vérifier que les modifications sont limitées aux fichiers concernés.

Pour rechercher les anciennes adresses IP et les configurations locales dans le projet, utiliser depuis la racine du dépôt :

```powershell
rg "192\.168\.|10\.0\.2\.2|localhost|:8080|:3307" mobile backend docs
```

Les résultats doivent être examinés avant une publication. Certaines adresses peuvent être des exemples ou des paramètres facultatifs et ne doivent pas être remplacées automatiquement.

---

**Dépôt GitHub :**
[https://github.com/abidisaif/Sifonet](https://github.com/abidisaif/Sifonet)
