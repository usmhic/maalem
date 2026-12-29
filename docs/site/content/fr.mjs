export default {
  name: 'Maalem',
  meta: {
    title: 'L’artisan de confiance, réservé et payé sans risque',
    description:
      'Maalem vous trouve un professionnel vérifié dans votre ville, réserve le créneau et garde votre paiement à l’abri jusqu’à la fin des travaux.',
    tagline:
      'Un maalem est un maître dans son métier : celui qu’on appelle parce qu’il travaille bien.',
  },
  hero: {
    title: 'Les bonnes mains pour l’ouvrage.',
    lead: 'Maalem vous trouve un professionnel vérifié dans votre ville, réserve le créneau et garde votre paiement à l’abri jusqu’à la fin des travaux.',
    cta: 'Voir comment ça marche',
  },
  problem: {
    title: 'Trouver quelqu’un de bien ne devrait pas dépendre du carnet d’un cousin.',
    text: 'On demande autour de soi, on attend un rappel, on découvre le prix à la fin et on paie en espèces. Le bon artisan y perd aussi : rien ne montre son travail, et rien ne garantit qu’il sera payé.',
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
  sides: {
    title: 'Chacun son établi',
    lead: 'Un seul Maalem, trois entrées. Chacun voit ce qui le concerne, et rien d’autre.',
    items: [
      [
        'Le professionnel',
        'Un métier, une ville, des prix et des horaires : une liste montre ce qu’il reste à faire avant le premier chantier.',
        [
          'Les demandes à traiter, et les travaux du jour',
          'Services, horaires, congés et photos',
          'Les gains, et les virements à demander',
        ],
      ],
      [
        'L’équipe',
        'Une administration, sur le web uniquement, pour ceux qui font tourner Maalem.',
        [
          'Rencontrer et approuver chaque professionnel',
          'Régler litiges, remboursements et virements',
          'Chaque changement laisse une trace : qui, quoi, quand',
        ],
      ],
    ],
  },
  screens: {
    title: 'Une application, tous les écrans',
    text: 'Sur iPhone, iPad et Android, à l’atelier ou sur le canapé. Maalem garde partout son bleu et son jaune.',
    points: [
      'Les professionnels côte à côte sur une tablette, ou sur un téléphone tenu à l’horizontale',
      'Clair ou sombre, comme votre téléphone',
      'Votre connexion reste chiffrée sur votre téléphone',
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
  market: {
    title: 'Pourquoi maintenant',
    values: ['2,03 millions', '85,5 %', '24,9 %'],
    items: [
      'd’entreprises informelles au Maroc en 2023, tous métiers confondus.',
      'd’entre elles se résument à une personne seule.',
      'des Marocains ont acheté en ligne en 2024, contre 15,1 % en 2019.',
    ],
  },
  model: {
    title: 'Maalem gagne quand le travail est fait.',
    text: 'Une réparation à 250 MAD, avec les frais prévus par défaut :',
    items: [
      'Prix du travail',
      'Frais de service payés par le client, 5 %',
      'Commission payée par le professionnel, 10 %',
      'Maalem garde',
    ],
    note: 'Avant les frais bancaires. Les frais se règlent par ville et par métier, et le client voit les siens avant de réserver.',
  },
  today: {
    title: 'La plateforme est prête. Il lui faut ses premiers professionnels.',
    done: [
      'Ce qui marche déjà',
      [
        'Recherche, réservation, devis, avis et litiges',
        'Paiement en ligne avec CMI, conservé jusqu’à la fin des travaux',
        'Un site web, et une application pour iPhone, iPad et Android',
        'Un espace pour chacun : clients, professionnels et équipe',
        'Six villes et quatre langues',
      ],
    ],
    next: [
      'La suite',
      [
        'Une première ville et deux ou trois métiers',
        'Des professionnels rencontrés et approuvés un par un',
        'Un contrat de paiement avec une banque',
      ],
    ],
  },
  ask: {
    title: 'Vous connaissez un métier, ou une ville ?',
    text: 'Professionnels, réseaux, villes, banques : parlons-en. Nous pouvons vous montrer la plateforme avec vos métiers et vos quartiers.',
  },
};
