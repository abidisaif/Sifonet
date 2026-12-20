flutter run --debug -d 670d485a











Get-Content C:\xampp\mysql\data\mysql_error.log -Tail 30

# Guide de fonctionnement local et de retour en hébergement - Sifonet

> **Note sur le nom du fichier** : ce fichier porte encore le suffixe `_ar` pour conserver le chemin historique du projet. Son contenu est volontairement rédigé en français.

## 1. Architecture actuelle

Sifonet est composé de trois parties qui doivent pouvoir communiquer :

1. **Application Flutter** : code dans `lib/`.
2. **API PHP** : copie locale dans `docs/sifonet/`.
3. **Base MySQL/MariaDB** : structure et données initiales dans `docs/cgqrzvyracines.sql`.

L'application ne se connecte pas directement à MySQL. Le chemin est toujours :

```text
Flutter -> API PHP/Apache -> MySQL
```

Les URL de l'API sont construites à partir de la constante `AppLink.server`. Cette constante existe dans les trois fichiers suivants :

- `lib/linkapi.dart` : application client ;
- `lib/modules/admin/linkapi.dart` : application administration ;
- `lib/modules/delivery/linkapi.dart` : application livraison.

La valeur locale actuellement utilisée est :

```text
http://192.168.1.173:8080/sifonet
```

Le dossier `docs/sifonet` doit donc être publié par Apache sous le nom `sifonet`.

## 2. Préparer XAMPP

### 2.1 Installer et démarrer les services

Installer XAMPP sur l'ordinateur qui héberge l'API, puis ouvrir le panneau XAMPP et démarrer :

- **Apache** ;
- **MySQL**.

Le port HTTP utilisé par l'application est `8080`. Il faut donc vérifier la configuration Apache :

- soit Apache écoute directement sur `8080` ;
- soit Apache écoute sur un autre port, par exemple `80`, et la valeur de `AppLink.server` doit utiliser ce port.

Dans XAMPP, un port occupé est généralement indiqué dans le panneau. En cas de doute, ouvrir dans un navigateur sur le PC serveur :

```text
http://localhost:8080/
```

Si cette adresse ne répond pas, tester le port effectivement affiché par XAMPP.

### 2.2 Copier l'API PHP

Copier le dossier :

```text
docs/sifonet
```

vers le répertoire web Apache, généralement :

```text
C:\xampp\htdocs\sifonet
```

Le fichier suivant doit alors exister :

```text
C:\xampp\htdocs\sifonet\test.php
```

Le dossier `phpmailer/` doit être copié lui aussi, car il est utilisé pour l'envoi des codes et des messages électroniques.

### 2.3 Vérifier PHP

L'API utilise PDO MySQL et PHPMailer. Vérifier que les extensions PHP nécessaires sont activées dans `php.ini`, notamment :

- `pdo_mysql` ;
- `openssl` pour SMTP/TLS ;
- `mbstring` si nécessaire à PHPMailer.

Après toute modification de `php.ini`, redémarrer Apache.

## 3. Préparer la base de données

### 3.1 Créer la base

Ouvrir phpMyAdmin depuis le PC serveur, généralement :

```text
http://localhost:8080/phpmyadmin
```

Créer une base nommée exactement :

```text
cgqrzvyracines
```

Choisir l'encodage `utf8mb4` si phpMyAdmin propose ce choix.

### 3.2 Importer le fichier SQL

Dans phpMyAdmin :

1. sélectionner la base `cgqrzvyracines` ;
2. ouvrir l'onglet **Importer** ;
3. sélectionner `docs/cgqrzvyracines.sql` ;
4. lancer l'importation ;
5. vérifier que les tables sont présentes.

Le script contient notamment les tables `users`, `admin`, `delivery`, `categories`, `items`, `orders`, `cart`, `favorite`, `address`, `coupon`, `notification` et `producers`, ainsi que plusieurs vues utilisées par l'API.

Le fichier SQL est un export de production. Il peut contenir des données réelles ou sensibles. Pour un environnement de développement, utiliser une copie protégée et remplacer les mots de passe, comptes et données personnelles si nécessaire.

### 3.3 Vérifier la connexion PHP à MySQL

Le fichier `docs/sifonet/connect.php` utilise actuellement :

```php
$dsn = "mysql:host=127.0.0.1;port=3307;dbname=cgqrzvyracines;charset=utf8mb4";
$user = "root";
$pass = "";
```

Le port `3307` est important. Dans une installation XAMPP standard, MySQL utilise souvent `3306`. Il faut donc faire correspondre la valeur au port réellement affiché par XAMPP :

- si MySQL écoute sur `3307`, ne rien changer ;
- s'il écoute sur `3306`, remplacer `port=3307` par `port=3306` ;
- si un mot de passe est défini pour `root`, renseigner `$pass` au lieu de le laisser vide.

Ne pas exposer ce fichier publiquement avec des identifiants de production.

## 4. Configurer l'adresse réseau de Flutter

### 4.1 Trouver l'adresse IPv4 du PC

Sur Windows, exécuter :

```powershell
ipconfig
```

Relever l'adresse **IPv4** de la carte Wi-Fi ou Ethernet utilisée par le téléphone. Dans la configuration actuelle, cette adresse est `192.168.1.173`.

Le PC et le téléphone doivent être connectés au même réseau local. L'adresse peut changer après un redémarrage du routeur ; si cela arrive, il faut mettre à jour les trois fichiers `linkapi.dart`.

### 4.2 Modifier les trois fichiers Flutter

Dans chacun des fichiers suivants :

```text
lib/linkapi.dart
lib/modules/admin/linkapi.dart
lib/modules/delivery/linkapi.dart
```

modifier uniquement la ligne `server` pour qu'elle corresponde à l'IP et au port Apache :

```dart
static const String server = "http://ADRESSE_IPV4:PORT/sifonet";
```

Exemple actuel :

```dart
static const String server = "http://192.168.1.173:8080/sifonet";
```

Toutes les autres URL (`login.php`, `home.php`, `orders/...`, images `upload/...`, etc.) sont dérivées automatiquement de cette constante. Il ne faut donc pas remplacer les URL une par une.

### 4.3 Cas de l'émulateur Android

Si Flutter s'exécute dans l'émulateur Android officiel et que le serveur PHP tourne sur le même PC, utiliser :

```text
http://10.0.2.2:8080/sifonet
```

`10.0.2.2` représente le PC hôte depuis l'émulateur Android. Cette adresse n'est pas valable pour un téléphone physique.

### 4.4 Cas d'un téléphone physique

Utiliser l'IPv4 réelle du PC, par exemple :

```text
http://192.168.1.173:8080/sifonet
```

Autoriser Apache dans le pare-feu Windows pour les réseaux privés. Le téléphone doit pouvoir atteindre le port `8080` depuis le même réseau.

## 5. Autorisations Android et HTTP local

Le manifeste Android contient déjà :

- la permission `INTERNET` ;
- `android:usesCleartextTraffic="true"` pour autoriser les URL HTTP locales.

Cette autorisation est utile en développement, car l'API locale n'utilise pas encore HTTPS. Elle ne doit pas être conservée telle quelle pour une version publique hébergée en production : la production doit utiliser HTTPS et cette autorisation peut alors être supprimée ou restreinte.

## 6. Configuration facultative d'Ollama

Le module d'intelligence artificielle peut utiliser Ollama. L'adresse par défaut actuelle est :

```text
http://192.168.1.186:11434
```

Pour le fonctionnement local :

1. installer Ollama sur le PC qui exécute le modèle ;
2. installer le modèle attendu, actuellement `phi3:mini` ;
3. rendre Ollama accessible sur le réseau local si Flutter tourne sur un autre appareil ;
4. renseigner l'adresse Ollama dans l'écran de configuration de l'administration ;
5. utiliser le bouton de test de connexion.

Le module d'administration mémorise cette adresse dans `SharedPreferences`. Pour revenir à la valeur par défaut, utiliser l'option de réinitialisation dans l'écran de configuration Ollama.

Si l'application et Ollama tournent sur le même émulateur/PC, adapter l'adresse comme pour l'API. Une adresse `localhost` utilisée depuis un téléphone désigne le téléphone lui-même, pas le PC.

## 7. Google Maps et clé de directions

La clé Google Maps Android est déclarée dans le manifeste Android. Le module livraison accepte également une clé Directions au moment de l'exécution :

```powershell
flutter run --dart-define=GOOGLE_DIRECTIONS_API_KEY=VOTRE_CLE
```

Pour la production, créer des restrictions de clé par application Android et par API Google utilisée. Éviter de publier une clé non restreinte dans le dépôt.

## 8. Lancer et tester l'application

Depuis la racine du projet :

```powershell
flutter clean
flutter pub get
flutter devices
flutter run
```

Pour vérifier d'abord l'API depuis le PC serveur :

```text
http://localhost:8080/sifonet/test.php
```

Puis vérifier depuis le téléphone ou l'émulateur l'adresse correspondant à son cas réseau. Une réponse JSON confirme que PHP est atteint ; une erreur de connexion à la base indique généralement un mauvais port, un mauvais nom de base ou des identifiants incorrects dans `connect.php`.

Checklist fonctionnelle :

- l'écran d'accueil affiche les catégories et les produits ;
- les images sous `upload/` s'affichent ;
- l'inscription et la connexion fonctionnent ;
- l'ajout au panier et le passage de commande fonctionnent ;
- la connexion administration fonctionne ;
- la connexion livraison et la mise à jour d'une commande fonctionnent ;
- l'envoi d'e-mail est testé séparément, car il dépend des identifiants SMTP ;
- la carte et, si nécessaire, Ollama sont testés séparément.

## 9. Résolution des problèmes fréquents

### `Connection refused` ou délai dépassé

Vérifier dans cet ordre :

1. Apache est démarré ;
2. le port est bien `8080` ;
3. l'IP utilisée par Flutter est l'IPv4 actuelle du PC ;
4. le téléphone et le PC sont sur le même réseau ;
5. le pare-feu Windows autorise Apache ;
6. l'émulateur utilise `10.0.2.2` et non l'IP du téléphone.

### Erreur `Database Connection Error`

Vérifier :

- la base `cgqrzvyracines` existe ;
- l'import SQL est terminé ;
- le port MySQL dans `connect.php` est correct (`3306` ou `3307`) ;
- le mot de passe de l'utilisateur MySQL est correct ;
- MySQL est démarré dans XAMPP.

### Les images ne s'affichent pas

Vérifier que le dossier suivant existe dans Apache :

```text
C:\xampp\htdocs\sifonet\upload
```

Puis ouvrir directement une URL d'image générée à partir de `AppLink.imageststatic`. Les répertoires attendus sont notamment `categories/`, `items/` et `producers/`.

### Les e-mails ne partent pas

La fonction d'envoi lit le mot de passe SMTP depuis la variable d'environnement `SIFONET_SMTP_PASS`. Configurer cette variable dans l'environnement Apache/PHP, puis redémarrer Apache. Ne pas écrire le mot de passe SMTP dans Git.

## 10. Retour futur vers un hébergement en ligne

Le retour à l'hébergement se fait en trois étapes indépendantes : base de données, API PHP, puis Flutter.

### 10.1 Base de données distante

Sur l'hébergeur :

1. créer une base MySQL distante ;
2. créer un utilisateur dédié avec un mot de passe fort ;
3. attribuer uniquement les droits nécessaires à cette base ;
4. importer `docs/cgqrzvyracines.sql` ;
5. noter l'hôte, le port, le nom de base, l'utilisateur et le mot de passe.

Dans `connect.php`, remplacer les paramètres locaux par ceux fournis par l'hébergeur :

```php
$dsn = "mysql:host=HOTE_MYSQL;port=PORT_MYSQL;dbname=NOM_BASE;charset=utf8mb4";
$user = "UTILISATEUR_MYSQL";
$pass = "MOT_DE_PASSE_MYSQL";
```

Certains hébergeurs utilisent un hôte différent de `localhost` et un nom de base préfixé par le compte. Il faut reprendre exactement les valeurs de leur panneau de contrôle.

### 10.2 API PHP distante

Copier le contenu de `docs/sifonet` vers le répertoire public du domaine, par exemple :

```text
https://api.exemple.com/sifonet
```

Tester d'abord `test.php`, puis une route non destructive. Vérifier aussi que `upload/` est accessible en lecture et que les répertoires d'images sont présents.

Avant la mise en ligne :

- supprimer ou désactiver l'affichage des détails d'erreur SQL ;
- utiliser HTTPS ;
- configurer le mot de passe SMTP par variable d'environnement ;
- restreindre `Access-Control-Allow-Origin` au domaine nécessaire si l'API est appelée par un client web ;
- créer une sauvegarde de la base et du dossier `upload/`.

### 10.3 Flutter vers l'API distante

Dans les trois fichiers `linkapi.dart`, remplacer la valeur locale par l'URL HTTPS de production :

```dart
static const String server = "https://api.exemple.com/sifonet";
```

Faire le même changement dans les trois modules. Comme toutes les routes sont dérivées de `server`, les chemins PHP restent identiques.

Pour la version de production Android :

- utiliser HTTPS partout ;
- retirer `android:usesCleartextTraffic="true"` si aucune URL HTTP n'est nécessaire ;
- vérifier les clés Google et Firebase avec les restrictions de production ;
- reconstruire l'application avec `flutter build apk --release` ou le format de publication voulu ;
- tester sur un appareil ne se trouvant pas sur le réseau local.

## 11. Procédure de bascule recommandée

Conserver deux valeurs documentées et ne jamais mélanger leurs paramètres :

| Élément | Local | Production |
|---|---|---|
| API Flutter | `http://IP_LOCALE:8080/sifonet` | `https://api.exemple.com/sifonet` |
| Base MySQL | `127.0.0.1:3306` ou `3307` | hôte fourni par l'hébergeur |
| HTTP | autorisé pour le test local | HTTPS uniquement |
| Ollama | IP locale et port `11434` | serveur sécurisé ou désactivé |
| E-mail | SMTP de test ou compte dédié | secret SMTP de production |

Après chaque bascule :

1. tester `test.php` ;
2. tester la connexion client ;
3. tester l'administration ;
4. tester le rôle livraison ;
5. tester une image, un panier et une commande ;
6. consulter les journaux Apache et PHP en cas d'erreur ;
7. vérifier que l'application ne contient plus l'ancienne IP locale.

Pour retrouver les références locales dans le projet :

```powershell
rg "192\.168\.|10\.0\.2\.2|localhost|:8080|:3307" lib docs/sifonet
```

Cette recherche doit être effectuée avant une publication afin d'éviter qu'une fonctionnalité secondaire continue d'appeler le réseau local.
