<div style="page-break-before: always;"></div>

# Conclusiones

## Conclusiones y recomendaciones

### Conclusiones

AgroLeak partió de un problema concreto del riego tecnificado: las fugas y las plagas se detectan tarde porque la supervisión depende de recorridos físicos. Al cierre del proyecto, el equipo construyó una solución IoT completa: el nodo de sector mide el caudal de entrada y de salida, el Edge API evalúa si la pérdida persiste y puede cerrar la válvula sin esperar a la nube, y la plataforma web permite monitorear cada sector, atender alertas, operar la válvula a distancia y revisar la evidencia de plagas. A continuación se contrastan los planteamientos del proceso Lean UX (sección 1.2.2) con los resultados de la implementación y de las entrevistas de validación (sección 6.3).

**Problem Statement y criterios de éxito**

| Criterio de éxito | Resultado obtenido | Estado |
|---|---|---|
| Reducir en 50 % el tiempo promedio para detectar una fuga | Los entrevistados indicaron que hoy una fuga puede tardar horas o hasta el siguiente turno en detectarse. En el prototipo, el Edge API confirma una fuga persistente después de tres muestras seguidas tomadas cada 3 segundos, es decir, en segundos y no en horas. | Validado en el prototipo; falta medirlo en campo |
| Precisión mayor a 85 % en la detección temprana de plagas | La plataforma recibe las observaciones de la cámara, muestra la imagen, el tipo de plaga y su porcentaje de confianza, y genera una alerta. La precisión del modelo de visión no se midió con un conjunto de imágenes etiquetadas. | No validado |
| Más del 70 % de las alertas atendidas en la plataforma cada mes | Las alertas se pueden reconocer y resolver con registro de usuario y fecha, lo que permite calcular este indicador. Aún no hay usuarios reales que generen datos de uso mensual. | Pendiente de un piloto |

**Hypothesis Statements**

| Hipótesis | Contraste con los resultados |
|---|---|
| H1: el sensado diferencial de caudal reduce en 50 % el agua perdida durante una fuga | Se confirmó la parte técnica: la comparación entre entrada y salida identifica la fuga del sector, y el cierre automático corta el agua. La reducción del volumen perdido requiere medirse en un fundo real. |
| H2: la cámara con visión por computador reduce en 30 % las pérdidas por plagas | Alexis Alarcón valoró las alertas con fotografía y porcentaje de certeza y estimó que podrían reducir hasta en 30 % el uso de fitosanitarios, lo que respalda el valor de la funcionalidad. El efecto sobre las pérdidas del cultivo no se pudo medir. |
| H3: el corte automático de la bomba aumenta la confianza y reduce costos de energía | La hipótesis se ajustó. Los entrevistados no aceptan un corte automático sin control: el Ing. Vega prefirió empezar con el cierre remoto o manual, y Alexis Alarcón exigió validar que la anomalía persiste y autorizar con credenciales la reapertura. Por eso la solución ofrece tres modos (Solo monitoreo, Manual y Cierre automático), arranca en Manual y bloquea la válvula hasta una reapertura autorizada. |
| H4: un dashboard web en tiempo real logra una adopción mensual mayor a 70 % | La Web Application está desplegada con dashboard, monitoreo, alertas, riego y plagas. Alexis Alarcón confirmó que usa a diario la laptop y el smartphone con dashboards web y notificaciones push. La tasa de adopción solo se podrá medir en un piloto. |

**Assumptions frente al comportamiento real de los segmentos**

- *User Assumption 1* (los usuarios tienen smartphone o computadora con internet): se confirmó con el segmento de jefes de operaciones, y el dato de OSIPTEL sobre el acceso a internet en hogares rurales respalda su alcance.
- *User Assumption 2* (prefieren alertas en el celular antes que recorridos): se confirmó con Michael Quispe, quien señaló que los recorridos retrasan la respuesta a las fugas.
- *User Assumption 3* (aceptarán que el dispositivo corte la bomba por su cuenta): se cumplió solo en parte. Los usuarios aceptan la automatización con interlocks, control humano y trazabilidad, lo que cambió el diseño de la funcionalidad.
- *Business Assumption 2* (modelo híbrido de kit más suscripción): Alexis Alarcón propuso una suscripción por hectárea que incluya el arrendamiento del hardware, la garantía y el mantenimiento, una variante del modelo que conviene evaluar para el segmento corporativo.
- *Feature Assumptions 2 y 3*: la cámara ESP32-CAM se reemplazó por una ESP32-S3 con cámara, y el relé de la bomba se complementó con una válvula de corte movida por servo, que permite aislar un sector sin detener todo el bombeo.

En conjunto, el proyecto validó el problema y la propuesta de valor con ambos segmentos y demostró en un prototipo el circuito completo de detección y cierre. Los indicadores cuantitativos de éxito dependen ahora de un piloto en campo.

### Recomendaciones

Para el roadmap de los productos de AgroLeak se recomienda:

1. **Piloto en campo:** instalar el kit en un sector de un fundo durante al menos cuatro semanas para medir el tiempo de detección, el volumen de agua perdido y la tasa de atención de alertas, y así contrastar los criterios de éxito del Problem Statement.
2. **Aplicación móvil:** implementar en Kotlin la aplicación Android diseñada en el capítulo V, con notificaciones push y cierre de la válvula desde la alerta, y distribuirla con Firebase App Distribution.
3. **Modelo de plagas:** entrenar y evaluar el modelo de visión con imágenes etiquetadas de las plagas del valle (queresa, arañita roja y trips) para medir su precisión antes de prometerla a los usuarios.
4. **Seguridad de los dispositivos:** dar a cada nodo una credencial propia frente al RESTful API, retirar la cuenta de demostración de producción y automatizar las pruebas con integración continua en GitHub Actions.
5. **Analítica y operación:** incorporar la eficiencia hídrica y la pérdida estimada por sector, la bitácora de la válvula, la exportación de reportes para auditorías, la gestión de usuarios con roles y el clima del fundo, que son las historias pendientes del Product Backlog.
6. **Experiencia de usuario:** corregir los problemas de la evaluación heurística de la sección 6.3.3 y repetir las sesiones de validación con usuarios que usen el producto desplegado.
7. **Modelo de negocio:** probar con el segmento corporativo una suscripción por hectárea con hardware en arrendamiento, junto con los planes actuales para productores.

## Video About-the-Team

El video About-the-Team resume el proceso de trabajo del equipo AgroTech durante el ciclo 202620. Muestra las sesiones de planificación y desarrollo, el tablero de Trello, los repositorios en GitHub, la construcción del prototipo físico y la integración del nodo con el Edge API y la nube, con narración en off del proceso. Incluye una retrospectiva grupal y el testimonio de cada integrante sobre las actividades que realizó, los outcomes que logró y las competencias que desarrolló.

| Inicio (hh:mm:ss) | Sección |
|---|---|
| 00:00:00 | Presentación del equipo y del proyecto AgroLeak |
| 00:00:40 | Proceso de trabajo: Sprints, Trello, GitHub y sesiones de trabajo del equipo |
| 00:02:00 | Retrospectiva grupal: aciertos, dificultades y aprendizajes |
| 00:05:30 | Testimonio de Meza Tataje, David |
| 00:06:30 | Testimonio de Flores Manrique, Sebastian |
| 00:07:30 | Testimonio de Dueñas Canales, Leonardo Manuel |
| 00:08:30 | Testimonio de Palacios Jauregui, Kalid |
| 00:09:30 | Testimonio de Ramos Calagua, Sebastian Alexander |
| 00:10:30 | Cierre |

Video publicado en la carpeta de OneDrive del proyecto: [Videos de AgroLeak](URL_CARPETA_ONEDRIVE). Nombre del archivo: `upc-pre-202620-1asi0572-8725-agroleak-about-the-team-sprint-3.mp4`.

# Bibliografía

ACM/IEEE-CS Joint Task Force on Software Engineering Ethics and Professional Practices. (1999). *Software engineering code of ethics and professional practice* (Versión 5.2). Association for Computing Machinery. https://www.acm.org/code-of-ethics/software-engineering-code

Agencia Andina. (2025, 16 de septiembre). *Osiptel: 92.6% de hogares peruanos tiene acceso a internet*. https://andina.pe/agencia/noticia-osiptel-926-hogares-peruanos-tiene-acceso-a-internet-1044936.aspx

Angular. (s.f.). *Angular coding style guide*. https://angular.dev/style-guide

Brandolini, A. (2021). *Introducing EventStorming*. Leanpub. https://leanpub.com/introducing_eventstorming

Brown, S. (s.f.). *The C4 model for visualising software architecture*. https://c4model.com

Cohn, M. (2004). *User stories applied: For agile software development*. Addison-Wesley.

Conventional Commits. (s.f.). *Conventional Commits 1.0.0*. https://www.conventionalcommits.org/en/v1.0.0/

CropX. (s.f.). *CropX: Soil and irrigation management platform*. https://cropx.com

Cucumber. (s.f.). *Gherkin reference*. https://cucumber.io/docs/gherkin/reference/

Driessen, V. (2010, 5 de enero). *A successful Git branching model*. nvie.com. https://nvie.com/posts/a-successful-git-branching-model/

Espressif Systems. (s.f.). *ESP32 series datasheet*. https://www.espressif.com/sites/default/files/documentation/esp32_datasheet_en.pdf

Evans, E. (2003). *Domain-driven design: Tackling complexity in the heart of software*. Addison-Wesley.

Google. (s.f.-a). *Google C++ style guide*. https://google.github.io/styleguide/cppguide.html

Google. (s.f.-b). *Google HTML/CSS style guide*. https://google.github.io/styleguide/htmlcssguide.html

Google. (s.f.-c). *Google Java style guide*. https://google.github.io/styleguide/javaguide.html

Google. (s.f.-d). *Google TypeScript style guide*. https://google.github.io/styleguide/tsguide.html

Google. (s.f.-e). *Material Design 3*. https://m3.material.io

Gothelf, J., y Seiden, J. (2021). *Lean UX: Designing great products with agile teams* (3.ª ed.). O'Reilly Media.

Hofer, S., y Schwentner, H. (2021). *Domain storytelling: A collaborative, visual, and agile way to build domain-driven software*. Addison-Wesley.

Kilimo. (s.f.). *Kilimo: Gestión inteligente del riego*. https://kilimo.com

Nielsen, J. (2024, 30 de enero). *10 usability heuristics for user interface design*. Nielsen Norman Group. https://www.nngroup.com/articles/ten-usability-heuristics/

Organización de las Naciones Unidas para la Alimentación y la Agricultura. (2020). *El estado mundial de la agricultura y la alimentación 2020: Superar los desafíos relacionados con el agua en la agricultura*. https://www.fao.org/state-of-food-agriculture/2020/es/

Organización para la Cooperación y el Desarrollo Económicos. (2021). *Gobernanza del agua en Perú*. OECD Publishing. https://www.oecd.org/es/publications/gobernanza-del-agua-en-peru_f826f55f-es.html

Preston-Werner, T. (s.f.). *Semantic Versioning 2.0.0*. https://semver.org

Schwaber, K., y Sutherland, J. (2020). *La Guía Scrum*. https://scrumguides.org

Spring. (s.f.). *Spring Boot reference documentation*. https://docs.spring.io/spring-boot/

van Rossum, G., Warsaw, B., y Coghlan, N. (2001). *PEP 8: Style guide for Python code*. Python Software Foundation. https://peps.python.org/pep-0008/

WiseConn. (s.f.). *DropControl*. https://wiseconn.com

World Wide Web Consortium. (2023). *Web Content Accessibility Guidelines (WCAG) 2.2*. https://www.w3.org/TR/WCAG22/

# Anexos

<div style="page-break-before: always;"></div>

## Anexo A: Videos de Exposiciones

| Entrega | Título del video | Enlace |
|---|---|---|
| AV1 – Sprint Review – Semana 4 | upc-pre-202620-1asi0572-8725-agroleak-exposicion-av1 | [Videos de AgroLeak](URL_CARPETA_ONEDRIVE) |
| TB1 – Stage Review – Semana 7 | upc-pre-202620-1asi0572-8725-agroleak-exposicion-tb1 | [Videos de AgroLeak](URL_CARPETA_ONEDRIVE) |
| AV2 – Sprint Review – Semana 12 | upc-pre-202620-1asi0572-8725-agroleak-exposicion-av2 | [Videos de AgroLeak](URL_CARPETA_ONEDRIVE) |
| TB2 – Release Review – Semana 15 | upc-pre-202620-1asi0572-8725-agroleak-exposicion-tb2 | [Videos de AgroLeak](URL_CARPETA_ONEDRIVE) |

<div style="page-break-before: always;"></div>

## Anexo B: Recursos del proyecto

| Recurso | Enlace |
|---|---|
| Organización en GitHub | https://github.com/upc-pre-202620-AgroLeak-Final-Project |
| Informe del proyecto | https://github.com/upc-pre-202620-AgroLeak-Final-Project/Project-report |
| Landing Page | https://upc-pre-202620-agroleak-final-project.github.io/Landing-page-AgroLeak/ |
| Web Application | https://agro-leak-webapp.vercel.app |
| Documentación del RESTful API (Swagger UI) | https://agroleak-backend.onrender.com/swagger-ui/index.html |
| Product Backlog y Sprint Backlogs (Trello) | https://trello.com/b/YZ4ITOUN/agroleak-product-backlog |
