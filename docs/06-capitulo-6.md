# Capítulo VI: Product Implementation, Validation & Deployment

En este capítulo se presenta cómo el equipo implementó, probó, documentó, desplegó y validó los productos de AgroLeak: el Landing Page, el RESTful API (Web Services), la Web Application, el Edge API y el firmware del nodo de sector. El trabajo se organizó en tres Sprints que coinciden con las entregas del curso: el Sprint 1 cierra en el TB1 (semana 7), el Sprint 2 en el AV2 (semana 12) y el Sprint 3 en el TB2 (semana 15).

## 6.1. Software Configuration Management

La gestión de la configuración del software reúne las herramientas, las convenciones y los pasos que permiten que los cinco integrantes trabajen sobre los mismos productos sin perder consistencia. Abarca el entorno de desarrollo, el control de versiones, las guías de estilo del código y la configuración del despliegue.

### 6.1.1. Software Development Environment Configuration

La tabla resume los productos de software que usa el equipo en cada actividad del ciclo de vida, su propósito en el proyecto y la ruta de acceso (SaaS) o de descarga (instalación local).

| Actividad | Producto | Propósito en AgroLeak | Ruta de acceso o descarga |
|---|---|---|---|
| Project Management | Trello | Product Backlog, Sprint Backlog y tablero de cada Sprint. | https://trello.com/b/YZ4ITOUN/agroleak-product-backlog |
| Project Management | GitHub (organización) | Repositorios, Pull Requests, revisiones e Insights de colaboración. | https://github.com/upc-pre-202620-AgroLeak-Final-Project |
| Requirements Management | Trello + Markdown | User Stories con criterios de aceptación en Gherkin, épicas y Story Points. | https://trello.com |
| Requirements Management | Miro | EventStorming y Domain Storytelling. | https://miro.com |
| Product UX/UI Design | UXPressia | User Personas, Empathy Maps, Journey Maps e Impact Map. | https://uxpressia.com |
| Product UX/UI Design | Figma | Style guide, wireframes, mock-ups y prototipos. | https://www.figma.com |
| Product UX/UI Design | Structurizr / Mermaid | Diagramas C4 y diagramas de clases y de base de datos. | https://structurizr.com · https://mermaid.js.org |
| Software Development | IntelliJ IDEA | Desarrollo del RESTful API en Java 21 y Spring Boot 3.5. | https://www.jetbrains.com/idea/download |
| Software Development | Visual Studio Code | Landing Page, Web Application (Angular 20), Edge API (Python) y firmware. | https://code.visualstudio.com/download |
| Software Development | JDK 21 (Eclipse Temurin) y Apache Maven 3.9 | Compilación, pruebas y empaquetado del backend. | https://adoptium.net · https://maven.apache.org/download.cgi |
| Software Development | Node.js 20 LTS, npm y Angular CLI 20 | Compilación y ejecución de la Web Application. | https://nodejs.org · `npm install -g @angular/cli` |
| Software Development | Python 3.9 o superior | Ejecución del Edge API (Flask, Peewee ORM, SQLite). | https://www.python.org/downloads |
| Software Development | PlatformIO IDE | Compilación y carga del firmware C++ del ESP32 y ESP32-S3. | https://platformio.org/install/ide?install=vscode |
| Software Development | Wokwi | Simulación del circuito del nodo de sector. | https://wokwi.com |
| Software Development | Docker Desktop | PostgreSQL 16 local con Docker Compose. | https://www.docker.com/products/docker-desktop |
| Software Development | pgAdmin | Consulta y administración de la base de datos PostgreSQL. | https://www.pgadmin.org/download |
| Software Testing | JUnit 5, Mockito, Spring Boot Test y H2 | Pruebas unitarias y de integración del backend. | Dependencias de Maven del proyecto |
| Software Testing | Cucumber JVM | Pruebas de aceptación BDD del backend con archivos .feature. | https://cucumber.io/docs/installation/java |
| Software Testing | pytest y pytest-bdd | Pruebas unitarias, de integración y BDD del Edge API. | https://pypi.org/project/pytest-bdd |
| Software Testing | Postman | Pruebas manuales de los endpoints con la colección del repositorio. | https://www.postman.com/downloads |
| Software Deployment | GitHub Pages | Publicación del Landing Page. | https://pages.github.com |
| Software Deployment | Vercel | Publicación de la Web Application. | https://vercel.com |
| Software Deployment | Render | Contenedor Docker del RESTful API y PostgreSQL gestionado. | https://render.com |
| Software Documentation | Swagger UI (springdoc-openapi) | Documentación OpenAPI del RESTful API. | https://agroleak-backend.onrender.com/swagger-ui/index.html |
| Software Documentation | GitHub (Markdown) | Informe del proyecto y README de cada repositorio. | https://github.com/upc-pre-202620-AgroLeak-Final-Project/Project-report |
| Software Documentation | Microsoft Stream / Clipchamp y YouTube | Videos de entrevistas, navegación del producto y About-the-Product. | https://www.microsoft.com/microsoft-365/microsoft-stream · https://www.youtube.com |

### 6.1.2. Source Code Management

El equipo usa Git y GitHub para controlar las versiones de todos los productos. Cada producto tiene su propio repositorio dentro de la organización `upc-pre-202620-AgroLeak-Final-Project`:

| Producto | Repositorio |
|---|---|
| Landing Page | https://github.com/upc-pre-202620-AgroLeak-Final-Project/Landing-page-AgroLeak |
| Web Services (RESTful API, con pruebas unitarias, de integración y de aceptación) | https://github.com/upc-pre-202620-AgroLeak-Final-Project/AgroLeak-backend |
| Frontend Web Application | https://github.com/upc-pre-202620-AgroLeak-Final-Project/AgroLeak-webapp |
| Edge API (con sus pruebas) | https://github.com/upc-pre-202620-AgroLeak-Final-Project/AgroLeak-edge-api |
| Embedded Application (firmware del nodo de sector) | https://github.com/upc-pre-202620-AgroLeak-Final-Project/Embedded-system-AgroLeak |
| Informe del proyecto | https://github.com/upc-pre-202620-AgroLeak-Final-Project/Project-report |

**GitFlow.** El flujo de trabajo sigue el modelo *A successful Git branching model* de Vincent Driessen:

| Rama | Propósito | Se crea desde | Se fusiona en | Convención de nombre |
|---|---|---|---|---|
| `main` | Código en producción; cada fusión corresponde a un release etiquetado. | — | — | `main` |
| `develop` | Integración de las funcionalidades terminadas del Sprint. | `main` | `release/*` | `develop` |
| Feature | Una rama por User Story o Technical Story. | `develop` | `develop`, mediante Pull Request revisado por otro integrante | `feature/<id>-<descripcion-en-kebab-case>`, por ejemplo `feature/us20-remote-valve-command` |
| Release | Preparación de la versión que se entrega al cierre del Sprint. | `develop` | `main` y `develop` | `release/<version>`, por ejemplo `release/1.0.0` |
| Hotfix | Corrección urgente de un error en producción. | `main` | `main` y `develop` | `hotfix/<version>`, por ejemplo `hotfix/1.0.1` |

En el informe se usa una rama `feature/chapter-<n>` por capítulo, que se integra a `main` mediante Pull Request. En los repositorios de código, los Sprints 1 y 2 se trabajaron directamente sobre `main`; desde el Sprint 3 se aplica el flujo completo, con `develop`, feature branches y releases etiquetados.

**Semantic Versioning 2.0.0.** Los releases se nombran `MAJOR.MINOR.PATCH`: MAJOR cambia cuando un contrato público deja de ser compatible (por ejemplo, un endpoint), MINOR cuando se agrega una funcionalidad compatible y PATCH cuando se corrige un error. Cada release se marca con un tag `v<version>` en `main`:

| Sprint | Landing Page | RESTful API | Web Application | Edge API | Firmware |
|---|---|---|---|---|---|
| Sprint 1 | v0.1.0 | v0.1.0 | v0.1.0 | v0.1.0 | — |
| Sprint 2 | v0.2.0 | v0.2.0 | v0.2.0 | v0.1.0 | — |
| Sprint 3 | v1.0.0 | v1.0.0 | v1.0.0 | v1.0.0 | v1.0.0 |

**Conventional Commits.** Los mensajes siguen el formato `<tipo>(<alcance opcional>): <descripción>`, en inglés y en modo imperativo. Los tipos usados son `feat`, `fix`, `docs`, `test`, `refactor`, `build`, `chore` y `ci`; el alcance es el bounded context afectado, por ejemplo `feat(irrigation): add valve operation modes`. Un cambio incompatible agrega `!` después del tipo y el pie `BREAKING CHANGE:`.

### 6.1.3. Source Code Style Guide & Conventions

En todos los lenguajes, los nombres de clases, métodos, variables, archivos, endpoints y tablas se escriben en inglés. Los textos que ve el usuario se escriben en español y en inglés mediante el sistema de idiomas de cada aplicación.

| Lenguaje | Guía adoptada | Convenciones principales en AgroLeak |
|---|---|---|
| HTML | Google HTML/CSS Style Guide · W3Schools HTML Style Guide | Etiquetas en minúsculas, elementos semánticos (`header`, `main`, `section`, `footer`), un solo `h1` por página, atributo `alt` en todas las imágenes, sangría de 2 espacios. |
| CSS | Google HTML/CSS Style Guide | Clases en kebab-case, variables CSS para los tokens del Design System, estilos *mobile-first*. |
| JavaScript | Google JavaScript Style Guide | `const` y `let` en lugar de `var`, funciones en camelCase, sin variables globales fuera del módulo de idiomas. |
| TypeScript y Angular | Google TypeScript Style Guide · Angular coding style guide | Componentes *standalone*, un componente por archivo, nombres `feature-name.component.ts`, servicios con sufijo `Service`, carpetas por bounded context (`domain`, `application`, `infrastructure`, `presentation`). |
| Java y Spring Boot | Google Java Style Guide · Spring Boot Features | Clases en PascalCase, métodos y atributos en camelCase, constantes en UPPER_SNAKE_CASE, paquetes `pe.edu.upc.agroleak.<context>.<layer>`, DTOs como `record`, inyección por constructor, configuración externa con `application-<profile>.yml`. |
| Python | PEP 8 | Módulos y funciones en snake_case, clases en PascalCase, anotaciones de tipo y capas `domain`, `application`, `infrastructure` e `interfaces`. |
| C++ (Arduino) | Google C++ Style Guide | Clases en PascalCase (`SectorNode`, `FlowSensor`), métodos en camelCase, constantes en `kPascalCase` o `UPPER_SNAKE_CASE`, pines y credenciales en `config.h`, que no se sube al repositorio. |
| Gherkin | Gherkin Conventions for Readable Specifications | Un `Feature` por capacidad, escenarios escritos desde el usuario, un `Given/When/Then` por comportamiento, pasos en tercera persona y en inglés, y la User Story relacionada en un comentario. |
| SQL | Convenciones de Flyway | Tablas y columnas en snake_case y en plural; migraciones `V<n>__<description>.sql` que nunca se modifican después de aplicarse. |

### 6.1.4. Software Deployment Configuration

A continuación se describen los pasos para desplegar cada producto a partir de su repositorio.

**Landing Page (GitHub Pages)**

1. En el repositorio `Landing-page-AgroLeak`, abrir *Settings › Pages*.
2. En *Build and deployment*, elegir *Deploy from a branch*, la rama `main` y la carpeta `/ (root)`.
3. Cada fusión en `main` publica una nueva versión en https://upc-pre-202620-agroleak-final-project.github.io/Landing-page-AgroLeak/.

**RESTful API (Render, contenedor Docker)**

1. Crear en Render una base de datos *PostgreSQL* y copiar su URL interna de conexión.
2. Crear un *Web Service* conectado al repositorio `AgroLeak-backend`, rama `main`, con entorno *Docker*. El `Dockerfile` compila con Maven 3.9 y Java 21 y ejecuta el `.jar` sobre `eclipse-temurin:21-jre`.
3. Configurar las variables de entorno: `SPRING_PROFILES_ACTIVE=prod`, `DB_URL` (`jdbc:postgresql://…?sslmode=require`), `DB_USERNAME`, `DB_PASSWORD`, `JWT_SECRET` (32 caracteres o más), `CORS_ALLOWED_ORIGINS=https://agro-leak-webapp.vercel.app` y, para la demostración, `PRESENTATION_DATA_ENABLED=true`.
4. Render expone el puerto mediante la variable `PORT`. Al arrancar, Flyway aplica las migraciones pendientes.
5. Comprobar el servicio en https://agroleak-backend.onrender.com/actuator/health y la documentación en https://agroleak-backend.onrender.com/swagger-ui/index.html.

**Web Application (Vercel)**

1. Importar el repositorio `AgroLeak-webapp` en Vercel con el *framework preset* Angular.
2. Configurar el comando de compilación `npm run build:prod` y el directorio de salida `dist/agroleak-web/browser`.
3. La URL del API se define en `src/environments/environment.production.ts` (`https://agroleak-backend.onrender.com/api/v1`).
4. Cada fusión en `main` genera un despliegue de producción en https://agro-leak-webapp.vercel.app.

**Edge API (computadora Edge en la red del fundo)**

1. Clonar `AgroLeak-edge-api` en la laptop o Raspberry Pi que estará en la misma red WiFi que los nodos.
2. Crear el entorno virtual e instalar dependencias: `python -m venv .venv` y `pip install -r requirements.txt`.
3. Copiar `.env.example` a `.env` y completar `CLOUD_API_URL`, `CLOUD_EMAIL`, `CLOUD_PASSWORD`, `GATEWAY_DEVICE_ID` y `GATEWAY_API_KEY`.
4. Ejecutar `python app.py` y comprobar `http://<ip-de-la-computadora>:5000/api/v1/health`.

**Embedded Application (firmware del ESP32)**

1. Clonar `Embedded-system-AgroLeak` y abrirlo en VS Code con PlatformIO.
2. Copiar `include/config.example.h` a `include/config.h` y completar la red WiFi, la URL del Edge API, el UUID del dispositivo y su API key.
3. Conectar la placa por USB y ejecutar `pio run -e esp32dev -t upload` (ESP32 DevKit) o `pio run -e esp32s3 -t upload` (ESP32-S3).
4. Abrir el monitor serial a 115200 baudios y usar el comando `s` para ver el estado del nodo.

**Deployment Diagram (C4 Model)**

<img src="../assets/cap6/c4-deployment-diagram.png" alt="C4 Deployment Diagram de AgroLeak" width="100%">

## 6.2. Landing Page, Services & Applications Implementation

En esta sección se registra, por cada Sprint, la planificación, el trabajo realizado y sus evidencias de implementación, pruebas, ejecución, documentación, despliegue y colaboración.

### 6.2.1. Sprint 1

#### 6.2.1.1. Sprint Planning 1

El Sprint 1 inició el desarrollo de los productos: la primera versión del Landing Page, la identidad y el acceso de los usuarios en el RESTful API, la primera versión de la Web Application y la recepción de telemetría en el Edge API.

| Sprint # | Sprint 1 |
|---|---|
| **Sprint Planning Background** | |
| Date | 2026-09-21 |
| Prepared By | Dueñas Canales, Leonardo |
| Attendees (to planning meeting) | Flores Manrique, Sebastian / Meza Tataje, David / Dueñas Canales, Leonardo / Palacios Jauregui, Kalid / Ramos Calagua, Sebastian |
| Sprint 0 Review Summary | No aplica: es el primer Sprint de implementación. En el AV1 se entregaron la investigación, la especificación de requisitos y el diseño de la solución. |
| Sprint 0 Retrospective Summary | No aplica. El equipo acordó trabajar con feature branches, revisar cada Pull Request y registrar el avance diario en Trello. |
| **Sprint Goal & User Stories** | |
| Sprint 1 Goal | **Nuestro foco está en** presentar AgroLeak a los productores y jefes de operaciones mediante un Landing Page publicado, y en permitirles crear una cuenta e iniciar sesión en una primera versión de la Web Application, mientras el Edge API empieza a recibir la telemetría del nodo de sector. **Creemos que entrega** una forma clara de conocer la propuesta y pedir una demostración a los visitantes, y una base segura de acceso y de datos de campo al equipo de desarrollo. **Esto se confirmará cuando** un visitante pueda recorrer el Landing Page desde su celular y enviar una solicitud de demostración, un usuario pueda registrarse e iniciar sesión en la Web Application desplegada, y el Edge API almacene las muestras de un nodo autenticado. |
| Sprint 1 Velocity | 25 |
| Sum of Story Points | 24 |

#### 6.2.1.2. Aspect Leaders and Collaborators

Los aspectos del Sprint 1 son el Landing Page, la identidad y el acceso (IAM) en el RESTful API, la base de la Web Application, la telemetría en el Edge API y la configuración de repositorios y despliegue.

| Team Member (Last Name, First Name) | GitHub Username | Landing Page | IAM (Web Services) | Web Application | Edge Telemetry | SCM & Deployment |
|---|---|---|---|---|---|---|
| Flores Manrique, Sebastian | Sebas2999 | L | — | L | — | C |
| Meza Tataje, David | de1v11 | C | — | — | — | L |
| Dueñas Canales, Leonardo | Insonnio | — | L | — | L | — |
| Palacios Jauregui, Kalid | KalidPalaci0s | C | C | C | — | C |
| Ramos Calagua, Sebastian | DazzliBoy | — | C | — | C | C |

#### 6.2.1.3. Sprint Backlog 1

El objetivo del Sprint 1 es publicar el Landing Page y construir la base de acceso, datos y telemetría sobre la que se apoyan los Sprints siguientes. El tablero del Sprint se gestiona en Trello: https://trello.com/b/YZ4ITOUN/agroleak-product-backlog


| Sprint # | Sprint 1 | | | | | | |
|---|---|---|---|---|---|---|---|
| **Story Id** | **Story Title** | **Task Id** | **Task Title** | **Task Description** | **Estimation (Hours)** | **Assigned To** | **Status** |
| US01 | Conocer la propuesta de valor | T1.01 | Maquetar el hero y la sección Solución | Estructura semántica HTML, estilos con los tokens de marca y textos de la propuesta de valor. | 4 | Flores Manrique, Sebastian | Done |
| US01 | Conocer la propuesta de valor | T1.02 | Adaptar el Landing Page a móviles | Grillas responsive desde 360 px y prueba en smartphone sin desplazamiento horizontal. | 3 | Flores Manrique, Sebastian | Done |
| US02 | Revisar cómo funciona la solución | T1.03 | Sección Cómo funciona y Kit | Pasos sensar, validar, actuar y trazar, y componentes del kit de campo. | 3 | Flores Manrique, Sebastian | Done |
| US03 | Consultar planes y precios | T1.04 | Sección Precios | Tarjeta del kit y planes Esencial, Productor y Fundo con el plan recomendado destacado. | 3 | Palacios Jauregui, Kalid | Done |
| US04 | Conocer los modos de operación seguros | T1.05 | Sección Seguridad | Descripción de los modos de operación y del control humano sobre la válvula. | 2 | Palacios Jauregui, Kalid | Done |
| US05 | Solicitar una demostración | T1.06 | Formulario de demostración | Campos de contacto y de cultivo con validación y mensaje de confirmación. | 3 | Flores Manrique, Sebastian | Done |
| US05 | Solicitar una demostración | T1.07 | Publicar el Landing Page | Configuración de GitHub Pages desde la rama main del repositorio del Landing Page. | 1 | Meza Tataje, David | Done |
| US08 | Registrar una cuenta | T1.08 | Endpoint de registro | POST /api/v1/iam/auth/register con validación y contraseña cifrada con BCrypt. | 3 | Dueñas Canales, Leonardo | Done |
| US08 | Registrar una cuenta | T1.09 | Vista de registro | Formulario de registro en Angular con mensajes de error por campo. | 3 | Flores Manrique, Sebastian | Done |
| US09 | Iniciar sesión | T1.10 | Endpoints de inicio de sesión y perfil | POST /api/v1/iam/auth/login y GET /api/v1/iam/users/me. | 3 | Dueñas Canales, Leonardo | Done |
| US09 | Iniciar sesión | T1.11 | Vista de inicio de sesión y guard | Formulario de login, almacenamiento del token y protección de rutas. | 4 | Flores Manrique, Sebastian | Done |
| TS08 | Autenticar usuarios con JWT | T1.12 | JwtService y Resource Server | Emisión y validación de tokens firmados; rechazo de tokens vencidos o mal firmados. | 4 | Palacios Jauregui, Kalid | Done |
| TS08 | Autenticar usuarios con JWT | T1.13 | Pruebas del contexto IAM | Pruebas unitarias de User y JwtService, de persistencia y escenarios BDD de autenticación. | 4 | Ramos Calagua, Sebastian | Done |
| TS01 | Recibir telemetría en el Edge API | T1.14 | Estructura del Edge API | Proyecto Flask + Peewee + SQLite organizado por bounded contexts. | 4 | Dueñas Canales, Leonardo | Done |
| TS01 | Recibir telemetría en el Edge API | T1.15 | Endpoint de telemetría | POST /api/v1/monitoring/telemetry con autenticación por X-Device-Id y X-API-Key. | 4 | Dueñas Canales, Leonardo | Done |
| TS01 | Recibir telemetría en el Edge API | T1.16 | Pruebas de telemetría | Pruebas con pytest de credenciales, validación y almacenamiento. | 2 | Ramos Calagua, Sebastian | Done |
| — | Tareas técnicas del Sprint | T1.17 | Organización y repositorios | Organización en GitHub, repositorios por producto y convenciones de ramas. | 2 | Meza Tataje, David | Done |
| — | Tareas técnicas del Sprint | T1.18 | Base de datos y migraciones | PostgreSQL local con Docker Compose y migraciones Flyway. | 3 | Ramos Calagua, Sebastian | Done |
| — | Tareas técnicas del Sprint | T1.19 | Despliegue inicial | Backend en Render y Web Application en Vercel con variables de entorno. | 4 | Meza Tataje, David | Done |
| — | Tareas técnicas del Sprint | T1.20 | Documentación OpenAPI | springdoc-openapi con Swagger UI y esquema de seguridad Bearer. | 2 | Palacios Jauregui, Kalid | Done |

#### 6.2.1.4. Development Evidence for Sprint Review

En el Sprint 1 se implementaron las secciones del Landing Page con su formulario de demostración; el proyecto Spring Boot del RESTful API con la configuración común, el manejo de errores y el bounded context IAM con JWT; la base de la Web Application en Angular, y el primer endpoint de telemetría del Edge API.

| Repository | Branch | Commit Id | Commit Message | Commit Message Body | Committed on (Date) |
|---|---|---|---|---|---|
| upc-pre-202620-AgroLeak-Final-Project/Landing-page-AgroLeak | main | 73ef505 | Upload AgroLeak landing page | — | 18/09/2026 |
| upc-pre-202620-AgroLeak-Final-Project/Landing-page-AgroLeak | main | 0548699 | Upload AgroLeak landing page | — | 18/09/2026 |
| upc-pre-202620-AgroLeak-Final-Project/Landing-page-AgroLeak | main | 61351a5 | Add files via upload | — | 06/10/2026 |
| upc-pre-202620-AgroLeak-Final-Project/Landing-page-AgroLeak | main | a514a05 | Add files via upload | — | 06/10/2026 |
| upc-pre-202620-AgroLeak-Final-Project/Landing-page-AgroLeak | main | 336ab2c | Add files via upload | — | 06/10/2026 |
| upc-pre-202620-AgroLeak-Final-Project/AgroLeak-backend | main | d256767 | chore: initialize AgroLeak Spring Boot backend | — | 06/10/2026 |
| upc-pre-202620-AgroLeak-Final-Project/AgroLeak-backend | main | 3fc9a2a | feat: add common configuration and exception handling | — | 06/10/2026 |
| upc-pre-202620-AgroLeak-Final-Project/AgroLeak-backend | main | 1d32860 | feat: agregar dominio IAM y persistencia de usuarios | — | 07/10/2026 |
| upc-pre-202620-AgroLeak-Final-Project/AgroLeak-backend | main | 86c68aa | chore: add PostgreSQL Docker environment | — | 07/10/2026 |
| upc-pre-202620-AgroLeak-Final-Project/AgroLeak-backend | main | 1630c87 | docs: add API documentation and project roadmap | — | 07/10/2026 |
| upc-pre-202620-AgroLeak-Final-Project/AgroLeak-webapp | main | 9352c5d | build: pin dependency versions so the project installs reproducibly | — | 07/10/2026 |
| upc-pre-202620-AgroLeak-Final-Project/AgroLeak-webapp | main | 4ca9caf | build: add package-lock.json | — | 07/10/2026 |

#### 6.2.1.5. Testing Suite Evidence for Sprint Review

Las pruebas del Sprint 1 cubren el bounded context IAM del RESTful API y la recepción de telemetría del Edge API. Se ejecutan con `mvn test` en el backend y con `python -m pytest` en el Edge API.

| Tipo | Clase o archivo | Comportamiento verificado | User Story |
|---|---|---|---|
| Unit | `iam/domain/model/UserTest` | Rechaza nombres, correos y contraseñas inválidos al crear un usuario. | US08 |
| Unit | `iam/infrastructure/security/JwtServiceTest` | Rechaza tokens vencidos o mal firmados y secretos débiles. | TS08 |
| Integration | `iam/infrastructure/persistence/UserPersistenceIntegrationTest` | Persiste usuarios, impide correos duplicados y guarda el rol como texto. | US08 |
| Integration | `iam/infrastructure/IamCompatibilityIntegrationTest` | Mantiene las rutas OpenAPI y protege los endpoints con JWT. | TS08 |
| Integration | `iam/presentation/rest/IamFarmIntegrationTest` (registro e inicio de sesión) | Registro con contraseña cifrada, inicio de sesión con JWT y rechazo de credenciales incorrectas. | US08, US09 |
| Acceptance (BDD) | `features/iam_authentication.feature` | Escenarios de inicio de sesión, credenciales incorrectas y correo duplicado. | US09, TS08 |
| Integration (Edge) | `tests/test_api.py` (telemetría) | Credenciales del dispositivo, validación y almacenamiento de muestras. | TS01 |

Archivo `src/test/resources/features/iam_authentication.feature` del RESTful API:

```gherkin
Feature: Sign in to AgroLeak
  As a technified grower
  I want to create an account and sign in with my email and password
  So that only I can see and operate my farm

  # Related stories: US09 (Sign in), TS08 (Authenticate users with JWT)

  Scenario: A registered grower signs in and receives a token
    Given a grower registered with email "vega@fundosantarosa.pe" and password "Secret123!"
    When the grower signs in with email "vega@fundosantarosa.pe" and password "Secret123!"
    Then the response status is 200
    And the response contains a "Bearer" access token
    And the profile of the signed-in user has the role "FARMER"

  Scenario: Wrong credentials are rejected
    Given a grower registered with email "vega@fundosantarosa.pe" and password "Secret123!"
    When the grower signs in with email "vega@fundosantarosa.pe" and password "Wrong123!"
    Then the response status is 401

  Scenario: An email can only be registered once
    Given a grower registered with email "vega@fundosantarosa.pe" and password "Secret123!"
    When another person registers with email "VEGA@fundosantarosa.pe"
    Then the response status is 409
```



#### 6.2.1.6. Execution Evidence for Sprint Review

Al cierre del Sprint 1, el Landing Page está publicado con su propuesta de valor, el funcionamiento, el kit, los precios, los modos de operación y el formulario de demostración. La Web Application permite registrarse e iniciar sesión con el RESTful API desplegado.

<img src="https://i.postimg.cc/44Vxx41k/image.png" alt="Landing Page publicado" width="100%">

<img src="https://i.postimg.cc/vTkrhYcd/image.png" alt="Web Application del Sprint 1" width="100%">


#### 6.2.1.7. Services Documentation Evidence for Sprint Review

En el Sprint 1 se documentaron con OpenAPI los endpoints de identidad y acceso. La documentación se genera con springdoc-openapi y se publica en Swagger UI junto con el servicio desplegado: https://agroleak-backend.onrender.com/swagger-ui/index.html. Los endpoints protegidos usan el esquema `Bearer` (JWT).

| Endpoint | Acción | Verbo | Sintaxis de llamada | Parámetros | Ejemplo de response | Documentación |
|---|---|---|---|---|---|---|
| Registro | Crea una cuenta con rol `FARMER`. | POST | `/api/v1/iam/auth/register` | Body: `firstName`, `lastName`, `email`, `password` (8 a 72 caracteres) | `201` `{"id":"6f1c…","firstName":"Miguel","lastName":"Vega","email":"vega@fundosantarosa.pe","role":"FARMER"}`. `409` si el correo ya existe; `400` con `validationErrors` si un campo es inválido. | [Swagger](https://agroleak-backend.onrender.com/swagger-ui/index.html#/IAM%20Authentication) |
| Inicio de sesión | Valida las credenciales y emite un JWT. | POST | `/api/v1/iam/auth/login` | Body: `email`, `password` | `200` `{"accessToken":"eyJhbGciOi…","tokenType":"Bearer","user":{…}}`. `401` si las credenciales son incorrectas. | [Swagger](https://agroleak-backend.onrender.com/swagger-ui/index.html#/IAM%20Authentication) |
| Perfil | Devuelve el usuario autenticado. | GET | `/api/v1/iam/users/me` | Header `Authorization: Bearer <token>` | `200` con el mismo objeto `user`; `401` si el token es inválido o venció. | [Swagger](https://agroleak-backend.onrender.com/swagger-ui/index.html#/IAM%20Users) |
| Telemetría (Edge API) | Recibe una muestra del nodo y responde con la evaluación. | POST | `http://<edge>:5000/api/v1/monitoring/telemetry` | Headers `X-Device-Id`, `X-API-Key`; body `flowIn`, `flowOut`, `soilMoisture`, `valveState` | `201` `{"leakSuspected":false,"leakPersistent":false,"lossPercent":1.4,"command":null,"settings":{"mode":"MANUAL",…}}` | README del Edge API |

Interacción con la documentación usando datos de muestra: registro de un usuario y ejecución de `POST /api/v1/iam/auth/login` desde Swagger UI.

<img src="https://i.postimg.cc/7P3qysqF/Whats-App-Image-2026-10-08-at-7-52-07-PM.jpg" alt="Swagger UI del RESTful API" width="100%">

Commits relacionados con la documentación del Sprint 1: `1630c87` (`docs: add API documentation and project roadmap`) en https://github.com/upc-pre-202620-AgroLeak-Final-Project/AgroLeak-backend.

#### 6.2.1.8. Software Deployment Evidence for Sprint Review

En el Sprint 1 se crearon las cuentas y los recursos de despliegue:

1. **GitHub Pages:** se activó Pages en el repositorio del Landing Page sobre la rama `main`.
2. **Render:** se creó la base de datos PostgreSQL y el Web Service del RESTful API, con las variables `DB_URL`, `DB_USERNAME`, `DB_PASSWORD` y `JWT_SECRET`.
3. **Vercel:** se importó el repositorio de la Web Application y se configuró la compilación de producción.

<img src="https://i.postimg.cc/52xqfNZf/web-despliegue-vercel.jpg" alt="Despliegue de la Web Application en Vercel" width="100%">

<img src="https://i.postimg.cc/HkB0n1gm/back-despliegue-render.jpg" alt="Despliegue del RESTful API en Render" width="100%">

<img src="https://i.postimg.cc/5tyBFK4T/despliegue-postgre.jpg" alt="Base de datos PostgreSQL en la nube" width="100%">

#### 6.2.1.9. Team Collaboration Insights during Sprint

En el Sprint 1 el trabajo se dividió por producto: Sebastian Flores lideró el Landing Page y las vistas de acceso; Leonardo Dueñas, el contexto IAM y la telemetría del Edge; Sebastian Ramos, la base de datos y las pruebas; David Meza, los repositorios y el despliegue; y Kalid Palacios, la integración del backend y la documentación OpenAPI. Los analíticos de GitHub muestran que los commits de código de este Sprint se concentraron en la cuenta de Kalid Palacios, mientras que el informe recibió aportes de todos los integrantes mediante feature branches y Pull Requests.


### 6.2.2. Sprint 2

#### 6.2.2.1. Sprint Planning 2

El Sprint 2 construyó el núcleo operativo de AgroLeak: la estructura del fundo, el registro y la asignación de dispositivos, el monitoreo del riego, la detección de anomalías de caudal y la atención de alertas, además de una nueva versión del Landing Page.

| Sprint # | Sprint 2 |
|---|---|
| **Sprint Planning Background** | |
| Date | 2026-10-12 |
| Prepared By | Dueñas Canales, Leonardo |
| Attendees (to planning meeting) | Flores Manrique, Sebastian / Meza Tataje, David / Dueñas Canales, Leonardo / Palacios Jauregui, Kalid / Ramos Calagua, Sebastian |
| Sprint 1 Review Summary | Se publicaron el Landing Page, el RESTful API con IAM y JWT, y la primera versión de la Web Application. El Edge API recibe telemetría autenticada. Para el Sprint 2 se priorizó la versión en inglés del Landing Page y un acceso directo a la Web Application. |
| Sprint 1 Retrospective Summary | Acierto: el despliegue temprano en Render y Vercel permitió probar la integración desde el inicio. Por mejorar: los commits de código se concentraron en un integrante y varios mensajes no siguieron Conventional Commits; se acordó revisar los mensajes en cada Pull Request. |
| **Sprint Goal & User Stories** | |
| Sprint 2 Goal | **Nuestro foco está en** que el productor registre su fundo, parcelas y sectores, conecte sus dispositivos y vea en la Web Application el caudal de cada sector, con alertas cuando la salida cae por debajo de la entrada. **Creemos que entrega** información oportuna sobre fugas a los productores tecnificados y a los jefes de operaciones, sin depender de recorridos físicos. **Esto se confirmará cuando** un usuario registre su jerarquía y un dispositivo en menos de cinco minutos, una diferencia de caudal mayor al 20 % genere una alerta visible en la Web Application y el usuario pueda reconocerla y resolverla dejando registro de quién la atendió. |
| Sprint 2 Velocity | 55 |
| Sum of Story Points | 53 |

#### 6.2.2.2. Aspect Leaders and Collaborators

Los aspectos del Sprint 2 son la gestión del fundo (Farm Management), los dispositivos, el monitoreo y la detección de anomalías, las alertas, la nueva versión del Landing Page y de la Web Application, y la validación con usuarios.

| Team Member (Last Name, First Name) | GitHub Username | Farm Management | Devices | Monitoring & Detection | Alerts | Landing Page & Web Application | Validation |
|---|---|---|---|---|---|---|---|
| Flores Manrique, Sebastian | Sebas2999 | C | C | C | C | L | C |
| Meza Tataje, David | de1v11 | — | — | — | — | C | C |
| Dueñas Canales, Leonardo | Insonnio | L | — | L | L | — | — |
| Palacios Jauregui, Kalid | KalidPalaci0s | C | L | C | C | C | L |
| Ramos Calagua, Sebastian | DazzliBoy | C | C | C | — | — | C |

#### 6.2.2.3. Sprint Backlog 2

El objetivo del Sprint 2 es que el productor pueda configurar su fundo y sus dispositivos y reciba alertas de anomalías de caudal desde la Web Application. Tablero en Trello: https://trello.com/b/YZ4ITOUN/agroleak-product-backlog


| Sprint # | Sprint 2 | | | | | | |
|---|---|---|---|---|---|---|---|
| **Story Id** | **Story Title** | **Task Id** | **Task Title** | **Task Description** | **Estimation (Hours)** | **Assigned To** | **Status** |
| US06 | Cambiar el idioma del sitio | T2.01 | Selector de idioma | Traducción ES/EN del Landing Page con preferencia guardada en el navegador. | 3 | Flores Manrique, Sebastian | Done |
| US07 | Acceder a la aplicación web | T2.02 | Botón Comenzar | Enlace del Landing Page al inicio de sesión de la Web Application. | 1 | Flores Manrique, Sebastian | Done |
| US12 | Registrar un fundo y sus parcelas | T2.03 | Agregados Farm y Field | Dominio, repositorios JPA y endpoints REST de fundos y parcelas. | 5 | Dueñas Canales, Leonardo | Done |
| US12 | Registrar un fundo y sus parcelas | T2.04 | Vista Fundos | Listado, creación y edición de fundos y parcelas en Angular. | 4 | Flores Manrique, Sebastian | Done |
| US13 | Registrar sectores de riego y cultivos | T2.05 | Sectores y cultivos | Endpoints REST de sectores y cultivos con validación de áreas. | 4 | Dueñas Canales, Leonardo | Done |
| US13 | Registrar sectores de riego y cultivos | T2.06 | Gestión de la estructura | Gestión de sectores y cultivos desde la vista Fundos. | 3 | Flores Manrique, Sebastian | Done |
| TS09 | Gestionar fundos, parcelas, sectores y cultivos | T2.07 | Reglas de propiedad | Un usuario solo lee y modifica su propia jerarquía (403 en recursos ajenos). | 3 | Palacios Jauregui, Kalid | Done |
| TS09 | Gestionar fundos, parcelas, sectores y cultivos | T2.08 | Migración de la jerarquía | Migración Flyway de las tablas de fundo, parcela, sector y cultivo. | 2 | Ramos Calagua, Sebastian | Done |
| US15 | Configurar un sector de riego | T2.09 | Estado del sector | Estado del sector y validaciones de área y pertenencia. | 2 | Dueñas Canales, Leonardo | Done |
| US14 | Registrar un dispositivo IoT | T2.10 | Registro de dispositivos | POST /api/v1/devices con tipo, batería y versión de firmware. | 3 | Palacios Jauregui, Kalid | Done |
| US14 | Registrar un dispositivo IoT | T2.11 | Vista Dispositivos | Tabla de dispositivos con estado y formulario de registro. | 3 | Flores Manrique, Sebastian | Done |
| TS10 | Registrar dispositivos y asignarlos a sectores | T2.12 | Asignación a sectores | PATCH /api/v1/devices/{id}/sector y pruebas de acceso entre usuarios. | 3 | Ramos Calagua, Sebastian | Done |
| US17 | Consultar el estado actual de un sector de riego | T2.13 | Consultas de monitoreo | Últimas lecturas, lecturas por tipo y resumen por dispositivo. | 3 | Palacios Jauregui, Kalid | Done |
| US17 | Consultar el estado actual de un sector de riego | T2.14 | Vista Monitoreo | Indicadores, gráfico de telemetría e historial con filtros. | 5 | Flores Manrique, Sebastian | Done |
| TS11 | Registrar las lecturas de los sensores | T2.15 | Registro de lecturas | POST /api/v1/monitoring/readings con validación de unidad y rango. | 3 | Dueñas Canales, Leonardo | Done |
| TS11 | Registrar las lecturas de los sensores | T2.16 | Pruebas de lecturas | Prueba de integración que genera una alerta tras lecturas inconsistentes. | 2 | Ramos Calagua, Sebastian | Done |
| US18 | Detectar una anomalía persistente de caudal | T2.17 | Motor de detección | Reglas de fuga, obstrucción y presión fuera de rango con ventana de pares. | 6 | Dueñas Canales, Leonardo | Done |
| US18 | Detectar una anomalía persistente de caudal | T2.18 | Dispositivos sin conexión | Detección de dispositivos sin datos y alerta DEVICE_OFFLINE. | 3 | Palacios Jauregui, Kalid | Done |
| US18 | Detectar una anomalía persistente de caudal | T2.19 | Pruebas del motor de detección | Pruebas unitarias de DetectionEngine y FlowVolumeCalculator. | 3 | Ramos Calagua, Sebastian | Done |
| US30 | Reconocer y resolver alertas | T2.20 | Atención de alertas | PATCH acknowledge y resolve con usuario y fecha de atención. | 3 | Dueñas Canales, Leonardo | Done |
| US30 | Reconocer y resolver alertas | T2.21 | Vista Alertas | Contadores por estado, filtros y acciones de reconocer y resolver. | 4 | Flores Manrique, Sebastian | Done |
| TS13 | Consultar y atender alertas | T2.22 | Consulta de alertas | GET /api/v1/alerts con filtros y supresión de incidentes duplicados. | 3 | Palacios Jauregui, Kalid | Done |
| — | Tareas técnicas del Sprint | T2.23 | Nueva versión desplegada | Contenedor Docker del backend en Render y nueva versión de la Web Application en Vercel. | 3 | Meza Tataje, David | Done |
| — | Tareas técnicas del Sprint | T2.24 | Sesiones de validación | Guion, tareas y registro de las entrevistas de validación con ambos segmentos. | 6 | Palacios Jauregui, Kalid | Done |

#### 6.2.2.4. Development Evidence for Sprint Review

En el Sprint 2 se implementaron los bounded contexts de dispositivos, monitoreo y alertas, la reorganización del backend por bounded contexts, el motor de detección de anomalías, el contenedor Docker para Render y la Web Application completa en Angular conectada al API de producción. En el Landing Page se agregó el selector de idioma y el botón Comenzar.

| Repository | Branch | Commit Id | Commit Message | Commit Message Body | Committed on (Date) |
|---|---|---|---|---|---|
| upc-pre-202620-AgroLeak-Final-Project/Landing-page-AgroLeak | main | 29512e0 | Agrega selector de idioma espanol/ingles a la landing | — | 07/10/2026 |
| upc-pre-202620-AgroLeak-Final-Project/Landing-page-AgroLeak | main | 86dcb08 | Agrega boton Comenzar que redirige a la webapp | — | 09/10/2026 |
| upc-pre-202620-AgroLeak-Final-Project/AgroLeak-backend | main | 0360bbb | feat: implement IoT device management | — | 06/10/2026 |
| upc-pre-202620-AgroLeak-Final-Project/AgroLeak-backend | main | 914486e | feat: implement sensor telemetry ingestion | — | 06/10/2026 |
| upc-pre-202620-AgroLeak-Final-Project/AgroLeak-backend | main | dbc62d2 | feat: add anomaly detection and alert management | — | 07/10/2026 |
| upc-pre-202620-AgroLeak-Final-Project/AgroLeak-backend | main | 86a1e11 | feat: add aggregated monitoring dashboard | — | 07/10/2026 |
| upc-pre-202620-AgroLeak-Final-Project/AgroLeak-backend | main | f7c6306 | refactor: reorganize backend into DDD bounded context structure | — | 07/10/2026 |
| upc-pre-202620-AgroLeak-Final-Project/AgroLeak-backend | main | ed3ad22 | refactor: consolidar telemetría en el contexto de monitoreo | — | 07/10/2026 |
| upc-pre-202620-AgroLeak-Final-Project/AgroLeak-backend | main | f18f6ba | docs: actualizar arquitectura DDD y contexto de monitoreo | — | 07/10/2026 |
| upc-pre-202620-AgroLeak-Final-Project/AgroLeak-backend | main | 6e0113d | chore: alinear configuración local y ejemplos con los puertos 8081 y 5433 | — | 07/10/2026 |
| upc-pre-202620-AgroLeak-Final-Project/AgroLeak-backend | main | f8ce468 | feat: complete AgroLeak monitoring and production backend | — | 08/10/2026 |
| upc-pre-202620-AgroLeak-Final-Project/AgroLeak-backend | main | 175018f | chore: add Docker configuration for Render deployment | — | 08/10/2026 |
| upc-pre-202620-AgroLeak-Final-Project/AgroLeak-webapp | main | afe66cf | feat: add Angular frontend | — | 08/10/2026 |
| upc-pre-202620-AgroLeak-Final-Project/AgroLeak-webapp | main | 3ef1bdd | chore: connect production frontend to Render API | — | 08/10/2026 |

#### 6.2.2.5. Testing Suite Evidence for Sprint Review

Las pruebas del Sprint 2 verifican la jerarquía del fundo, la asignación de dispositivos, el registro de lecturas, la detección de anomalías y la atención de alertas.

| Tipo | Clase o archivo | Comportamiento verificado | User Story |
|---|---|---|---|
| Unit | `monitoring/application/DetectionEngineTest` | Detecta fuga sobre el umbral, obstrucción y presión fuera de rango; no alerta en riego normal. | US18 |
| Unit | `monitoring/domain/model/FlowVolumeCalculatorTest` | Integra el caudal en el tiempo y calcula la pérdida solo con pares de lecturas. | US18 |
| Unit | `monitoring/application/OfflineDetectionServiceTest` | Marca como sin conexión un dispositivo sin datos y evita falsas alertas. | US18 |
| Integration | `monitoring/presentation/rest/ReadingControllerIntegrationTest` | Crea una alerta de fuga después de lecturas inconsistentes. | TS11, US18 |
| Integration | `iam/presentation/rest/IamFarmIntegrationTest` (jerarquía) | Crea, consulta, actualiza y elimina la jerarquía; rechaza accesos a recursos ajenos; asigna dispositivos. | US12, US13, US15, TS09, TS10 |
| Integration | `production/BackendProductionIntegrationTest` | Historial y resumen de lecturas; reconocimiento, resolución y deduplicación de alertas. | US17, US30, TS13 |
| Acceptance (BDD) | `features/farm_hierarchy.feature` | Registro de la jerarquía y asignación del nodo al sector. | US12, US15, TS09, TS10 |
| Acceptance (BDD) | `features/leak_alerts.feature` | Alerta por pérdida de caudal, riego normal sin alertas, reconocer y resolver. | US18, US30, TS11, TS13 |

Archivo `src/test/resources/features/farm_hierarchy.feature`:

```gherkin
Feature: Register the farm structure and connect a sector node
  As a technified grower
  I want to register my farm, its plots and irrigation sectors and assign my node to a sector
  So that AgroLeak can monitor each sector separately

  # Related stories: US12 (Register a farm and its plots), US15 (Configure an irrigation sector),
  # TS09 (Manage farms, plots, sectors and crops), TS10 (Register devices and assign them to sectors)

  Background:
    Given a signed-in grower

  Scenario: The grower registers a farm, a plot and an irrigation sector
    When the grower registers the farm "Fundo Santa Rosa" with 12 hectares
    And registers the plot "Parcela Norte" with 6 hectares
    And registers the irrigation sector "Sector 2" with 1.8 hectares
    Then the response status is 201
    And the sector "Sector 2" belongs to the plot "Parcela Norte"

  Scenario: The grower assigns a gateway node to the sector
    Given the grower has a farm with an irrigation sector
    When the grower registers a "GATEWAY" device named "SN-02"
    And assigns the device to the irrigation sector
    Then the response status is 200
    And the device is linked to the irrigation sector

  Scenario: A grower cannot assign a device to another grower's sector
    Given the grower has a farm with an irrigation sector
    And another grower has a farm with an irrigation sector
    When the grower registers a "GATEWAY" device named "SN-03"
    And assigns the device to the other grower's sector
    Then the response status is 403
```

Archivo `src/test/resources/features/leak_alerts.feature`:

```gherkin
Feature: Detect flow anomalies and manage alerts
  As a farm operations manager
  I want AgroLeak to raise an alert when the outflow of a sector is well below its inflow
  So that I can acknowledge it and leave a record of how it was resolved

  # Related stories: US18 (Detect a persistent flow anomaly), US30 (Acknowledge and resolve alerts),
  # TS11 (Record sensor readings), TS13 (Query and handle alerts)

  Background:
    Given a signed-in grower
    And the grower has a gateway installed in an irrigation sector

  Scenario: A flow loss above the threshold raises a leak alert
    When the gateway reports an inflow of 25.0 L/min and an outflow of 17.0 L/min
    Then there is 1 active alert of type "LEAK" with severity "HIGH" for the gateway

  Scenario: Normal irrigation does not raise alerts
    When the gateway reports an inflow of 25.0 L/min and an outflow of 24.5 L/min
    Then there are no alerts for the gateway

  Scenario: The grower acknowledges and resolves a leak alert
    Given the gateway reported an inflow of 25.0 L/min and an outflow of 17.0 L/min
    When the grower acknowledges the leak alert
    Then the alert status is "ACKNOWLEDGED"
    When the grower resolves the leak alert
    Then the alert status is "RESOLVED"

  Scenario: A resolved alert cannot be acknowledged again
    Given the gateway reported an inflow of 25.0 L/min and an outflow of 17.0 L/min
    And the grower resolved the leak alert
    When the grower acknowledges the leak alert
    Then the response status is 409
```

Los pasos de los escenarios están en el paquete `pe.edu.upc.agroleak.acceptance` (`IamSteps`, `FarmSteps`, `MonitoringSteps`, `ValveSteps`). Usan MockMvc sobre la aplicación completa con H2 en memoria, y la clase `CucumberAcceptanceTest` ejecuta todos los `.feature` con `mvn test`.

Commits relacionados con testing en el Sprint 2:

| Repository | Branch | Commit Id | Commit Message | Commit Message Body | Committed on (Date) |
|---|---|---|---|---|---|
| upc-pre-202620-AgroLeak-Final-Project/AgroLeak-backend | main | 6e6785b | test: add backend unit and integration tests | — | 07/10/2026 |

#### 6.2.2.6. Execution Evidence for Sprint Review

Al cierre del Sprint 2, el usuario registra su fundo, parcelas, sectores y cultivos, registra sus dispositivos y los asigna a un sector, consulta las lecturas en Monitoreo y atiende las alertas de anomalías. El Landing Page está disponible en español e inglés y el botón Comenzar lleva a la Web Application.

<img src="../assets/cap6/dashboard-pricipal-mockup.jpg" alt="Dashboard de la Web Application desplegada" width="100%">

<img src="../assets/cap6/fundos-mockup.jpg" alt="Vista Fundos" width="100%">

<img src="../assets/cap6/dispositivos-mockup.jpg" alt="Vista Dispositivos IoT" width="100%">

<img src="../assets/cap6/monitoreo-mockup.jpg" alt="Vista Monitoreo" width="100%">

<img src="../assets/cap6/alertas-mockup.jpg" alt="Vista Alertas" width="100%">







#### 6.2.2.7. Services Documentation Evidence for Sprint Review

En el Sprint 2 se documentaron en OpenAPI los endpoints de la jerarquía del fundo, los dispositivos, el monitoreo y las alertas. Todos requieren `Authorization: Bearer <token>` y responden `403` cuando el recurso pertenece a otro usuario.

| Endpoint | Acción | Verbo | Sintaxis de llamada | Parámetros | Ejemplo de response | Documentación |
|---|---|---|---|---|---|---|
| Fundos | Crea, lista, consulta, actualiza y elimina fundos. | POST, GET, PUT, DELETE | `/api/v1/farms`, `/api/v1/farms/{id}` | Body: `name`, `location`, `areaHectares` | `201` `{"id":"a1…","name":"Fundo Santa Rosa","location":"Ica","areaHectares":12.0,"ownerId":"6f1c…"}` | [Swagger](https://agroleak-backend.onrender.com/swagger-ui/index.html#/Farm%20-%20Farm) |
| Parcelas | Gestiona las parcelas de un fundo. | POST, GET, PUT, DELETE | `/api/v1/farms/{farmId}/fields`, `/api/v1/fields/{id}` | Body: `name`, `areaHectares`, `description` | `201` `{"id":"b2…","farmId":"a1…","name":"Parcela Norte","areaHectares":6.0}` | [Swagger](https://agroleak-backend.onrender.com/swagger-ui/index.html#/Farm%20-%20Field) |
| Sectores de riego | Gestiona los sectores de una parcela. | POST, GET, PUT, DELETE | `/api/v1/fields/{fieldId}/sectors`, `/api/v1/sectors/{id}` | Body: `name`, `areaHectares`, `status` | `201` `{"id":"c3…","fieldId":"b2…","name":"Sector 2","areaHectares":1.8,"status":"ACTIVE"}`. `409` al eliminar un sector con dispositivos. | [Swagger](https://agroleak-backend.onrender.com/swagger-ui/index.html#/Farm%20-%20Sector) |
| Cultivos | Gestiona los cultivos de un sector. | POST, GET, PUT, DELETE | `/api/v1/sectors/{sectorId}/crops`, `/api/v1/crops/{id}` | Body: `name`, `variety`, `plantedAt`, `status` | `201` `{"id":"d4…","sectorId":"c3…","name":"Uva","variety":"Red Globe"}` | [Swagger](https://agroleak-backend.onrender.com/swagger-ui/index.html#/Farm%20-%20Crop) |
| Dispositivos | Registra, lista y consulta dispositivos. | POST, GET | `/api/v1/devices`, `/api/v1/devices/{id}` | Body: `name`, `location`, `deviceType` (`GATEWAY`, `FLOW_SENSOR`, `CAMERA`, `VALVE`…), `batteryLevel`, `firmwareVersion`, `sectorId` | `201` `{"id":"e5…","name":"SN-02","deviceType":"GATEWAY","status":"ONLINE","sectorId":"c3…"}` | [Swagger](https://agroleak-backend.onrender.com/swagger-ui/index.html#/device-controller) |
| Asignar a sector | Asigna un dispositivo a un sector propio. | PATCH | `/api/v1/devices/{id}/sector` | Body: `sectorId` | `200` con el dispositivo y su `sectorId` | [Swagger](https://agroleak-backend.onrender.com/swagger-ui/index.html#/device-controller) |
| Lecturas | Registra y consulta lecturas de sensores. | POST, GET | `/api/v1/monitoring/readings` | Body: `deviceId`, `sensorType` (`FLOW_IN`, `FLOW_OUT`, `PRESSURE`, `SOIL_MOISTURE`), `value`, `unit`, `recordedAt`. Query: `deviceId`, `sensorType`, `from`, `to`, `limit` | `201` `{"id":"f6…","deviceId":"e5…","sensorType":"FLOW_IN","value":12.4,"unit":"L/min","recordedAt":"2026-11-30T15:41:03Z"}` | [Swagger](https://agroleak-backend.onrender.com/swagger-ui/index.html#/Monitoring) |
| Estado actual | Últimas lecturas y resumen de un dispositivo. | GET | `/api/v1/monitoring/devices/{deviceId}/latest`, `/latest-by-type`, `/summary` | Path: `deviceId` | `200` `{"flowIn":{"average":12.2,"min":11.8,"max":12.6,"samples":240},…}` | [Swagger](https://agroleak-backend.onrender.com/swagger-ui/index.html#/Monitoring) |
| Alertas | Lista alertas con filtros. | GET | `/api/v1/alerts` | Query: `deviceId`, `type` (`LEAK`, `OBSTRUCTION`, `LOW_PRESSURE`, `DEVICE_OFFLINE`, `PEST_DETECTED`…), `severity`, `status` | `200` `[{"id":"g7…","type":"LEAK","severity":"HIGH","status":"ACTIVE","message":"Posible fuga: diferencia de caudal de 32.0% (entrada 25.00 / salida 17.00 L/min)","sectorId":"c3…"}]` | [Swagger](https://agroleak-backend.onrender.com/swagger-ui/index.html#/alert-controller) |
| Atender alerta | Reconoce o resuelve una alerta. | PATCH | `/api/v1/alerts/{id}/acknowledge`, `/api/v1/alerts/{id}/resolve` | Path: `id` | `200` con `status` `ACKNOWLEDGED` o `RESOLVED`, `acknowledgedBy` o `resolvedBy` y la fecha. `409` al reconocer una alerta resuelta. | [Swagger](https://agroleak-backend.onrender.com/swagger-ui/index.html#/alert-controller) |



Commits relacionados con la documentación del Sprint 2: `f18f6ba` (`docs: actualizar arquitectura DDD y contexto de monitoreo`) en https://github.com/upc-pre-202620-AgroLeak-Final-Project/AgroLeak-backend.

#### 6.2.2.8. Software Deployment Evidence for Sprint Review

En el Sprint 2 se actualizó el despliegue de todos los productos:

1. **RESTful API:** se agregó el `Dockerfile` de dos etapas (Maven 3.9 y Temurin 21) y el servicio de Render pasó a entorno Docker con el perfil `prod` y CORS restringido a la URL de Vercel.
2. **Web Application:** se configuró `environment.production.ts` con la URL del API en Render y se publicó la nueva versión en Vercel.
3. **Landing Page:** GitHub Pages publicó la versión con selector de idioma y botón Comenzar.



#### 6.2.2.9. Team Collaboration Insights during Sprint

En el Sprint 2 Leonardo Dueñas lideró los bounded contexts de fundos, monitoreo y alertas; Sebastian Flores, las vistas de la Web Application y el Landing Page; Kalid Palacios, los dispositivos y la validación con usuarios; Sebastian Ramos, las migraciones y las pruebas; y David Meza, el despliegue. En los analíticos de GitHub se ve que los commits de código siguieron concentrados en una sola cuenta. En la retrospectiva el equipo acordó que, desde el Sprint 3, cada integrante sube su trabajo desde su propia cuenta mediante feature branches y Pull Requests.


### 6.2.3. Sprint 3

#### 6.2.3.1. Sprint Planning 3

El Sprint 3 cierra el circuito de protección del sector: el nodo de sector mide el caudal y actúa sobre la válvula, el Edge API evalúa las fugas y cierra la válvula en modo automático, y la plataforma permite operar la válvula a distancia y sincroniza los registros con la nube.

| Sprint # | Sprint 3 |
|---|---|
| **Sprint Planning Background** | |
| Date | 2026-11-16 |
| Prepared By | Dueñas Canales, Leonardo |
| Attendees (to planning meeting) | Flores Manrique, Sebastian / Meza Tataje, David / Dueñas Canales, Leonardo / Palacios Jauregui, Kalid / Ramos Calagua, Sebastian |
| Sprint 2 Review Summary | La Web Application permite registrar la jerarquía del fundo y los dispositivos, ver el monitoreo y atender alertas. Para el Sprint 3 se priorizó cerrar la válvula desde la plataforma y que la protección funcione aunque falle internet, como pidió el segmento de jefes de operaciones en el Needfinding (validar la persistencia de la anomalía y autorizar la reapertura). |
| Sprint 2 Retrospective Summary | Acierto: las pruebas automatizadas detectaron errores de permisos antes del despliegue. Por mejorar: aplicar GitFlow en los repositorios de código, repartir los commits entre todos los integrantes y probar el prototipo físico antes de la semana de entrega. |
| **Sprint Goal & User Stories** | |
| Sprint 3 Goal | **Nuestro foco está en** que el productor pueda cerrar la válvula de un sector desde la plataforma y que, en modo de cierre automático, el sistema corte el agua por sí solo ante una fuga persistente, con el nodo de sector y el Edge API funcionando en campo y sincronizados con la nube. **Creemos que entrega** menos pérdida de agua y menos tiempo de reacción a los productores tecnificados y a los jefes de operaciones, y un prototipo físico verificable a los fabricantes del dispositivo. **Esto se confirmará cuando** en el prototipo una fuga simulada cierre la válvula en menos de 10 segundos sin intervención humana, un comando enviado desde la Web Application se ejecute y se confirme en el nodo, y los registros guardados sin conexión lleguen a la nube al recuperarla. |
| Sprint 3 Velocity | 60 |
| Sum of Story Points | 59 |

#### 6.2.3.2. Aspect Leaders and Collaborators

Los aspectos del Sprint 3 son el nodo de sector (Embedded Application), el Edge API, el control de válvulas en los Web Services, la vista Riego de la Web Application, la sincronización Edge–Cloud y las pruebas BDD.

| Team Member (Last Name, First Name) | GitHub Username | Sector Node (Embedded) | Edge API | Valve Control (Web Services) | Irrigation View (Web App) | Edge–Cloud Sync | BDD Testing |
|---|---|---|---|---|---|---|---|
| Flores Manrique, Sebastian | Sebas2999 | — | — | C | L | — | — |
| Meza Tataje, David | de1v11 | C | C | — | — | C | — |
| Dueñas Canales, Leonardo | Insonnio | — | L | C | — | L | C |
| Palacios Jauregui, Kalid | KalidPalaci0s | — | C | L | C | C | — |
| Ramos Calagua, Sebastian | DazzliBoy | L | C | — | — | — | L |

#### 6.2.3.3. Sprint Backlog 3

El objetivo del Sprint 3 es cerrar la válvula a distancia y de forma automática ante una fuga persistente, con el prototipo físico integrado al Edge API y a la nube. Tablero en Trello: https://trello.com/b/YZ4ITOUN/agroleak-product-backlog


| Sprint # | Sprint 3 | | | | | | |
|---|---|---|---|---|---|---|---|
| **Story Id** | **Story Title** | **Task Id** | **Task Title** | **Task Description** | **Estimation (Hours)** | **Assigned To** | **Status** |
| TS05 | Medir el caudal y la humedad en el nodo de sector | T3.01 | Sensores del nodo | FlowSensor por interrupciones (450 pulsos/L) y SoilMoistureSensor. | 5 | Ramos Calagua, Sebastian | Done |
| TS05 | Medir el caudal y la humedad en el nodo de sector | T3.02 | Montaje del prototipo | Cableado del nodo, convertidor de nivel, bomba y válvula con servo. | 6 | Ramos Calagua, Sebastian | Done |
| TS02 | Evaluar fugas persistentes en el Edge | T3.03 | LeakGuard | Regla de pérdida mayor al umbral en N muestras seguidas. | 4 | Dueñas Canales, Leonardo | Done |
| TS02 | Evaluar fugas persistentes en el Edge | T3.04 | Pruebas de LeakGuard | Pruebas unitarias y escenarios BDD de fuga persistente. | 3 | Ramos Calagua, Sebastian | Done |
| TS03 | Entregar y confirmar comandos de válvula | T3.05 | Cola de comandos | Entrega del comando en la respuesta de telemetría, reintento y confirmación. | 4 | Dueñas Canales, Leonardo | Done |
| TS03 | Entregar y confirmar comandos de válvula | T3.06 | EdgeClient del firmware | Cliente HTTP del nodo que envía la muestra y aplica el comando. | 4 | Ramos Calagua, Sebastian | Done |
| US29 | Recibir alertas de incidentes | T3.07 | Alertas de operación | Alertas por cierre automático y por comando fallido. | 3 | Palacios Jauregui, Kalid | Done |
| US29 | Recibir alertas de incidentes | T3.08 | Contador de alertas | Indicador de alertas activas en la barra lateral de la Web Application. | 2 | Flores Manrique, Sebastian | Done |
| TS12 | Gestionar el modo y los comandos de válvula | T3.09 | Comandos de válvula | POST /api/v1/valves/{deviceId}/commands y PATCH de confirmación con estados PENDING, CONFIRMED y FAILED. | 3 | Palacios Jauregui, Kalid | Done |
| TS12 | Gestionar el modo y los comandos de válvula | T3.10 | Modo de operación | PUT /api/v1/valves/{deviceId}/mode con rechazo si hay comandos pendientes. | 2 | Palacios Jauregui, Kalid | Done |
| TS12 | Gestionar el modo y los comandos de válvula | T3.11 | Pruebas de válvulas | Prueba unitaria de ValveService y escenarios BDD de valve_control.feature. | 3 | Ramos Calagua, Sebastian | Done |
| US20 | Abrir o cerrar la válvula de forma remota | T3.12 | Vista Riego | Botones de abrir y cerrar con diálogo de confirmación y último comando. | 4 | Flores Manrique, Sebastian | Done |
| US19 | Configurar el modo de operación de un sector | T3.13 | Selector de modo | Selector Solo monitoreo, Manual y Cierre automático en la vista Riego. | 2 | Flores Manrique, Sebastian | Done |
| US21 | Cerrar la válvula automáticamente ante una fuga persistente | T3.14 | Interlock AUTO_SAFE | Cierre en el Edge y bloqueo de seguridad hasta una reapertura autorizada. | 4 | Dueñas Canales, Leonardo | Done |
| US21 | Cerrar la válvula automáticamente ante una fuga persistente | T3.15 | Pruebas de cierre automático | Escenarios BDD del cierre automático en el Edge y en el backend. | 3 | Ramos Calagua, Sebastian | Done |
| TS06 | Ejecutar comandos y aplicar el cierre local de respaldo | T3.16 | Actuadores | ServoValve, PumpSwitch, Buzzer y StatusLed con estado seguro al arrancar. | 4 | Ramos Calagua, Sebastian | Done |
| TS06 | Ejecutar comandos y aplicar el cierre local de respaldo | T3.17 | Respaldo local | Cierre AUTO_SAFE en el nodo cuando el Edge no responde. | 3 | Meza Tataje, David | Done |
| US22 | Reabrir la válvula después de una inspección | T3.18 | Reapertura autorizada | Desbloqueo solo al cambiar a Manual desde la plataforma. | 3 | Dueñas Canales, Leonardo | Done |
| US22 | Reabrir la válvula después de una inspección | T3.19 | Flujo de reapertura | Mensaje de bloqueo y pasos de reapertura en la vista Riego. | 2 | Flores Manrique, Sebastian | Done |
| TS04 | Sincronizar los registros con el RESTful API | T3.20 | Sincronización | Worker store-and-forward con JWT para lecturas, plagas, modo y comandos. | 5 | Dueñas Canales, Leonardo | Done |
| TS04 | Sincronizar los registros con el RESTful API | T3.21 | Pruebas de sincronización | Pruebas con una nube simulada, sin conexión y con comandos remotos. | 3 | Ramos Calagua, Sebastian | Done |
| — | Tareas técnicas del Sprint | T3.22 | Pruebas BDD del backend | Cucumber con features de autenticación, jerarquía, alertas y válvulas. | 4 | Ramos Calagua, Sebastian | Done |
| — | Tareas técnicas del Sprint | T3.23 | Releases y despliegue de campo | Tags v1.0.0, guía de despliegue del Edge API y del firmware. | 3 | Meza Tataje, David | Done |
| — | Tareas técnicas del Sprint | T3.24 | Video About-the-Product | Guion, grabación y publicación en Microsoft Stream y YouTube. | 4 | Flores Manrique, Sebastian | Done |

#### 6.2.3.4. Development Evidence for Sprint Review

En el Sprint 3 se implementaron el flujo de comandos y modos de operación de la válvula en el RESTful API, la cuenta de presentación con historial para las demostraciones, el Edge API completo (LeakGuard, cola de comandos, bloqueo AUTO_SAFE y sincronización) y el firmware del nodo de sector con sus sensores y actuadores. El código del Edge API y del firmware está en los repositorios `AgroLeak-edge-api` y `Embedded-system-AgroLeak`.

| Repository | Branch | Commit Id | Commit Message | Commit Message Body | Committed on (Date) |
|---|---|---|---|---|---|
| upc-pre-202620-AgroLeak-Final-Project/AgroLeak-backend | main | b27d220 | feat: implement valve command and confirmation workflow | — | 07/10/2026 |
| upc-pre-202620-AgroLeak-Final-Project/AgroLeak-backend | main | c639e65 | feat: add demo scenarios for IoT monitoring | — | 07/10/2026 |
| upc-pre-202620-AgroLeak-Final-Project/AgroLeak-backend | main | 0a77657 | feat(demo): add master presentation account with populated history | — | 09/10/2026 |
| upc-pre-202620-AgroLeak-Final-Project/AgroLeak-backend | main | 4216a53 | fix(demo): allow explicit presentation seed opt-in for deployments | — | 09/10/2026 |

#### 6.2.3.5. Testing Suite Evidence for Sprint Review

Las pruebas del Sprint 3 verifican el control de válvulas en el RESTful API y el comportamiento del Edge API ante fugas, comandos y pérdida de conexión. En el Edge API, `python -m pytest` ejecuta 28 pruebas: 21 unitarias y de integración y 7 escenarios BDD. El firmware se verificó en la simulación de Wokwi y en el prototipo con el monitor serial.

| Tipo | Clase o archivo | Comportamiento verificado | User Story |
|---|---|---|---|
| Unit | `irrigation/application/ValveServiceTest` | Rechaza un segundo comando pendiente para el mismo dispositivo. | US20 |
| Integration | `production/BackendProductionIntegrationTest.manualValveFlowAndModesPreventUnsupportedActuation` | Solo el modo MANUAL acepta comandos; confirmación, falla y bloqueo del cambio de modo con comandos pendientes. | US19, US20, TS12 |
| Integration | `production/DemoIntegrationTest` | La cuenta de presentación inicia sesión, ve el dashboard y no duplica datos al reiniciar. | — |
| Acceptance (BDD) | `features/valve_control.feature` (backend) | Modo inicial, cierre en MANUAL con confirmación, rechazo fuera de MANUAL y un solo comando pendiente. | US19, US20, TS12 |
| Unit (Edge) | `tests/test_leak_guard.py` | Una muestra es sospecha; tres seguidas son fuga persistente; ignora caudales bajos y valores inválidos. | TS02 |
| Integration (Edge) | `tests/test_api.py` | Modo MANUAL solo advierte; AUTO_SAFE cierra una vez; reentrega de comandos sin confirmar; validación del ack; estado de la válvula. | TS03, US21, US22 |
| Integration (Edge) | `tests/test_sync.py` | Reenvío a la nube, espera sin conexión, comando remoto de ida y vuelta, AUTO_SAFE desde la nube y reapertura autorizada. | TS04, US22 |
| Acceptance (BDD, Edge) | `tests/features/leak_guard.feature` | Riego normal, sospecha, fuga persistente en MANUAL y cierre en AUTO_SAFE. | TS02, US21 |
| Acceptance (BDD, Edge) | `tests/features/valve_commands.feature` | Confirmación del cierre, reentrega de comandos sin confirmar y rechazo de confirmaciones inválidas. | TS03, US22 |

Archivo `src/test/resources/features/valve_control.feature` del RESTful API:

```gherkin
Feature: Operate the sector valve remotely
  As a technified grower
  I want to choose the operation mode of each valve and open or close it from the platform
  So that I can stop the water when there is a leak without walking to the sector

  # Related stories: US19 (Configure the operation mode of a sector), US20 (Open or close the valve remotely),
  # TS12 (Manage valve mode and commands)

  Background:
    Given a signed-in grower
    And the grower has a gateway installed in an irrigation sector

  Scenario: A new valve starts in MANUAL mode
    When the grower checks the valve mode
    Then the valve mode is "MANUAL"

  Scenario: The grower closes the valve in MANUAL mode and the node confirms it
    Given the valve mode is set to "MANUAL"
    When the grower sends a "CLOSE" command
    Then the response status is 201
    And the command status is "PENDING"
    When the node confirms the command as successful
    Then the command status is "CONFIRMED"

  Scenario Outline: Commands are rejected outside MANUAL mode
    Given the valve mode is set to "<mode>"
    When the grower sends a "CLOSE" command
    Then the response status is 409

    Examples:
      | mode         |
      | MONITOR_ONLY |
      | AUTO_SAFE    |

  Scenario: Only one command can be pending at a time
    Given the valve mode is set to "MANUAL"
    And the grower sent an "OPEN" command
    When the grower sends a "CLOSE" command
    Then the response status is 409
```

Archivo `tests/features/leak_guard.feature` del Edge API (pasos en `tests/test_bdd_edge.py`):

```gherkin
Feature: Persistent leak evaluation at the edge
  As the AgroLeak Edge API
  I want to compare the inflow and outflow of each irrigation sector
  So that a persistent leak is detected and, in AUTO_SAFE mode, the valve is closed without waiting for the cloud

  # Related stories: TS02 (Evaluate persistent leaks at the edge), US21 (Close the valve automatically)

  Background:
    Given an Edge API with a registered sector node

  Scenario: Normal irrigation does not raise a leak
    Given the sector is in "MANUAL" mode
    When the node sends 1 sample with inflow 1.40 and outflow 1.38 L/min
    Then the leak is not suspected
    And no valve command is returned

  Scenario: A single low outflow sample is only a suspicion
    Given the sector is in "MANUAL" mode
    When the node sends 1 sample with inflow 1.40 and outflow 0.80 L/min
    Then the leak is suspected but not persistent

  Scenario: Three consecutive losses in MANUAL mode only warn
    Given the sector is in "MANUAL" mode
    When the node sends 3 samples with inflow 1.40 and outflow 0.80 L/min
    Then the leak is persistent
    And no valve command is returned

  Scenario: Three consecutive losses in AUTO_SAFE mode close the valve
    Given the sector is in "AUTO_SAFE" mode
    When the node sends 3 samples with inflow 1.40 and outflow 0.80 L/min
    Then the leak is persistent
    And a "CLOSE" command with origin "EDGE_AUTO_SAFE" is returned
    And the safety lock is active
```

Archivo `tests/features/valve_commands.feature` del Edge API:

```gherkin
Feature: Valve command delivery and confirmation
  As the AgroLeak Edge API
  I want to deliver each valve command to the sector node until it is confirmed
  So that the platform always knows the real state of the valve

  # Related stories: TS03 (Deliver and confirm valve commands), US22 (Reopen the valve after an inspection)

  Background:
    Given an Edge API with a registered sector node
    And the sector is in "AUTO_SAFE" mode
    And the node has received a "CLOSE" command after a persistent leak

  Scenario: The node confirms the closing command
    When the node confirms the command with valve state "CLOSED"
    Then the command status is "CONFIRMED"
    And the reported valve state is "CLOSED"
    And no new command is returned on the next sample

  Scenario: An unconfirmed command is delivered again
    Given the command confirmation timeout has expired
    When the node asks for its next command
    Then the same command is delivered again

  Scenario: An invalid confirmation is rejected
    When the node sends a confirmation without the success flag
    Then the Edge API answers with status 400
```



#### 6.2.3.6. Execution Evidence for Sprint Review

Al cierre del Sprint 3, el usuario elige el modo de operación de cada válvula, la abre o la cierra desde la vista Riego y ve la confirmación del nodo. En el prototipo, una fuga simulada enciende el LED y el buzzer del nodo y, en modo de cierre automático, el Edge API cierra la válvula y la plataforma muestra el bloqueo de seguridad.




#### 6.2.3.7. Services Documentation Evidence for Sprint Review

En el Sprint 3 se documentaron los endpoints de control de válvulas del RESTful API y los endpoints del Edge API que usa el nodo de sector.

| Endpoint | Acción | Verbo | Sintaxis de llamada | Parámetros | Ejemplo de response | Documentación |
|---|---|---|---|---|---|---|
| Modo de operación | Consulta o cambia el modo de la válvula. | GET, PUT | `/api/v1/valves/{deviceId}/mode` | Body (PUT): `mode` (`MONITOR_ONLY`, `MANUAL`, `AUTO_SAFE`) | `200` `{"deviceId":"e5…","mode":"AUTO_SAFE"}`. `409` si hay un comando pendiente. | [Swagger](https://agroleak-backend.onrender.com/swagger-ui/index.html#/valve-controller) |
| Comando de válvula | Ordena abrir o cerrar la válvula. | POST | `/api/v1/valves/{deviceId}/commands` | Body: `action` (`OPEN`, `CLOSE`) | `201` `{"id":"h8…","deviceId":"e5…","action":"CLOSE","status":"PENDING","requestedAt":"2026-11-30T15:43:10Z","confirmedAt":null}`. `409` fuera de MANUAL o con otro comando pendiente. | [Swagger](https://agroleak-backend.onrender.com/swagger-ui/index.html#/valve-controller) |
| Confirmar comando | Registra el resultado informado por el nodo. | PATCH | `/api/v1/valves/commands/{commandId}/confirm` | Body: `success` (booleano) | `200` con `status` `CONFIRMED` o `FAILED` y `confirmedAt`. `409` si ya se confirmó. | [Swagger](https://agroleak-backend.onrender.com/swagger-ui/index.html#/valve-controller) |
| Último comando | Devuelve el último comando de la válvula. | GET | `/api/v1/valves/{deviceId}/latest` | Path: `deviceId` | `200` con el último comando | [Swagger](https://agroleak-backend.onrender.com/swagger-ui/index.html#/valve-controller) |
| Siguiente comando (Edge) | Entrega al nodo el comando pendiente. | GET | `http://<edge>:5000/api/v1/irrigation/devices/{id}/commands/next` | Headers `X-Device-Id`, `X-API-Key` | `200` `{"command":{"id":3,"action":"CLOSE","origin":"EDGE_AUTO_SAFE","status":"DELIVERED"}}` | README del Edge API |
| Confirmar comando (Edge) | El nodo confirma la ejecución. | POST | `http://<edge>:5000/api/v1/irrigation/commands/{commandId}/ack` | Body: `success`, `valveState` (`OPEN`, `CLOSED`) | `200` `{"command":{"id":3,"status":"CONFIRMED"}}`. `400` si falta `success`. | README del Edge API |
| Estado de la válvula (Edge) | Modo, estado, bloqueo y últimos comandos. | GET | `http://<edge>:5000/api/v1/irrigation/devices/{id}/status` | Headers de dispositivo | `200` `{"mode":"AUTO_SAFE","valveState":"CLOSED","safetyLock":true,…}` | README del Edge API |
| Salud del Edge | Estado del servicio y datos pendientes de sincronizar. | GET | `http://<edge>:5000/api/v1/health` | — | `200` `{"status":"UP","cloud":{"syncEnabled":true,"lastSuccessAt":"…"},"pending":{"telemetryRecords":0,"pestObservations":0,"commandConfirmations":0}}` | README del Edge API |


Repositorios: https://github.com/upc-pre-202620-AgroLeak-Final-Project/AgroLeak-backend y https://github.com/upc-pre-202620-AgroLeak-Final-Project/AgroLeak-edge-api.

#### 6.2.3.8. Software Deployment Evidence for Sprint Review

En el Sprint 3 se desplegaron los productos de campo y se publicaron las versiones finales:

1. **Edge API:** instalación en la computadora Edge del laboratorio, configuración de `.env` con la cuenta del fundo y el UUID del nodo, y verificación de `/api/v1/health`.
2. **Firmware:** carga con PlatformIO en el ESP32 del nodo de sector y en la ESP32-S3 de la cámara, con `config.h` apuntando a la IP de la computadora Edge.
3. **RESTful API:** activación de `PRESENTATION_DATA_ENABLED` en Render para la cuenta de demostración.
4. **Releases:** tags `v1.0.0` en `main` de cada repositorio.




#### 6.2.3.9. Team Collaboration Insights during Sprint

En el Sprint 3 el trabajo se repartió por producto: Sebastian Ramos lideró el firmware del nodo de sector y las pruebas BDD; Leonardo Dueñas, el Edge API y la sincronización con la nube; Kalid Palacios, el control de válvulas en el RESTful API; Sebastian Flores, la vista Riego de la Web Application; y David Meza, los releases y el despliegue de campo.

## 6.3. Validation Interviews

Las entrevistas de validación comprueban si los usuarios de los dos segmentos objetivo encuentran en AgroLeak una respuesta a los problemas de su operación y si pueden completar las tareas principales en el Landing Page y en la Web Application. La sección incluye el diseño de las sesiones, el registro de las entrevistas y la evaluación según heurísticas de las versiones desplegadas.

### 6.3.1. Diseño de Entrevistas

Cada sesión dura entre 20 y 30 minutos, se realiza de forma presencial o por videollamada con pantalla compartida y se graba con el consentimiento del participante. El participante usa el Landing Page en https://upc-pre-202620-agroleak-final-project.github.io/Landing-page-AgroLeak/ y la Web Application en https://agro-leak-webapp.vercel.app con la cuenta de demostración, que tiene datos de un fundo con lecturas, alertas y válvulas. El entrevistador lee cada tarea, no indica cómo hacerla y registra si el participante la completa, el tiempo que le toma y sus comentarios.

**Segmento 1: productores tecnificados (pequeños y medianos)**

| # | Producto | Tarea | User flow relacionado |
|---|---|---|---|
| 1 | Landing Page | Explica con tus palabras qué problema resuelve AgroLeak y qué incluye el kit. | Recorrido de Inicio, Solución, Cómo funciona y Kit |
| 2 | Landing Page | Solicita una demostración para tu fundo. | Formulario de demostración |
| 3 | Web Application | Crea tu cuenta, registra tu fundo, una parcela y un sector, y asigna el nodo SN-02. | User Flow 2: Registrar el fundo y conectar el nodo |
| 4 | Web Application | Revisa si hay una posible fuga en tus sectores y cierra la válvula del sector afectado. | User Flow 1 (versión web): Cerrar la válvula ante una posible fuga |

Preguntas al cierre: ¿qué fue lo más fácil y lo más difícil? ¿Confiarías en que AgroLeak cierre la válvula por su cuenta? ¿Qué le falta para que lo uses en tu fundo?

**Segmento 2: jefes de operaciones agrícolas y administradores de fundo**

| # | Producto | Tarea | User flow relacionado |
|---|---|---|---|
| 1 | Landing Page | Encuentra cuánto cuesta AgroLeak para un fundo y qué modos de operación ofrece. | Secciones Precios y Seguridad |
| 2 | Web Application | Atiende la alerta de plaga del Sector 3: revisa la evidencia, reconócela y resuélvela. | User Flow 3: Atender una alerta de plaga |
| 3 | Web Application | Activa el cierre automático en el Sector 2 y explica qué pasará si hay una fuga. | User Flow 4: Activar el cierre automático de un sector |
| 4 | Web Application | Revisa en Monitoreo el caudal del Sector 2 en las últimas 24 horas. | Consulta del estado del sector |

Preguntas al cierre: ¿la información te alcanza para decidir si enviar a alguien a campo? ¿Qué reportes necesitarías para una auditoría? ¿Qué cambiarías antes de usarlo con tu equipo?

### 6.3.2. Registro de Entrevistas

Se registran las sesiones con los participantes de los dos segmentos objetivo entrevistados en la sección 2.2.2. En ellas se presentó la propuesta de AgroLeak (alertas de caudal, evidencia de plagas y cierre de la válvula) y cada participante comentó si responde a su forma de trabajo. Los resúmenes recogen solo lo que cada participante expresó en su entrevista.

#### Segmento 1: productores tecnificados (pequeños y medianos)

**Entrevista 1**

| Dato | Valor |
|---|---|
| Nombres y apellidos | Michael Quispe |
| Edad | 24 años |
| Distrito | Cañete, Lima |
| Ocupación | Asistente técnico de riego |
| Video | [entrevista-michael.mp4](https://upcedupe-my.sharepoint.com/:v:/g/personal/u202222846_upc_edu_pe/IQCAaAcW1oK_Tqof8YVhn2hPAeoTG09J7UKSdoKXZTXxL40?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=cwsQ3o) |

<img src="https://i.postimg.cc/W30DmYNn/Captura-de-pantalla-(384).png" alt="Captura de la entrevista a Michael Quispe" width="100%">

**Resumen:** Michael explicó que hoy las fugas se detectan solo en los recorridos por las parcelas, por lo que la respuesta llega tarde y se pierde agua y se daña el cultivo. Validó la propuesta de AgroLeak: recibir la alerta en el celular, ver la evidencia y cerrar la válvula a distancia reduciría el tiempo de reacción del personal técnico. Para él, esta combinación responde a la necesidad de supervisar el riego sin depender de estar en el sector.

#### Segmento 2: jefes de operaciones agrícolas y administradores de fundo

**Entrevista 1**

| Dato | Valor |
|---|---|
| Nombres y apellidos | Ing. Vega |
| Edad | 27 años |
| Distrito | Palpa, Ica |
| Ocupación | Administrador de una empresa agrícola de 8 hectáreas (palta y cítricos) |
| Video | [entrevista-Vega.mp4](https://drive.google.com/file/d/1lvKcFmLgGJu_Ca_NJWwq2QYOh67I5BB2/view?usp=share_link) |

<img src="https://github.com/user-attachments/assets/f009fba5-7343-4391-b7a7-e6b57b4790ce" alt="Captura de la entrevista al Ing. Vega" width="100%">

**Resumen:** El Ing. Vega contó que la verificación del riego y la inspección de plagas son manuales, y que mangueras desacopladas, fugas o goteros obstruidos pueden tardar horas o hasta el siguiente turno en detectarse. Se mostró receptivo a gestionar el riego desde el celular con alertas puntuales por diferencia de caudal, y prefirió empezar con el cierre remoto o manual de la válvula antes que con una automatización total. También valoró recibir la imagen, el tipo de plaga y el sector afectado para orientar intervenciones focalizadas.

**Entrevista 2**

| Dato | Valor |
|---|---|
| Nombres y apellidos | Alexis Alarcón Vargas |
| Edad | 32 años |
| Distrito | Cañete, Lima |
| Ocupación | Jefe de Operaciones Agrícolas, fundo San José (45 hectáreas) |
| Video | [entrevista-sector-2.mp4](https://upcedupe-my.sharepoint.com/:v:/g/personal/u202516291_upc_edu_pe/IQBUZID357uxQYUte2Gb4geMARDM9A0AdXGqjCBTxWvffuV?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXcifX0%3D&e=Lhg1P9) |

<img src="../assets/cap6/imagen-entrevista-2.png" alt="Captura de la entrevista a Alexis Alarcón Vargas" width="100%">

**Resumen:** Alexis señaló que la falta de información en tiempo real retrasa la detección de roturas y errores, y que el fundo tiene entre tres y cinco fugas al mes. Sobre la actuación automática de válvulas, consideró necesarios los interlocks que validen que la anomalía persiste y la autorización con credenciales para reabrir después de una inspección, que es como funciona el modo de cierre automático de AgroLeak. Valoró las alertas de plagas con fotografía y porcentaje de certeza, que según su estimación podrían reducir hasta en 30 % el uso de fitosanitarios. Para el panel pidió el balance de caudal de entrada y salida, el registro de incidencias, la bitácora de la válvula y la eficiencia hídrica, y usa a diario la laptop y el smartphone con dashboards web y notificaciones push.

### 6.3.3. Evaluaciones según heurísticas

<div align="center">

**UX Heuristics & Principles Evaluation**
**Usability – Inclusive Design – Information Architecture**

</div>

| | |
|---|---|
| **CARRERA** | Ingeniería de Software |
| **CURSO** | Desarrollo de Soluciones IoT |
| **SECCIÓN** | 8725 |
| **PROFESORES** | León Baca, Marco Antonio |
| **AUDITOR** | AgroLeak |
| **CLIENTE(S)** | Equipo AgroLeak (inspección de las versiones desplegadas del Landing Page y de la Web Application) |

**SITE o APP A EVALUAR:** Landing Page de AgroLeak y AgroLeak Web Application.

**TAREAS A EVALUAR:** el alcance de esta evaluación incluye la usabilidad de las siguientes tareas:

1. Conocer la propuesta de valor, el kit y los precios en el Landing Page.
2. Solicitar una demostración.
3. Registrar una cuenta e iniciar sesión.
4. Registrar un fundo, una parcela y un sector, y asignar un dispositivo.
5. Consultar el monitoreo de caudal de un sector.
6. Atender una alerta (reconocer y resolver).
7. Cambiar el modo de operación y enviar un comando a la válvula.

No están incluidas en esta versión de la evaluación las siguientes tareas:

1. Recibir notificaciones push en el celular (la aplicación móvil no forma parte de esta versión).
2. Exportar reportes.
3. Consultar el clima del fundo.
4. Dar acceso al equipo con roles.

**ESCALA DE SEVERIDAD:** los errores se puntúan con la siguiente escala.

| Nivel | Descripción |
|---|---|
| 1 | Problema superficial: el usuario lo supera fácilmente o ocurre con muy poca frecuencia. No necesita arreglarse a menos que haya tiempo disponible. |
| 2 | Problema menor: ocurre con algo más de frecuencia o es algo más difícil de superar. Se le asigna prioridad baja para el siguiente release. |
| 3 | Problema mayor: ocurre con frecuencia o los usuarios no logran resolverlo. Es importante corregirlo y se le asigna prioridad alta. |
| 4 | Problema muy grave: impide al usuario continuar con el uso de la herramienta. Es imperativo corregirlo antes del lanzamiento. |

**TABLA RESUMEN**

| # | Problema | Escala de severidad | Heurística o principio violado |
|---|---|---|---|
| 1 | La vista Riego muestra el botón "Simular éxito", que confirma un comando sin que el nodo lo haya ejecutado. | 3 | Usability: Prevención de errores |
| 2 | La descripción del modo AUTO_SAFE ("fuera del 80 %") no explica qué hace el sistema ni cuándo actúa. | 2 | Usability: Relación entre el sistema y el mundo real |
| 3 | El Landing Page muestra nombres internos de los modos (MANUAL_APPROVAL, SAFE_AUTO_DEMO) distintos de los de la aplicación. | 2 | Usability: Consistencia y estándares |
| 4 | Los estados vacíos usan valores técnicos, como "No hay dispositivos VALVE disponibles", y no indican qué hacer. | 2 | Information Architecture: Is it usable? |
| 5 | El kit del Landing Page nombra componentes que no coinciden con el prototipo (YF-S201, ESP32-CAM, CR-05). | 2 | Information Architecture: Is it accurate? |
| 6 | En la versión en español, el título "Sense → Validate → Act → Trace" sigue en inglés. | 1 | Inclusive Design: Ofrece experiencias comparables |
| 7 | Monitoreo muestra una tarjeta de presión vacía para nodos que no tienen ese sensor. | 1 | Usability: Diseño estético y minimalista |
| 8 | Un texto del Landing Page se dirige al curso ("La landing traduce los requisitos del proyecto…") y no al productor. | 1 | Information Architecture: Is it findable? |

**DESCRIPCIÓN DE PROBLEMAS**

**PROBLEMA #1: La vista Riego permite confirmar un comando sin el nodo**

Severidad: 3
Heurística violada: Usability – Prevención de errores

Problema: la vista Riego muestra un botón "Simular éxito" que marca como confirmado el comando pendiente. Un usuario puede pulsarlo y creer que la válvula se cerró, aunque el nodo nunca recibió la orden.


Recomendación: retirar el botón de la versión de producción y dejarlo solo en el modo de demostración; mientras el comando esté pendiente, mostrar "Esperando confirmación del nodo".

**PROBLEMA #2: El modo AUTO_SAFE no explica qué hace**

Severidad: 2
Heurística violada: Usability – Relación entre el sistema y el mundo real

Problema: la descripción del modo de cierre automático usa la expresión "fuera del 80 %", que no dice qué se compara ni qué acción toma el sistema.


Recomendación: usar el texto "Cierra la válvula si la salida queda más de 20 % por debajo de la entrada durante 3 muestras seguidas. Para reabrirla, cambia a Manual".

**PROBLEMA #3: Los modos tienen nombres distintos en el Landing Page y en la aplicación**

Severidad: 2
Heurística violada: Usability – Consistencia y estándares

Problema: la sección Seguridad del Landing Page presenta los modos MANUAL_APPROVAL y SAFE_AUTO_DEMO, mientras que la aplicación usa Manual y Cierre automático (MANUAL y AUTO_SAFE).


Recomendación: usar en todos los productos las etiquetas de la sección 5.2.2: Solo monitoreo, Manual y Cierre automático.

**PROBLEMA #4: Estados vacíos con valores técnicos**

Severidad: 2
Heurística violada: Information Architecture – Is it usable?

Problema: cuando no hay datos, algunas vistas muestran mensajes como "No hay dispositivos VALVE disponibles", con el nombre del tipo en inglés y sin indicar el siguiente paso.


Recomendación: escribir el mensaje en el idioma del usuario y agregar una acción, por ejemplo: "Aún no tienes válvulas. Registra una en Dispositivos".

**PROBLEMA #5: Componentes del kit que no coinciden con el prototipo**

Severidad: 2
Heurística violada: Information Architecture – Is it accurate?

Problema: el Landing Page lista caudalímetros YF-S201, una cámara ESP32-CAM y una válvula CR-05, pero el prototipo usa ZJ-S201, una ESP32-S3 con cámara y una llave con servo SG90.

Recomendación: actualizar la sección Kit con los componentes reales del nodo de sector.

**PROBLEMA #6: Título sin traducir en la versión en español**

Severidad: 1
Heurística violada: Inclusive Design – Ofrece experiencias comparables

Problema: con el sitio en español, el título de la sección Cómo funciona sigue en inglés ("Sense → Validate → Act → Trace").

Recomendación: agregar la traducción "Sensar → Validar → Actuar → Trazar" al diccionario de idiomas.

**PROBLEMA #7: Tarjeta de presión sin datos**

Severidad: 1
Heurística violada: Usability – Diseño estético y minimalista

Problema: la vista Monitoreo muestra la tarjeta de presión aunque el nodo del prototipo no tiene ese sensor, por lo que siempre aparece vacía.

Recomendación: ocultar la tarjeta cuando el dispositivo no reporta lecturas de presión o indicar "Este nodo no mide presión".

**PROBLEMA #8: Texto dirigido al curso en el Landing Page**

Severidad: 1
Heurística violada: Information Architecture – Is it findable?

Problema: la sección de la propuesta dice "La landing traduce los requisitos del proyecto…", un texto que habla del trabajo académico y no del problema del productor.

Recomendación: reemplazarlo por un mensaje para el visitante, por ejemplo: "Detecta pérdidas de agua y registra evidencia de plagas en una sola plataforma".

## 6.4. Video About-the-Product

El video About-the-Product está dirigido a los visitantes del Landing Page que quieren conocer el modelo de negocio y las características de AgroLeak, y a los usuarios de la Web Application que buscan ver cómo se realizan las tareas principales. Mantiene el tono del producto: serio, cercano y sereno, como un técnico de confianza.

**Contenido del video**

| Tramo | Contenido |
|---|---|
| 0:00 – 0:20 | El problema: fugas que nadie ve hasta el siguiente recorrido y plagas que se confirman tarde. |
| 0:20 – 0:50 | La solución: el nodo de sector mide la entrada y la salida, el Edge API evalúa la fuga y la válvula se cierra a distancia o de forma automática. |
| 0:50 – 1:40 | Demostración: alerta de posible fuga, cierre de la válvula desde la vista Riego, cierre automático en el prototipo y evidencia de una plaga con su confianza. |
| 1:40 – 2:10 | Modelo de negocio: kit de campo con pago único y planes Esencial, Productor y Fundo. |
| 2:10 – 2:40 | Testimonios de un productor tecnificado y de un jefe de operaciones que participaron en la validación. |
| 2:40 – 3:00 | Cierre: invitación a solicitar una demostración en el Landing Page. |


Los videos About-the-Product y About-the-Team se publican en la carpeta de OneDrive del proyecto: [Videos de AgroLeak](https://upcedupe-my.sharepoint.com/:f:/g/personal/u201611430_upc_edu_pe/IgCwyYm0q6f8QovqENKkrmgOAUSnfdIliKDO9EUPx_OWLFA?e=80K5Ju). El nombre del archivo del video About-the-Product es `upc-pre-202620-1asi0572-8725-agroleak-about-the-product-sprint-3.mp4`.
