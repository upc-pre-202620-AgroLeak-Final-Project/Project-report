# Capítulo V: Solution UI/UX Design

En este capítulo se presenta la propuesta de experiencia de usuario de AgroLeak para todos sus productos: el Landing Page, la aplicación web, la aplicación móvil y la interfaz física del nodo de sector. La propuesta parte de los User Personas y las User Stories del capítulo III y del Impact Map. Se organiza en las guías de estilo, la arquitectura de información, el diseño del Landing Page, el diseño de las aplicaciones, los prototipos y el diseño del dispositivo IoT.

## 5.1. Style Guidelines

Las guías de estilo son el repositorio común de decisiones visuales y de interacción del equipo. Su objetivo es que el Ing. Vega y Alexis Alarcón identifiquen rápido qué ocurre, en qué sector ocurre y qué pueden hacer, con los mismos nombres, colores y estados en todos los productos. Los recursos (logo, paleta, tipografía e íconos) se guardan en la carpeta `assets` de cada repositorio y en el archivo de Figma del proyecto.

### 5.1.1. General Style Guidelines

**Principios de diseño**

| Principio | Aplicación en AgroLeak |
|---|---|
| Claridad operativa | Cada pantalla muestra primero el estado, el sector, la hora del último dato y la siguiente acción posible. |
| Evidencia antes de la acción | Una alerta muestra las lecturas o la imagen que la sustentan antes de ofrecer cerrar la válvula o atender la plaga. |
| Control humano | El usuario elige el modo de operación de cada sector (MONITOR_ONLY, MANUAL o AUTO_SAFE) y solo un usuario autorizado reabre una válvula bloqueada. |
| Trazabilidad | Cada lectura, comando y alerta muestra su origen, su hora y quién lo atendió. |
| Uso en campo | Contraste alto, textos de 16 px como mínimo en el móvil y áreas táctiles de 48 px. |
| Consistencia | Web, móvil y dispositivo usan los términos del Ubiquitous Language: fundo, parcela, sector de riego, caudal, válvula, alerta. |

**Branding.** El logo combina una gota, que representa el riego, con el nombre AgroLeak en tipografía de peso 800. El eslogan es "Protege tu agua. Cuida tu cultivo." Se usa sobre fondo oscuro (Campo) o claro (Fondo), nunca sobre fotografías sin una capa oscura que asegure el contraste.

**Colores.** El Design System tiene una paleta de marca, que usa el Landing Page, y una paleta de aplicación, que usan la aplicación web y la móvil. Las dos comparten el verde como color de control y el ámbar como color de revisión.

| Token | Valor | Uso |
|---|---|---|
| Campo | `#071A18` | Fondo del hero, pie de página y textos sobre claro en el Landing Page. |
| Control | `#247A59` | Acciones confirmadas, enlaces y navegación activa en el Landing Page. |
| Activo | `#67E8A5` | Botón principal del Landing Page y estado "en línea". |
| Alerta | `#F4B942` | Posible fuga, revisión requerida y plan recomendado. |
| Fondo | `#F5F7F2` | Fondo de lectura del Landing Page. |
| ag-primary | `#0F4C3A` | Barra lateral, botones principales y encabezados de la aplicación. |
| ag-accent | `#78B159` | Indicadores positivos y gráficos de caudal de entrada. |
| ag-success / ag-warning / ag-danger / ag-info | `#1F7A4C` / `#B57418` / `#C33E3E` / `#2D6F9F` | Estados: normal, revisión, crítico e información. |
| ag-bg / ag-surface | `#F5F7F3` / `#FFFFFF` | Fondo de la aplicación y de las tarjetas. |

**Tipografía.** Se usa Inter en todos los productos, con Roboto y Arial como alternativas. Los títulos usan peso 800; el texto, peso 400 o 500; los valores críticos (caudal, porcentaje de pérdida) usan peso 700. La escala es: título de página de 28 a 32 px, título de tarjeta de 18 px, texto de 14 a 16 px y etiquetas de 12 px.

**Espaciado.** Se usa una grilla de 8 px. Las tarjetas tienen un radio de 14 a 20 px y un margen interior de 24 px. Entre secciones del Landing Page se deja un espacio de 92 px.

**Tono de comunicación.** AgroLeak habla como un técnico de confianza: serio, casual, respetuoso y sereno. Explica qué pasó y qué hacer sin alarmar ("Posible fuga en el Sector 2", no "¡PELIGRO!") y no promete precisión que no se ha validado (la confianza del modelo de plagas siempre se muestra como un porcentaje).

**Íconos y estados.** Los íconos son lineales (Material Icons) y siempre van con un texto. Ningún estado depende solo del color: cada alerta lleva un ícono, una etiqueta de severidad y una descripción.

**Diseño inclusivo.** Los colores de texto cumplen el contraste WCAG AA. Los formularios tienen etiquetas visibles y mensajes de error que explican cómo corregir el dato. Las imágenes tienen texto alternativo y la aplicación web se puede usar con el teclado. Todos los productos están en inglés por defecto y se pueden cambiar a español.

<img src="../assets/cap5/agroleak-visual-style-guide.png" alt="Guía visual de AgroLeak: logo, paletas de marca y de aplicación, tipografía y componentes" width="100%">

**Componentes y estados**

| Componente | Regla de diseño |
|---|---|
| Botón primario | Una acción principal por vista, con un verbo explícito: Cerrar válvula, Guardar, Solicitar demostración. |
| Botón secundario | Alternativa reversible: Revisar evidencia, Cancelar, Volver. |
| Tarjeta de indicador | Valor grande, unidad, nombre del indicador y comparación o fecha. |
| Alerta | Ícono, severidad, tipo, sector, dispositivo, hora y acción disponible. |
| Confirmación de acción física | Resume la válvula, el sector y el efecto antes de enviar el comando. |
| Estado vacío | Explica por qué no hay datos y ofrece una acción concreta. |
| Estado sin conexión | Indica que el dato está desactualizado y la hora del último dato recibido. |
| Error | No culpa al usuario; explica qué pasó y el siguiente paso. |

### 5.1.2. Web, Mobile and IoT Style Guidelines

| Producto | Criterios de diseño |
|---|---|
| Landing Page | Narrativa vertical con anclas, un botón principal visible en cada sección, diseño responsive desde 360 px y cambio de idioma en el encabezado. |
| Web Application | Angular Material sobre Material Design. Barra lateral fija, tarjetas de indicadores, tablas con filtros y gráficos con valores numéricos y unidades. Las acciones físicas se separan de los filtros y piden confirmación. |
| Mobile Application | Material Design 3 en Android. Barra de navegación inferior, tarjetas a todo el ancho, áreas táctiles de 48 dp y notificaciones push para las alertas. Una acción física no se ejecuta con un solo toque: siempre pide confirmación. |
| Nodo de sector (IoT) | Indicadores físicos con un significado único y documentado, etiquetas en los cables y estado seguro por defecto. |

**Web Application.** El dashboard resume el fundo y permite profundizar por sector, dispositivo, alerta o periodo. Las gráficas siempre van con el valor numérico y su unidad (L/min, bar, %). Los controles de apertura y cierre de la válvula están en la vista de Riego, separados del monitoreo, y piden confirmación.

**Mobile Application.** La pantalla de inicio prioriza las alertas activas y el estado de los sectores. Cerrar una válvula exige abrir la alerta o el sector y confirmar. Si el teléfono pierde conexión, la aplicación indica que el dato está desactualizado y aclara que el Edge sigue protegiendo el sector.

**Interacción con la interfaz física del nodo de sector.** El prototipo no tiene pantalla; se comunica con el usuario mediante un LED, un buzzer y la posición de la válvula:

| Señal | Significado | Cuándo ocurre |
|---|---|---|
| Un pitido corto al encender | El nodo arrancó correctamente. | Al conectar la alimentación. |
| LED rojo apagado y sin sonido | Riego normal. | La pérdida de caudal está por debajo del umbral. |
| LED rojo encendido y un pitido cada 3 segundos | Fuga sospechada o válvula bloqueada. | El Edge informa una fuga, el bloqueo de seguridad está activo o el nodo cerró la válvula por su cuenta. |
| Palanca de la válvula girada 90° | Válvula cerrada. | Se ejecutó un comando CLOSE o el cierre automático. |

Los cables siguen un código de colores (rojo 5 V, negro GND, amarillo señal de caudal, naranja señal del servo) y cada sensor está rotulado como "Entrada" o "Salida". Ante cualquier falla de comunicación, el nodo mantiene la válvula en su último estado y, si el sector estaba en AUTO_SAFE, la cierra.

## 5.2. Information Architecture

La arquitectura de información organiza el contenido según cómo trabajan los User Personas: el Ing. Vega revisa sus sectores desde el celular y reacciona a una alerta, y Alexis Alarcón controla varios sectores desde la laptop y necesita historial para auditorías. La jerarquía principal es Fundo › Parcela › Sector de riego › Dispositivo, y las tareas más frecuentes son monitorear, atender una alerta y operar una válvula.

<img src="../assets/cap5/information-architecture.png" alt="Arquitectura de información de AgroLeak" width="100%">

### 5.2.1. Organization Systems

| Grupo de información | Organización visual | Esquema de categorización | Ejemplo |
|---|---|---|---|
| Landing Page | Secuencial | Por tópicos y por audiencia | Inicio → Solución → Cómo funciona → Kit → En campo → Precios → Seguridad → Demostración. Precios y Seguridad se dirigen al Segmento 2. |
| Estructura del fundo | Jerárquica | Alfabético | Fundo Santa Rosa › Parcela Norte › Sector 2. |
| Dashboard | Matricial | Por tópicos | Tarjetas de consumo, pérdida, alertas y plagas en una grilla, seguidas de gráficos. |
| Monitoreo y lecturas | Jerárquica | Cronológico | Lecturas del dispositivo de la más reciente a la más antigua. |
| Alertas | Jerárquica | Por estado y severidad, luego cronológico | Activas críticas primero; resueltas en el historial. |
| Registro de fundo y dispositivos | Secuencial | Paso a paso | Crear fundo → parcela → sector → registrar dispositivo → asignar al sector. |
| Menú de la aplicación | Jerárquica | Por tópicos | Dashboard, Fundos, Dispositivos, Monitoreo, Alertas, Riego, Plagas. |

### 5.2.2. Labeling Systems

Las etiquetas usan el Ubiquitous Language del capítulo II, con el mínimo de palabras, y tienen su versión en inglés para el cambio de idioma.

| Conjunto de información | Etiqueta (ES) | Etiqueta (EN) | Etiqueta que se evita |
|---|---|---|---|
| Resumen del fundo | Dashboard | Dashboard | Inicio general |
| Estructura agrícola | Fundos | Farms | Granjas |
| Inventario IoT | Dispositivos | Devices | Hardware |
| Lecturas | Monitoreo | Monitoring | Telemetría cruda |
| Incidencias | Alertas | Alerts | Errores |
| Válvulas | Riego | Irrigation | Actuadores |
| Observaciones de la cámara | Plagas | Pests | Diagnóstico IA |
| Alerta `LEAK` | Posible fuga | Possible leak | Fuga confirmada |
| Alerta `PEST_DETECTED` | Plaga detectada (confianza 82 %) | Pest detected (82 % confidence) | Plaga confirmada |
| Alerta `DEVICE_OFFLINE` | Dispositivo sin conexión | Device offline | Error desconocido |
| Bloqueo de seguridad | Válvula bloqueada | Valve locked | Falla |
| Modos de operación | Solo monitoreo · Manual · Cierre automático | Monitor only · Manual · Auto-safe | MANUAL_APPROVAL, SAFE_AUTO_DEMO |

En los botones se usan verbos específicos: Cerrar válvula, Abrir válvula, Reconocer, Resolver, Revisar evidencia, Solicitar demostración. Se evita "Aceptar" cuando no comunica el efecto de la acción. Las asociaciones también se apoyan en las etiquetas: "Comenzar" en el encabezado del Landing Page lleva al inicio de sesión, y el contador junto a "Alertas" en el menú indica cuántas están activas.

### 5.2.3. SEO Tags and Meta Tags

**Landing Page** (indexable)

| Elemento | Valor |
|---|---|
| `lang` | `en` por defecto, con versión `es-PE` mediante `hreflang` |
| `title` | AgroLeak · Detect irrigation leaks and pests in time |
| `meta description` | AgroLeak monitors inflow and outflow, closes the valve when a leak persists and sends pest evidence from the field to your phone. |
| `meta keywords` | irrigation leak detection, IoT agriculture, drip irrigation monitoring, pest monitoring camera, smart valve, Peru agtech |
| `meta author` | AgroLeak – UPC 1ASI0572, 2026-20 |
| `meta viewport` | `width=device-width, initial-scale=1` |
| `meta theme-color` | `#071A18` |
| `meta robots` | `index, follow` |
| Open Graph | `og:title`, `og:description`, `og:image` (logo sobre fondo Campo), `og:type=website` |
| Encabezados | Un solo `h1` con la propuesta de valor; `h2` por sección y `h3` en tarjetas, sin saltos de nivel. |

**Web Application** (no indexable)

| Elemento | Valor |
|---|---|
| `title` | AgroLeak · Irrigation monitoring (cada vista agrega su nombre: "Alerts · AgroLeak") |
| `meta description` | AgroLeak: IoT monitoring of irrigation sectors, alerts, valves, pests and water analytics. |
| `meta keywords` | AgroLeak, irrigation dashboard, leak alerts, valve control |
| `meta author` | AgroLeak – UPC 1ASI0572, 2026-20 |
| `meta robots` | `noindex, nofollow` (las vistas requieren sesión) |
| `meta theme-color` | `#0F4C3A` |

**Mobile Application** (ASO en Google Play)

| Elemento | Valor |
|---|---|
| App title | AgroLeak: Irrigation & Pests |
| App subtitle (short description) | Leak alerts, valve control and pest evidence for your farm. |
| App keywords | irrigation, drip irrigation, leak detection, smart farming, IoT, valve, pests, agriculture Peru |
| App description | AgroLeak connects the sensors in your irrigation sectors to your phone. Get an alert when outflow drops below inflow, check the readings, close the valve remotely or let AgroLeak close it automatically, and review pest photos with their confidence before sending an evaluator. |
| Categoría | Productividad / Agricultura |

### 5.2.4. Searching Systems

El Landing Page no necesita un buscador: es una sola página y se recorre con las anclas del menú. En las aplicaciones, la búsqueda se resuelve con filtros, porque los usuarios buscan por sector, dispositivo y periodo más que por texto.

| Vista | Búsqueda y filtros | Cómo se muestran los resultados |
|---|---|---|
| Fundos | Búsqueda por nombre de fundo. | Tarjetas por fundo con su área y número de sectores. |
| Dispositivos | Filtros por tipo (gateway, sensor, cámara, válvula), estado (en línea, sin conexión) y sector. | Tabla con nombre, tipo, sector, estado y última actividad; los dispositivos sin conexión se resaltan en ámbar. |
| Monitoreo | Dispositivo, tipo de lectura (caudal de entrada, caudal de salida, presión, humedad) y rango de fechas (24 h, 7 días o personalizado). | Gráfico de líneas y tabla cronológica con mínimo, máximo y promedio. |
| Alertas | Estado (activa, reconocida, resuelta), severidad, tipo y dispositivo. | Lista de la más reciente a la más antigua, con contadores por estado arriba. |
| Plagas | Sector y rango de fechas. | Tarjetas con la imagen, el tipo de plaga, la cantidad y la confianza. |

Los filtros activos siempre están visibles, se pueden quitar con un clic y se conservan al volver desde un detalle. Si ningún dato coincide, la vista lo indica y mantiene los filtros.

### 5.2.5. Navigation Systems

| Producto | Navegación global | Navegación local y contextual |
|---|---|---|
| Landing Page | Encabezado fijo con anclas: Solución, Cómo funciona, Kit, En campo, Precios, Seguridad; botones "Solicitar demo" y "Comenzar". En el móvil, el menú se abre con un botón. | Cada sección termina con un botón hacia la demostración; "Comenzar" lleva al inicio de sesión de la aplicación web. |
| Web Application | Barra lateral: Dashboard, Fundos, Dispositivos, Monitoreo, Alertas, Riego, Plagas; abajo, idioma y Cerrar sesión. Encabezado con el estado de conexión y el perfil. | Desde una alerta se llega al monitoreo del dispositivo y al riego del sector; desde un fundo, a sus parcelas y sectores. |
| Mobile Application | Barra inferior: Inicio, Alertas, Sectores, Plagas, Perfil. | Una notificación abre directamente el detalle de la alerta; desde el detalle se puede ver el sector y cerrar la válvula. |
| Nodo de sector | Sin navegación; solo señales del LED y del buzzer. | Monitor serial para el técnico: `h` ayuda, `i` información, `s` estado. |

Las rutas protegidas llevan al inicio de sesión y, después de autenticarse, al destino original. La acción "Volver" nunca ejecuta ni deshace un comando de válvula.

## 5.3. Landing Page UI Design

El Landing Page traduce el Impact Map en una narrativa vertical. Primero responde qué resuelve AgroLeak (BG04, US01), luego cómo funciona y qué se instala (US02), cuánto cuesta (US03) y por qué es seguro (US04), y termina en el formulario de demostración (US05). La organización secuencial y las anclas del encabezado permiten a cada segmento saltar a lo que le interesa: el Ing. Vega a "Cómo funciona" y "Kit", y Alexis Alarcón a "Precios" y "Seguridad".

### 5.3.1. Landing Page Wireframe

Los wireframes definen la estructura y la jerarquía de cada sección antes del diseño visual. En la versión de escritorio, el hero se divide en dos columnas (mensaje y evidencia visual) y las secciones alternan texto e imagen. En la versión móvil, todo pasa a una columna, el menú se agrupa en un botón y los planes se apilan. El botón principal queda siempre visible en el primer pantallazo.

**Desktop Web Browser**

<img src="../assets/cap5/landing-wireframe-desktop.png" alt="Wireframe del Landing Page en escritorio" width="100%">

**Mobile Web Browser**

<img src="../assets/cap5/landing-wireframe-mobile.png" alt="Wireframe del Landing Page en móvil" width="60%">

### 5.3.2. Landing Page Mock-up

Los mock-ups aplican la paleta de marca, la tipografía Inter y los componentes de la sección 5.1. El hero usa el fondo Campo con el botón principal en verde Activo para el contraste. Las fotografías de campo llevan una capa oscura y una leyenda, y cada sección mantiene un solo botón principal.

**Desktop Web Browser**

Sección de inicio: presenta la propuesta de valor, el botón "Comenzar" y una tarjeta con la diferencia de caudal de un sector.

<img src="../assets/cap5/landing-mockup-1.jpg.png" alt="Mock-up de la sección de inicio del Landing Page" width="100%">

Sección de solución: presenta los dos riesgos que AgroLeak monitorea, las fugas y las plagas.

<img src="../assets/cap5/landing-mockup-2.jpg.png" alt="Mock-up de la sección de solución" width="100%">

Funcionamiento y kit: explica los pasos sensar, validar, actuar y trazar, y los componentes del kit.

<img src="../assets/cap5/landing-mockup-3.jpg.png" alt="Mock-up de funcionamiento y kit" width="100%">

En campo: muestra fotografías reales de riego y de plagas con su leyenda.

<img src="../assets/cap5/landing-mockup-4.jpg.png" alt="Mock-up de la sección en campo" width="100%">

Precios: presenta el kit y los planes Esencial, Productor y Fundo.

<img src="../assets/cap5/landing-mockup-6.jpg.png" alt="Mock-up de precios" width="100%">

Solicitud de demostración: formulario con los datos de contacto y del cultivo.

<img src="../assets/cap5/landing-mockup-5.jpg.png" alt="Mock-up del formulario de demostración" width="100%">

**Mobile Web Browser**

<img src="../assets/cap5/landing-mockup-mobile.png" alt="Mock-up del Landing Page en móvil" width="100%">

## 5.4. Applications UX/UI Design

La solución tiene dos aplicaciones: la aplicación web (Angular), pensada para Alexis Alarcón y la gestión desde la laptop, y la aplicación móvil (Android), pensada para el Ing. Vega y la atención de alertas en campo. Ambas comparten la paleta de aplicación, las etiquetas y los estados de la sección 5.1.

### 5.4.1. Applications Wireframes

#### Web Application

Los wireframes de la aplicación web muestran la estructura de cada vista. Todas comparten la barra lateral y el encabezado, lo que permite cambiar de tarea sin perder el contexto.

Inicio de sesión y registro: formulario a la derecha y mensaje de valor a la izquierda; el registro pide nombres, apellidos, correo y contraseña.

<img src="../assets/cap5/wireframe-login.png" alt="Wireframe de inicio de sesión" width="100%">

<img src="../assets/cap5/wireframe-registro.png" alt="Wireframe de registro" width="100%">

Dashboard: grilla de cuatro indicadores, gráfico de telemetría de 24 horas, estado de los dispositivos y distribución de alertas.

<img src="../assets/cap5/wirefram-dashboard.png" alt="Wireframe del dashboard" width="100%">

Fundos: tarjetas por fundo con acceso a su estructura de parcelas, sectores y cultivos.

<img src="../assets/cap5/wirefram-fundos.png" alt="Wireframe de fundos" width="100%">

Dispositivos: tabla con el tipo, el sector, el estado y la última actividad, y el formulario para registrar un dispositivo.

<img src="../assets/cap5/wirefram-dispositivos.png" alt="Wireframe de dispositivos" width="100%">

Monitoreo: filtros de dispositivo y rango, indicadores de caudal, presión y humedad, e historial.

<img src="../assets/cap5/wireframe-monitoreo.png" alt="Wireframe de monitoreo" width="100%">

Alertas: contadores por estado, filtros y lista de alertas con sus acciones.

<img src="../assets/cap5/wireframe-alertas.png" alt="Wireframe de alertas" width="100%">

Riego: selección de la válvula, modo de operación, botones de abrir y cerrar y último comando.

<img src="../assets/cap5/wirefram-control-riego.png" alt="Wireframe de riego" width="100%">

Plagas: observaciones por sector con su imagen, tipo, cantidad y confianza.

<img src="../assets/cap5/wireframe-plagas.png" alt="Wireframe de plagas" width="100%">

Perfil: nombre, correo y rol del usuario.

<img src="../assets/cap5/wireframe-perfil.png" alt="Wireframe del perfil" width="100%">

#### Mobile Application

Los wireframes de la aplicación móvil priorizan la atención de alertas. La pantalla de inicio muestra primero las alertas activas y luego el estado de cada sector. El detalle de una alerta muestra la evidencia antes de la acción. El cierre de la válvula siempre pasa por una confirmación.

<img src="../assets/cap5/mobile-wireframes.png" alt="Wireframes de la aplicación móvil" width="100%">

### 5.4.2. Applications Wireflow Diagrams

Para cada User goal se elaboró un Wireflow con los wireframes de las aplicaciones. Cada paso muestra la pantalla en el estado que resulta de la interacción anterior, y las flechas indican la acción que produce el cambio.

**Wireflow 1 · Ing. Vega · Cerrar la válvula ante una posible fuga (aplicación móvil)**

User goal: como productor tecnificado, quiero enterarme de una posible fuga y cerrar la válvula del sector desde mi celular para no perder más agua (US29, US17, US20).

El Ing. Vega recibe la notificación y abre el detalle de la alerta, donde ve la pérdida de caudal y las lecturas. Desde ahí entra al sector, elige "Cerrar válvula" y confirma en el diálogo. La pantalla del sector muestra el comando como pendiente hasta que el nodo lo confirma, y luego la válvula como cerrada.

<img src="../assets/cap5/wireflow-1-cerrar-valvula.png" alt="Wireflow 1: cerrar la válvula ante una posible fuga" width="100%">

**Wireflow 2 · Ing. Vega · Registrar el fundo y conectar el nodo (aplicación web)**

User goal: como productor tecnificado, quiero registrar mi fundo y asignar mi nodo a un sector para empezar a monitorear el riego (US08, US12, US13, US14, US15).

El Ing. Vega crea su cuenta, registra el fundo, agrega una parcela y un sector, registra el nodo como dispositivo de tipo gateway y lo asigna al sector. Al terminar, el monitoreo muestra las primeras lecturas.

<img src="../assets/cap5/wireflow-2-registrar-fundo.png" alt="Wireflow 2: registrar el fundo y conectar el nodo" width="100%">

**Wireflow 3 · Alexis Alarcón · Atender una alerta de plaga (aplicación web)**

User goal: como jefe de operaciones agrícolas, quiero revisar la evidencia de una plaga y dejar registro de su atención para enviar al evaluador solo cuando hace falta (US25, US26, US30).

Alexis ve en el dashboard una plaga detectada, filtra las alertas por tipo, abre la observación con su imagen y su confianza, reconoce la alerta y, después de la visita del evaluador, la resuelve.

<img src="../assets/cap5/wireflow-3-alerta-plaga.png" alt="Wireflow 3: atender una alerta de plaga" width="100%">

**Wireflow 4 · Alexis Alarcón · Activar el cierre automático de un sector (aplicación web)**

User goal: como jefe de operaciones agrícolas, quiero configurar un sector en cierre automático para que una fuga persistente se corte aunque nadie esté mirando la plataforma (US19, US21, US22).

Alexis abre Riego, elige la válvula del sector, cambia el modo a cierre automático y confirma. Cuando el Edge cierra la válvula, la vista muestra el bloqueo de seguridad; para reabrir, Alexis cambia a manual y ordena abrir.

<img src="../assets/cap5/wireflow-4-auto-safe.png" alt="Wireflow 4: activar el cierre automático" width="100%">

### 5.4.3. Applications Mock-ups

#### Web Application

Los mock-ups aplican la paleta de aplicación, la tipografía Inter, los componentes de Angular Material y las etiquetas de la sección 5.2.2. La barra lateral en verde `ag-primary` marca la sección activa, las tarjetas blancas agrupan cada tema y los estados usan color, ícono y texto.

Inicio de sesión:

<img src="../assets/cap5/inicio-seion-mockup.jpg" alt="Mock-up de inicio de sesión" width="100%">

Registro de usuario:

<img src="../assets/cap5/inicio-sesion-mockup2.jpg" alt="Mock-up de registro" width="100%">

Dashboard: consumo de agua, pérdida estimada, alertas activas, plagas detectadas, telemetría de 24 horas y estado de los dispositivos.

<img src="../assets/cap5/dashboard-pricipal-mockup.jpg" alt="Mock-up del dashboard" width="100%">

Fundos:

<img src="../assets/cap5/fundos-mockup.jpg" alt="Mock-up de fundos" width="100%">

Dispositivos IoT:

<img src="../assets/cap5/dispositivos-mockup.jpg" alt="Mock-up de dispositivos" width="100%">

Monitoreo:

<img src="../assets/cap5/monitoreo-mockup.jpg" alt="Mock-up de monitoreo" width="100%">

Alertas:

<img src="../assets/cap5/alertas-mockup.jpg" alt="Mock-up de alertas" width="100%">

Riego:

<img src="../assets/cap5/control-riego-mockup.jpg" alt="Mock-up de riego" width="100%">

Plagas:

<img src="../assets/cap5/monitoreo-plagas-mockup.jpg" alt="Mock-up de plagas" width="100%">

Perfil:

<img src="../assets/cap5/profile-mockup.jpg" alt="Mock-up del perfil" width="100%">

#### Mobile Application

Los mock-ups móviles usan Material Design 3, la paleta de aplicación y tarjetas a todo el ancho. La alerta crítica se distingue por color, ícono y etiqueta, y el botón "Cerrar válvula" ocupa todo el ancho para facilitar el toque en campo.

<img src="../assets/cap5/mobile-mockups.png" alt="Mock-ups de la aplicación móvil" width="100%">

### 5.4.4. Applications User Flow Diagrams

Los User Flows parten de los Wireflows anteriores y usan los mock-ups de cada vista. Cada uno muestra la ruta esperada (happy path, en verde) y las rutas alternativas (unhappy paths, en rojo) con la condición que las activa.

**User Flow 1 · Ing. Vega · Cerrar la válvula ante una posible fuga**

User goal: cerrar la válvula del sector desde el celular al recibir una alerta de posible fuga.

- **Happy path:** notificación → detalle de la alerta → sector → confirmar cierre → comando pendiente → válvula cerrada.
- **Unhappy path 1:** si el sector no está en modo manual, la aplicación indica que solo el modo manual acepta comandos y ofrece cambiar el modo.
- **Unhappy path 2:** si el nodo no confirma, el comando queda como fallido y se genera una alerta.

<img src="../assets/cap5/userflow-1-cerrar-valvula.png" alt="User Flow 1: cerrar la válvula" width="100%">

**User Flow 2 · Ing. Vega · Registrar el fundo y conectar el nodo**

User goal: crear la cuenta, registrar el fundo y dejar el nodo asignado a un sector.

- **Happy path:** registro → fundos → nuevo fundo, parcela y sector → dispositivos → nuevo gateway → asignar sector → monitoreo con lecturas.
- **Unhappy path 1:** si el correo ya está registrado, el formulario lo indica y ofrece iniciar sesión.
- **Unhappy path 2:** si todavía no llegan lecturas, el monitoreo muestra el estado vacío con la indicación de revisar el nodo.

<img src="../assets/cap5/userflow-2-registrar-fundo.png" alt="User Flow 2: registrar el fundo" width="100%">

**User Flow 3 · Alexis Alarcón · Atender una alerta de plaga**

User goal: revisar la evidencia de una plaga, reconocer la alerta y resolverla después de la visita del evaluador.

- **Happy path:** dashboard → alertas filtradas por plaga → observación con imagen y confianza → reconocer → resolver.
- **Unhappy path 1:** si ninguna alerta coincide con los filtros, se muestra el estado vacío y se conservan los filtros.
- **Unhappy path 2:** si la alerta ya fue resuelta por otro usuario, la acción se rechaza y la lista se actualiza.

<img src="../assets/cap5/userflow-3-alerta-plaga.png" alt="User Flow 3: atender una alerta de plaga" width="100%">

**User Flow 4 · Alexis Alarcón · Activar el cierre automático de un sector**

User goal: configurar un sector en cierre automático y reabrir la válvula después de una inspección.

- **Happy path:** riego → elegir válvula → modo cierre automático → confirmación → válvula cerrada por el Edge con bloqueo → cambiar a manual → abrir válvula.
- **Unhappy path 1:** si hay un comando pendiente, el cambio de modo se rechaza hasta que se confirme.
- **Unhappy path 2:** un usuario con rol de técnico no puede reabrir la válvula.

<img src="../assets/cap5/userflow-4-auto-safe.png" alt="User Flow 4: activar el cierre automático" width="100%">

## 5.5. Applications Prototyping

Los prototipos se construyeron en Figma enlazando los mock-ups según los User Flows de la sección 5.4.4. Las decisiones de interacción siguen la arquitectura de información:

- La navegación global (barra lateral en la web y barra inferior en el móvil) está disponible en todas las vistas.
- Las acciones físicas siempre pasan por un diálogo de confirmación.
- Los filtros se aplican sin recargar la vista.
- Las notificaciones del móvil abren directamente el detalle de la alerta.


## 5.6. IoT Device Design

El prototipo del nodo de sector reproduce un sector de riego a escala: una mini bomba impulsa el agua desde un recipiente, pasa por la válvula de corte y por el caudalímetro de entrada, recorre la manguera del sector y vuelve por el caudalímetro de salida. La fuga se simula abriendo una derivación entre ambos sensores. Los criterios de diseño fueron:

- **Seguridad primero:** la válvula está justo después de la bomba, para cortar todo el sector, y el nodo mantiene su último estado ante cualquier falla.
- **Señales simples:** un LED y un buzzer, con el significado definido en la sección 5.1.2.
- **Bajo costo:** los componentes se consiguen en el mercado local y la válvula es una llave de acuario movida por un servo.

Los estados que muestra el dispositivo son los mismos que ve el usuario en las aplicaciones: riego normal, posible fuga y válvula cerrada o bloqueada.

### 5.6.1. Flujo de funcionamiento del nodo de sector

<img src="../assets/cap5/diagrama-funcional-nodo.png" alt="Diagrama funcional del nodo de sector" width="100%">

| Etapa | Qué hace el nodo |
|---|---|
| Medición | Cada 3 segundos cuenta los pulsos de los dos caudalímetros (450 pulsos por litro) y los convierte en L/min; lee la humedad del suelo en porcentaje. |
| Envío | Envía la muestra al Edge API por WiFi y recibe la evaluación y el siguiente comando. |
| Evaluación | El Edge confirma una fuga persistente cuando 3 muestras seguidas pierden más del 20 % del caudal de entrada. |
| Actuación | Si llega un comando, el servo gira la llave y el nodo confirma el estado de la válvula. En modo AUTO_SAFE, si el Edge deja de responder, el nodo aplica la misma regla y cierra la válvula por su cuenta. |
| Señalización | Con una fuga sospechada o la válvula bloqueada, el LED se enciende y el buzzer suena cada 3 segundos. |

### 5.6.2. Diseño físico de los dispositivos IoT

El nodo se monta sobre una base dividida en dos zonas: la zona de agua (recipiente, bomba, válvula, caudalímetros y manguera) y la zona electrónica (ESP32, protoboard, fuente y módulos), separadas para que una salpicadura no alcance la electrónica. La cámara ESP32-S3 se coloca sobre el sector, apuntando a las hojas.

<img src="../assets/cap5/iot-recorrido-agua.png" alt="Recorrido del agua en el prototipo" width="100%">

<img src="../assets/cap5/iot-servo-valvula.png" alt="Montaje del servo sobre la válvula de corte" width="100%">


### 5.6.3. Diagramas de circuito y simulación

El circuito se documentó en Wokwi. La simulación usa el mismo ESP32, el servo, el LED y el buzzer del prototipo; como Wokwi no incluye caudalímetros, los caudales de entrada y salida se simulan con dos potenciómetros (GPIO 32 y 35, de 0 a 20 L/min), un tercero simula la humedad del suelo (GPIO 34) y un LED azul representa la bomba (GPIO 19). Al bajar el caudal de salida por debajo del 80 % del de entrada durante tres muestras, el LED y el buzzer se activan y el servo cierra la válvula.

<img src="../assets/cap5/wokwi-nodo-sector.png" alt="Simulación del nodo de sector en Wokwi" width="100%">

Simulación en Wokwi: [Nodo de sector AgroLeak](https://wokwi.com/projects/482222313199538177)

En el monitor serial de la simulación se pueden usar los mismos comandos del firmware (`h`, `i`, `s`) y, además, `o` para abrir la válvula y retirar el bloqueo y `c` para cerrarla.

Las conexiones reales del prototipo son las siguientes:

| Componente | Pin del ESP32 | Alimentación |
|---|---|---|
| Caudalímetro de entrada (ZJ-S201) | GPIO 27 mediante el convertidor de nivel | 5 V |
| Caudalímetro de salida (ZJ-S201) | GPIO 26 mediante el convertidor de nivel | 5 V |
| Sensor de humedad YL-38 (AO) | GPIO 34 | 3,3 V |
| Servo SG90 (señal) | GPIO 18 | 5 V |
| Bomba (módulo MOSFET) | GPIO 19 | 5 V |
| Buzzer pasivo | GPIO 33 | 3,3 V |
| LED rojo con resistencia de 220 Ω | GPIO 25 | — |

Los pines corresponden al ESP32 DevKit; en la ESP32-S3 se usan los de la tabla del firmware (`config.h`).

<img src="../assets/cap5/iot-alimentacion.png" alt="Alimentación y GND común del nodo de sector" width="100%">

<img src="../assets/cap5/iot-caudalimetros.png" alt="Conexión de los caudalímetros con el convertidor de nivel" width="100%">

<img src="../assets/cap5/iot-led-buzzer-humedad.png" alt="Conexión del LED, el buzzer y el sensor de humedad" width="100%">

<img src="../assets/cap5/iot-bomba-mosfet.png" alt="Conexión de la bomba con el módulo MOSFET" width="100%">
