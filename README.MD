# 💼 Billetera

Aplicación web de billetera para registrar y gestionar información.

## 🚀 Tecnologías

- **Java 17**
- **Spring Boot 3.2.0**
- **Spring Data JPA**
- **MariaDB** (base de datos en Docker)
- **Thymeleaf** (vistas HTML con Tailwind CSS)
- **Maven** (gestión de dependencias)
- **Docker** (containerización)

## 📋 Requisitos Previos

- Java 17 o superior (solo para desarrollo local)
- Maven 3.6+ (solo para desarrollo local)
- **Docker** y **Docker Compose** (requerido)
- Red Docker `doli-brik` (debe existir previamente)

## 🐳 Ejecutar con Docker (Recomendado)

### 1. Verificar que el contenedor MariaDB está corriendo

Asegúrate de que tu contenedor `my-mariadb-container` esté corriendo y en la red `doli-brik`:

```bash
# Verificar que el contenedor existe y está corriendo
docker ps | grep my-mariadb-container

# Verificar que la red existe
docker network ls | grep doli-brik
```

Si la red no existe, créala:
```bash
docker network create doli-brik
```

Si el contenedor MariaDB no está en la red, conéctalo:
```bash
docker network connect doli-brik my-mariadb-container
```

### 2. Construir y ejecutar la aplicación

```bash
# Construir y levantar solo la aplicación (la BD ya está corriendo)
docker-compose up --build

# O en modo detached (segundo plano)
docker-compose up -d --build
```

La aplicación estará disponible en: `http://localhost:8080`

### 3. Ver logs

```bash
# Ver logs de la aplicación
docker-compose logs -f billetera-app

# O directamente con docker
docker logs -f billetera-app
```

### 4. Detener la aplicación

```bash
# Detener solo la aplicación (no afecta a MariaDB)
docker-compose down
```

## 🛠️ Desarrollo Local (sin Docker)

Si prefieres ejecutar la aplicación localmente (sin dockerizar):

### 1. Instalar dependencias

```bash
mvn clean install
```

### 2. Verificar Base de Datos

Asegúrate de que tu contenedor MariaDB (`my-mariadb-container`) esté corriendo:

```bash
docker ps | grep my-mariadb-container
```

### 3. Ejecutar la aplicación

```bash
mvn spring-boot:run
```

O desde tu IDE, ejecuta la clase:
```
com.billetera.BilleteraApplication
```

**Nota:** Si ejecutas localmente, cambia en `application.properties`:
```properties
spring.datasource.url=jdbc:mariadb://localhost:3306/billetera
```

## ✅ Verificar que funciona

### Verificar API REST

```bash
curl http://localhost:8080/api/health
```

Deberías recibir:
```json
{
  "status": "ok",
  "message": "Servidor funcionando correctamente"
}
```

### Verificar Vista Web

Abre en tu navegador: `http://localhost:8080`

## 📁 Estructura del Proyecto

```
billetera/
├── src/
│   ├── main/
│   │   ├── java/com/billetera/
│   │   │   ├── BilleteraApplication.java    # Clase principal
│   │   │   ├── controller/                   # Controladores
│   │   │   │   ├── HealthController.java     # API REST
│   │   │   │   └── HomeController.java       # Vistas HTML
│   │   │   ├── service/                      # Lógica de negocio (crear después)
│   │   │   ├── repository/                   # Repositorios JPA (crear después)
│   │   │   ├── model/                        # Entidades (crear después)
│   │   │   └── config/                       # Configuraciones (crear después)
│   │   └── resources/
│   │       ├── templates/                    # Vistas Thymeleaf
│   │       │   └── index.html
│   │       ├── application.properties        # Configuración principal
│   │       ├── application-dev.properties    # Configuración desarrollo
│   │       └── application-docker.properties # Configuración Docker
│   └── test/                                 # Tests (crear después)
├── Dockerfile                                # Imagen Docker de la app
├── docker-compose.yml                        # Orquestación de servicios
├── .dockerignore                             # Archivos a ignorar en Docker
├── pom.xml                                   # Configuración Maven
└── README.MD
```

## 🔧 Configuración de Base de Datos

La aplicación está configurada para conectarse a MariaDB con:

- **Host:** `my-mariadb-container` (nombre del contenedor en Docker)
- **Puerto:** `3306`
- **Base de datos:** `billetera`
- **Usuario:** `fer`
- **Contraseña:** `123`
- **Red Docker:** `doli-brik`

Estos valores están en:
- `src/main/resources/application.properties` (desarrollo local)
- `docker-compose.yml` (variables de entorno para Docker)

### 📊 ¿La base de datos se crea sola?

**Depende de cómo configuraste tu contenedor MariaDB:**

1. **La base de datos `billetera` NO se crea automáticamente**:
   - ❌ Necesitas crearla manualmente (es una base de datos nueva para este proyecto)
   - Usa el script en `scripts/crear-base-datos.sql` o ejecuta:
   ```sql
   CREATE DATABASE IF NOT EXISTS billetera CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
   ```

3. **Las tablas dentro de la base de datos**:
   - ✅ Se crean automáticamente por Spring Boot cuando defines entidades JPA
   - Esto funciona porque tienes `spring.jpa.hibernate.ddl-auto=update` en `application.properties`
   - Cuando crees tus entidades (modelos), Spring Boot creará las tablas automáticamente

### 🔍 Verificar si la base de datos existe

```bash
# Conectarte al contenedor MariaDB
docker exec -it my-mariadb-container mysql -u fer -p123

# Dentro de MySQL, ejecutar:
SHOW DATABASES;
USE billetera;
SHOW TABLES;
```

### 📝 Crear la base de datos manualmente (si no existe)

**Opción 1: Desde el contenedor**
```bash
docker exec -it my-mariadb-container mysql -u fer -p123 -e "CREATE DATABASE IF NOT EXISTS billetera CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
```

**Opción 2: Usando el script SQL**
```bash
docker exec -i my-mariadb-container mysql -u fer -p123 < scripts/crear-base-datos.sql
```

**Opción 3: Desde dentro del contenedor**
```bash
docker exec -it my-mariadb-container mysql -u fer -p123
```
Luego ejecuta:
```sql
CREATE DATABASE IF NOT EXISTS billetera CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

## 🐳 Comandos Docker Útiles

```bash
# Reconstruir solo la aplicación
docker-compose build billetera-app

# Reiniciar solo la aplicación
docker-compose restart billetera-app

# Entrar al contenedor de la aplicación
docker exec -it billetera-app sh

# Ver estado de los contenedores
docker-compose ps

# Limpiar todo (¡cuidado! borra volúmenes)
docker-compose down -v
```

## 🔧 Próximos Pasos

1. **Crear las entidades/modelos**
   - Define qué información quieres almacenar en la billetera

2. **Crear repositorios y servicios**
   - Implementa la lógica de negocio

3. **Crear controladores y vistas**
   - Expone los endpoints y crea las vistas con Tailwind CSS

4. **Agregar funcionalidades**
   - CRUD completo, autenticación, etc.

## 📝 Notas

- La aplicación usa **MariaDB** (compatible con MySQL)
- Spring Boot creará automáticamente las tablas si usas `spring.jpa.hibernate.ddl-auto=update`
- Las vistas usan **Tailwind CSS** vía CDN
- La aplicación está dockerizada y lista para producción
- Los datos de MariaDB se persisten en `./mariadb-data/`

## 🚨 Solución de Problemas

### Error: "Network doli-brik not found"
```bash
docker network create doli-brik
```

### Error: "Cannot connect to database"
- Verifica que el contenedor MariaDB esté corriendo: `docker-compose ps`
- Verifica los logs: `docker-compose logs mariadb`
- Asegúrate de que ambos contenedores estén en la misma red

### Error: "Port 8080 already in use"
- Cambia el puerto en `docker-compose.yml` o detén el proceso que usa el puerto 8080
