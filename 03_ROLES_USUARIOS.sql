-- ============================================================================
-- ROLES Y USUARIOS - SEGURIDAD MYSQL
-- ============================================================================

-- ============================================================================
-- CREAR ROLES
-- ============================================================================
CREATE ROLE 'rol_admin'@'localhost';
CREATE ROLE 'rol_reclutador'@'localhost';
CREATE ROLE 'rol_auditor'@'localhost';
CREATE ROLE 'rol_solo_lectura'@'localhost';
CREATE ROLE 'rol_app_interno'@'localhost';

-- ============================================================================
-- ASIGNAR PERMISOS AL ROL ADMIN - Acceso total a la BD
-- ============================================================================
GRANT ALL PRIVILEGES ON sistema_reclutamiento_seguro_avanzado.* 
  TO 'rol_admin'@'localhost';
GRANT GRANT OPTION ON sistema_reclutamiento_seguro_avanzado.* 
  TO 'rol_admin'@'localhost';

-- ============================================================================
-- ASIGNAR PERMISOS AL ROL RECLUTADOR - Acceso a gestión de vacantes y postulaciones
-- ============================================================================
GRANT SELECT, INSERT, UPDATE ON sistema_reclutamiento_seguro_avanzado.vacantes 
  TO 'rol_reclutador'@'localhost';
GRANT SELECT, INSERT, UPDATE ON sistema_reclutamiento_seguro_avanzado.postulaciones 
  TO 'rol_reclutador'@'localhost';
GRANT SELECT ON sistema_reclutamiento_seguro_avanzado.postulantes 
  TO 'rol_reclutador'@'localhost';
GRANT SELECT ON sistema_reclutamiento_seguro_avanzado.usuarios_app 
  TO 'rol_reclutador'@'localhost';
GRANT SELECT ON sistema_reclutamiento_seguro_avanzado.departamentos 
  TO 'rol_reclutador'@'localhost';
GRANT SELECT ON sistema_reclutamiento_seguro_avanzado.evaluacion_ia 
  TO 'rol_reclutador'@'localhost';
GRANT SELECT ON sistema_reclutamiento_seguro_avanzado.historial_estados 
  TO 'rol_reclutador'@'localhost';
GRANT EXECUTE ON sistema_reclutamiento_seguro_avanzado.* 
  TO 'rol_reclutador'@'localhost';

-- ============================================================================
-- ASIGNAR PERMISOS AL ROL AUDITOR - Solo lectura + auditoría
-- ============================================================================
GRANT SELECT ON sistema_reclutamiento_seguro_avanzado.* 
  TO 'rol_auditor'@'localhost';
GRANT SELECT ON sistema_reclutamiento_seguro_avanzado.logs_auditoria 
  TO 'rol_auditor'@'localhost';
GRANT SELECT ON sistema_reclutamiento_seguro_avanzado.intentos_login 
  TO 'rol_auditor'@'localhost';
GRANT EXECUTE ON sistema_reclutamiento_seguro_avanzado.* 
    TO 'rol_auditor'@'localhost';

-- ============================================================================
-- ASIGNAR PERMISOS AL ROL SOLO LECTURA - Acceso mínimo, solo lectura
-- ============================================================================
GRANT SELECT ON sistema_reclutamiento_seguro_avanzado.vacantes 
  TO 'rol_solo_lectura'@'localhost';
GRANT SELECT ON sistema_reclutamiento_seguro_avanzado.postulaciones 
  TO 'rol_solo_lectura'@'localhost';
GRANT SELECT ON sistema_reclutamiento_seguro_avanzado.departamentos 
  TO 'rol_solo_lectura'@'localhost';

-- ============================================================================
-- ASIGNAR PERMISOS AL ROL APP INTERNO - Acceso de la aplicación
-- ============================================================================
-- La aplicación puede leer casi todo pero solo modifica a través de stored procedures
GRANT SELECT ON sistema_reclutamiento_seguro_avanzado.* 
  TO 'rol_app_interno'@'localhost';
GRANT INSERT, UPDATE ON sistema_reclutamiento_seguro_avanzado.usuarios_app 
  TO 'rol_app_interno'@'localhost';
GRANT INSERT, UPDATE ON sistema_reclutamiento_seguro_avanzado.postulantes 
  TO 'rol_app_interno'@'localhost';
GRANT INSERT, UPDATE ON sistema_reclutamiento_seguro_avanzado.postulaciones 
  TO 'rol_app_interno'@'localhost';
GRANT INSERT ON sistema_reclutamiento_seguro_avanzado.intentos_login 
  TO 'rol_app_interno'@'localhost';
GRANT INSERT, UPDATE ON sistema_reclutamiento_seguro_avanzado.sesiones_activas 
  TO 'rol_app_interno'@'localhost';
GRANT INSERT ON sistema_reclutamiento_seguro_avanzado.logs_auditoria 
  TO 'rol_app_interno'@'localhost';
GRANT EXECUTE ON sistema_reclutamiento_seguro_avanzado.* 
  TO 'rol_app_interno'@'localhost';

-- ============================================================================
-- CREAR USUARIOS MYSQL
-- ============================================================================

CREATE USER 'admin_rrhh'@'localhost' IDENTIFIED BY 'AdminSecure#2024!Pass123';
GRANT 'rol_admin'@'localhost' TO 'admin_rrhh'@'localhost';
SET DEFAULT ROLE 'rol_admin'@'localhost' TO 'admin_rrhh'@'localhost';

CREATE USER 'reclutador_user'@'localhost' IDENTIFIED BY 'Reclutador#2024!Pass456';
GRANT 'rol_reclutador'@'localhost' TO 'reclutador_user'@'localhost';
SET DEFAULT ROLE 'rol_reclutador'@'localhost' TO 'reclutador_user'@'localhost';

CREATE USER 'auditor_user'@'localhost' IDENTIFIED BY 'Auditor#2024!Pass789';
GRANT 'rol_auditor'@'localhost' TO 'auditor_user'@'localhost';
SET DEFAULT ROLE 'rol_auditor'@'localhost' TO 'auditor_user'@'localhost';

CREATE USER 'readonly_user'@'localhost' IDENTIFIED BY 'ReadOnly#2024!Pass101';
GRANT 'rol_solo_lectura'@'localhost' TO 'readonly_user'@'localhost';
SET DEFAULT ROLE 'rol_solo_lectura'@'localhost' TO 'readonly_user'@'localhost';

CREATE USER 'app_user'@'localhost' IDENTIFIED BY 'AppInternal#2024!Pass202';
GRANT 'rol_app_interno'@'localhost' TO 'app_user'@'localhost';
SET DEFAULT ROLE 'rol_app_interno'@'localhost' TO 'app_user'@'localhost';

-- ============================================================================
-- ACTIVAR ROLES POR DEFECTO EN TODA LA SESIÓN
-- ============================================================================
GRANT 'rol_admin'@'localhost', 'rol_reclutador'@'localhost', 'rol_auditor'@'localhost', 
      'rol_solo_lectura'@'localhost', 'rol_app_interno'@'localhost' 
TO 'admin_rrhh'@'localhost';
