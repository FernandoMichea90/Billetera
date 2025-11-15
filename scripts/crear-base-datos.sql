-- Script para crear la base de datos si no existe
-- Ejecutar este script en MariaDB si la base de datos 'billetera' no existe

CREATE DATABASE IF NOT EXISTS billetera CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Verificar que se creó
SHOW DATABASES LIKE 'billetera';

