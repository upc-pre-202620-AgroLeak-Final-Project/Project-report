<div align="center">

<img src="assets/agroleak-logo.png" alt="Logo de AgroLeak" width="120">

# AgroLeak · Informe del Trabajo Final

**Universidad Peruana de Ciencias Aplicadas (UPC)**
Carrera de Ingeniería de Software · 1ASI0572 Desarrollo de Soluciones IoT · NRC 8725 · Período 202620
Docente: León Baca, Marco Antonio

</div>

---

## Acerca del proyecto

AgroLeak es una solución IoT que detecta a tiempo las fugas de agua y las plagas en sistemas de riego tecnificado. Un nodo de sector (ESP32) mide el caudal de entrada y de salida. Un Edge API evalúa en el borde si la fuga persiste y puede cerrar la válvula de forma automática. La plataforma web permite monitorear cada sector, atender alertas, operar las válvulas a distancia y revisar la evidencia de plagas.

Este repositorio contiene el informe del proyecto, escrito en Markdown, y los recursos gráficos que lo acompañan.

## Equipo AgroTech

| Código | Apellidos y nombres | GitHub |
|---|---|---|
| U202117475 | Dueñas Canales, Leonardo Manuel | [Insonnio](https://github.com/Insonnio) |
| U201611430 | Flores Manrique, Sebastian | [Sebas2999](https://github.com/Sebas2999) |
| U202516291 | Meza Tataje, David | [de1v11](https://github.com/de1v11) |
| U201913639 | Palacios Jauregui, Kalid | [KalidPalaci0s](https://github.com/KalidPalaci0s) |
| U202222846 | Ramos Calagua, Sebastian Alexander | [DazzliBoy](https://github.com/DazzliBoy) |

## Contenido del informe

| Sección | Archivo |
|---|---|
| Carátula, registro de versiones, Project Report Collaboration Insights y Student Outcome | [00-caratula.md](docs/00-caratula.md) |
| Capítulo I: Introducción | [01-capitulo-1.md](docs/01-capitulo-1.md) |
| Capítulo II: Requirements Elicitation & Analysis | [02-capitulo-2.md](docs/02-capitulo-2.md) |
| Capítulo III: Requirements Specification | [03-capitulo-3.md](docs/03-capitulo-3.md) |
| Capítulo IV: Solution Software Design | [04-capitulo-4.md](docs/04-capitulo-4.md) |
| Capítulo V: Solution UI/UX Design | [05-capitulo-5.md](docs/05-capitulo-5.md) |
| Capítulo VI: Product Implementation, Validation & Deployment | [06-capitulo-6.md](docs/06-capitulo-6.md) |
| Conclusiones, bibliografía y anexos | [07-conclusiones-referencias.md](docs/07-conclusiones-referencias.md) |

## Productos de la solución

| Producto | Tecnología | Repositorio | Despliegue |
|---|---|---|---|
| Landing Page | HTML, CSS, JavaScript | [Landing-page-AgroLeak](https://github.com/upc-pre-202620-AgroLeak-Final-Project/Landing-page-AgroLeak) | [GitHub Pages](https://upc-pre-202620-agroleak-final-project.github.io/Landing-page-AgroLeak/) |
| Web Application | Angular 20, TypeScript | [AgroLeak-webapp](https://github.com/upc-pre-202620-AgroLeak-Final-Project/AgroLeak-webapp) | [Vercel](https://agro-leak-webapp.vercel.app) |
| RESTful API (Web Services) | Java 21, Spring Boot 3.5, PostgreSQL | [AgroLeak-backend](https://github.com/upc-pre-202620-AgroLeak-Final-Project/AgroLeak-backend) | [Render · Swagger UI](https://agroleak-backend.onrender.com/swagger-ui/index.html) |
| Edge API | Python, Flask, Peewee, SQLite | [AgroLeak-edge-api](https://github.com/upc-pre-202620-AgroLeak-Final-Project/AgroLeak-edge-api) | Computadora Edge en la red del fundo |
| Embedded Application | C++, Arduino, PlatformIO (ESP32) | [Embedded-system-AgroLeak](https://github.com/upc-pre-202620-AgroLeak-Final-Project/Embedded-system-AgroLeak) | Nodo de sector ESP32 |

Product Backlog y Sprint Backlogs: [tablero de Trello](https://trello.com/b/YZ4ITOUN/agroleak-product-backlog)

