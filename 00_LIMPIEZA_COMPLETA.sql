-- ============================================================================
-- LIMPIEZA COMPLETA: Eliminar BD existente y recrear desde cero
-- ============================================================================
-- ADVERTENCIA: Este script ELIMINA la base de datos completamente
-- Usar solo cuando quieras empezar de cero
-- ============================================================================

DROP DATABASE IF EXISTS `sistema_reclutamiento_seguro_avanzado`;

-- Ahora proceder con la creación limpia
CREATE DATABASE `sistema_reclutamiento_seguro_avanzado` 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE `sistema_reclutamiento_seguro_avanzado`;

-- ============================================================================
-- Base de datos creada exitosamente - Proceder con el resto de módulos
-- ============================================================================
