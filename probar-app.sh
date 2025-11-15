#!/bin/bash

echo "🚀 Probando la aplicación Billetera..."
echo ""

# 1. Verificar que el contenedor MariaDB está corriendo
echo "📋 Paso 1: Verificando contenedor MariaDB..."
if docker ps | grep -q my-mariadb-container; then
    echo "✅ Contenedor MariaDB está corriendo"
else
    echo "❌ ERROR: El contenedor my-mariadb-container no está corriendo"
    echo "   Por favor, inicia tu contenedor MariaDB primero"
    exit 1
fi

# 2. Verificar que está en la red
echo ""
echo "📋 Paso 2: Verificando red doli-brik..."
if docker network ls | grep -q doli-brik; then
    echo "✅ Red doli-brik existe"
    
    # Verificar si el contenedor está en la red
    if docker network inspect doli-brik | grep -q my-mariadb-container; then
        echo "✅ Contenedor MariaDB está en la red doli-brik"
    else
        echo "⚠️  Contenedor MariaDB no está en la red. Conectándolo..."
        docker network connect doli-brik my-mariadb-container
        echo "✅ Conectado a la red"
    fi
else
    echo "⚠️  Red doli-brik no existe. Creándola..."
    docker network create doli-brik
    docker network connect doli-brik my-mariadb-container
    echo "✅ Red creada y contenedor conectado"
fi

# 3. Crear la base de datos si no existe
echo ""
echo "📋 Paso 3: Verificando base de datos billetera..."
DB_EXISTS=$(docker exec my-mariadb-container mysql -u fer -p123 -e "SHOW DATABASES LIKE 'billetera';" 2>/dev/null | grep -c billetera || echo "0")

if [ "$DB_EXISTS" -eq "0" ]; then
    echo "⚠️  Base de datos billetera no existe. Creándola..."
    docker exec -i my-mariadb-container mysql -u fer -p123 -e "CREATE DATABASE IF NOT EXISTS billetera CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;" 2>/dev/null
    echo "✅ Base de datos creada"
else
    echo "✅ Base de datos billetera ya existe"
fi

# 4. Construir y ejecutar la aplicación
echo ""
echo "📋 Paso 4: Construyendo y ejecutando la aplicación..."
echo "   Esto puede tardar unos minutos la primera vez..."
docker-compose up --build -d

# 5. Esperar a que la aplicación inicie
echo ""
echo "📋 Paso 5: Esperando a que la aplicación inicie..."
sleep 10

# 6. Verificar que funciona
echo ""
echo "📋 Paso 6: Verificando que la aplicación funciona..."
for i in {1..30}; do
    if curl -s http://localhost:8080/api/health > /dev/null 2>&1; then
        echo "✅ ¡Aplicación funcionando correctamente!"
        echo ""
        echo "🌐 Puedes acceder a:"
        echo "   - Vista web: http://localhost:8080"
        echo "   - API health: http://localhost:8080/api/health"
        echo ""
        echo "📊 Ver logs: docker-compose logs -f billetera-app"
        exit 0
    fi
    echo "   Esperando... ($i/30)"
    sleep 2
done

echo "❌ La aplicación no respondió después de 60 segundos"
echo "   Revisa los logs con: docker-compose logs billetera-app"
exit 1

