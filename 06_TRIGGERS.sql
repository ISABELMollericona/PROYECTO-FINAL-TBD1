-- ============================================================================
-- TRIGGERS - AUDITORÍA Y VALIDACIÓN
-- ============================================================================

DELIMITER $$

CREATE TRIGGER tr_before_insert_vacantes
BEFORE INSERT ON vacantes
FOR EACH ROW
BEGIN
    IF NEW.titulo_vacante IS NULL OR NEW.titulo_vacante = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: Título de vacante no puede estar vacío';
    END IF;
    IF NEW.salario_minimo IS NULL OR NEW.salario_minimo <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: salario_minimo debe ser mayor que 0';
    END IF;
    IF NEW.salario_maximo IS NULL OR NEW.salario_maximo < NEW.salario_minimo THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: salario_maximo debe ser >= salario_minimo';
    END IF;
    IF NEW.cantidad_posiciones IS NULL OR NEW.cantidad_posiciones <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: cantidad_posiciones debe ser mayor que 0';
    END IF;
END$$

DELIMITER ;

DELIMITER $$

CREATE TRIGGER tr_before_update_vacantes
BEFORE UPDATE ON vacantes
FOR EACH ROW
BEGIN
    IF NEW.titulo_vacante IS NULL OR NEW.titulo_vacante = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: Título de vacante no puede estar vacío';
    END IF;
    IF NEW.salario_minimo IS NULL OR NEW.salario_minimo <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: salario_minimo debe ser mayor que 0';
    END IF;
    IF NEW.salario_maximo IS NULL OR NEW.salario_maximo < NEW.salario_minimo THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: salario_maximo debe ser >= salario_minimo';
    END IF;
    IF NEW.cantidad_posiciones IS NULL OR NEW.cantidad_posiciones <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: cantidad_posiciones debe ser mayor que 0';
    END IF;
END$$

DELIMITER ;

DELIMITER $$

CREATE TRIGGER tr_before_update_usuarios_app
BEFORE UPDATE ON usuarios_app
FOR EACH ROW
BEGIN
    IF NEW.email NOT LIKE '%@%.%' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: Email inválido (before update)';
    END IF;
    IF NEW.id_rol IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: Usuario debe tener rol asignado';
    END IF;
END$$

DELIMITER ;

DELIMITER $$

CREATE TRIGGER tr_before_delete_vacantes
BEFORE DELETE ON vacantes
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Eliminación física de vacantes no permitida; utilice sp_eliminar_seguro (soft delete)';
END$$

DELIMITER ;

DELIMITER $$

CREATE TRIGGER tr_after_delete_usuarios_app
AFTER DELETE ON usuarios_app
FOR EACH ROW
BEGIN
    INSERT INTO logs_auditoria (id_usuario_mysql, tipo_operacion, tabla_afectada, registro_id, datos_anteriores, ip_origen, descripcion)
    VALUES (CURRENT_USER(), 'DELETE', 'usuarios_app', OLD.id_usuario, JSON_OBJECT('nombre_usuario', OLD.nombre_usuario, 'email', OLD.email), NULL, 'Eliminación física detectada - revisar');
END$$

DELIMITER ;

DELIMITER $$

CREATE TRIGGER tr_after_delete_postulaciones
AFTER DELETE ON postulaciones
FOR EACH ROW
BEGIN
    INSERT INTO logs_auditoria (id_usuario_mysql, tipo_operacion, tabla_afectada, registro_id, datos_anteriores, ip_origen, descripcion)
    VALUES (CURRENT_USER(), 'DELETE', 'postulaciones', OLD.id_postulacion, JSON_OBJECT('vacante', OLD.id_vacante, 'postulante', OLD.id_postulante, 'estado', OLD.estado_postulacion), NULL, 'Eliminación física detectada - revisar');
END$$

DELIMITER ;

DELIMITER $$

CREATE TRIGGER tr_before_insert_usuarios_app
BEFORE INSERT ON usuarios_app
FOR EACH ROW
BEGIN
    -- Validaciones adicionales
    IF NEW.nombre_usuario = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: Nombre de usuario no puede estar vacío';
    END IF;
    
    IF NEW.email NOT LIKE '%@%.%' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: Email inválido';
    END IF;
    
    IF NEW.password_hash IS NULL OR OCTET_LENGTH(NEW.password_hash) != 32 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: Contraseña debe ser hash SHA2-256 (32 bytes binarios)';
    END IF;
    
    -- Intentos fallidos no pueden ser negativos
    IF NEW.intentos_fallidos < 0 THEN
        SET NEW.intentos_fallidos = 0;
    END IF;
END$$

DELIMITER ;

DELIMITER $$

CREATE TRIGGER tr_after_insert_usuarios_app
AFTER INSERT ON usuarios_app
FOR EACH ROW
BEGIN
    INSERT INTO logs_auditoria (id_usuario_mysql, tipo_operacion, tabla_afectada, registro_id, datos_nuevos, id_usuario_app, descripcion)
    VALUES (CURRENT_USER(), 'INSERT', 'usuarios_app', NEW.id_usuario,
            JSON_OBJECT('nombre_usuario', NEW.nombre_usuario, 'email', NEW.email, 
                       'id_rol', NEW.id_rol, 'activo', NEW.activo), NEW.id_usuario, 'Nuevo usuario insertado automáticamente por trigger');
END$$

DELIMITER ;

DELIMITER $$

CREATE TRIGGER tr_after_update_usuarios_app
AFTER UPDATE ON usuarios_app
FOR EACH ROW
BEGIN
    -- Solo registrar si hay cambios significativos
    IF OLD.nombre_usuario != NEW.nombre_usuario OR 
       OLD.email != NEW.email OR 
       OLD.activo != NEW.activo OR 
       OLD.bloqueado != NEW.bloqueado OR
       OLD.password_hash != NEW.password_hash THEN
        
        INSERT INTO logs_auditoria (id_usuario_mysql, tipo_operacion, tabla_afectada, registro_id,
                        datos_anteriores, datos_nuevos, id_usuario_app, descripcion)
        VALUES (CURRENT_USER(), 'UPDATE', 'usuarios_app', NEW.id_usuario,
            JSON_OBJECT('nombre_usuario', OLD.nombre_usuario, 'email', OLD.email, 
                   'bloqueado', OLD.bloqueado),
            JSON_OBJECT('nombre_usuario', NEW.nombre_usuario, 'email', NEW.email, 
                   'bloqueado', NEW.bloqueado), NEW.id_usuario,
            'Cambios detectados en usuario');
    END IF;
END$$

DELIMITER ;

DELIMITER $$

CREATE TRIGGER tr_before_insert_postulaciones
BEFORE INSERT ON postulaciones
FOR EACH ROW
BEGIN
    -- Validar que vacante existe y está activa
    IF NOT EXISTS(SELECT 1 FROM vacantes WHERE id_vacante = NEW.id_vacante AND estado_vacante = 'activa') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: Vacante no existe o no está activa';
    END IF;
    
    -- Validar que postulante existe
    IF NOT EXISTS(SELECT 1 FROM postulantes WHERE id_postulante = NEW.id_postulante) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: Postulante no existe';
    END IF;
    
    -- Evitar duplicados
    IF EXISTS(SELECT 1 FROM postulaciones 
              WHERE id_vacante = NEW.id_vacante AND id_postulante = NEW.id_postulante) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: Postulación duplicada para este postulante y vacante';
    END IF;
END$$

DELIMITER ;

DELIMITER $$

CREATE TRIGGER tr_after_insert_postulaciones
AFTER INSERT ON postulaciones
FOR EACH ROW
BEGIN
    INSERT INTO logs_auditoria (id_usuario_mysql, tipo_operacion, tabla_afectada, registro_id,
                                datos_nuevos, id_usuario_app, descripcion)
    VALUES (CURRENT_USER(), 'INSERT', 'postulaciones', NEW.id_postulacion,
            JSON_OBJECT('vacante', NEW.id_vacante, 'postulante', NEW.id_postulante, 
                       'estado', NEW.estado_postulacion), NULL, 'Nueva postulación registrada automáticamente');
END$$

DELIMITER ;

DELIMITER $$

CREATE TRIGGER tr_before_update_evaluacion_ia
BEFORE UPDATE ON evaluacion_ia
FOR EACH ROW
BEGIN
    -- Validar que scores están en rango 0-100
    IF NEW.score_experiencia < 0 OR NEW.score_experiencia > 100 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: score_experiencia debe estar entre 0 y 100';
    END IF;
    
    IF NEW.score_educacion < 0 OR NEW.score_educacion > 100 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: score_educacion debe estar entre 0 y 100';
    END IF;
    
    IF NEW.score_habilidades < 0 OR NEW.score_habilidades > 100 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: score_habilidades debe estar entre 0 y 100';
    END IF;
    
    IF NEW.score_disponibilidad < 0 OR NEW.score_disponibilidad > 100 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: score_disponibilidad debe estar entre 0 y 100';
    END IF;
END$$

DELIMITER ;

DELIMITER $$

CREATE TRIGGER tr_after_insert_postulaciones_cambiar_estado
AFTER INSERT ON postulaciones
FOR EACH ROW
BEGIN
    -- Registrar entrada en auditoría; el cambio a 'en_evaluacion' lo realiza
    -- el Event Scheduler `ev_mark_en_evaluacion` para evitar lógica de espera en trigger.
    INSERT INTO logs_auditoria (id_usuario_mysql, tipo_operacion, tabla_afectada, registro_id, datos_nuevos, id_usuario_app, descripcion)
    VALUES (CURRENT_USER(), 'INSERT', 'postulaciones', NEW.id_postulacion,
            JSON_OBJECT('vacante', NEW.id_vacante, 'postulante', NEW.id_postulante, 'estado', NEW.estado_postulacion), NULL, 'Postulación registrada; pendiente cambio a en_evaluacion por evento programado');
END$$

DELIMITER ;

