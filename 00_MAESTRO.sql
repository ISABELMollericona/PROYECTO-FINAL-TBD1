-- ============================================================================
-- ARCHIVO MAESTRO: Crear Base de Datos Completa desde Cero
-- ============================================================================
-- OPCIÓN 1: Crear desde cero (RECOMENDADO para primera vez)
-- OPCIÓN 2: Si existe BD vieja, ejecutar primero: 00_LIMPIEZA_COMPLETA.sql
-- ============================================================================

-- PASO 1: Inicializar base de datos
SOURCE ./BD/01_INICIALIZACION.sql

-- PASO 2: Crear tablas
SOURCE ./BD/02_TABLAS.sql

-- PASO 3: Crear roles y usuarios
SOURCE ./BD/03_ROLES_USUARIOS.sql

-- PASO 4: Crear funciones
SOURCE ./BD/04_FUNCIONES.sql

-- PASO 5: Crear procedimientos
SOURCE ./BD/05_PROCEDIMIENTOS.sql

-- PASO 6: Crear triggers
SOURCE ./BD/06_TRIGGERS.sql

-- PASO 7: Crear vistas
SOURCE ./BD/07_VISTAS.sql

-- PASO 8: Configurar eventos
SOURCE ./BD/08_EVENTOS.sql

-- PASO 9: Asignar permisos
SOURCE ./BD/09_PERMISOS.sql

-- PASO 10: Insertar datos iniciales
SOURCE ./BD/10_DATOS_INICIALES.sql

-- PASO 11: Ejemplos de prueba y scripts de validación
SOURCE ./BD/11_EJEMPLOS_PRUEBA.sql

-- ============================================================================
-- ✓ BASE DE DATOS CREADA EXITOSAMENTE
-- ============================================================================
SELECT '✓ Sistema de Reclutamiento Seguro - Base de Datos Creada' AS status;
SELECT DATABASE() AS base_de_datos_activa;
SELECT COUNT(*) AS tablas_creadas FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = DATABASE();

