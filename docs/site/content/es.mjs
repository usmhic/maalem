export default {
  name: 'Maalem',
  meta: {
    title: 'Encuentra y reserva un profesional de confianza en Marruecos',
    description:
      'Encuentra un fontanero, un electricista o un pintor en tu ciudad, reserva una hora y paga en línea. Un mercado libre y gratuito para Marruecos, en francés, inglés, árabe y español.',
    tagline: 'Un maalem es un maestro de su oficio: a quien llamas porque lo hace bien.',
  },
  hero: {
    title: 'Las mejores manos para cada trabajo.',
    lead: 'Maalem te encuentra un profesional verificado en tu ciudad, reserva la hora y guarda tu pago hasta que el trabajo esté hecho.',
    cta: 'Ver cómo funciona',
    cta2: 'Instalarlo en tu equipo',
  },
  strip: [
    'Fontanería',
    'Electricidad',
    'Climatización',
    'Electrodomésticos',
    'Pintura',
    'Carpintería',
    'Albañilería y azulejos',
    'Cerrajería',
    'Impermeabilización',
    'Limpieza',
    'Jardinería',
    'Mudanzas',
  ],
  steps: {
    title: 'De la fuga al último tornillo',
    lead: 'Son pantallas reales, tomadas de la aplicación con sus datos de demostración.',
    items: [
      [
        'Di qué necesitas',
        'Elige un oficio y una ciudad: Casablanca, Rabat, Marrakech, Tánger, Fez o Agadir.',
      ],
      [
        'Compara',
        'Precio, valoración, barrio y trabajos hechos, de profesionales aprobados por nuestro equipo.',
      ],
      [
        'Elige a alguien',
        'Sus servicios, precios, opiniones y fotos, y las horas en que de verdad está libre.',
      ],
      [
        'Reserva y paga',
        'Cuando acepte, paga en línea. El dinero espera a que el trabajo termine.',
      ],
      [
        'Al otro lado',
        'El profesional ve sus solicitudes, los trabajos del día y sus ganancias en una página.',
      ],
    ],
  },
  play: {
    title: 'Desliza una reserva por el metro',
    text: 'Una fuga que reparar, 250 MAD. Mueve el cursor para ver quién actúa y dónde está el dinero en cada paso.',
    slider: 'Paso de la reserva',
    people: ['El cliente ha pagado', 'Maalem guarda', 'El profesional ha recibido'],
    stops: [
      [
        'Solicitada',
        'El cliente elige un servicio y una hora libre. El profesional tiene 24 horas para responder.',
      ],
      [
        'Aceptada',
        'La hora queda guardada. El cliente tiene 24 horas para pagar el precio y un 5 % de gastos.',
      ],
      [
        'Pagada',
        'El banco confirma con un mensaje firmado. Maalem guarda el dinero y la visita sigue adelante.',
      ],
      [
        'Terminada',
        'El cliente confirma, o tiene 48 horas para abrir una disputa. Después se liberan las ganancias.',
      ],
      ['Cobrada', 'El profesional pide su cobro y recibe el precio menos un 10 % de comisión.'],
    ],
  },
  features: {
    title: 'Mucho más que una guía telefónica',
    items: [
      ['Una búsqueda que afina', 'Por oficio, ciudad, barrio, precio y valoración.'],
      [
        'El dinero, a salvo',
        'Se paga en línea, se guarda durante el trabajo y se devuelve con reglas claras si se cancela.',
      ],
      [
        'Precios a la vista',
        'Fijo, por hora, por metro cuadrado o con presupuesto. Los gastos se ven antes de reservar.',
      ],
      [
        'Un taller para profesionales',
        'Solicitudes, horario semanal, vacaciones, presupuestos, opiniones, ganancias y cobros.',
      ],
      [
        'Pregunta primero',
        'Un chat y consultas cortas de pago, para cuando no sabes qué está roto.',
      ],
      [
        'Alguien a quien acudir',
        'El equipo aprueba a cada profesional y resuelve las disputas desde su propio panel.',
      ],
      [
        'Web, Android e iOS',
        'Las mismas reservas en todas partes, y páginas web que funcionan incluso sin JavaScript.',
      ],
    ],
  },
  langs: {
    title: 'Cuatro idiomas, en ambos sentidos',
    text: 'Francés, inglés, árabe y español. Una misma familia tipográfica dibuja las dos escrituras, y toda la página se da la vuelta en árabe.',
  },
  cases: {
    title: 'Para quién es',
    items: [
      {
        who: 'Clientes',
        title: 'Agua en el suelo, nuevo en la ciudad',
        points: [
          'Ver quién está libre esta semana',
          'Saber el precio antes de la visita',
          'Pagar sin usar efectivo',
        ],
      },
      {
        who: 'Profesionales',
        title: 'Bueno en su oficio, harto del teléfono',
        points: [
          'Elegir horario y barrios',
          'Recibir trabajos ya pagados',
          'Crear una reputación propia',
        ],
      },
      {
        who: 'Ciudades y redes',
        title: 'Un servicio local por lanzar',
        points: [
          'Alojar su propio mercado',
          'Fijar los gastos por ciudad y oficio',
          'Abrir una ciudad sin programar',
        ],
      },
    ],
  },
  tryit: {
    title: 'Abre el taller en tu equipo',
    text: 'Dos órdenes arrancan toda la plataforma y la llenan con ocho profesionales en seis ciudades. Solo necesitas Docker.',
    cta: 'Seguir el tutorial',
    after:
      'Entra como amina@demo.maalem.ma (cliente), youssef.plombier@demo.maalem.ma (profesional) o staff@demo.maalem.ma. La contraseña es maalem-demo.',
  },
  next: { tech: 'Cómo está hecho', contribute: 'Participar', docs: 'Leer las guías' },
  tech: {
    title: 'Ensamblado como buena carpintería',
    lead: 'Una API Django, una base PostgreSQL y clientes para la web, Android e iOS. Cada pieza encaja mediante un solo contrato verificado.',
    facts: [
      ['{endpoints}', 'operaciones de API, todas en el contrato'],
      ['3', 'clientes sobre una API: web, Android, iOS'],
      ['85 %', 'de cobertura mínima de tests en la API'],
      ['4', 'idiomas, comprobados con tests'],
    ],
    flow: {
      title: 'Sigue una petición',
      text: 'Elige una situación y mira qué parte del sistema trabaja.',
      nodes: {
        browser: 'HTML y formularios',
        mobile: 'Android e iOS',
        web: 'Genera páginas, guarda la sesión',
        api: 'Dueña de los datos y las reglas',
        worker: 'Correos y push',
        scheduler: 'Plazos y ganancias',
        db: 'Datos y cola de tareas',
        redis: 'Caché y límites',
        cmi: 'Pagos con tarjeta',
        files: 'Fotos',
      },
      flows: [
        {
          name: 'Solicitar una reserva',
          steps: [
            ['browser', 'El cliente envía el formulario. Funciona sin JavaScript.'],
            ['web', 'SvelteKit añade el token de una cookie httpOnly y llama a la API.'],
            [
              'api',
              'La API bloquea la fila del profesional: dos personas no pueden tomar la misma hora.',
            ],
            ['db', 'La reserva, su precio y su primer evento se guardan juntos.'],
            ['worker', 'El profesional recibe un aviso en su idioma.'],
          ],
        },
        {
          name: 'Pagarla',
          steps: [
            ['mobile', 'La aplicación abre la página de pago en una ventana del navegador.'],
            [
              'cmi',
              'El cliente paga en la página de CMI. Ningún número de tarjeta pasa por Maalem.',
            ],
            [
              'api',
              'CMI responde con un resultado firmado. Solo eso confirma la reserva, nunca el navegador.',
            ],
            [
              'db',
              'El pago guarda una copia de los gastos aplicados, y la parte del profesional queda retenida.',
            ],
          ],
        },
        {
          name: 'Liberar las ganancias',
          steps: [
            ['scheduler', 'Busca trabajos terminados cuyo plazo de disputa ha pasado.'],
            ['db', 'Las ganancias retenidas pasan a estar disponibles, una sola vez.'],
            ['worker', 'El profesional recibe el aviso de que el dinero está listo.'],
            ['api', 'Pide un cobro y el equipo lo marca como pagado.'],
          ],
        },
      ],
    },
    decisions: {
      title: 'Decisiones, con su precio',
      items: [
        [
          'Una API para todos los clientes',
          'La web, Android e iOS siguen las mismas reglas porque solo un lugar las conoce. La CI falla si el contrato se aparta del código.',
          'Cambiar la API obliga a regenerar los tipos.',
        ],
        [
          'PostgreSQL guarda la cola',
          'Las tareas viven junto a los datos: una reserva y su aviso se guardan o se pierden juntos, sin otro servicio que mantener.',
          'Un volumen muy alto pediría una cola dedicada.',
        ],
        [
          'Los tokens no llegan al navegador',
          'El servidor web los guarda en cookies httpOnly, fuera del alcance de los scripts de la página.',
          'Cada página necesita un servidor Node.',
        ],
        [
          'Solo el banco confirma un pago',
          'Volver a la web no demuestra nada. La respuesta firmada, sí.',
          'El servidor debe ser accesible desde Internet para aceptar tarjetas.',
        ],
        [
          'Los gastos son datos',
          'Una política por ciudad, oficio y tipo de reserva, editable en la administración. Cada pago guarda una copia, así que lo pasado no cambia.',
          'El equipo debe editarlos con cuidado.',
        ],
        [
          'Una sola máquina de estados',
          'Cada cambio de estado pasa por una función que lo comprueba y lo escribe en el historial.',
          'Un estado nuevo afecta a la API y a todos los clientes.',
        ],
      ],
    },
    stack: {
      title: 'Las tecnologías',
      parts: {
        api: [
          'API',
          'Rutas tipadas que validan y comprueban permisos, sobre servicios que contienen las reglas.',
        ],
        db: [
          'Datos',
          'PostgreSQL guarda los datos y las tareas. Redis es una caché de la que puedes prescindir.',
        ],
        web: [
          'Web',
          'Páginas renderizadas en el servidor y formularios, con tipos generados del contrato.',
        ],
        mobile: [
          'Aplicación móvil',
          'Un solo código, los tokens en el almacén seguro del teléfono y las mismas rutas que la web.',
        ],
        tests: [
          'Tests',
          'Con un PostgreSQL real para la API y con las pantallas reales para la aplicación móvil.',
        ],
        ops: [
          'Entrega',
          'Un archivo Compose con HTTPS mediante Caddy, e imágenes publicadas en cada fusión.',
        ],
      },
    },
    integrations: {
      title: 'Con qué se conecta',
      items: [
        [
          'CMI',
          'Pagos con tarjeta de los bancos marroquíes. En desarrollo lo sustituye un entorno de pruebas, que producción rechaza.',
        ],
        [
          'Tu servicio push',
          'Los teléfonos se registran y los mensajes están listos. Conecta Firebase, APNs o UnifiedPush con una clase; hasta entonces, los avisos quedan en la aplicación.',
        ],
        [
          'Almacenamiento compatible con S3',
          'Las fotos en disco por defecto, o en un bucket detrás de una CDN.',
        ],
        ['SMTP', 'Correos con cualquier proveedor, con una sola URL.'],
        [
          'Sentry o GlitchTip',
          'Informes de errores sin datos de usuario, cookies ni contenido de las peticiones.',
        ],
        [
          'Tu aplicación',
          'La API es pública y está documentada. El ejemplo reserva un fontanero en pocas líneas.',
        ],
      ],
    },
    api: {
      title: 'Una API que se lee',
      text: 'JSON sobre HTTP, códigos de error estables, horas con su zona y dinero en céntimos. Buscar un profesional no requiere cuenta.',
    },
    quality: {
      title: 'Lo que asegura la calidad',
      items: [
        [
          'Contraseñas y sesiones',
          'Hashes Argon2, tokens de acceso de 15 minutos y tokens de renovación revocables.',
        ],
        ['Dinero exacto', 'Los importes son céntimos enteros. Nunca coma flotante para un precio.'],
        ['Tests sobre lo real', 'Los tests de la API usan PostgreSQL, no un simulacro.'],
        ['Pantallas probadas', 'Los tests móviles recorren las pantallas reales.'],
        ['Legible para todos', 'El contraste cumple WCAG AA y la página se invierte en árabe.'],
        [
          'Un contrato que no se desvía',
          'La CI vuelve a generar el esquema y los tipos de los clientes, y los compara.',
        ],
      ],
    },
    scale: {
      title: 'Crece cuando hace falta',
      text: 'Las mismas imágenes van de un servidor pequeño a varias ciudades. Cada etapa dice cuándo pasar a la siguiente.',
      items: [
        ['Un servidor', 'Docker Compose, hasta unos miles de reservas al día.'],
        [
          'Dos o más',
          'Una base gestionada, S3 para las fotos y servidores idénticos tras un balanceador.',
        ],
        [
          'Varias ciudades',
          'Réplicas de lectura, una CDN y workers separados, cuando las medidas lo pidan.',
        ],
      ],
    },
  },
  contribute: {
    title: 'Trae tus herramientas',
    lead: 'Corrige una frase, añade un oficio, crea una función. El tutorial recorre todo el proyecto en una tarde.',
    stepsTitle: 'Tu primer cambio',
    steps: [
      [
        'Descarga el código',
        'Necesitas Python 3.14 con uv, Node.js 26 con pnpm, y Flutter solo para la aplicación móvil.',
      ],
      [
        'Arranca la plataforma',
        'Todo el sistema con datos de demostración. La guía de desarrollo también arranca cada parte por separado.',
      ],
      ['Pasa las comprobaciones', 'Las mismas que la CI: linters, tipos y tests.'],
      [
        'Abre una pull request',
        'Trabaja en una rama y usa Conventional Commits. La CI también construye las imágenes y las aplicaciones.',
      ],
    ],
    waysTitle: 'Formas de ayudar',
    ways: [
      ['Escribir una función', 'El capítulo 3 del tutorial añade una, de la API a la página.'],
      ['Mejorar una traducción', 'Cada idioma es un archivo. Un test avisa si falta algo.'],
      ['Informar de un problema', 'Di qué hiciste, qué esperabas y qué pasó.'],
      [
        'Informar de una vulnerabilidad',
        'En privado, por favor. La política de seguridad explica cómo.',
      ],
    ],
  },
  docs: {
    tutorial: ['Tutorial', 'Cuatro capítulos, del primer arranque a la primera pull request'],
    'tutorial-1': ['1. Arrancar', 'Poner en marcha la plataforma y conocerla en cada papel'],
    'tutorial-2': ['2. Seguir una reserva', 'Hacer de ambas partes con curl y leer el código'],
    'tutorial-3': ['3. Tu primer cambio', 'Crear una pequeña función a través de cada capa'],
    'tutorial-4': ['4. Y después', 'Elegir una primera contribución'],
    architecture: ['Arquitectura', 'Componentes, flujo de reserva, dinero y decisiones'],
    design: ['Guía de marca', 'Logo, colores, tipografía e iconos'],
    scaling: ['Escalado y alojamiento', 'Tres etapas, costes y más allá de Marruecos'],
    development: ['Desarrollo', 'Instalar, ejecutar y probar cada aplicación'],
    configuration: ['Configuración', 'Cada ajuste, su valor por defecto y su uso'],
    deployment: ['Despliegue', 'Publicar con HTTPS, copias de seguridad y actualizaciones'],
    api: ['Usar la API', 'Iniciar sesión, reservar, tratar errores y paginar'],
    'example-book-a-pro': [
      'Reservar un profesional',
      'Un script tipado que busca, calcula y reserva',
    ],
    contributing: ['Guía de contribución', 'Ramas, commits, revisiones y tests'],
    'code-of-conduct': ['Código de conducta', 'Cómo nos tratamos'],
    security: ['Política de seguridad', 'Informar de una vulnerabilidad en privado'],
    changelog: ['Registro de cambios', 'Qué cambió, versión a versión'],
  },
};
