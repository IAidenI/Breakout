# Breakout

Petit clone de Breakout fait avec **Godot 4**, pour s'entraîner sur les bases du moteur : scènes, physique 2D, collisions, signaux, ressources, autoloads et interfaces.

## Screenshots

<p align="center">
  <img src="docs/screenshots/gameplay.png" alt="Gameplay" width="480">
</p>

<table align="center">
  <tr>
    <td align="center"><img src="docs/screenshots/main_menu.png" alt="Menu principal" width="220"><br><sub>Menu principal</sub></td>
    <td align="center"><img src="docs/screenshots/settings.png" alt="Paramètres" width="220"><br><sub>Paramètres</sub></td>
    <td align="center"><img src="docs/screenshots/level_select.png" alt="Sélection de niveau" width="220"><br><sub>Sélection de niveau</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/skin_select.png" alt="Choix du skin" width="220"><br><sub>Choix du skin</sub></td>
    <td align="center"><img src="docs/screenshots/victory.png" alt="Victoire" width="220"><br><sub>Victoire</sub></td>
    <td align="center"><img src="docs/screenshots/game_over.png" alt="Défaite" width="220"><br><sub>Défaite</sub></td>
  </tr>
</table>

## Fonctionnalités

- 5 niveaux de difficulté croissante, décrits en texte et construits automatiquement
- Écran de sélection de niveau avec une miniature générée de chaque niveau
- Rebond de la balle dont l'angle dépend du point d'impact sur le paddle
- Briques à plusieurs PV avec états de casse (plates, épaisses, carrées)
- Power-ups qui tombent des briques détruites
- Multi-balles : une vie n'est perdue que quand la dernière balle tombe
- Contrôle au clavier ou à la souris, au choix dans les paramètres
- Paramètres enregistrés entre deux sessions
- Menu principal, menu pause, écrans de victoire et de game over

## Contrôles

| Action | Mode clavier | Mode souris |
|---|---|---|
| Déplacer le paddle | ← / → | Souris |
| Lancer la balle | Espace | Clic gauche |
| Pause | Échap | Échap |

Le mode de contrôle se choisit dans les paramètres.

## Power-ups

| | Nom | Effet |
|:---:|---|---|
| <img src="docs/powerups/large.png" alt="Large" width="64"> | Large | Agrandit le paddle |
| <img src="docs/powerups/small.png" alt="Small" width="64"> | Small | Rétrécit le paddle (malus) |
| <img src="docs/powerups/multi.png" alt="Multi-balles" width="64"> | Multi-balles | La balle se divise en trois |
| <img src="docs/powerups/life.png" alt="Vie" width="64"> | Vie | +1 vie (dans la limite du maximum) |
| <img src="docs/powerups/fire.png" alt="Feu" width="64"> | Feu | La balle traverse et détruit les briques d'un coup |

Chaque power-up est un fichier `.tres` : le script définit ce que fait l'effet, la ressource définit ses réglages (icône, durée…).

## Structure

```
res://
├── autoload/            # singletons : PlayerState, SceneManager, Settings
├── game/                # scène de jeu : orchestre la partie (vies, victoire, power-ups)
├── arena/               # murs, paddle, zone de mort
├── entities/
│   ├── paddle/
│   ├── ball/            # balle + BallManager
│   ├── brick/           # forme, couleur, briques incassables
│   └── powerup/
│       ├── effects/     # un script par comportement
│       └── types/       # les power-ups du jeu : un .tres par power-up
├── levels/
│   ├── maps/            # un niveau = une scène (.tscn) avec ses briques placées dans l'éditeur
│   ├── level.gd         # script commun à tous les niveaux (comptage des briques, statistiques)
│   └── level_base.tscn  # scène de base dont héritent tous les niveaux (grille, zone interdite)
├── ui/
│   ├── components/      # éléments d'interface réutilisables
│   │   ├── background/  # fond en grille des menus
│   │   ├── buttons/     # bouton de menu, bouton de sélection de niveau, bouton retour
│   │   ├── label/       # titre en relief, blocs de statistiques
│   │   └── level_card/  # aperçu d'un niveau avec ses statistiques
│   ├── theme/           # thème par défaut (styles de texte partagés)
│   ├── hud/
│   └── menus/
│       ├── screens/     # menu principal, sélection de niveau, paramètres
│       └── overlays/    # pause, game over, victoire
└── shared/
    ├── fonts/           # Inter
    ├── sprites/         # spritesheets des briques, du paddle et des balles
    └── audio/
```

## Roadmap

### Gameplay
- [x] Paddle, murs et balle (rebond selon la position sur le paddle)
- [x] Briques (6 couleurs, briques carrées et incassables)
- [x] Zone de mort et vies
- [x] Victoire et défaite
- [x] Score
- [x] Power-ups (Large, Small, Multi-balles, Vie, Feu)
- [x] Affichage des power-ups actifs et de leur temps restant dans le HUD
- [ ] Effet visuel sur la balle quand un power-up la concerne
- [ ] Paramètres de triche : taux d'apparition et choix des power-ups

### Niveaux
- [x] 6 niveaux créés comme scènes dans l'éditeur
- [x] Sélection de niveau avec aperçu et statistiques
- [ ] Éditeur de niveaux

### Interface
- [x] Refonte des menus (menu principal, sélection de niveau, pause, écrans de fin)
- [x] Police personnalisée
- [ ] Section du HUD pour l'affichage des erreurs
- [ ] Choix de la langue

### Personnalisation
- [x] Choix du mode de contrôle (souris ou clavier)
- [ ] Choix des couleurs (paddle, balle, briques, fond)
- [ ] Plus de paramètres

### Effets
- [ ] Sons
- [ ] Particules

### Sauvegarde
- [ ] Persistance des paramètres
- [ ] Meilleur score par niveau
- [ ] Niveau completé

### Code
- [x] Refacto complet : commentaires, renommages, membres privés
- [ ] Gestion des erreurs

## Lancer le projet

Ouvrir le dossier dans Godot 4 et lancer avec **F5**.
