# Capítulo IV: Solution Software Design

En este capítulo se presenta el diseño de la solución de software de AgroLeak. En el nivel estratégico se aplica Domain-Driven Design para descomponer el dominio en Bounded Contexts mediante Design-Level EventStorming, Domain Storytelling, Bounded Context Canvases y Context Mapping, y se representa la arquitectura con el C4 Model. En el nivel táctico se detalla, para cada Bounded Context, sus clases por capa, sus Component Diagrams y sus diagramas de clases y de base de datos.

## 4.1. Strategic-Level Domain-Driven Design

El diseño estratégico parte del Big Picture EventStorming y del Ubiquitous Language del capítulo II. Su objetivo es encontrar los límites naturales del dominio, decidir qué partes son core y cuáles de soporte, y definir cómo colaboran entre sí. El resultado son ocho Bounded Contexts que se implementan como módulos del RESTful API y, en el caso de Monitoring, Irrigation, Pest Monitoring e IAM, también como módulos del Edge API y del sistema embebido.

### 4.1.1. Design-Level EventStorming

La sesión de Design-Level EventStorming se realizó en Miro con todo el equipo, a partir del tablero del Big Picture EventStorming. En lugar de recorrer todo el dominio, se profundizó en los cuatro flujos con mayor valor para los User Personas:

1. **Registro de lecturas y detección de fugas:** el nodo de sector envía lecturas, el Edge evalúa el balance de caudal y, si la pérdida es persistente, se registra la anomalía y se genera la alerta.
2. **Operación de la válvula:** el usuario cambia el modo de operación del sector, envía un comando en modo MANUAL o el Edge cierra la válvula en modo AUTO_SAFE, y el nodo confirma la ejecución.
3. **Detección de plagas:** la cámara registra una observación y, si supera los umbrales de confianza y cantidad, se genera la alerta de plaga.
4. **Dispositivo sin conexión:** la verificación periódica marca como OFFLINE a los dispositivos que dejaron de reportar.

Para cada flujo se identificaron los comandos que inician cada paso, los agregados que los reciben y validan sus reglas, los eventos que resultan, las políticas que reaccionan a esos eventos y los read models que consultan los usuarios para decidir. Los hotspots que quedaron abiertos en el Big Picture se resolvieron así:

- La detección de fugas se evalúa también en el Edge, para que funcione sin internet.
- Un comando de válvula no se considera ejecutado hasta que el nodo lo confirma.
- Una válvula cerrada automáticamente solo se reabre con la autorización de un usuario.

<img src="../assets/diagramas-cap4/design-level-eventstorming.png" alt="Design-Level EventStorming de AgroLeak en Miro" width="100%">

#### 4.1.1.1. Candidate Context Discovery

La sesión de Candidate Context Discovery duró 1 hora y 30 minutos y se trabajó sobre el EventStorm de la sección anterior. Se aplicaron tres técnicas:

- **Start with value.** El mayor valor para el negocio está en detectar a tiempo las anomalías hídricas (fugas, obstrucciones y presión fuera de rango), alertar al usuario y operar las válvulas con seguridad. De ahí surgieron Monitoring, Irrigation y Alerts como contextos core, junto con Pest Monitoring para la segunda línea de valor.
- **Start with simple.** Se descompuso el timeline en pasos secuenciales: identidad, estructura agrícola, inventario IoT, captura de lecturas, reacción y visualización. Cada tramo mostró un vocabulario propio y dio lugar a un contexto candidato.
- **Look for pivotal events.** Se buscaron los eventos que marcan un cambio de contexto: `SessionStarted` (de identidad a operación), `DeviceAssignedToSector` (de inventario a captura), `SensorReadingRegistered` (de captura a análisis), `LeakDetected` y `PestDetected` (de análisis a gestión de incidencias) y `ValveOperated` (de decisión a actuación).

<img src="../assets/diagramas-cap4/ccd-start-with-value.png" alt="Candidate Context Discovery: start with value" width="100%">

<img src="../assets/diagramas-cap4/ccd-start-with-simple.png" alt="Candidate Context Discovery: start with simple" width="100%">

<img src="../assets/diagramas-cap4/ccd-pivotal-events.png" alt="Candidate Context Discovery: look for pivotal events" width="100%">

Los Bounded Contexts candidatos resultantes son los siguientes:

| Bounded Context candidato | Tipo | Evento pivote | Responsabilidad principal |
|---|---|---|---|
| IAM | Generic | `SessionStarted` | Registro de cuentas, autenticación con JWT, roles y credenciales de los dispositivos en el Edge. |
| Farm Management | Supporting | `SectorAdded` | Estructura del fundo: fundos, parcelas, sectores de riego y cultivos. |
| Devices | Supporting | `DeviceAssignedToSector` | Inventario IoT, asignación de dispositivos a sectores y estado de conexión. |
| Monitoring | Core | `SensorReadingRegistered` | Registro de lecturas y detección de fugas, obstrucciones y presión fuera de rango. |
| Irrigation | Core | `ValveOperated` | Modo de operación, comandos de válvula, cierre automático y bloqueo de seguridad. |
| Pest Monitoring | Core | `PestDetected` | Registro de observaciones de plagas y confirmación según umbrales. |
| Alerts | Core | `AlertCreated` | Creación sin duplicados, reconocimiento y resolución de alertas. |
| Analytics | Supporting | — (solo vistas de lectura) | Dashboard, series de consumo y distribución de alertas. |

#### 4.1.1.2. Domain Message Flows Modeling

Para visualizar cómo colaboran los Bounded Contexts se aplicó Domain Storytelling con la herramienta Egon.io. Se modelaron cuatro historias, una por cada flujo del EventStorming. En cada una, los actores son los User Personas y los sistemas, los objetos de trabajo son los mensajes que se intercambian y la numeración indica el orden de las actividades.

**Historia 1: Fuga detectada con el sector en modo AUTO_SAFE**

El nodo de sector envía al Edge API las lecturas de caudal y humedad cada tres segundos (Monitoring). El Edge evalúa el balance de caudal y, al confirmar tres lecturas seguidas con una pérdida mayor al 20 %, ordena cerrar la válvula y activa el bloqueo de seguridad (Irrigation). El nodo cierra la válvula y confirma la ejecución. Cuando hay conexión, el Edge sincroniza las lecturas con el RESTful API, que vuelve a evaluar el balance y crea la alerta de fuga (Alerts). Alexis Alarcón recibe la alerta, la reconoce y envía a un técnico a revisar el sector.

<img src="../assets/diagramas-cap4/dst-fuga-auto-safe.png" alt="Domain Storytelling: fuga detectada en modo AUTO_SAFE" width="100%">

**Historia 2: Cierre remoto de la válvula en modo MANUAL**

El Ing. Vega recibe una alerta de fuga en su celular, revisa el estado del sector (Monitoring) y ordena cerrar la válvula (Irrigation). El RESTful API registra el comando como PENDING. En su siguiente sincronización, el Edge descarga el comando y lo entrega al nodo en la respuesta de telemetría. El nodo cierra la válvula y confirma; el Edge informa la confirmación al RESTful API, que marca el comando como CONFIRMED.

<img src="../assets/diagramas-cap4/dst-valvula-manual.png" alt="Domain Storytelling: cierre remoto de la válvula en modo MANUAL" width="100%">

**Historia 3: Detección de plaga**

La cámara del sector registra una observación con el tipo de plaga, la cantidad, la confianza y la imagen, y la envía al Edge API, que la sincroniza con el RESTful API (Pest Monitoring). Si la observación supera los umbrales de cantidad y confianza, se publica el evento `PestDetected` y Alerts crea una alerta de plaga. Alexis Alarcón revisa la evidencia y decide enviar a un evaluador al sector.

<img src="../assets/diagramas-cap4/dst-plaga.png" alt="Domain Storytelling: detección de plaga" width="100%">

**Historia 4: Dispositivo sin conexión**

La verificación programada del RESTful API revisa la última lectura de cada dispositivo (Devices). Si un dispositivo no reporta durante más de cinco minutos, lo marca como OFFLINE y Alerts crea una alerta de dispositivo sin conexión. El Ing. Vega recibe la alerta y revisa la alimentación y el WiFi del nodo.

<img src="../assets/diagramas-cap4/dst-dispositivo-offline.png" alt="Domain Storytelling: dispositivo sin conexión" width="100%">

En las cuatro historias, la orden física nunca depende solo de la nube: el Edge vuelve a comprobar la identidad del dispositivo y el modo de operación antes de entregar un comando, y aplica el cierre automático aunque no haya internet.

#### 4.1.1.3. Bounded Context Canvases

Cada Bounded Context candidato se diseñó con un Bounded Context Canvas, en orden de importancia: Monitoring, Irrigation, Alerts, Pest Monitoring, Devices, Farm Management, IAM y Analytics. Para cada uno se siguieron los pasos de Context Overview Definition, Business Rules Distillation & Ubiquitous Language Capture, Capability Analysis, Capability Layering (cuando aplicó), Dependencies Capture y Design Critique.

##### Monitoring

Contexto core de tipo execution y analysis. Recibe las lecturas validadas de caudal de entrada, caudal de salida, presión y humedad del suelo, y evalúa las reglas de fuga, obstrucción y presión fuera de rango. Su regla principal es que una lectura solo se acepta si su dispositivo existe, pertenece al usuario y su valor está dentro del rango del sensor. En el Design Critique se decidió duplicar la regla de fuga en el Edge, para que la detección funcione sin internet.

<img src="../assets/diagramas-cap4/Canvases-Monitoring.jpg" alt="Bounded Context Canvas de Monitoring" width="100%">

##### Irrigation

Contexto core de tipo execution. Gestiona el modo de operación de cada válvula y el ciclo de vida de sus comandos (PENDING, CONFIRMED o FAILED). Sus reglas son que el RESTful API solo acepta comandos en modo MANUAL, que no puede haber dos comandos pendientes para la misma válvula y que una válvula cerrada en modo AUTO_SAFE queda bloqueada hasta que un usuario autorice su reapertura. El cierre automático se ejecuta en el Edge.

<img src="../assets/diagramas-cap4/Canvases-Irrigation.jpg" alt="Bounded Context Canvas de Irrigation" width="100%">

##### Alerts

Contexto core de tipo execution. Convierte las detecciones de Monitoring, Pest Monitoring y Devices en alertas con tipo y severidad, y registra su reconocimiento y resolución. Sus reglas son que no se crea una alerta si ya existe una activa del mismo tipo para el mismo dispositivo, y que una alerta resuelta no puede volver a reconocerse.

<img src="../assets/diagramas-cap4/Canvases-Alerts.jpg" alt="Bounded Context Canvas de Alerts" width="100%">

##### Pest Monitoring

Contexto core de tipo analysis. Registra las observaciones de plagas con su tipo, cantidad, confianza, imagen y sector, y publica el evento `PestDetected` cuando la observación alcanza al menos 5 individuos y una confianza de 0,7. La confianza del modelo no reemplaza la validación del evaluador.

<img src="../assets/diagramas-cap4/Canvases-PestMonitoring.jpg" alt="Bounded Context Canvas de Pest Monitoring" width="100%">

##### Devices

Contexto de soporte. Mantiene el inventario IoT con el tipo, el sector asignado, el estado, la batería, el firmware y la última actividad de cada dispositivo. Su regla principal es que un dispositivo solo puede asignarse a un sector del mismo propietario.

<img src="../assets/diagramas-cap4/Canvases-Devices.jpg" alt="Bounded Context Canvas de Devices" width="100%">

##### Farm Management

Contexto de soporte. Gestiona la jerarquía fundo → parcela → sector de riego → cultivo. Sus reglas son que solo el propietario o un administrador modifica un fundo, y que no se elimina un elemento que todavía tiene dependientes, como un sector con dispositivos asignados.

<img src="../assets/diagramas-cap4/Canvases-FarmManagement.jpg" alt="Bounded Context Canvas de Farm Management" width="100%">

##### IAM

Contexto genérico. Registra cuentas, autentica con JWT y define los roles FARMER, TECHNICIAN y ADMIN. En el Edge, autentica a los dispositivos con un identificador y una clave cifrada. Ningún otro contexto accede a los datos de IAM más allá del identificador y el rol del usuario actual.

<img src="../assets/diagramas-cap4/Canvases-IAM.jpg" alt="Bounded Context Canvas de IAM" width="100%">

##### Analytics

Contexto de soporte de solo lectura. Arma el dashboard y las series horarias a partir de los datos de Monitoring, Devices, Alerts, Irrigation y Pest Monitoring. No define reglas de negocio propias ni modifica datos de otros contextos.

<img src="../assets/diagramas-cap4/Canvases-Analytics.jpg" alt="Bounded Context Canvas de Analytics" width="100%">

### 4.1.2. Context Mapping

El Context Map se construyó a partir de las dependencias identificadas en los canvases. Antes de llegar al diseño final, el equipo evaluó las siguientes alternativas:

| Pregunta | Alternativa evaluada | Decisión |
|---|---|---|
| ¿Qué pasaría si unimos Farm Management y Devices en un solo contexto? | Un contexto "Farm & Device Management" con la estructura del fundo y el inventario IoT. | Se descartó. El inventario cambia con cada instalación y el Edge solo necesita los dispositivos; separarlos evita que Monitoring dependa de toda la jerarquía del fundo. |
| ¿Qué pasaría si movemos la detección de fugas de Monitoring a Alerts? | Alerts evalúa las lecturas y crea la alerta en un solo paso. | Se descartó. Alerts quedaría acoplado a las reglas hidráulicas; Monitoring detecta y Alerts solo gestiona el ciclo de vida de la incidencia. |
| ¿Qué pasaría si duplicamos la regla de fuga en el Edge para romper la dependencia con la nube? | El Edge evalúa el balance de caudal y cierra la válvula sin esperar al RESTful API. | Se aceptó. La protección del sector no puede depender de internet; el RESTful API vuelve a evaluar las lecturas al sincronizarse. |
| ¿Qué pasaría si creamos un contexto aparte para la seguridad de la actuación? | Un contexto "Actuation Safety" para las aprobaciones y los bloqueos de los actuadores. | Se descartó. El único actuador del alcance es la válvula; el modo de operación y el bloqueo de seguridad pertenecen a Irrigation. |
| ¿Qué pasaría si Analytics lee directamente las tablas de los demás contextos? | Consultas SQL sobre las tablas de los otros contextos. | Se descartó. Analytics consume los servicios de consulta de cada contexto y no conoce su persistencia. |

Las relaciones del diseño final son las siguientes:

| Upstream | Downstream | Patrón | Descripción |
|---|---|---|---|
| IAM | Todos los contextos | Open Host Service / Conformist | IAM expone el usuario actual (identificador y rol) y los demás contextos lo usan sin traducirlo. |
| Farm Management | Devices | Customer/Supplier | Devices necesita validar que el sector de una asignación exista y pertenezca al usuario. |
| Devices | Farm Management | Anti-corruption Layer | Farm Management pregunta si un sector tiene dispositivos antes de eliminarlo, mediante el puerto `SectorDeviceUsage`. |
| Devices | Monitoring, Irrigation, Pest Monitoring | Customer/Supplier | Validan que el dispositivo exista, sea del usuario y sea del tipo correcto. |
| Monitoring | Alerts | Customer/Supplier | Monitoring entrega candidatos de alerta (fuga, obstrucción, presión, dispositivo sin conexión). |
| Pest Monitoring | Alerts | Published Language | Pest Monitoring publica el evento `PestDetected` y Alerts lo consume. |
| Monitoring, Devices, Alerts, Irrigation, Pest Monitoring | Analytics | Conformist | Analytics usa los modelos de consulta de cada contexto tal como están. |
| RESTful API (Monitoring, Irrigation, Pest Monitoring) | Edge API | Anti-corruption Layer | El `CloudClient` y el `SyncService` del Edge traducen sus registros locales al contrato del RESTful API. |
| Open-Meteo (servicio externo) | Analytics | Anti-corruption Layer | Un adaptador traduce la respuesta del proveedor al modelo de clima del fundo. |

<img src="../assets/diagramas-cap4/Context-Mapping.png" alt="Context Map de AgroLeak" width="100%">

### 4.1.3. Software Architecture

La arquitectura se representa con el C4 Model en Structurizr. AgroLeak es una solución IoT distribuida en tres niveles:

- **Embedded Systems:** el nodo de sector (ESP32) lee los sensores y acciona la válvula, y la cámara (ESP32-S3) registra las observaciones de plagas.
- **Edge Computing:** el Edge API (Flask, Peewee y SQLite) corre en una computadora del fundo, aplica las reglas de seguridad localmente y sincroniza con la nube.
- **Cloud Computing:** el RESTful API (Spring Boot) con su base de datos PostgreSQL, la Web Application, la Mobile Application y el Landing Page.

El RESTful API es un monolito modular con un módulo por Bounded Context, lo que permite separar cada módulo en un servicio independiente más adelante.

#### 4.1.3.1. Software Architecture System Landscape Diagram

El System Landscape Diagram muestra a AgroLeak junto con las personas y los sistemas externos con los que se relaciona: los visitantes del Landing Page, los usuarios de la plataforma, los sensores y actuadores del campo y el servicio meteorológico Open-Meteo.

<img src="../assets/diagramas-cap4/DiagramSystemLandscape.png" alt="System Landscape Diagram de AgroLeak" width="100%">

#### 4.1.3.2. Software Architecture Context Level Diagrams

El Context Diagram muestra a AgroLeak como un recuadro central, rodeado por sus usuarios y los sistemas con los que interactúa:

- El **visitante** conoce la propuesta de valor y solicita una demostración en el Landing Page.
- El **productor** (rol FARMER) registra su fundo y sus dispositivos, consulta el monitoreo, opera las válvulas y atiende las alertas.
- El **técnico** (rol TECHNICIAN) consulta el monitoreo y atiende las alertas.
- El **administrador** (rol ADMIN) supervisa los usuarios y los fundos.
- Los **sensores y actuadores del campo** (sensores de caudal y de humedad, servo de la válvula, bomba y cámara) se conectan físicamente a los dispositivos de AgroLeak.
- **Open-Meteo** es el servicio externo que entrega el pronóstico del clima para las coordenadas del fundo.

<img src="../assets/diagramas-cap4/DiagramSystemContext.png" alt="Context Diagram de AgroLeak" width="100%">

#### 4.1.3.3. Software Architecture Container Level Diagrams

El Container Diagram muestra las unidades de despliegue de AgroLeak, su tecnología y cómo se comunican:

| Container | Tecnología | Responsabilidad | Comunicación |
|---|---|---|---|
| Landing Page | HTML5, CSS3 y JavaScript | Presenta la propuesta de valor, los planes y el formulario de demostración, y enlaza con la Web Application. | El visitante la abre en el navegador. |
| Web Application | Angular, Angular Material y TypeScript | SPA responsive para productores, técnicos y administradores. | Consume el RESTful API por HTTPS/JSON con JWT. |
| Mobile Application | Kotlin (Android) | Monitoreo, alertas y notificaciones en el celular. | Consume el RESTful API por HTTPS/JSON con JWT. |
| RESTful API | Java 21, Spring Boot 3.5, Spring Data JPA, Spring Security y Flyway | Monolito modular con un módulo por Bounded Context; documentado con OpenAPI/Swagger. | Lee y escribe en la base de datos por JDBC; consume Open-Meteo por HTTPS. |
| Database | PostgreSQL | Persistencia de la nube; el esquema se versiona con Flyway. | — |
| Edge API | Python, Flask, Peewee y SQLite | Recibe la telemetría del nodo, evalúa las fugas, entrega los comandos de válvula y sincroniza con la nube. | Recibe HTTP/JSON del nodo y la cámara en la red local; sincroniza con el RESTful API por HTTPS/JSON con JWT. |
| Edge Database | SQLite | Almacena lecturas, comandos y observaciones mientras no hay internet. | Acceso local mediante Peewee. |
| Sector Node Firmware | C++ (Arduino framework, PlatformIO) en ESP32 | Mide caudal y humedad, acciona la válvula, la alarma y la bomba, y aplica el cierre local de respaldo. | Envía la telemetría y las confirmaciones al Edge API por HTTP/JSON sobre WiFi. |
| Camera Firmware | C++ en ESP32-S3 AI Camera | Captura imágenes, detecta plagas y envía las observaciones. | Envía las observaciones al Edge API por HTTP/JSON sobre WiFi. |

<img src="../assets/diagramas-cap4/DiagramContainers.png" alt="Container Diagram de AgroLeak" width="100%">

#### 4.1.3.4. Software Architecture Deployment Diagrams

El Deployment Diagram muestra dónde se ejecuta cada container:

- **Nube:**
  - el Landing Page está publicado en GitHub Pages;
  - la Web Application, en Vercel;
  - el RESTful API corre en un contenedor Docker en Render y se conecta a un servidor PostgreSQL gestionado;
  - la Mobile Application se distribuye como APK mediante Firebase App Distribution.
- **Fundo del productor:** el Edge API y su base SQLite corren en una computadora conectada a la misma red WiFi de 2,4 GHz que el nodo de sector (ESP32) y la cámara (ESP32-S3).

<img src="../assets/diagramas-cap4/DiagramDeployment.png" alt="Deployment Diagram de AgroLeak" width="100%">

## 4.2. Tactical-Level Domain-Driven Design

En esta sección se presenta el diseño táctico de los ocho Bounded Contexts. Cada uno se implementa como un paquete del RESTful API (`pe.edu.upc.agroleak.<contexto>`) organizado en capas:

- **Domain Layer:** entities, value objects, enumeraciones, domain events e interfaces de repositorio.
- **Interface Layer:** controllers REST y sus DTO de request y response.
- **Application Layer:** application services con las operaciones de comando y de consulta, y los event handlers.
- **Infrastructure Layer:** repositorios con Spring Data JPA sobre PostgreSQL, adaptadores hacia otros contextos y configuración.

Monitoring, Irrigation, Pest Monitoring e IAM tienen además un módulo con las mismas capas en el Edge API. Monitoring e Irrigation tienen también clases en el firmware del nodo de sector. Por eso, en esos contextos se presenta una tabla por container y un Component Diagram por container.

### 4.2.1. Bounded Context: IAM

#### 4.2.1.1. Domain Layer

**RESTful API**

| Clase | Categoría | Propósito | Atributos | Métodos |
|---|---|---|---|---|
| `User` | Aggregate Root (Entity) | Persona con acceso a la plataforma. | `id: UUID`, `firstName: String`, `lastName: String`, `email: String`, `passwordHash: String`, `role: Role`, `active: boolean`, `createdAt: Instant`, `updatedAt: Instant` | `User(firstName, lastName, email, passwordHash, role)`, `isActive()`, `setActive(active)` |
| `Role` | Enumeration | Rol del usuario. | `ADMIN`, `FARMER`, `TECHNICIAN` | — |
| `UserRepository` | Repository (interfaz) | Contrato de persistencia de usuarios. | — | `save(user)`, `findById(id)`, `findByEmail(email)`, `existsByEmail(email)`, `findAll()` |

**Edge API**

| Clase | Categoría | Propósito | Atributos | Métodos |
|---|---|---|---|---|
| `Device` | Entity | Credencial de un dispositivo autorizado a hablar con el Edge. | `device_id: str`, `kind: str` (GATEWAY o CAMERA), `api_key_hash: str` | `verify(api_key)` |

#### 4.2.1.2. Interface Layer

| Container | Clase | Tipo | Endpoints / Función |
|---|---|---|---|
| RESTful API | `AuthController` | Controller | `POST /api/v1/iam/auth/register`, `POST /api/v1/iam/auth/login` (devuelve el JWT) |
| RESTful API | `UserController` | Controller | `GET /api/v1/iam/users/me` |
| RESTful API | `RegisterRequest`, `LoginRequest`, `LoginResponse`, `UserResponse` | DTO | Contratos de entrada y salida de los endpoints. |
| Edge API | `require_device(*kinds)` | Decorator | Valida los headers `X-Device-Id` y `X-API-Key` en cada endpoint y restringe el tipo de dispositivo. |

#### 4.2.1.3. Application Layer

| Container | Clase | Tipo | Responsabilidad |
|---|---|---|---|
| RESTful API | `AuthService` | Application Service (comandos) | `register(...)`: valida que el correo no exista y cifra la contraseña. `login(email, password)`: verifica las credenciales y emite el token. |
| RESTful API | `UserQueryService` | Application Service (consultas) | `getById(id)`, `getByEmail(email)`, `findAll()`. |
| RESTful API | `CurrentUser` | Puerto (interfaz) | Expone el identificador y el rol del usuario autenticado a los demás contextos. |
| RESTful API | `TokenIssuer` | Puerto (interfaz) | Emite el token de acceso sin depender de la librería JWT. |
| Edge API | `DeviceAuthApplicationService` | Application Service | `register(device_id, kind, api_key)` al iniciar el Edge; `authenticate(device_id, api_key)` en cada solicitud. |

#### 4.2.1.4. Infrastructure Layer

| Container | Clase | Implementa | Descripción |
|---|---|---|---|
| RESTful API | `UserRepositoryAdapter` y `JpaUserRepository` | `UserRepository` | Persistencia con Spring Data JPA en PostgreSQL. |
| RESTful API | `JwtService` | `TokenIssuer` | Emite y decodifica los JWT firmados. |
| RESTful API | `SecurityConfig` | — | Configura Spring Security: endpoints públicos, rol requerido por método HTTP y filtro JWT. |
| RESTful API | `SecurityCurrentUser` | `CurrentUser` | Obtiene el usuario actual del contexto de seguridad. |
| Edge API | `DeviceRepository` y `DeviceModel` | — | Persistencia de las credenciales en SQLite con Peewee; la clave se guarda con SHA-256. |

#### 4.2.1.5. Bounded Context Software Architecture Component Level Diagrams

Component Diagram del RESTful API:

<img src="../assets/diagramas-cap4/DiagramComponents-IAM.png" alt="Component Diagram de IAM en el RESTful API" width="100%">

Component Diagram del Edge API:

<img src="../assets/diagramas-cap4/DiagramComponents-IAM-Edge.png" alt="Component Diagram de IAM en el Edge API" width="100%">

#### 4.2.1.6. Bounded Context Software Architecture Code Level Diagrams

##### 4.2.1.6.1. Bounded Context Domain Layer Class Diagrams

<img src="../assets/diagramas-cap4/Class-IAM.png" alt="Diagrama de clases de IAM" width="100%">

##### 4.2.1.6.2. Bounded Context Database Design Diagram

La tabla `users` guarda las cuentas con un correo único y un rol restringido por un `CHECK`. En el Edge, la tabla `devices` de SQLite guarda las credenciales de los dispositivos.

<img src="../assets/diagramas-cap4/DB-IAM.png" alt="Diagrama de base de datos de IAM" width="100%">

### 4.2.2. Bounded Context: Farm Management

#### 4.2.2.1. Domain Layer

| Clase | Categoría | Propósito | Atributos | Métodos |
|---|---|---|---|---|
| `Farm` | Aggregate Root (Entity) | Fundo de un productor. | `id: UUID`, `name: String`, `location: String`, `areaHectares: BigDecimal`, `ownerId: UUID`, `createdAt: Instant`, `updatedAt: Instant` | `Farm(name, location, areaHectares, ownerId)`, `update(name, location, areaHectares)` |
| `Field` | Entity | Parcela de un fundo. | `id: UUID`, `farmId: UUID`, `name: String`, `areaHectares: BigDecimal`, `description: String` | `Field(farmId, name, areaHectares, description)`, `update(name, areaHectares, description)` |
| `Sector` | Entity | Sector de riego de una parcela; es la referencia que usan Devices, Pest Monitoring y Alerts. | `id: UUID`, `fieldId: UUID`, `name: String`, `areaHectares: BigDecimal`, `status: SectorStatus` | `Sector(fieldId, name, areaHectares)`, `update(name, areaHectares, status)` |
| `Crop` | Entity | Cultivo sembrado en un sector. | `id: UUID`, `sectorId: UUID`, `name: String`, `variety: String`, `plantedAt: LocalDate`, `status: CropStatus` | `Crop(sectorId, name, variety, plantedAt)`, `update(name, variety, plantedAt, status)` |
| `SectorStatus` | Enumeration | Estado del sector. | `ACTIVE`, `INACTIVE`, `MAINTENANCE` | — |
| `CropStatus` | Enumeration | Estado del cultivo. | `PLANTED`, `GROWING`, `HARVESTED`, `INACTIVE` | — |
| `FarmRepository`, `FieldRepository`, `SectorRepository`, `CropRepository` | Repository (interfaz) | Contratos de persistencia de cada entidad. | — | `save`, `findById`, `findByOwnerId` / `findByFarmId` / `findByFieldId` / `findBySectorId`, `existsBy...`, `delete` |

#### 4.2.2.2. Interface Layer

| Clase | Tipo | Endpoints |
|---|---|---|
| `FarmController` | Controller | `POST /api/v1/farms`, `GET /api/v1/farms`, `GET /api/v1/farms/{id}`, `PUT /api/v1/farms/{id}`, `DELETE /api/v1/farms/{id}` |
| `FieldController` | Controller | `POST` y `GET /api/v1/farms/{farmId}/fields`, `GET`, `PUT` y `DELETE /api/v1/fields/{id}` |
| `SectorController` | Controller | `POST` y `GET /api/v1/fields/{fieldId}/sectors`, `GET`, `PUT` y `DELETE /api/v1/sectors/{id}` |
| `CropController` | Controller | `POST` y `GET /api/v1/sectors/{sectorId}/crops`, `GET`, `PUT` y `DELETE /api/v1/crops/{id}` |
| `FarmRequest`, `FieldRequest`, `SectorRequest`, `CropRequest` y sus `...Response` | DTO | Contratos de entrada y salida. |

#### 4.2.2.3. Application Layer

| Clase | Tipo | Responsabilidad |
|---|---|---|
| `FarmService` | Application Service (comandos y consultas) | Crea, actualiza, lista y elimina fundos, parcelas, sectores y cultivos. Antes de eliminar un sector consulta `SectorDeviceUsage` para no dejar dispositivos huérfanos. |
| `FarmAccessService` | Application Service (política de acceso) | `requireFarm`, `requireField`, `requireSector` y `requireManager`: verifican que el usuario sea el propietario o un administrador. Lo usan también Devices, Alerts y Pest Monitoring. |
| `SectorDeviceUsage` | Puerto (interfaz) | Pregunta a Devices si un sector tiene dispositivos asignados. |

#### 4.2.2.4. Infrastructure Layer

| Clase | Implementa | Descripción |
|---|---|---|
| `FarmRepositoryAdapter`, `FieldRepositoryAdapter`, `SectorRepositoryAdapter`, `CropRepositoryAdapter` | Repositorios del dominio | Adaptadores sobre `JpaFarmRepository`, `JpaFieldRepository`, `JpaSectorRepository` y `JpaCropRepository` (Spring Data JPA). `SectorRepositoryAdapter` ofrece `findLockedById` para bloquear el sector al asignar dispositivos. |

#### 4.2.2.5. Bounded Context Software Architecture Component Level Diagrams

<img src="../assets/diagramas-cap4/DiagramComponents-FarmManagement.png" alt="Component Diagram de Farm Management" width="100%">

#### 4.2.2.6. Bounded Context Software Architecture Code Level Diagrams

##### 4.2.2.6.1. Bounded Context Domain Layer Class Diagrams

<img src="../assets/diagramas-cap4/Class-FarmManagement.png" alt="Diagrama de clases de Farm Management" width="100%">

##### 4.2.2.6.2. Bounded Context Database Design Diagram

Las tablas `farms`, `fields`, `sectors` y `crops` forman la jerarquía del fundo mediante claves foráneas: cada fundo pertenece a un usuario (`fk_farm_owner`), cada parcela a un fundo, cada sector a una parcela y cada cultivo a un sector.

<img src="../assets/diagramas-cap4/DB-FarmManagement.png" alt="Diagrama de base de datos de Farm Management" width="100%">

### 4.2.3. Bounded Context: Devices

#### 4.2.3.1. Domain Layer

| Clase | Categoría | Propósito | Atributos | Métodos |
|---|---|---|---|---|
| `Device` | Aggregate Root (Entity) | Dispositivo IoT del inventario. | `id: UUID`, `name: String`, `location: String`, `status: DeviceStatus`, `lastSeen: Instant`, `deviceType: DeviceType`, `batteryLevel: Integer`, `firmwareVersion: String`, `installationDate: LocalDate`, `sectorId: UUID`, `ownerId: UUID` | `Device(name, location)`, `configure(type, battery, firmware, installed)`, `assignSector(sectorId)`, `setStatus(status)`, `setLastSeen(at)` |
| `DeviceType` | Enumeration | Tipo de dispositivo. | `GATEWAY`, `FLOW_SENSOR`, `PRESSURE_SENSOR`, `SOIL_MOISTURE_SENSOR`, `CAMERA`, `VALVE` | — |
| `DeviceStatus` | Enumeration | Estado de conexión. | `ONLINE`, `OFFLINE`, `MAINTENANCE` | — |
| `DeviceRepository` | Repository (interfaz Spring Data) | Persistencia de dispositivos. | — | `findById`, `findAll`, `save`, `existsBySectorId(sectorId)`, `findLockedById(id)`, `findStaleOnline(cutoff)` |

#### 4.2.3.2. Interface Layer

| Clase | Tipo | Endpoints |
|---|---|---|
| `DeviceController` | Controller | `POST /api/v1/devices`, `GET /api/v1/devices`, `GET /api/v1/devices/{id}`, `PATCH /api/v1/devices/{id}/sector` |
| `CreateDeviceRequest`, `AssignSectorRequest`, `DeviceResponse` | DTO | Contratos de entrada y salida. |

#### 4.2.3.3. Application Layer

| Clase | Tipo | Responsabilidad |
|---|---|---|
| `DeviceService` | Application Service (comandos y consultas) | `create(...)` registra el dispositivo a nombre del usuario actual; `assignSector(deviceId, sectorId)` valida el sector con `FarmAccessService`; `markSeen(deviceId)` actualiza la última actividad y el estado ONLINE; `get`, `findAll` y `visibleIds` filtran por propietario. Lo usan Monitoring, Irrigation y Pest Monitoring para validar dispositivos. |

#### 4.2.3.4. Infrastructure Layer

| Clase | Implementa | Descripción |
|---|---|---|
| `DeviceRepository` | Spring Data JPA | Persistencia en PostgreSQL. |
| `DeviceSectorUsageAdapter` | `SectorDeviceUsage` (de Farm Management) | Responde si un sector tiene dispositivos; es la capa anticorrupción entre ambos contextos. |

#### 4.2.3.5. Bounded Context Software Architecture Component Level Diagrams

<img src="../assets/diagramas-cap4/DiagramComponents-Devices.png" alt="Component Diagram de Devices" width="100%">

#### 4.2.3.6. Bounded Context Software Architecture Code Level Diagrams

##### 4.2.3.6.1. Bounded Context Domain Layer Class Diagrams

<img src="../assets/diagramas-cap4/Class-Devices.png" alt="Diagrama de clases de Devices" width="100%">

##### 4.2.3.6.2. Bounded Context Database Design Diagram

La tabla `devices` guarda el inventario; `sector_id` referencia a `sectors` (`fk_device_sector`) y se indexa junto con el estado y la última actividad para la verificación de conexión.

<img src="../assets/diagramas-cap4/DB-Devices.png" alt="Diagrama de base de datos de Devices" width="100%">

### 4.2.4. Bounded Context: Monitoring

#### 4.2.4.1. Domain Layer

**RESTful API**

| Clase | Categoría | Propósito | Atributos | Métodos |
|---|---|---|---|---|
| `SensorReading` | Aggregate Root (Entity) | Lectura validada de un sensor. | `id: UUID`, `device: Device`, `sensorType: SensorType`, `value: double`, `unit: String`, `recordedAt: Instant` | `SensorReading(device, sensorType, value, unit, recordedAt)` |
| `SensorType` | Enumeration | Tipo de lectura. | `FLOW_IN`, `FLOW_OUT`, `PRESSURE`, `SOIL_MOISTURE` | — |
| `SensorSnapshot` | Value Object (record) | Últimas lecturas emparejadas de un dispositivo dentro de la ventana de 120 s. | `flowIn: Double`, `flowOut: Double`, `pressure: Double` | — |
| `AlertCandidate` | Value Object (record) | Resultado de una regla de detección, que Alerts convierte en alerta. | `type: AlertType`, `severity: AlertSeverity`, `message: String` | — |
| `ReadingStatistics` | Value Object (record) | Mínimo, máximo y promedio de un tipo de lectura en un rango. | `average: Double`, `min: Double`, `max: Double`, `samples: long` | — |
| `FlowVolumeCalculator` | Domain Service | Integra el caudal en el tiempo para estimar el volumen bombeado y la pérdida. | — | `calculate(samples, from, to): Volume` |
| `SensorReadingRepository` | Repository (interfaz Spring Data) | Persistencia de lecturas. | — | `save`, `findTopByDeviceIdAndSensorTypeOrderByRecordedAtDesc`, `findByDeviceIdOrderByRecordedAtDesc`, `summarize(deviceId, from, to)` |

**Edge API**

| Clase | Categoría | Propósito | Atributos | Métodos |
|---|---|---|---|---|
| `TelemetryRecord` | Entity | Muestra recibida del nodo y su estado de sincronización. | `id`, `device_id`, `flow_in`, `flow_out`, `soil_moisture`, `pressure`, `recorded_at`, `sync_mask`, `sync_error` | `loss_percent()`, `required_sync_mask()`, `fully_synced()` |
| `LeakGuard` | Domain Service | Regla de fuga persistente: N lecturas seguidas con una pérdida mayor al umbral y caudal mínimo. | `threshold_percent`, `min_flow`, `consecutive` | `assess(recent): LeakAssessment` |
| `LeakAssessment` | Value Object | Resultado de la evaluación. | `leak_suspected`, `leak_persistent`, `loss_percent`, `consecutive` | — |

**Sector Node Firmware**

| Clase | Categoría | Propósito | Atributos | Métodos |
|---|---|---|---|---|
| `Sensor` | Clase base abstracta | Sensor conectado a un pin que emite eventos. | `pin_`, `handler_` | `begin()`, `setHandler(handler)` |
| `FlowSensor` | Sensor | Cuenta los pulsos por interrupción y los convierte en L/min. | `pulsesPerLiter_`, `lastPulses_` | `begin()`, `measure(): float`, `lastPulses()` |
| `SoilMoistureSensor` | Sensor | Convierte la lectura analógica en porcentaje de humedad. | `rawDry_`, `rawWet_` | `readRaw()`, `readPercent()` |

#### 4.2.4.2. Interface Layer

| Container | Clase | Tipo | Endpoints / Función |
|---|---|---|---|
| RESTful API | `ReadingController` | Controller | `POST /api/v1/readings` (usado por el Edge), `GET /api/v1/readings/device/{deviceId}`, `GET /api/v1/readings/device/{deviceId}/latest` |
| RESTful API | `MonitoringController` | Controller | `GET /api/v1/monitoring/readings` (historial con filtros), `GET /api/v1/monitoring/devices/{deviceId}/latest`, `/latest-by-type` y `/summary` |
| RESTful API | `DemoScenarioController` | Controller | `POST /api/v1/demo/scenarios/{escenario}/{deviceId}`, con los escenarios `normal`, `leak` y `obstruction`: genera lecturas simuladas para la demostración. |
| Edge API | `monitoring_api` (Blueprint) | Controller | `POST /api/v1/monitoring/telemetry` (responde con la evaluación y el siguiente comando), `GET /api/v1/monitoring/devices/{id}/telemetry` |
| Edge API | `health_api` (Blueprint) | Controller | `GET /api/v1/health`: estado del Edge, última sincronización y registros pendientes. |
| Sector Node Firmware | `SectorNode` | Controlador del dispositivo | Ejecuta el ciclo de muestreo cada 3 segundos y atiende los comandos del monitor serial. |

#### 4.2.4.3. Application Layer

| Container | Clase | Tipo | Responsabilidad |
|---|---|---|---|
| RESTful API | `ReadingService` | Application Service (comandos) | `create(...)` valida el dispositivo con `DeviceService`, el rango y la unidad, y que la fecha no sea futura; guarda la lectura, marca el dispositivo como visto y llama a `DetectionService`. |
| RESTful API | `DetectionService` | Application Service | Arma el `SensorSnapshot` del dispositivo con las lecturas de la ventana de emparejamiento, ejecuta `DetectionEngine` y pide a Alerts crear cada candidato. |
| RESTful API | `DetectionEngine` | Componente de reglas | Reglas de presión fuera de rango (fuera de 1–4 bar), fuga (pérdida ≥ 20 % con caudal de entrada ≥ caudal mínimo) y obstrucción (caudal de salida bajo con presión alta). |
| RESTful API | `OfflineDetectionService` | Scheduled Handler | Cada minuto marca como OFFLINE a los dispositivos sin lecturas durante 5 minutos y crea la alerta correspondiente. |
| RESTful API | `ReadingQueryService` | Application Service (consultas) | `history`, `latest`, `summary` y `series` para la Web Application y Analytics. |
| Edge API | `TelemetryApplicationService` | Application Service | `record(...)` guarda la muestra, la evalúa con `LeakGuard`, pide a Irrigation el cierre automático si corresponde y devuelve el siguiente comando. |
| Edge API | `SyncService` | Application Service | `run_once()` descarga el modo y los comandos, envía las confirmaciones, la telemetría y las observaciones al RESTful API. |

#### 4.2.4.4. Infrastructure Layer

| Container | Clase | Implementa | Descripción |
|---|---|---|---|
| RESTful API | `SensorReadingRepository` | Spring Data JPA | Persistencia en PostgreSQL. |
| RESTful API | `DetectionProperties` | Configuración | Umbrales de detección configurables por variables de entorno. |
| Edge API | `TelemetryRecordRepository` y `TelemetryRecordModel` | — | Persistencia en SQLite con Peewee; consulta los registros pendientes de sincronizar. |
| Edge API | `CloudClient` | — | Cliente HTTP del RESTful API: inicia sesión, renueva el JWT ante un `401` y distingue entre nube no disponible y dato rechazado. |
| Edge API | `SyncWorker` y `SyncStatusModel` | — | Hilo que ejecuta `SyncService` periódicamente y guarda el resultado de la última sincronización. |
| Sector Node Firmware | `EdgeClient` | — | Conecta el ESP32 al WiFi y envía la telemetría al Edge API por HTTP/JSON. |

#### 4.2.4.5. Bounded Context Software Architecture Component Level Diagrams

Component Diagram del RESTful API:

<img src="../assets/diagramas-cap4/DiagramComponents-Monitoring.png" alt="Component Diagram de Monitoring en el RESTful API" width="100%">

Component Diagram del Edge API:

<img src="../assets/diagramas-cap4/DiagramComponents-Monitoring-Edge.png" alt="Component Diagram de Monitoring en el Edge API" width="100%">

Component Diagram del firmware del nodo de sector:

<img src="../assets/diagramas-cap4/DiagramComponents-SectorNode.png" alt="Component Diagram del firmware del nodo de sector" width="100%">

#### 4.2.4.6. Bounded Context Software Architecture Code Level Diagrams

##### 4.2.4.6.1. Bounded Context Domain Layer Class Diagrams

<img src="../assets/diagramas-cap4/Class-Monitoring.png" alt="Diagrama de clases de Monitoring" width="100%">

##### 4.2.4.6.2. Bounded Context Database Design Diagram

En la nube, la tabla `sensor_readings` guarda las lecturas con su dispositivo, tipo, valor, unidad y fecha, con índices por dispositivo, tipo y fecha. En el Edge, la tabla `telemetry_records` guarda cada muestra con una máscara de los tipos ya sincronizados y `sync_status` guarda el resultado de la última sincronización.

<img src="../assets/diagramas-cap4/DB-Monitoring.png" alt="Diagrama de base de datos de Monitoring" width="100%">

<img src="../assets/diagramas-cap4/DB-Monitoring-Edge.png" alt="Diagrama de base de datos de Monitoring en el Edge" width="100%">

### 4.2.5. Bounded Context: Irrigation

#### 4.2.5.1. Domain Layer

**RESTful API**

| Clase | Categoría | Propósito | Atributos | Métodos |
|---|---|---|---|---|
| `ValveCommand` | Aggregate Root (Entity) | Orden de apertura o cierre con su ciclo de vida. | `id: UUID`, `device: Device`, `action: ValveAction`, `status: ValveCommandStatus`, `requestedAt: Instant`, `confirmedAt: Instant` | `ValveCommand(device, action)`, `confirm(success)` |
| `IrrigationSettings` | Aggregate Root (Entity) | Modo de operación de la válvula de un dispositivo. | `deviceId: UUID`, `mode: OperationMode` | `changeMode(mode)` |
| `OperationMode` | Enumeration | Modo de operación. | `MONITOR_ONLY`, `MANUAL`, `AUTO_SAFE` | — |
| `ValveAction` | Enumeration | Acción sobre la válvula. | `OPEN`, `CLOSE` | — |
| `ValveCommandStatus` | Enumeration | Estado del comando. | `PENDING`, `CONFIRMED`, `FAILED` | — |
| `ValveCommandRepository`, `IrrigationSettingsRepository` | Repository (interfaz Spring Data) | Persistencia. | — | `save`, `findLockedById`, `existsByDeviceIdAndStatus`, `findTopByDeviceIdOrderByRequestedAtDesc` |

**Edge API**

| Clase | Categoría | Propósito | Atributos | Métodos |
|---|---|---|---|---|
| `ValveCommand` | Entity | Comando local, recibido de la nube o generado por el cierre automático. | `id`, `device_id`, `action`, `origin` (CLOUD o EDGE_AUTO_SAFE), `status` (PENDING, DELIVERED, CONFIRMED o FAILED), `cloud_command_id`, `reason`, `created_at`, `delivered_at`, `completed_at`, `cloud_confirmed` | `is_open()`, `mark_delivered(at)`, `complete(success, at)`, `needs_cloud_confirmation()` |
| `IrrigationSettings` | Entity | Modo, estado de la válvula y bloqueo de seguridad del nodo. | `device_id`, `mode`, `valve_state`, `safety_lock`, `mode_synced_at` | — |

**Sector Node Firmware**

| Clase | Categoría | Propósito | Atributos | Métodos |
|---|---|---|---|---|
| `Actuator` | Clase base abstracta | Actuador conectado a un pin que recibe comandos. | `pin_` | `begin()`, `handle(command)` |
| `ServoValve` | Actuator | Abre o cierra la válvula con el servo SG90. | `servo_`, `open_`, `closed_`, `isOpen_` | `handle(command)`, `isOpen()` |
| `PumpSwitch` | Actuator | Enciende o apaga la bomba mediante el MOSFET, si está habilitado. | `enabled_`, `on_` | `handle(command)`, `isOn()` |
| `Buzzer`, `StatusLed` | Actuator | Alarma sonora y luminosa ante una fuga o un cierre. | `active_` | `handle(command)`, `beep(ms)` |

#### 4.2.5.2. Interface Layer

| Container | Clase | Tipo | Endpoints / Función |
|---|---|---|---|
| RESTful API | `ValveController` | Controller | `GET` y `PUT /api/v1/valves/{deviceId}/mode`, `POST /api/v1/valves/{deviceId}/commands`, `GET /api/v1/valves/{deviceId}/latest`, `PATCH /api/v1/valves/commands/{commandId}/confirm` |
| RESTful API | `CreateValveCommandRequest`, `ConfirmValveCommandRequest`, `ValveCommandResponse` | DTO | Contratos de entrada y salida. |
| Edge API | `irrigation_api` (Blueprint) | Controller | `GET /api/v1/irrigation/devices/{id}/commands/next`, `POST /api/v1/irrigation/commands/{id}/ack`, `GET /api/v1/irrigation/devices/{id}/status` |
| Sector Node Firmware | `SectorNode` | Controlador del dispositivo | `execute(command)` acciona la válvula y confirma; `evaluateLocalFailsafe(...)` cierra la válvula si pierde el Edge en modo AUTO_SAFE. |

#### 4.2.5.3. Application Layer

| Container | Clase | Tipo | Responsabilidad |
|---|---|---|---|
| RESTful API | `ValveService` | Application Service (comandos y consultas) | `request(deviceId, action)`: valida que el dispositivo sea una válvula o un gateway, que el modo sea MANUAL y que no haya un comando pendiente. `confirm(commandId, success)`: marca CONFIRMED o FAILED. `changeMode(deviceId, mode)`: rechaza el cambio si hay un comando pendiente. `mode` y `latest`: consultas. |
| Edge API | `IrrigationApplicationService` | Application Service | `next_command` entrega el siguiente comando y lo reentrega si no se confirma en 30 s; `acknowledge` registra la confirmación del nodo y libera el bloqueo ante un OPEN de la nube; `auto_close` crea el cierre automático una sola vez en AUTO_SAFE; `register_cloud_command` y `update_mode_from_cloud` aplican lo descargado de la nube sin duplicar. |

#### 4.2.5.4. Infrastructure Layer

| Container | Clase | Implementa | Descripción |
|---|---|---|---|
| RESTful API | `ValveCommandRepository`, `IrrigationSettingsRepository` | Spring Data JPA | Persistencia en PostgreSQL. |
| Edge API | `ValveCommandRepository`, `IrrigationSettingsRepository` y sus modelos Peewee | — | Persistencia en SQLite; consultan los comandos abiertos y los pendientes de confirmar en la nube. |
| Sector Node Firmware | `EdgeClient` | — | Envía la confirmación del comando con `acknowledge(commandId, success, valveOpen)`. |

#### 4.2.5.5. Bounded Context Software Architecture Component Level Diagrams

Component Diagram del RESTful API:

<img src="../assets/diagramas-cap4/DiagramComponents-Irrigation.png" alt="Component Diagram de Irrigation en el RESTful API" width="100%">

Component Diagram del Edge API:

<img src="../assets/diagramas-cap4/DiagramComponents-Irrigation-Edge.png" alt="Component Diagram de Irrigation en el Edge API" width="100%">

El firmware del nodo de sector se muestra en el Component Diagram de la sección 4.2.4.5.

#### 4.2.5.6. Bounded Context Software Architecture Code Level Diagrams

##### 4.2.5.6.1. Bounded Context Domain Layer Class Diagrams

<img src="../assets/diagramas-cap4/Class-Irrigation.png" alt="Diagrama de clases de Irrigation" width="100%">

##### 4.2.5.6.2. Bounded Context Database Design Diagram

En la nube, `valve_commands` guarda los comandos de cada dispositivo e `irrigation_settings` guarda su modo de operación, restringido por un `CHECK`. En el Edge, `valve_commands` agrega el origen del comando y su identificador en la nube, e `irrigation_settings` agrega el estado de la válvula y el bloqueo de seguridad.

<img src="../assets/diagramas-cap4/DB-Irrigation.png" alt="Diagrama de base de datos de Irrigation" width="100%">

<img src="../assets/diagramas-cap4/DB-Irrigation-Edge.png" alt="Diagrama de base de datos de Irrigation en el Edge" width="100%">

### 4.2.6. Bounded Context: Pest Monitoring

#### 4.2.6.1. Domain Layer

**RESTful API**

| Clase | Categoría | Propósito | Atributos | Métodos |
|---|---|---|---|---|
| `PestObservation` | Aggregate Root (Entity) | Observación de plaga en un sector. | `id: UUID`, `device: Device`, `sectorId: UUID`, `pestType: String`, `pestCount: int`, `confidence: double`, `imageUrl: String`, `recordedAt: Instant` | `PestObservation(device, pestCount, confidence, imageUrl, recordedAt)`, `describe(sectorId, pestType)` |
| `PestDetected` | Domain Event (record) | Una observación superó los umbrales; Alerts lo consume. | `deviceId: UUID`, `sectorId: UUID`, `pestType: String`, `pestCount: int`, `confidence: double` | — |
| `PestObservationRepository` | Repository (interfaz Spring Data) | Persistencia. | — | `save`, `findByDeviceIdOrderByRecordedAtDesc`, `findTopByDeviceIdOrderByRecordedAtDesc`, `total(...)` |

**Edge API**

| Clase | Categoría | Propósito | Atributos | Métodos |
|---|---|---|---|---|
| `PestObservation` | Entity | Observación recibida de la cámara, pendiente de sincronizar. | `id`, `device_id`, `pest_type`, `pest_count`, `confidence`, `image_url`, `sector_id`, `recorded_at`, `synced`, `sync_error` | Valida que la confianza esté entre 0 y 1 y que la cantidad no sea negativa. |

#### 4.2.6.2. Interface Layer

| Container | Clase | Tipo | Endpoints |
|---|---|---|---|
| RESTful API | `PestObservationController` | Controller | `POST /api/v1/pest-observations`, `GET /api/v1/pest-observations` (filtros `deviceId`, `sectorId`, `from`, `to`), `GET /api/v1/pest-observations/device/{deviceId}` |
| RESTful API | `CreatePestObservationRequest`, `PestObservationResponse` | DTO | Contratos de entrada y salida. |
| Edge API | `pests_api` (Blueprint) | Controller | `POST /api/v1/pests/observations` (solo dispositivos CAMERA) |

#### 4.2.6.3. Application Layer

| Container | Clase | Tipo | Responsabilidad |
|---|---|---|---|
| RESTful API | `PestObservationService` | Application Service (comandos y consultas) | `create(...)`: valida el dispositivo y el sector, que la confianza esté entre 0 y 1 y que la fecha no sea futura; guarda la observación y, si alcanza 5 individuos y una confianza de 0,7, publica `PestDetected`. `search`, `recent`, `latest` y `total`: consultas. |
| Edge API | `PestObservationApplicationService` | Application Service | `record(...)` guarda la observación para que `SyncService` la envíe a la nube. |

#### 4.2.6.4. Infrastructure Layer

| Container | Clase | Implementa | Descripción |
|---|---|---|---|
| RESTful API | `PestObservationRepository` | Spring Data JPA | Persistencia en PostgreSQL. |
| RESTful API | `ApplicationEventPublisher` (Spring) | Publicador de eventos | Publica `PestDetected` dentro del monolito. |
| Edge API | `PestObservationRepository` y `PestObservationModel` | — | Persistencia en SQLite. |

#### 4.2.6.5. Bounded Context Software Architecture Component Level Diagrams

Component Diagram del RESTful API:

<img src="../assets/diagramas-cap4/DiagramComponents-PestMonitoring.png" alt="Component Diagram de Pest Monitoring en el RESTful API" width="100%">

Component Diagram del Edge API:

<img src="../assets/diagramas-cap4/DiagramComponents-PestMonitoring-Edge.png" alt="Component Diagram de Pest Monitoring en el Edge API" width="100%">

#### 4.2.6.6. Bounded Context Software Architecture Code Level Diagrams

##### 4.2.6.6.1. Bounded Context Domain Layer Class Diagrams

<img src="../assets/diagramas-cap4/Class-PestMonitoring.png" alt="Diagrama de clases de Pest Monitoring" width="100%">

##### 4.2.6.6.2. Bounded Context Database Design Diagram

La tabla `pest_observations` exige un dispositivo o un sector (`pests_source_check`) y se indexa por sector y fecha. En el Edge, la tabla del mismo nombre agrega el estado de sincronización.

<img src="../assets/diagramas-cap4/DB-PestMonitoring.png" alt="Diagrama de base de datos de Pest Monitoring" width="100%">

<img src="../assets/diagramas-cap4/DB-PestMonitoring-Edge.png" alt="Diagrama de base de datos de Pest Monitoring en el Edge" width="100%">

### 4.2.7. Bounded Context: Alerts

#### 4.2.7.1. Domain Layer

| Clase | Categoría | Propósito | Atributos | Métodos |
|---|---|---|---|---|
| `Alert` | Aggregate Root (Entity) | Incidencia que requiere atención. | `id: UUID`, `device: Device`, `sectorId: UUID`, `type: AlertType`, `severity: AlertSeverity`, `message: String`, `status: AlertStatus`, `createdAt: Instant`, `acknowledgedAt: Instant`, `acknowledgedBy: UUID`, `resolvedAt: Instant`, `resolvedBy: UUID` | `Alert(device, type, severity, message)`, `locate(sectorId)`, `acknowledge(actor)` (rechaza si está resuelta), `resolve(actor)` |
| `AlertType` | Enumeration | Tipo de alerta. | `LEAK`, `OBSTRUCTION`, `LOW_PRESSURE`, `HIGH_PRESSURE`, `DEVICE_OFFLINE`, `PEST_DETECTED`, `PRESSURE_OUT_OF_RANGE` (valor heredado) | — |
| `AlertSeverity` | Enumeration | Severidad. | `LOW`, `MEDIUM`, `HIGH`, `CRITICAL` | — |
| `AlertStatus` | Enumeration | Estado. | `ACTIVE`, `ACKNOWLEDGED`, `RESOLVED` | — |
| `AlertRepository` | Repository (interfaz Spring Data) | Persistencia. | — | `save`, `findLockedById`, `existsByDeviceIdAndTypeAndStatusNot`, `findByDeviceIdAndStatusOrderByCreatedAtDesc`, `countUnresolved` |

#### 4.2.7.2. Interface Layer

| Clase | Tipo | Endpoints / Función |
|---|---|---|
| `AlertController` | Controller | `GET /api/v1/alerts` (filtros `deviceId`, `status`, `severity`, `type`), `PATCH /api/v1/alerts/{id}/acknowledge`, `PATCH /api/v1/alerts/{id}/resolve` |
| `AlertResponse` | DTO | Contrato de salida. |
| `AlertService.onPestDetected` | Event Consumer (`@EventListener`) | Escucha `PestDetected` de Pest Monitoring. |

#### 4.2.7.3. Application Layer

| Clase | Tipo | Responsabilidad |
|---|---|---|
| `AlertService` | Application Service y Event Handler | `createIfNotActive(device, type, severity, message)` crea la alerta solo si no existe una activa del mismo tipo para el dispositivo; la usan Monitoring y el handler de plagas. `acknowledge(id)` y `resolve(id)` registran el usuario y la hora. `search`, `findByDevice`, `overview` y `activeCount`: consultas. |

#### 4.2.7.4. Infrastructure Layer

| Clase | Implementa | Descripción |
|---|---|---|
| `AlertRepository` | Spring Data JPA | Persistencia en PostgreSQL con consultas filtradas. |

#### 4.2.7.5. Bounded Context Software Architecture Component Level Diagrams

<img src="../assets/diagramas-cap4/DiagramComponents-Alerts.png" alt="Component Diagram de Alerts" width="100%">

#### 4.2.7.6. Bounded Context Software Architecture Code Level Diagrams

##### 4.2.7.6.1. Bounded Context Domain Layer Class Diagrams

<img src="../assets/diagramas-cap4/Class-Alerts.png" alt="Diagrama de clases de Alerts" width="100%">

##### 4.2.7.6.2. Bounded Context Database Design Diagram

La tabla `alerts` exige un dispositivo o un sector (`alerts_source_check`) y restringe el tipo, la severidad y el estado con `CHECK`. Se indexa por dispositivo y estado y por sector y estado.

<img src="../assets/diagramas-cap4/DB-Alerts.png" alt="Diagrama de base de datos de Alerts" width="100%">

### 4.2.8. Bounded Context: Analytics

#### 4.2.8.1. Domain Layer

Analytics no tiene entidades propias: trabaja con read models que arma a partir de los servicios de consulta de los demás contextos.

| Clase | Categoría | Propósito | Atributos | Métodos |
|---|---|---|---|---|
| `Dashboard` | Read Model (record) | Indicadores del día para el dashboard. | `waterUsageToday`, `estimatedWaterLoss`, `activeAlerts`, `criticalAlerts` y los demás indicadores de dispositivos y plagas | — |
| `Charts` | Read Model (record) | Series para los gráficos. | `hourly: List<Point>`, `alertsByType: Map<AlertType, Long>`, `alertsBySeverity: Map<AlertSeverity, Long>` | — |
| `Point` | Value Object (record) | Punto de una serie horaria. | `from: Instant`, `to: Instant`, `waterUsage`, `estimatedWaterLoss`, `flowIn`, `flowOut`, `pressure`, `soilMoisture` | — |
| `DashboardResponse` | Read Model | Vista resumida de un dispositivo: últimas lecturas, alertas, último comando y observaciones. | — | — |
| `TimeRange` | Value Object (compartido) | Rango de fechas validado. | `from`, `to` | — |

#### 4.2.8.2. Interface Layer

| Clase | Tipo | Endpoints |
|---|---|---|
| `AnalyticsController` | Controller | `GET /api/v1/analytics/dashboard`, `GET /api/v1/analytics/charts?deviceId=` |
| `DashboardController` | Controller | `GET /api/v1/dashboard/{deviceId}` |

#### 4.2.8.3. Application Layer

| Clase | Tipo | Responsabilidad |
|---|---|---|
| `AnalyticsQueryService` | Application Service (consultas) | Calcula el consumo y la pérdida estimada con `FlowVolumeCalculator`, y reúne los indicadores de Devices, Alerts y Pest Monitoring. No tiene operaciones de comando. |
| `DashboardService` | Application Service (consultas) | Arma la vista resumida de un dispositivo con Monitoring, Alerts, Irrigation y Pest Monitoring. |

#### 4.2.8.4. Infrastructure Layer

Analytics no tiene repositorios propios: obtiene los datos mediante los servicios de consulta de los demás contextos (`ReadingQueryService`, `DeviceService`, `AlertService`, `ValveService` y `PestObservationService`). La integración con Open-Meteo (TS16) se ubicará en esta capa como un adaptador anticorrupción.

#### 4.2.8.5. Bounded Context Software Architecture Component Level Diagrams

<img src="../assets/diagramas-cap4/DiagramComponents-Analytics.png" alt="Component Diagram de Analytics" width="100%">

#### 4.2.8.6. Bounded Context Software Architecture Code Level Diagrams

##### 4.2.8.6.1. Bounded Context Domain Layer Class Diagrams

<img src="../assets/diagramas-cap4/Class-Analytics.png" alt="Diagrama de clases de Analytics" width="100%">

##### 4.2.8.6.2. Bounded Context Database Design Diagram

Analytics no tiene tablas propias. El diagrama muestra las tablas de otros contextos que sus consultas leen, a través de los servicios de cada contexto.

<img src="../assets/diagramas-cap4/DB-Analytics.png" alt="Tablas leídas por Analytics" width="100%">
