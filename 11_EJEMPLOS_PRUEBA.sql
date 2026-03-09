-- ============================================================================
-- EJEMPLOS DE PRUEBA - CASOS DE USO DEL SISTEMA
-- ============================================================================

-- ============================================================================
-- 1. PRUEBA: Registrar usuario (Postulante)
-- ============================================================================
-- Este ejemplo registra un nuevo postulante en el sistema
DELIMITER $$

CREATE PROCEDURE sp_prueba_registrar_postulante()
BEGIN
    DECLARE p_id_usuario INT;
    DECLARE p_resultado VARCHAR(255);
    
    CALL sp_registrar_usuario(
        'juan.perez@email.com',      -- email
        'JuanPerez123!',             -- password (encriptado internamente)
        'Ingeniero de Alimentos',    -- rol_nombre (se resuelve a rol_id)
        1,                           -- activo
        p_id_usuario,                -- OUT: id asignado
        p_resultado                  -- OUT: mensaje resultado
    );
    
    SELECT CONCAT('Usuario registrado: ', p_id_usuario, ' - ', p_resultado) AS resultado;
END$$

DELIMITER ;

-- Ejecutar: CALL sp_prueba_registrar_postulante();


-- ============================================================================
-- 2. PRUEBA: Autenticar usuario
-- ============================================================================
-- Este ejemplo autentica un usuario y registra el intento
DELIMITER $$

CREATE PROCEDURE sp_prueba_autenticar()
BEGIN
    DECLARE p_id_usuario INT;
    DECLARE p_resultado VARCHAR(255);
    
    CALL sp_autenticar_usuario(
        'admin_rrhh',                -- nombre_usuario
        'AdminSecure#2024!Pass123',  -- password
        '192.168.1.100',             -- ip_origen
        p_id_usuario,                -- OUT: id del usuario (NULL si falla)
        p_resultado                  -- OUT: mensaje resultado
    );
    
    SELECT CONCAT('Autenticación: ', p_resultado, ' - ID Usuario: ', COALESCE(p_id_usuario, 'N/A')) AS resultado;
END$$

DELIMITER ;

-- Ejecutar: CALL sp_prueba_autenticar();


-- ============================================================================
-- 3. PRUEBA: Crear una vacante
-- ============================================================================
-- Este ejemplo crea una nueva vacante en el sistema
DELIMITER $$

CREATE PROCEDURE sp_prueba_crear_vacante()
BEGIN
    DECLARE p_id_vacante INT;
    DECLARE p_resultado VARCHAR(255);
    
    -- Asumir que el usuario admin_rrhh tiene id_usuario = 1
    CALL sp_crear_vacante(
        'Ingeniero Senior de Alimentos',          -- titulo
        'Posición senior para innovación en procesos',  -- descripcion
        1,                                         -- id_departamento (Recursos Humanos)
        3000.00,                                   -- salario_minimo
        4500.00,                                   -- salario_maximo
        'Experiencia: 5+ años, Maestría en Ingeniería',  -- requisitos
        1,                                         -- cantidad_posiciones
        1,                                         -- id_usuario_creador (admin)
        '192.168.1.50',                           -- ip_origen
        p_id_vacante,                             -- OUT: id de la vacante
        p_resultado                               -- OUT: mensaje resultado
    );
    
    SELECT CONCAT('Vacante creada: ID=', p_id_vacante, ' - ', p_resultado) AS resultado;
END$$

DELIMITER ;

-- Ejecutar: CALL sp_prueba_crear_vacante();


-- ============================================================================
-- 4. PRUEBA: Crear postulación
-- ============================================================================
-- Este ejemplo simula una postulación de un candidato a una vacante
DELIMITER $$

CREATE PROCEDURE sp_prueba_crear_postulacion()
BEGIN
    DECLARE p_id_postulacion INT;
    DECLARE p_resultado VARCHAR(255);
    
    -- Asumir que existe vacante id=1 y postulante id=1
    CALL sp_crear_postulacion(
        1,                                         -- id_vacante
        1,                                         -- id_postulante
        '192.168.1.100',                          -- ip_origen
        p_id_postulacion,                         -- OUT: id de la postulación
        p_resultado                               -- OUT: mensaje resultado
    );
    
    SELECT CONCAT('Postulación creada: ID=', p_id_postulacion, ' - ', p_resultado) AS resultado;
END$$

DELIMITER ;

-- Ejecutar: CALL sp_prueba_crear_postulacion();


-- ============================================================================
-- 5. PRUEBA: Cambiar estado de postulación
-- ============================================================================
-- Este ejemplo cambia el estado de una postulación
DELIMITER $$

CREATE PROCEDURE sp_prueba_cambiar_estado_postulacion()
BEGIN
    DECLARE p_resultado VARCHAR(255);
    
    -- Asumir que existe postulación id=1
    CALL sp_cambiar_estado_postulacion(
        1,                                         -- id_postulacion
        'en_evaluacion',                          -- estado_nuevo
        'Primera evaluación de currículum',       -- motivo_cambio
        1,                                         -- id_usuario_cambio (admin)
        '192.168.1.50',                           -- ip_origen
        p_resultado                               -- OUT: mensaje resultado
    );
    
    SELECT CONCAT('Estado actualizado: ', p_resultado) AS resultado;
END$$

DELIMITER ;

-- Ejecutar: CALL sp_prueba_cambiar_estado_postulacion();


-- ============================================================================
-- 6. PRUEBA: Generar evaluación IA
-- ============================================================================
-- Este ejemplo genera una evaluación automática para una postulación
DELIMITER $$

CREATE PROCEDURE sp_prueba_generar_evaluacion()
BEGIN
    DECLARE p_id_evaluacion INT;
    DECLARE p_resultado VARCHAR(255);
    
    CALL sp_generar_evaluacion(
        1,                                         -- id_postulacion
        80.5,                                      -- score_experiencia
        85.0,                                      -- score_educacion
        90.0,                                      -- score_habilidades
        75.5,                                      -- score_disponibilidad
        'Excelente candidato',                    -- recomendacion
        1,                                         -- id_usuario_creador (admin)
        '192.168.1.50',                           -- ip_origen
        p_id_evaluacion,                          -- OUT: id de la evaluación
        p_resultado                               -- OUT: mensaje resultado
    );
    
    SELECT CONCAT('Evaluación generada: ID=', p_id_evaluacion, ' - ', p_resultado) AS resultado;
END$$

DELIMITER ;

-- Ejecutar: CALL sp_prueba_generar_evaluacion();


-- ============================================================================
-- 7. PRUEBA: Generar ranking
-- ============================================================================
-- Este ejemplo genera un ranking de candidatos para una vacante
DELIMITER $$

CREATE PROCEDURE sp_prueba_generar_ranking()
BEGIN
    DECLARE p_resultado VARCHAR(255);
    
    CALL sp_generar_ranking(
        1,                                         -- id_vacante
        1,                                         -- id_usuario (admin)
        '192.168.1.50',                           -- ip_origen
        p_resultado                               -- OUT: mensaje resultado
    );
    
    SELECT CONCAT('Ranking generado: ', p_resultado) AS resultado;
END$$

DELIMITER ;

-- Ejecutar: CALL sp_prueba_generar_ranking();


-- ============================================================================
-- 8. PRUEBA: Consultar vista ranking público
-- ============================================================================
-- Este ejemplo consulta el ranking público disponible para candidatos
SELECT 
    id_postulante,
    email,
    titulo_vacante,
    puntuacion AS puntuacion_final,
    estado_postulacion,
    fecha_postulacion
FROM vista_ranking_publico
ORDER BY puntuacion DESC
LIMIT 10;


-- ============================================================================
-- 9. PRUEBA: Consultar logs de auditoría
-- ============================================================================
-- Este ejemplo visualiza los registros de auditoría del sistema
SELECT 
    id_log,
    id_usuario_app,
    tipo_operacion,
    tabla_afectada,
    fecha_hora,
    descripcion
FROM vista_auditoria
WHERE fecha_hora >= DATE_SUB(NOW(), INTERVAL 1 DAY)
ORDER BY fecha_hora DESC
LIMIT 20;


-- ============================================================================
-- 10. PRUEBA: Reporte general del sistema
-- ============================================================================
-- Este ejemplo genera un reporte consolidado del sistema
DELIMITER $$

CREATE PROCEDURE sp_prueba_reporte_general()
BEGIN
    DECLARE p_total_usuarios INT;
    DECLARE p_total_vacantes INT;
    DECLARE p_total_postulaciones INT;
    DECLARE p_postulantes_registrados INT;
    DECLARE p_vacantes_activas INT;
    DECLARE p_postulaciones_contratadas INT;
    
    CALL sp_reporte_general(
        p_total_usuarios,
        p_total_vacantes,
        p_total_postulaciones,
        p_postulantes_registrados,
        p_vacantes_activas,
        p_postulaciones_contratadas
    );
    
    SELECT 
        p_total_usuarios AS 'Usuarios Activos',
        p_total_vacantes AS 'Total Vacantes',
        p_total_postulaciones AS 'Total Postulaciones',
        p_postulantes_registrados AS 'Postulantes',
        p_vacantes_activas AS 'Vacantes Activas',
        p_postulaciones_contratadas AS 'Contratados';
END$$

DELIMITER ;

-- Ejecutar: CALL sp_prueba_reporte_general();


-- ============================================================================
-- 11. PRUEBA: Reporte por departamento
-- ============================================================================
-- Este ejemplo genera métricas específicas por departamento
DELIMITER $$

CREATE PROCEDURE sp_prueba_reporte_departamento()
BEGIN
    DECLARE p_total_vacantes INT;
    DECLARE p_vacantes_activas INT;
    DECLARE p_total_postulaciones INT;
    DECLARE p_total_contratados INT;
    DECLARE p_promedio_score DECIMAL(5,2);
    
    -- Reporte del departamento 1 (Recursos Humanos)
    CALL sp_reporte_departamento(
        1,
        p_total_vacantes,
        p_vacantes_activas,
        p_total_postulaciones,
        p_total_contratados,
        p_promedio_score
    );
    
    SELECT 
        1 AS id_departamento,
        'Recursos Humanos' AS departamento,
        p_total_vacantes AS 'Total Vacantes',
        p_vacantes_activas AS 'Vacantes Activas',
        p_total_postulaciones AS 'Total Postulaciones',
        p_total_contratados AS 'Contratados',
        p_promedio_score AS 'Puntuación Promedio';
END$$

DELIMITER ;

-- Ejecutar: CALL sp_prueba_reporte_departamento();


-- ============================================================================
-- 12. PRUEBA: Función - Validar si usuario es administrador
-- ============================================================================
SELECT 
    id_usuario,
    email,
    fn_es_admin(id_usuario) AS es_administrador
FROM usuarios_app
LIMIT 5;


-- ============================================================================
-- 13. PRUEBA: Función - Calcular puntuación de postulación
-- ============================================================================
SELECT 
    id_postulacion,
    id_vacante,
    fn_calcular_score(
        80,    -- score_experiencia
        85,    -- score_educacion
        90,    -- score_habilidades
        75     -- score_disponibilidad
    ) AS puntuacion_calculada
LIMIT 5;


-- ============================================================================
-- 14. PRUEBA: Función - Total de postulaciones de un postulante
-- ============================================================================
SELECT 
    id_postulante,
    fn_total_postulaciones(id_postulante) AS total_postulaciones
FROM postulantes
LIMIT 5;


-- ============================================================================
-- 15. PRUEBA: Verificación de integridad - Contar registros
-- ============================================================================
SELECT 
    'Usuarios' AS entidad, COUNT(*) AS cantidad FROM usuarios_app
UNION ALL
SELECT 'Postulantes' AS entidad, COUNT(*) AS cantidad FROM postulantes
UNION ALL
SELECT 'Vacantes' AS entidad, COUNT(*) AS cantidad FROM vacantes
UNION ALL
SELECT 'Postulaciones' AS entidad, COUNT(*) AS cantidad FROM postulaciones
UNION ALL
SELECT 'Evaluaciones' AS entidad, COUNT(*) AS cantidad FROM evaluacion_ia
UNION ALL
SELECT 'Departamentos' AS entidad, COUNT(*) AS cantidad FROM departamentos
UNION ALL
SELECT 'Logs Auditoría' AS entidad, COUNT(*) AS cantidad FROM logs_auditoria;

-- ============================================================================
-- FIN DE EJEMPLOS DE PRUEBA
-- ============================================================================
