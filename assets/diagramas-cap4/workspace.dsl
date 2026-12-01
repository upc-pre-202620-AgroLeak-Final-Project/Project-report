workspace "AgroLeak" "C4 Model de AgroLeak: monitoreo de riego y plagas con IoT, Edge y Cloud." {

    model {
        visitante = person "Visitante" "Productor o jefe de operaciones que conoce AgroLeak en el Landing Page."
        productor = person "Productor (FARMER)" "Registra su fundo y sus dispositivos, consulta el monitoreo, opera las válvulas y atiende alertas."
        tecnico = person "Técnico (TECHNICIAN)" "Consulta el monitoreo y atiende las alertas en campo."
        administrador = person "Administrador (ADMIN)" "Supervisa usuarios y fundos."

        campo = softwareSystem "Sensores y actuadores del campo" "Sensores de caudal ZJ-S201, sensor de humedad, servo de la válvula, bomba, buzzer y LED." "External"
        openMeteo = softwareSystem "Open-Meteo" "Servicio externo de pronóstico del clima (temperatura, precipitación y evapotranspiración)." "External"

        agroleak = softwareSystem "AgroLeak" "Plataforma IoT para detectar fugas de agua y plagas, y operar válvulas con seguridad." {
            landing = container "Landing Page" "Presenta la propuesta de valor, los planes y el formulario de demostración." "HTML5, CSS3, JavaScript" "Web Browser"
            webapp = container "Web Application" "SPA responsive para productores, técnicos y administradores." "Angular, Angular Material, TypeScript" "Web Browser"
            mobile = container "Mobile Application" "Monitoreo, alertas y notificaciones en el celular." "Kotlin (Android)" "Mobile App"

            api = container "RESTful API" "Monolito modular con un módulo por Bounded Context. Documentado con OpenAPI/Swagger." "Java 21, Spring Boot 3.5, Spring Data JPA, Spring Security, Flyway" {
                // IAM
                authController = component "AuthController" "POST /api/v1/iam/auth/register y /login." "Spring MVC RestController" "IAM"
                userController = component "UserController" "GET /api/v1/iam/users/me." "Spring MVC RestController" "IAM"
                authService = component "AuthService" "Registra cuentas y valida credenciales." "Spring Service" "IAM"
                userQueryService = component "UserQueryService" "Consulta usuarios." "Spring Service" "IAM"
                jwtService = component "JwtService" "Emite y decodifica los JWT (implementa TokenIssuer)." "Spring Security OAuth2 JOSE" "IAM"
                securityConfig = component "SecurityConfig + SecurityCurrentUser" "Filtro JWT, reglas por rol y usuario actual (CurrentUser)." "Spring Security" "IAM"
                userRepository = component "UserRepositoryAdapter" "Persistencia de usuarios." "Spring Data JPA" "IAM"

                // Farm Management
                farmControllers = component "Farm, Field, Sector y Crop Controllers" "CRUD de /farms, /fields, /sectors y /crops." "Spring MVC RestController" "Farm"
                farmService = component "FarmService" "Crea, actualiza, lista y elimina la jerarquía del fundo." "Spring Service" "Farm"
                farmAccessService = component "FarmAccessService" "Verifica que el usuario sea propietario o administrador." "Spring Service" "Farm"
                farmRepositories = component "Farm, Field, Sector y Crop RepositoryAdapters" "Persistencia de la jerarquía del fundo." "Spring Data JPA" "Farm"

                // Devices
                deviceController = component "DeviceController" "POST, GET /api/v1/devices y PATCH /devices/{id}/sector." "Spring MVC RestController" "Devices"
                deviceService = component "DeviceService" "Registra dispositivos, los asigna a sectores y actualiza su última actividad." "Spring Service" "Devices"
                deviceRepository = component "DeviceRepository" "Persistencia de dispositivos." "Spring Data JPA" "Devices"
                sectorUsageAdapter = component "DeviceSectorUsageAdapter" "Implementa SectorDeviceUsage para Farm Management (ACL)." "Spring Component" "Devices"

                // Monitoring
                readingController = component "ReadingController" "POST /api/v1/readings y lecturas recientes por dispositivo." "Spring MVC RestController" "Monitoring"
                monitoringController = component "MonitoringController" "Historial, últimas lecturas y resumen por dispositivo." "Spring MVC RestController" "Monitoring"
                demoController = component "DemoScenarioController" "Genera lecturas simuladas de los escenarios normal, fuga y obstrucción." "Spring MVC RestController" "Monitoring"
                readingService = component "ReadingService" "Valida y registra lecturas; dispara la detección." "Spring Service" "Monitoring"
                detectionService = component "DetectionService" "Arma el SensorSnapshot y crea las alertas candidatas." "Spring Service" "Monitoring"
                detectionEngine = component "DetectionEngine" "Reglas de fuga, obstrucción y presión fuera de rango." "Spring Component" "Monitoring"
                offlineDetection = component "OfflineDetectionService" "Marca OFFLINE a los dispositivos sin actividad." "Spring @Scheduled" "Monitoring"
                readingQueryService = component "ReadingQueryService" "Historial, últimas lecturas, resumen y series." "Spring Service" "Monitoring"
                readingRepository = component "SensorReadingRepository" "Persistencia de lecturas." "Spring Data JPA" "Monitoring"

                // Irrigation
                valveController = component "ValveController" "Modo, comandos, último comando y confirmación de la válvula." "Spring MVC RestController" "Irrigation"
                valveService = component "ValveService" "Valida el modo MANUAL y los comandos pendientes; confirma comandos." "Spring Service" "Irrigation"
                valveRepositories = component "ValveCommandRepository + IrrigationSettingsRepository" "Persistencia de comandos y modos." "Spring Data JPA" "Irrigation"

                // Pest Monitoring
                pestController = component "PestObservationController" "POST y GET /api/v1/pest-observations." "Spring MVC RestController" "Pests"
                pestService = component "PestObservationService" "Valida y registra observaciones; publica PestDetected." "Spring Service" "Pests"
                pestRepository = component "PestObservationRepository" "Persistencia de observaciones." "Spring Data JPA" "Pests"

                // Alerts
                alertController = component "AlertController" "GET /api/v1/alerts y PATCH acknowledge/resolve." "Spring MVC RestController" "Alerts"
                alertService = component "AlertService" "Crea alertas sin duplicados, las reconoce y resuelve; escucha PestDetected." "Spring Service + @EventListener" "Alerts"
                alertRepository = component "AlertRepository" "Persistencia de alertas." "Spring Data JPA" "Alerts"

                // Analytics
                analyticsController = component "AnalyticsController" "GET /api/v1/analytics/dashboard y /charts." "Spring MVC RestController" "Analytics"
                dashboardController = component "DashboardController" "GET /api/v1/dashboard/{deviceId}." "Spring MVC RestController" "Analytics"
                analyticsQueryService = component "AnalyticsQueryService" "Calcula consumo, pérdida estimada y distribución de alertas." "Spring Service" "Analytics"
                dashboardService = component "DashboardService" "Vista resumida de un dispositivo." "Spring Service" "Analytics"
                weatherAdapter = component "WeatherAdapter (TS16)" "Consulta Open-Meteo y guarda el clima en caché (ACL)." "Spring Component, RestClient" "Analytics"
            }

            db = container "Database" "Persistencia de la nube; esquema versionado con Flyway." "PostgreSQL" "Database"

            edge = container "Edge API" "Recibe la telemetría del nodo, evalúa fugas, entrega comandos de válvula y sincroniza con la nube." "Python, Flask, Peewee" {
                deviceAuth = component "require_device + DeviceAuthApplicationService" "Autentica dispositivos con X-Device-Id y X-API-Key." "Flask decorator" "IAM"
                edgeDeviceRepo = component "DeviceRepository (Edge)" "Credenciales de dispositivos con clave SHA-256." "Peewee" "IAM"
                monitoringApi = component "monitoring_api" "POST /api/v1/monitoring/telemetry y GET telemetría reciente." "Flask Blueprint" "Monitoring"
                healthApi = component "health_api" "GET /api/v1/health." "Flask Blueprint" "Monitoring"
                telemetryService = component "TelemetryApplicationService" "Guarda la muestra, la evalúa y devuelve el siguiente comando." "Python" "Monitoring"
                leakGuard = component "LeakGuard" "Regla de fuga persistente (N lecturas con pérdida mayor al umbral)." "Python domain service" "Monitoring"
                telemetryRepo = component "TelemetryRecordRepository" "Muestras y su estado de sincronización." "Peewee" "Monitoring"
                irrigationApi = component "irrigation_api" "Siguiente comando, confirmación (ack) y estado de la válvula." "Flask Blueprint" "Irrigation"
                irrigationService = component "IrrigationApplicationService" "Entrega y reentrega comandos, cierre automático AUTO_SAFE y bloqueo de seguridad." "Python" "Irrigation"
                irrigationRepo = component "ValveCommandRepository + IrrigationSettingsRepository (Edge)" "Comandos y modo local." "Peewee" "Irrigation"
                pestsApi = component "pests_api" "POST /api/v1/pests/observations (solo CAMERA)." "Flask Blueprint" "Pests"
                pestEdgeService = component "PestObservationApplicationService" "Guarda observaciones pendientes de sincronizar." "Python" "Pests"
                pestEdgeRepo = component "PestObservationRepository (Edge)" "Observaciones locales." "Peewee" "Pests"
                syncWorker = component "SyncWorker + SyncService" "Descarga modo y comandos; envía confirmaciones, telemetría y observaciones." "Python thread" "Sync"
                cloudClient = component "CloudClient" "Cliente HTTP del RESTful API con login JWT y renovación ante 401 (ACL)." "requests" "Sync"
            }

            edgeDb = container "Edge Database" "Lecturas, comandos y observaciones mientras no hay internet." "SQLite" "Database"

            sectorNode = container "Sector Node Firmware" "Mide caudal y humedad, acciona la válvula y aplica el cierre local de respaldo." "C++, Arduino framework, PlatformIO (ESP32)" {
                nodeMain = component "SectorNode" "Ciclo de muestreo de 3 s, ejecución de comandos y failsafe local." "C++ class"
                flowSensors = component "FlowSensor (entrada y salida)" "Cuenta pulsos por interrupción y calcula L/min." "C++ class, ISR"
                soilSensor = component "SoilMoistureSensor" "Convierte la lectura analógica en porcentaje." "C++ class, ADC"
                actuators = component "ServoValve, PumpSwitch, Buzzer, StatusLed" "Accionan la válvula, la bomba y la alarma." "C++ classes, ESP32Servo, GPIO"
                edgeClient = component "EdgeClient" "WiFi y HTTP/JSON hacia el Edge API." "C++ class, HTTPClient, ArduinoJson"
            }

            camera = container "Camera Firmware" "Captura imágenes, detecta plagas y envía las observaciones." "C++ (ESP32-S3 AI Camera)" "Embedded"
        }

        // Relaciones de nivel contexto y contenedor
        visitante -> landing "Conoce la propuesta y solicita una demostración" "HTTPS"
        landing -> webapp "Redirige a Comenzar" "HTTPS"
        productor -> webapp "Gestiona el fundo, opera válvulas y atiende alertas" "HTTPS"
        productor -> mobile "Recibe alertas y opera válvulas"
        tecnico -> webapp "Consulta el monitoreo y atiende alertas" "HTTPS"
        tecnico -> mobile "Atiende alertas en campo"
        administrador -> webapp "Supervisa usuarios y fundos" "HTTPS"

        webapp -> api "Consume" "HTTPS/JSON, JWT"
        mobile -> api "Consume" "HTTPS/JSON, JWT"
        api -> db "Lee y escribe" "JDBC"
        api -> openMeteo "Consulta el pronóstico" "HTTPS/JSON"
        edge -> api "Sincroniza lecturas, comandos y observaciones" "HTTPS/JSON, JWT"
        edge -> edgeDb "Lee y escribe" "Peewee ORM"
        sectorNode -> edge "Envía telemetría y confirma comandos" "HTTP/JSON sobre WiFi"
        camera -> edge "Envía observaciones de plagas" "HTTP/JSON sobre WiFi"
        sectorNode -> campo "Lee sensores y acciona la válvula y la bomba" "GPIO, PWM, ADC"
        camera -> campo "Captura imágenes del cultivo" "Cámara OV"

        // Componentes del RESTful API
        webapp -> authController "Registra e inicia sesión" "HTTPS/JSON"
        webapp -> farmControllers "Gestiona la jerarquía del fundo" "HTTPS/JSON"
        webapp -> deviceController "Registra y asigna dispositivos" "HTTPS/JSON"
        webapp -> monitoringController "Consulta lecturas" "HTTPS/JSON"
        webapp -> valveController "Cambia el modo y envía comandos" "HTTPS/JSON"
        webapp -> pestController "Consulta observaciones" "HTTPS/JSON"
        webapp -> alertController "Filtra, reconoce y resuelve alertas" "HTTPS/JSON"
        webapp -> analyticsController "Consulta el dashboard" "HTTPS/JSON"
        edge -> readingController "Envía lecturas FLOW_IN, FLOW_OUT y SOIL_MOISTURE" "HTTPS/JSON"
        edge -> valveController "Descarga modo y comandos; confirma ejecución" "HTTPS/JSON"
        edge -> pestController "Envía observaciones" "HTTPS/JSON"
        edge -> authController "Inicia sesión" "HTTPS/JSON"

        authController -> authService "Usa"
        userController -> userQueryService "Usa"
        authService -> userRepository "Usa"
        authService -> jwtService "Emite el token"
        userQueryService -> userRepository "Usa"
        userRepository -> db "Lee y escribe" "JDBC"

        farmControllers -> farmService "Usa"
        farmService -> farmAccessService "Verifica acceso"
        farmService -> farmRepositories "Usa"
        farmService -> sectorUsageAdapter "¿El sector tiene dispositivos?"
        farmAccessService -> securityConfig "Obtiene el usuario actual"
        farmRepositories -> db "Lee y escribe" "JDBC"

        deviceController -> deviceService "Usa"
        deviceService -> deviceRepository "Usa"
        deviceService -> farmAccessService "Valida el sector"
        sectorUsageAdapter -> deviceRepository "Usa"
        deviceRepository -> db "Lee y escribe" "JDBC"

        readingController -> readingService "Usa"
        monitoringController -> readingQueryService "Usa"
        demoController -> readingService "Genera lecturas"
        readingService -> deviceService "Valida el dispositivo y lo marca visto"
        readingService -> readingRepository "Guarda la lectura"
        readingService -> detectionService "Dispara la evaluación"
        detectionService -> detectionEngine "Evalúa el snapshot"
        detectionService -> readingRepository "Lee la ventana de 120 s"
        detectionService -> alertService "Crea alertas candidatas"
        offlineDetection -> deviceRepository "Busca dispositivos sin actividad"
        offlineDetection -> alertService "Crea alerta DEVICE_OFFLINE"
        readingQueryService -> readingRepository "Consulta"
        readingRepository -> db "Lee y escribe" "JDBC"

        valveController -> valveService "Usa"
        valveService -> deviceService "Valida el dispositivo"
        valveService -> valveRepositories "Usa"
        valveRepositories -> db "Lee y escribe" "JDBC"

        pestController -> pestService "Usa"
        pestService -> deviceService "Valida el dispositivo"
        pestService -> farmAccessService "Valida el sector"
        pestService -> pestRepository "Usa"
        pestService -> alertService "Publica PestDetected" "Spring ApplicationEvent"
        pestRepository -> db "Lee y escribe" "JDBC"

        alertController -> alertService "Usa"
        alertService -> alertRepository "Usa"
        alertService -> farmAccessService "Verifica acceso"
        alertRepository -> db "Lee y escribe" "JDBC"

        analyticsController -> analyticsQueryService "Usa"
        dashboardController -> dashboardService "Usa"
        analyticsQueryService -> readingQueryService "Consulta lecturas"
        analyticsQueryService -> deviceService "Consulta dispositivos"
        analyticsQueryService -> alertService "Consulta alertas"
        analyticsQueryService -> pestService "Consulta observaciones"
        analyticsQueryService -> weatherAdapter "Consulta el clima"
        dashboardService -> readingService "Últimas lecturas"
        dashboardService -> valveService "Último comando"
        dashboardService -> alertService "Alertas activas"
        weatherAdapter -> openMeteo "Pronóstico" "HTTPS/JSON"

        // Componentes del Edge API
        sectorNode -> monitoringApi "POST telemetría" "HTTP/JSON"
        sectorNode -> irrigationApi "Confirma comandos" "HTTP/JSON"
        camera -> pestsApi "POST observaciones" "HTTP/JSON"
        monitoringApi -> deviceAuth "Autentica"
        irrigationApi -> deviceAuth "Autentica"
        pestsApi -> deviceAuth "Autentica"
        deviceAuth -> edgeDeviceRepo "Verifica la clave"
        monitoringApi -> telemetryService "Usa"
        telemetryService -> leakGuard "Evalúa la fuga"
        telemetryService -> telemetryRepo "Guarda la muestra"
        telemetryService -> irrigationService "Cierre automático y siguiente comando"
        irrigationApi -> irrigationService "Usa"
        irrigationService -> irrigationRepo "Usa"
        pestsApi -> pestEdgeService "Usa"
        pestEdgeService -> pestEdgeRepo "Usa"
        healthApi -> syncWorker "Estado de sincronización"
        syncWorker -> telemetryRepo "Lee pendientes"
        syncWorker -> irrigationService "Registra modo y comandos de la nube"
        syncWorker -> pestEdgeRepo "Lee pendientes"
        syncWorker -> cloudClient "Usa"
        cloudClient -> api "Llama al RESTful API" "HTTPS/JSON, JWT"
        edgeDeviceRepo -> edgeDb "Lee y escribe" "SQL"
        telemetryRepo -> edgeDb "Lee y escribe" "SQL"
        irrigationRepo -> edgeDb "Lee y escribe" "SQL"
        pestEdgeRepo -> edgeDb "Lee y escribe" "SQL"

        // Componentes del firmware
        nodeMain -> flowSensors "Mide caudal cada 3 s"
        nodeMain -> soilSensor "Lee humedad"
        nodeMain -> actuators "Abre, cierra y alarma"
        nodeMain -> edgeClient "Envía telemetría y confirmaciones"
        edgeClient -> edge "POST telemetría y ack" "HTTP/JSON sobre WiFi"
        flowSensors -> campo "Pulsos de los sensores de caudal" "GPIO interrupción"
        soilSensor -> campo "Señal analógica" "ADC"
        actuators -> campo "Servo, MOSFET de la bomba, buzzer y LED" "PWM, GPIO"

        produccion = deploymentEnvironment "Produccion" {
            deploymentNode "Nube" {
                deploymentNode "GitHub Pages" "Hosting estático" {
                    containerInstance landing
                }
                deploymentNode "Vercel" "Hosting del frontend" {
                    containerInstance webapp
                }
                deploymentNode "Render" "Web Service" {
                    deploymentNode "Contenedor Docker" "Eclipse Temurin 21" {
                        containerInstance api
                    }
                }
                deploymentNode "PostgreSQL gestionado" "Servidor de base de datos" {
                    containerInstance db
                }
                deploymentNode "Firebase App Distribution" "Distribución del APK" {
                    containerInstance mobile
                }
            }
            deploymentNode "Fundo del productor" {
                deploymentNode "Computadora del fundo" "Windows, macOS o Linux con Python 3.9+" {
                    containerInstance edge
                    containerInstance edgeDb
                }
                deploymentNode "ESP32 DevKit" "Nodo de sector" {
                    containerInstance sectorNode
                }
                deploymentNode "ESP32-S3 AI Camera" "Cámara de plagas" {
                    containerInstance camera
                }
            }
        }
    }

    views {
        systemLandscape "SystemLandscape" "System Landscape de AgroLeak" {
            include *
            autoLayout lr
        }

        systemContext agroleak "SystemContext" "Context Diagram de AgroLeak" {
            include *
            autoLayout lr
        }

        container agroleak "Containers" "Container Diagram de AgroLeak" {
            include *
            autoLayout lr
        }

        component api "Components-IAM" "RESTful API: IAM" {
            include authController userController authService userQueryService jwtService securityConfig userRepository webapp edge db
            autoLayout lr
        }
        component edge "Components-IAM-Edge" "Edge API: IAM" {
            include deviceAuth edgeDeviceRepo monitoringApi irrigationApi pestsApi edgeDb
            autoLayout lr
        }
        component api "Components-FarmManagement" "RESTful API: Farm Management" {
            include farmControllers farmService farmAccessService farmRepositories sectorUsageAdapter securityConfig webapp db
            autoLayout lr
        }
        component api "Components-Devices" "RESTful API: Devices" {
            include deviceController deviceService deviceRepository sectorUsageAdapter farmAccessService webapp db
            autoLayout lr
        }
        component api "Components-Monitoring" "RESTful API: Monitoring" {
            include readingController monitoringController demoController readingService detectionService detectionEngine offlineDetection readingQueryService readingRepository deviceService alertService deviceRepository webapp edge db
            autoLayout lr
        }
        component edge "Components-Monitoring-Edge" "Edge API: Monitoring y sincronización" {
            include monitoringApi healthApi telemetryService leakGuard telemetryRepo deviceAuth irrigationService syncWorker cloudClient sectorNode api edgeDb
            autoLayout lr
        }
        component sectorNode "Components-SectorNode" "Firmware del nodo de sector" {
            include *
            autoLayout lr
        }
        component api "Components-Irrigation" "RESTful API: Irrigation" {
            include valveController valveService valveRepositories deviceService webapp edge db
            autoLayout lr
        }
        component edge "Components-Irrigation-Edge" "Edge API: Irrigation" {
            include irrigationApi irrigationService irrigationRepo telemetryService deviceAuth syncWorker sectorNode edgeDb
            autoLayout lr
        }
        component api "Components-PestMonitoring" "RESTful API: Pest Monitoring" {
            include pestController pestService pestRepository deviceService farmAccessService alertService webapp edge db
            autoLayout lr
        }
        component edge "Components-PestMonitoring-Edge" "Edge API: Pest Monitoring" {
            include pestsApi pestEdgeService pestEdgeRepo deviceAuth syncWorker cloudClient camera api edgeDb
            autoLayout lr
        }
        component api "Components-Alerts" "RESTful API: Alerts" {
            include alertController alertService alertRepository detectionService offlineDetection pestService farmAccessService webapp db
            autoLayout lr
        }
        component api "Components-Analytics" "RESTful API: Analytics" {
            include analyticsController dashboardController analyticsQueryService dashboardService weatherAdapter readingQueryService readingService deviceService alertService pestService valveService webapp openMeteo
            autoLayout lr
        }

        deployment agroleak "Produccion" "Deployment" "Deployment Diagram de AgroLeak" {
            include *
            autoLayout lr
        }

        styles {
            element "Person" {
                shape Person
                background #0b4f3c
                color #ffffff
            }
            element "Software System" {
                background #247a59
                color #ffffff
            }
            element "External" {
                background #8a8a8a
                color #ffffff
            }
            element "Container" {
                background #2f9e74
                color #ffffff
            }
            element "Component" {
                background #a9dfc5
                color #071a18
            }
            element "Database" {
                shape Cylinder
            }
            element "Web Browser" {
                shape WebBrowser
            }
            element "Mobile App" {
                shape MobileDevicePortrait
            }
        }
    }
}
