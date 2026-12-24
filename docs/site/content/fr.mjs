export default {
  name: 'Maalem',
  meta: {
    title: 'Trouver et réserver un artisan de confiance au Maroc',
    description:
      'Trouvez un plombier, un électricien ou un peintre dans votre ville, réservez un créneau et payez en ligne. Une place de marché libre et gratuite pour le Maroc, en français, anglais, arabe et espagnol.',
    tagline:
      'Un maalem est un maître dans son métier : celui qu’on appelle parce qu’il travaille bien.',
  },
  hero: {
    title: 'Les bonnes mains pour l’ouvrage.',
    lead: 'Maalem vous trouve un professionnel vérifié dans votre ville, réserve le créneau et garde votre paiement à l’abri jusqu’à la fin des travaux.',
    cta: 'Voir comment ça marche',
    cta2: 'L’installer chez vous',
  },
  strip: [
    'Plomberie',
    'Électricité',
    'Climatisation',
    'Électroménager',
    'Peinture',
    'Menuiserie',
    'Maçonnerie et carrelage',
    'Serrurerie',
    'Étanchéité',
    'Nettoyage',
    'Jardinage',
    'Déménagement',
  ],
  steps: {
    title: 'De la fuite à la dernière vis',
    lead: 'De vrais écrans, pris dans l’application avec ses données de démonstration.',
    items: [
      [
        'Dites ce qu’il vous faut',
        'Choisissez un métier et une ville : Casablanca, Rabat, Marrakech, Tanger, Fès ou Agadir.',
      ],
      [
        'Comparez',
        'Prix, note, quartier et travaux réalisés, pour des professionnels approuvés par notre équipe.',
      ],
      [
        'Choisissez quelqu’un',
        'Ses services, ses prix, ses avis, ses photos, et ses créneaux vraiment libres.',
      ],
      [
        'Réservez et payez',
        'Une fois la demande acceptée, payez en ligne. L’argent attend la fin des travaux.',
      ],
      [
        'De l’autre côté',
        'Le professionnel voit ses demandes, ses travaux du jour et ses gains sur une page.',
      ],
    ],
  },
  play: {
    title: 'Faites glisser une réservation sur le mètre',
    text: 'Une fuite à réparer, 250 MAD. Déplacez le curseur pour voir qui agit et où se trouve l’argent à chaque étape.',
    slider: 'Étape de la réservation',
    people: ['Le client a payé', 'Maalem conserve', 'Le professionnel a reçu'],
    stops: [
      [
        'Demandée',
        'Le client choisit un service et un créneau libre. Le professionnel a 24 heures pour répondre.',
      ],
      [
        'Acceptée',
        'Le créneau est gardé. Le client a 24 heures pour payer le prix et 5 % de frais.',
      ],
      [
        'Payée',
        'La banque confirme par un message signé. Maalem conserve l’argent et la visite est assurée.',
      ],
      [
        'Terminée',
        'Le client confirme, ou dispose de 48 heures pour ouvrir un litige. Les gains sont ensuite libérés.',
      ],
      [
        'Versée',
        'Le professionnel demande son versement et reçoit le prix moins 10 % de commission.',
      ],
    ],
  },
  features: {
    title: 'Bien plus qu’un annuaire',
    items: [
      ['Une recherche qui va au but', 'Par métier, ville, quartier, prix et note.'],
      [
        'L’argent en lieu sûr',
        'Payé en ligne, conservé pendant les travaux, remboursé selon des règles claires en cas d’annulation.',
      ],
      [
        'Des prix annoncés',
        'Au forfait, à l’heure, au mètre carré ou sur devis. Les frais s’affichent avant de réserver.',
      ],
      [
        'Un atelier pour les professionnels',
        'Demandes, horaires, congés, devis, avis, gains et versements.',
      ],
      [
        'Demander d’abord',
        'Une messagerie et de courtes consultations payantes, quand on ne sait pas ce qui est cassé.',
      ],
      [
        'Quelqu’un à qui parler',
        'L’équipe approuve chaque professionnel et règle les litiges depuis son propre espace.',
      ],
      [
        'Web, Android et iOS',
        'Les mêmes réservations partout, et des pages web qui marchent même sans JavaScript.',
      ],
    ],
  },
  langs: {
    title: 'Quatre langues, dans les deux sens',
    text: 'Français, anglais, arabe et espagnol. Une même famille de caractères dessine les deux écritures, et toute la mise en page se retourne en arabe.',
  },
  cases: {
    title: 'Pour qui',
    items: [
      {
        who: 'Clients',
        title: 'De l’eau par terre, nouveau en ville',
        points: [
          'Voir qui est libre cette semaine',
          'Connaître le prix avant la visite',
          'Payer sans sortir d’espèces',
        ],
      },
      {
        who: 'Professionnels',
        title: 'Bon artisan, fatigué du téléphone',
        points: [
          'Choisir ses horaires et ses quartiers',
          'Recevoir des travaux déjà payés',
          'Bâtir une réputation qui le suit',
        ],
      },
      {
        who: 'Villes et réseaux',
        title: 'Un service local à lancer',
        points: [
          'Héberger sa propre place de marché',
          'Fixer les frais par ville et par métier',
          'Ouvrir une ville sans coder',
        ],
      },
    ],
  },
  tryit: {
    title: 'Ouvrez l’atelier sur votre machine',
    text: 'Deux commandes lancent toute la plateforme et la remplissent avec huit professionnels dans six villes. Il suffit d’avoir Docker.',
    cta: 'Suivre le tutoriel',
    after:
      'Connectez-vous avec amina@demo.maalem.ma (cliente), youssef.plombier@demo.maalem.ma (professionnel) ou staff@demo.maalem.ma. Le mot de passe est maalem-demo.',
  },
  next: { tech: 'Comment c’est fait', contribute: 'Participer', docs: 'Lire les guides' },
  tech: {
    title: 'Assemblé comme une bonne menuiserie',
    lead: 'Une API Django, une base PostgreSQL, et des clients pour le web, Android et iOS. Chaque pièce s’ajuste par un seul contrat vérifié.',
    facts: [
      ['{endpoints}', 'opérations d’API, toutes dans le contrat'],
      ['3', 'clients sur une API : web, Android, iOS'],
      ['85 %', 'de couverture de tests minimum pour l’API'],
      ['4', 'langues, vérifiées par des tests'],
    ],
    flow: {
      title: 'Suivez une requête',
      text: 'Choisissez un scénario et regardez quelle partie du système travaille.',
      nodes: {
        browser: 'HTML et formulaires',
        mobile: 'Android et iOS',
        web: 'Rend les pages, garde la session',
        api: 'Possède les données et les règles',
        worker: 'E-mails et push',
        scheduler: 'Délais et gains',
        db: 'Données et file de tâches',
        redis: 'Cache et limites',
        cmi: 'Paiement par carte',
        files: 'Photos',
      },
      flows: [
        {
          name: 'Demander une réservation',
          steps: [
            ['browser', 'Le client envoie le formulaire. Il marche sans JavaScript.'],
            ['web', 'SvelteKit ajoute le jeton d’un cookie httpOnly et appelle l’API.'],
            [
              'api',
              'L’API verrouille la ligne du professionnel : deux personnes ne prennent pas le même créneau.',
            ],
            ['db', 'La réservation, son prix et son premier événement sont enregistrés ensemble.'],
            ['worker', 'Le professionnel est prévenu dans sa langue.'],
          ],
        },
        {
          name: 'La payer',
          steps: [
            ['mobile', 'L’application ouvre la page de paiement dans une fenêtre de navigateur.'],
            [
              'cmi',
              'Le client paie sur la page de CMI. Aucun numéro de carte ne passe par Maalem.',
            ],
            [
              'api',
              'CMI rappelle avec un résultat signé. Lui seul confirme la réservation, jamais le navigateur.',
            ],
            [
              'db',
              'Le paiement garde une copie des frais appliqués, et la part du professionnel est conservée.',
            ],
          ],
        },
        {
          name: 'Libérer les gains',
          steps: [
            ['scheduler', 'Il cherche les travaux finis dont le délai de litige est passé.'],
            ['db', 'Les gains conservés deviennent disponibles, une seule fois.'],
            ['worker', 'Le professionnel apprend que l’argent est prêt.'],
            ['api', 'Il demande un versement, que l’équipe marque comme payé.'],
          ],
        },
      ],
    },
    decisions: {
      title: 'Les choix, et leur prix',
      items: [
        [
          'Une API pour tous les clients',
          'Le web, Android et iOS suivent les mêmes règles, car un seul endroit les connaît. La CI échoue si le contrat s’écarte du code.',
          'Changer l’API oblige à régénérer les types.',
        ],
        [
          'La file est dans PostgreSQL',
          'Les tâches vivent à côté des données : une réservation et sa notification sont gardées ou perdues ensemble, sans autre service à gérer.',
          'De très gros volumes demanderaient une file dédiée.',
        ],
        [
          'Les jetons restent hors du navigateur',
          'Le serveur web les garde dans des cookies httpOnly, hors de portée des scripts de la page.',
          'Chaque page a besoin d’un serveur Node.',
        ],
        [
          'Seule la banque confirme un paiement',
          'Un retour sur le site ne prouve rien. Le rappel signé, si.',
          'Le serveur doit être joignable depuis Internet pour accepter les cartes.',
        ],
        [
          'Les frais sont des données',
          'Une politique par ville, métier et type de réservation, modifiable dans l’administration. Chaque paiement en garde une copie : le passé ne change jamais.',
          'L’équipe doit les modifier avec soin.',
        ],
        [
          'Une seule machine à états',
          'Chaque changement de statut passe par une fonction qui le vérifie et l’écrit dans l’historique.',
          'Un nouveau statut touche l’API et tous les clients.',
        ],
      ],
    },
    stack: {
      title: 'Les technologies',
      parts: {
        api: [
          'API',
          'Des routes typées qui valident et contrôlent les droits, au-dessus de services qui portent les règles.',
        ],
        db: [
          'Données',
          'PostgreSQL garde les données et les tâches. Redis est un cache dont on peut se passer.',
        ],
        web: [
          'Site web',
          'Pages rendues côté serveur et formulaires, avec des types tirés du contrat.',
        ],
        mobile: [
          'Application mobile',
          'Un seul code, les jetons dans le stockage sécurisé du téléphone, et les mêmes chemins que le web.',
        ],
        tests: [
          'Tests',
          'Sur un vrai PostgreSQL pour l’API, à travers les vrais écrans pour l’application mobile.',
        ],
        ops: [
          'Livraison',
          'Un fichier Compose avec HTTPS par Caddy, et des images publiées à chaque fusion.',
        ],
      },
    },
    integrations: {
      title: 'À quoi elle se connecte',
      items: [
        [
          'CMI',
          'Le paiement par carte avec les banques marocaines. Un bac à sable le remplace en développement ; la production le refuse.',
        ],
        [
          'Votre service push',
          'Les téléphones sont enregistrés et les messages prêts. Branchez Firebase, APNs ou UnifiedPush avec une classe ; d’ici là, les notifications restent dans l’application.',
        ],
        [
          'Stockage compatible S3',
          'Les photos sur disque par défaut, ou dans un bucket derrière un CDN.',
        ],
        ['SMTP', 'Les e-mails par n’importe quel fournisseur, avec une seule URL.'],
        [
          'Sentry ou GlitchTip',
          'Les erreurs, sans données d’utilisateur, ni cookies, ni contenu des requêtes.',
        ],
        [
          'Votre application',
          'L’API est publique et documentée. L’exemple réserve un plombier en quelques lignes.',
        ],
      ],
    },
    api: {
      title: 'Une API qui se lit',
      text: 'Du JSON sur HTTP, des codes d’erreur stables, des heures avec leur fuseau et des montants en centimes. Chercher un professionnel ne demande pas de compte.',
    },
    quality: {
      title: 'Ce qui garantit la qualité',
      items: [
        [
          'Mots de passe et sessions',
          'Empreintes Argon2, jetons d’accès de 15 minutes, jetons de renouvellement révocables.',
        ],
        [
          'De l’argent exact',
          'Les montants sont des centimes entiers. Jamais de virgule flottante pour un prix.',
        ],
        ['Des tests sur du réel', 'Les tests de l’API utilisent PostgreSQL, pas une imitation.'],
        ['Des écrans testés', 'Les tests mobiles parcourent les vrais écrans.'],
        ['Lisible par tous', 'Les contrastes respectent WCAG AA, et la page se retourne en arabe.'],
        [
          'Un contrat qui ne dérive pas',
          'La CI régénère le schéma et les types des clients, puis les compare.',
        ],
      ],
    },
    scale: {
      title: 'Grandit quand il le faut',
      text: 'Les mêmes images vont du petit serveur à plusieurs villes. Chaque étape dit quand passer à la suivante.',
      items: [
        ['Un serveur', 'Docker Compose, jusqu’à quelques milliers de réservations par jour.'],
        [
          'Deux ou plus',
          'Une base gérée, S3 pour les photos et des serveurs identiques derrière un répartiteur.',
        ],
        [
          'Plusieurs villes',
          'Des répliques de lecture, un CDN et des workers séparés, quand les mesures le demandent.',
        ],
      ],
    },
  },
  contribute: {
    title: 'Apportez vos outils',
    lead: 'Corrigez une phrase, ajoutez un métier, construisez une fonctionnalité. Le tutoriel parcourt tout le projet en un après-midi.',
    stepsTitle: 'Votre premier changement',
    steps: [
      [
        'Récupérez le code',
        'Il vous faut Python 3.14 avec uv, Node.js 26 avec pnpm, et Flutter seulement pour l’application mobile.',
      ],
      [
        'Lancez la plateforme',
        'Toute la pile avec ses données de démonstration. Le guide de développement lance aussi chaque partie seule.',
      ],
      ['Lancez les vérifications', 'Les mêmes que la CI : linters, types et tests.'],
      [
        'Ouvrez une pull request',
        'Travaillez sur une branche, avec des Conventional Commits. La CI construit aussi les images et les applications.',
      ],
    ],
    waysTitle: 'Comment aider',
    ways: [
      ['Écrire une fonctionnalité', 'Le chapitre 3 du tutoriel en ajoute une, de l’API à la page.'],
      ['Améliorer une traduction', 'Chaque langue est un fichier. Un test signale ce qui manque.'],
      [
        'Signaler un problème',
        'Dites ce que vous avez fait, ce que vous attendiez et ce qui s’est passé.',
      ],
      [
        'Signaler une faille',
        'En privé, s’il vous plaît. La politique de sécurité explique comment.',
      ],
    ],
  },
  docs: {
    tutorial: ['Tutoriel', 'Quatre chapitres, du premier lancement à la première pull request'],
    'tutorial-1': ['1. Lancer', 'Démarrer la plateforme et la découvrir dans chaque rôle'],
    'tutorial-2': [
      '2. Suivre une réservation',
      'Jouer les deux côtés avec curl et lire le code derrière',
    ],
    'tutorial-3': [
      '3. Votre premier changement',
      'Construire une petite fonctionnalité à travers chaque couche',
    ],
    'tutorial-4': ['4. Et ensuite', 'Choisir une première contribution'],
    architecture: ['Architecture', 'Composants, parcours de réservation, argent et choix'],
    design: ['Guide de marque', 'Logo, couleurs, typographie et icônes'],
    scaling: ['Montée en charge', 'Trois étapes, les coûts, et au-delà du Maroc'],
    development: ['Développement', 'Installer, lancer et tester chaque application'],
    configuration: ['Configuration', 'Chaque réglage, sa valeur par défaut et son usage'],
    deployment: ['Déploiement', 'Mettre en ligne avec HTTPS, sauvegardes et mises à jour'],
    api: ['Utiliser l’API', 'Se connecter, réserver, gérer les erreurs et paginer'],
    'example-book-a-pro': [
      'Réserver un professionnel',
      'Un script typé qui cherche, estime et réserve',
    ],
    contributing: ['Guide de contribution', 'Branches, commits, relectures et tests'],
    'code-of-conduct': ['Code de conduite', 'Comment nous nous traitons'],
    security: ['Politique de sécurité', 'Signaler une faille en privé'],
    changelog: ['Journal des versions', 'Ce qui a changé, version après version'],
  },
};
