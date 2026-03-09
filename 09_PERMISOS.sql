-- ============================================================================
-- PERMISOS - GRANTS POR ROL Y USUARIO
-- ============================================================================

-- ============================================================================
-- ROL ADMIN - Acceso total con DELETE
-- ============================================================================
GRANT ALL PRIVILEGES ON sistema_reclutamiento_seguro_avanzado.* 
  TO 'rol_admin'@'localhost';

GRANT GRANT OPTION ON sistema_reclutamiento_seguro_avanzado.* 
  TO 'rol_admin'@'localhost';

GRANT DELETE ON sistema_reclutamiento_seguro_avanzado.* 
  TO 'rol_admin'@'localhost';

-- ============================================================================
-- ROL RECLUTADOR - Gestión de vacantes y postulaciones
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
-- ROL AUDITOR - Solo lectura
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
-- ROL SOLO LECTURA - Acceso mínimo
-- ============================================================================
GRANT SELECT ON sistema_reclutamiento_seguro_avanzado.vacantes 
  TO 'rol_solo_lectura'@'localhost';

GRANT SELECT ON sistema_reclutamiento_seguro_avanzado.postulaciones 
  TO 'rol_solo_lectura'@'localhost';

GRANT SELECT ON sistema_reclutamiento_seguro_avanzado.departamentos 
  TO 'rol_solo_lectura'@'localhost';

-- ============================================================================
-- ROL APP INTERNO - Aplicación interna con DELETE limitado
-- ============================================================================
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

GRANT DELETE ON sistema_reclutamiento_seguro_avanzado.sesiones_activas 
  TO 'rol_app_interno'@'localhost';

GRANT INSERT ON sistema_reclutamiento_seguro_avanzado.logs_auditoria 
  TO 'rol_app_interno'@'localhost';

GRANT EXECUTE ON sistema_reclutamiento_seguro_avanzado.* 
  TO 'rol_app_interno'@'localhost';

-- ============================================================================
-- ASIGNACIÓN DE ROLES A USUARIOS
-- ============================================================================
GRANT 'rol_admin'@'localhost' TO 'admin_rrhh'@'localhost';

GRANT 'rol_reclutador'@'localhost' TO 'reclutador_user'@'localhost';

GRANT 'rol_auditor'@'localhost' TO 'auditor_user'@'localhost';

GRANT 'rol_solo_lectura'@'localhost' TO 'readonly_user'@'localhost';

GRANT 'rol_app_interno'@'localhost' TO 'app_user'@'localhost';

-- ============================================================================
-- ROLES POR DEFECTO PARA ADMIN
-- ============================================================================
GRANT 'rol_admin'@'localhost', 'rol_reclutador'@'localhost', 'rol_auditor'@'localhost', 
      'rol_solo_lectura'@'localhost', 'rol_app_interno'@'localhost' 
TO 'admin_rrhh'@'localhost';

