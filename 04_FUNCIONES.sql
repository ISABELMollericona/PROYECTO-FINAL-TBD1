-- ============================================================================
-- FUNCIONES - USER DEFINED FUNCTIONS
-- ============================================================================

DELIMITER $$

CREATE FUNCTION fn_hash_password(p_password VARCHAR(255)) 
RETURNS VARBINARY(32)
DETERMINISTIC
READS SQL DATA
COMMENT 'Genera hash SHA2-256 de una contraseña. Retorna VARBINARY de 32 bytes (binario)'
BEGIN
    -- Convertir contraseña a hexadecimal con SHA2 de 256 bits
    -- UNHEX convierte el hexadecimal a bytes
    DECLARE v_hash VARBINARY(64);
    SET v_hash = UNHEX(SHA2(CONCAT(p_password, 'lacteos_valle_salt_2024'), 256));
    RETURN v_hash;
END$$

DELIMITER ;

DELIMITER $$

CREATE FUNCTION fn_validar_password(p_password VARCHAR(255)) 
RETURNS JSON
DETERMINISTIC
NO SQL
COMMENT 'Valida la fortaleza de una contraseña según reglas de seguridad. Retorna JSON con resultado'
BEGIN
    DECLARE v_longitud INT;
    DECLARE v_tiene_mayuscula BOOLEAN DEFAULT FALSE;
    DECLARE v_tiene_minuscula BOOLEAN DEFAULT FALSE;
    DECLARE v_tiene_numero BOOLEAN DEFAULT FALSE;
    DECLARE v_tiene_especial BOOLEAN DEFAULT FALSE;
    DECLARE v_es_valida BOOLEAN DEFAULT TRUE;
    DECLARE v_errores TEXT DEFAULT '';
    
    SET v_longitud = CHAR_LENGTH(p_password);
    
    -- Validar longitud mínima (8 caracteres)
    IF v_longitud < 8 THEN
        SET v_es_valida = FALSE;
        SET v_errores = CONCAT(v_errores, 'Mínimo 8 caracteres. ');
    END IF;
    
    -- Validar mayúscula
    IF p_password REGEXP '[A-Z]' THEN
        SET v_tiene_mayuscula = TRUE;
    ELSE
        SET v_es_valida = FALSE;
        SET v_errores = CONCAT(v_errores, 'Debe incluir mayúscula. ');
    END IF;
    
    -- Validar minúscula
    IF p_password REGEXP '[a-z]' THEN
        SET v_tiene_minuscula = TRUE;
    END IF;
    
    -- Validar número
    IF p_password REGEXP '[0-9]' THEN
        SET v_tiene_numero = TRUE;
    ELSE
        SET v_es_valida = FALSE;
        SET v_errores = CONCAT(v_errores, 'Debe incluir número. ');
    END IF;
    
    -- Validar carácter especial
    IF p_password REGEXP '[!@#$%^&*()_+\\-=\\[\\]{};:,.<>?]' THEN
        SET v_tiene_especial = TRUE;
    ELSE
        SET v_es_valida = FALSE;
        SET v_errores = CONCAT(v_errores, 'Debe incluir carácter especial (!@#$%^&*). ');
    END IF;
    
    RETURN JSON_OBJECT(
        'valida', v_es_valida,
        'longitud', v_longitud,
        'tiene_mayuscula', v_tiene_mayuscula,
        'tiene_minuscula', v_tiene_minuscula,
        'tiene_numero', v_tiene_numero,
        'tiene_especial', v_tiene_especial,
        'errores', v_errores
    );
END$$

DELIMITER ;

DELIMITER $$

CREATE FUNCTION fn_usuario_bloqueado(p_id_usuario INT) 
RETURNS BOOLEAN
READS SQL DATA
COMMENT 'Retorna TRUE si usuario está bloqueado, FALSE en caso contrario'
BEGIN
    DECLARE v_bloqueado BOOLEAN;
    
    SELECT bloqueado INTO v_bloqueado
    FROM usuarios_app
    WHERE id_usuario = p_id_usuario;
    
    RETURN COALESCE(v_bloqueado, FALSE);
END$$

DELIMITER ;

DELIMITER $$

CREATE FUNCTION fn_validar_vacante_activa(p_id_vacante INT) 
RETURNS BOOLEAN
READS SQL DATA
COMMENT 'Retorna TRUE si vacante está activa, FALSE si está cerrada o suspendida'
BEGIN
    DECLARE v_activa BOOLEAN;
    
    SELECT (estado_vacante = 'activa') INTO v_activa
    FROM vacantes
    WHERE id_vacante = p_id_vacante;
    
    RETURN COALESCE(v_activa, FALSE);
END$$

DELIMITER ;

DELIMITER $$

CREATE FUNCTION fn_calcular_score(
    p_score_experiencia DECIMAL(5,2),
    p_score_educacion DECIMAL(5,2),
    p_score_habilidades DECIMAL(5,2),
    p_score_disponibilidad DECIMAL(5,2)
) 
RETURNS DECIMAL(5,2)
DETERMINISTIC
NO SQL
COMMENT 'Calcula la puntuación total promediando los 4 componentes'
BEGIN
    DECLARE v_total DECIMAL(5,2);
    SET v_total = (COALESCE(p_score_experiencia, 0) + 
                   COALESCE(p_score_educacion, 0) + 
                   COALESCE(p_score_habilidades, 0) + 
                   COALESCE(p_score_disponibilidad, 0)) / 4;
    RETURN ROUND(v_total, 2);
END$$

DELIMITER ;

DELIMITER $$

CREATE FUNCTION fn_calcular_promedio_score(p_id_postulante INT) 
RETURNS DECIMAL(5,2)
READS SQL DATA
COMMENT 'Calcula el promedio de puntuaciones totales de un postulante en todas sus postulaciones'
BEGIN
    DECLARE v_promedio DECIMAL(5,2);
    
    SELECT COALESCE(AVG(e.score_total), 0) INTO v_promedio
    FROM evaluacion_ia e
    JOIN postulaciones p ON e.id_postulacion = p.id_postulacion
    WHERE p.id_postulante = p_id_postulante;
    
    RETURN ROUND(v_promedio, 2);
END$$

DELIMITER ;

DELIMITER $$

CREATE FUNCTION fn_total_postulaciones(p_id_postulante INT) 
RETURNS INT
READS SQL DATA
COMMENT 'Retorna total de postulaciones realizadas por un postulante'
BEGIN
    DECLARE v_total INT;
    
    SELECT COUNT(*) INTO v_total
    FROM postulaciones
    WHERE id_postulante = p_id_postulante AND activo = TRUE;
    
    RETURN COALESCE(v_total, 0);
END$$

DELIMITER ;

DELIMITER $$

CREATE FUNCTION fn_existe_postulacion(p_id_vacante INT, p_id_postulante INT) 
RETURNS BOOLEAN
READS SQL DATA
COMMENT 'Retorna TRUE si el postulante ya se postó a esa vacante'
BEGIN
    DECLARE v_existe BOOLEAN DEFAULT FALSE;
    
    SELECT EXISTS(
        SELECT 1 FROM postulaciones 
        WHERE id_vacante = p_id_vacante 
        AND id_postulante = p_id_postulante
    ) INTO v_existe;
    
    RETURN v_existe;
END$$

DELIMITER ;

DELIMITER $$

CREATE FUNCTION fn_es_admin(p_id_usuario INT) 
RETURNS BOOLEAN
READS SQL DATA
COMMENT 'Retorna TRUE si usuario tiene rol de administrador'
BEGIN
    DECLARE v_es_admin BOOLEAN DEFAULT FALSE;
    
    SELECT EXISTS(
        SELECT 1 FROM usuarios_app u
        JOIN roles_app r ON u.id_rol = r.id_rol
        WHERE u.id_usuario = p_id_usuario
        AND r.nombre_rol = 'admin'
    ) INTO v_es_admin;
    
    RETURN v_es_admin;
END$$

DELIMITER ;

DELIMITER $$

CREATE FUNCTION fn_es_reclutador(p_id_usuario INT) 
RETURNS BOOLEAN
READS SQL DATA
COMMENT 'Retorna TRUE si usuario tiene rol de reclutador'
BEGIN
    DECLARE v_es_reclutador BOOLEAN DEFAULT FALSE;
    
    SELECT EXISTS(
        SELECT 1 FROM usuarios_app u
        JOIN roles_app r ON u.id_rol = r.id_rol
        WHERE u.id_usuario = p_id_usuario
        AND r.nombre_rol = 'reclutador'
    ) INTO v_es_reclutador;
    
    RETURN v_es_reclutador;
END$$

DELIMITER ;

DELIMITER $$

CREATE FUNCTION fn_tiempo_promedio_contratacion(p_id_departamento INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
COMMENT 'Calcula el tiempo promedio en días desde postulación hasta contratación para un departamento'
BEGIN
    DECLARE v_promedio DECIMAL(10,2);
    
    SELECT COALESCE(AVG(DATEDIFF(he.fecha_cambio, p.fecha_postulacion)), 0)
    INTO v_promedio
    FROM historial_estados he
    JOIN postulaciones p ON he.id_postulacion = p.id_postulacion
    JOIN vacantes v ON p.id_vacante = v.id_vacante
    WHERE he.estado_nuevo = 'contratado'
    AND v.id_departamento = p_id_departamento;
    
    RETURN ROUND(v_promedio, 2);
END$$

DELIMITER ;

