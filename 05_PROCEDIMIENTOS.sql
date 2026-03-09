-- ============================================================================
-- PROCEDIMIENTOS ALMACENADOS - STORED PROCEDURES
-- ============================================================================

DELIMITER $$
CREATE PROCEDURE sp_autenticar_usuario(
    IN p_nombre_usuario VARCHAR(50),
    IN p_password VARCHAR(255),
    IN p_ip_origen VARCHAR(45),
    OUT p_id_usuario INT,
    OUT p_resultado VARCHAR(255)
)
COMMENT 'Autentica a un usuario verificando contraseña y registrando intento'
proc_label: BEGIN
    DECLARE v_password_hash VARBINARY(64);
    DECLARE v_bloqueado BOOLEAN DEFAULT FALSE;
    DECLARE v_activo BOOLEAN DEFAULT FALSE;
    DECLARE v_intentos INT DEFAULT 0;
    DECLARE v_max_intentos INT DEFAULT 5;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_resultado = 'Error: Fallo en proceso de autenticación';
        SET p_id_usuario = NULL;
    END;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
    BEGIN
        -- Si SELECT ... INTO no devuelve fila, marcar usuario como no encontrado
        SET p_id_usuario = NULL;
    END;

    START TRANSACTION;

    -- Obtener parámetro de máximo intentos (usar SIGNED en CAST)
    SELECT CAST(valor_parametro AS SIGNED) INTO v_max_intentos
    FROM parametros_sistema WHERE nombre_parametro = 'max_intentos_login'
    LIMIT 1;

    -- Buscar usuario (si no existe, handler NOT FOUND dejará p_id_usuario NULL)
    SELECT id_usuario, password_hash, bloqueado, activo, intentos_fallidos
    INTO p_id_usuario, v_password_hash, v_bloqueado, v_activo, v_intentos
    FROM usuarios_app WHERE nombre_usuario = p_nombre_usuario
    LIMIT 1;

    -- Registrar intento de login (usar 0 si no hay id_usuario)
    INSERT INTO intentos_login (id_usuario, fecha_intento, exitoso, ip_origen)
    VALUES (COALESCE(p_id_usuario, 0), NOW(), FALSE, p_ip_origen);

    -- Validar que usuario existe
    IF p_id_usuario IS NULL THEN
        COMMIT;
        SET p_resultado = 'Error: Usuario no encontrado';
        LEAVE proc_label;
    END IF;

    -- Validar que usuario está activo
    IF v_activo = FALSE THEN
        COMMIT;
        SET p_resultado = 'Error: Usuario inactivo';
        LEAVE proc_label;
    END IF;

    -- Validar que usuario no está bloqueado
    IF v_bloqueado = TRUE THEN
        COMMIT;
        SET p_resultado = 'Error: Usuario bloqueado por intentos fallidos. Contacte al administrador';
        LEAVE proc_label;
    END IF;

    -- Verificar contraseña
    IF v_password_hash != fn_hash_password(p_password) THEN
        -- Incrementar intentos fallidos
        UPDATE usuarios_app SET intentos_fallidos = intentos_fallidos + 1
        WHERE id_usuario = p_id_usuario;

        -- Si llega al máximo, bloquear
        IF (v_intentos + 1) >= v_max_intentos THEN
            UPDATE usuarios_app SET bloqueado = TRUE WHERE id_usuario = p_id_usuario;

            INSERT INTO logs_auditoria (id_usuario_mysql, tipo_operacion, registro_id, id_usuario_app, ip_origen, descripcion)
            VALUES (CURRENT_USER(), 'LOGIN', p_id_usuario, p_id_usuario, p_ip_origen, 'Usuario bloqueado por exceso de intentos fallidos');

            COMMIT;
            SET p_resultado = CONCAT('Error: Usuario bloqueado tras ', v_max_intentos, ' intentos fallidos');
            LEAVE proc_label;
        END IF;

        COMMIT;
        SET p_resultado = CONCAT('Error: Contraseña incorrecta. Intento ', (v_intentos + 1), ' de ', v_max_intentos);
        SET p_id_usuario = NULL;
        LEAVE proc_label;
    END IF;

    -- Login exitoso: actualizar datos
    UPDATE usuarios_app
    SET fecha_ultimo_login = NOW(),
        intentos_fallidos = 0
    WHERE id_usuario = p_id_usuario;

    -- Actualizar registro de intento como exitoso (actualiza el intento más reciente)
    UPDATE intentos_login
    SET exitoso = TRUE
    WHERE id_usuario = p_id_usuario
    ORDER BY fecha_intento DESC
    LIMIT 1;

    -- Registrar login en auditoría
    INSERT INTO logs_auditoria (id_usuario_mysql, tipo_operacion, registro_id, id_usuario_app, ip_origen, descripcion)
    VALUES (CURRENT_USER(), 'LOGIN', p_id_usuario, p_id_usuario, p_ip_origen, 'Login exitoso');

    COMMIT;
    SET p_resultado = 'Éxito: Autenticación exitosa';
END proc_label$$
DELIMITER ;
-- 2.5 TABLA: SESIONES_ACTIVAS
-- ============================================================================
CREATE TABLE IF NOT EXISTS sesiones_activas (
    id_sesion INT PRIMARY KEY AUTO_INCREMENT COMMENT 'Identificador único de sesión',
    id_usuario INT NOT NULL UNIQUE COMMENT 'Usuario de la sesión',
    token_sesion VARCHAR(255) NOT NULL UNIQUE COMMENT 'Token único de sesión (hash)',
    fecha_inicio TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha/hora de inicio de sesión',
    fecha_expiracion TIMESTAMP NOT NULL COMMENT 'Fecha/hora de expiración de sesión',
    ip_sesion VARCHAR(45) COMMENT 'IP de la sesión',
    activa BOOLEAN NOT NULL DEFAULT TRUE COMMENT 'Indica si la sesión está activa',
    
    FOREIGN KEY (id_usuario) REFERENCES usuarios_app(id_usuario) ON DELETE CASCADE ON UPDATE CASCADE,
    
    INDEX idx_usuario (id_usuario),
    INDEX idx_activa (activa),
    INDEX idx_expiracion (fecha_expiracion)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE utf8mb4_unicode_ci 
COMMENT = 'Control de sesiones activas de usuarios';

-- ============================================================================
-- 2.6 TABLA: PARAMETROS_SISTEMA
-- ============================================================================
CREATE TABLE IF NOT EXISTS parametros_sistema (
    id_parametro INT PRIMARY KEY AUTO_INCREMENT COMMENT 'Identificador único del parámetro',
    nombre_parametro VARCHAR(100) NOT NULL UNIQUE COMMENT 'Nombre del parámetro (ej: max_intentos_login)',
    valor_parametro TEXT NOT NULL COMMENT 'Valor del parámetro',
    tipo_dato VARCHAR(50) NOT NULL COMMENT 'Tipo de dato: INT, VARCHAR, BOOLEAN, JSON',
    descripcion TEXT COMMENT 'Descripción del parámetro',
    modificable BOOLEAN NOT NULL DEFAULT TRUE COMMENT 'Indica si puede ser modificado por admin',
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_nombre (nombre_parametro)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE utf8mb4_unicode_ci 
COMMENT = 'Parámetros de configuración del sistema';

-- Insertar parámetros por defecto
INSERT IGNORE INTO parametros_sistema (nombre_parametro, valor_parametro, tipo_dato, descripcion, modificable) VALUES
('max_intentos_login', '5', 'INT', 'Máximo número de intentos fallidos de login antes de bloqueo', TRUE),
('duracion_sesion_minutos', '480', 'INT', 'Duración de sesión en minutos (480 = 8 horas)', TRUE),
('min_longitud_password', '8', 'INT', 'Longitud mínima de contraseña', TRUE),
('dias_retencion_logs', '90', 'INT', 'Días que se retienen los logs de auditoría', TRUE),
('requiere_mayuscula_password', 'true', 'BOOLEAN', 'Requerir mayúscula en contraseña', TRUE),
('requiere_numero_password', 'true', 'BOOLEAN', 'Requerir número en contraseña', TRUE),
('requiere_caracter_especial_password', 'true', 'BOOLEAN', 'Requerir carácter especial en contraseña', TRUE);

-- ============================================================================
-- 2.7 TABLA: VACANTES
-- ============================================================================
CREATE TABLE vacantes (
    id_vacante INT PRIMARY KEY AUTO_INCREMENT COMMENT 'Identificador único de vacante',
    titulo_vacante VARCHAR(150) NOT NULL COMMENT 'Título del puesto (ej: Ingeniero de Alimentos)',
    descripcion TEXT NOT NULL COMMENT 'Descripción detallada de la vacante',
    id_departamento INT NOT NULL COMMENT 'Departamento donde se requiere personal',
    salario_minimo DECIMAL(10,2) NOT NULL CHECK (salario_minimo > 0) COMMENT 'Salario mínimo ofrecido',
    salario_maximo DECIMAL(10,2) NOT NULL COMMENT 'Salario máximo ofrecido',
    requisitos_minimos TEXT NOT NULL COMMENT 'Requisitos mínimos (JSON o texto)',
    cantidad_posiciones INT NOT NULL DEFAULT 1 CHECK (cantidad_posiciones > 0) COMMENT 'Cantidad de posiciones disponibles',
    estado_vacante ENUM('activa', 'cerrada', 'suspendida') NOT NULL DEFAULT 'activa' COMMENT 'Estado de la vacante',
    id_usuario_creador INT NOT NULL COMMENT 'Usuario que creó la vacante',
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha de creación de la vacante',
    fecha_cierre TIMESTAMP NULL COMMENT 'Fecha de cierre de la vacante',
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (id_departamento) REFERENCES departamentos(id_departamento) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (id_usuario_creador) REFERENCES usuarios_app(id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE,
    
    INDEX idx_departamento (id_departamento),
    INDEX idx_estado (estado_vacante),
    INDEX idx_creador (id_usuario_creador),
    INDEX idx_fecha_creacion (fecha_creacion),
    CHECK (titulo_vacante != '')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE utf8mb4_unicode_ci 
COMMENT = 'Vacantes disponibles en la empresa';

-- ============================================================================
-- TRIGGERS: Validaciones para vacantes (evitar CHECKs que referencian otras columnas)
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

CREATE PROCEDURE sp_registrar_usuario(
    IN p_nombre_usuario VARCHAR(50),
    IN p_email VARCHAR(100),
    IN p_nombres VARCHAR(100),
    IN p_apellidos VARCHAR(100),
    IN p_password VARCHAR(255),
    IN p_id_rol INT,
    IN p_id_departamento INT,
    IN p_ip_origen VARCHAR(45),
    OUT p_id_usuario INT,
    OUT p_resultado VARCHAR(255)
)
COMMENT 'Registra un nuevo usuario con validaciones de seguridad'
PROC_LABEL: BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_resultado = 'Error: No se pudo registrar el usuario';
        SET p_id_usuario = NULL;
    END;
    
    -- Iniciar transacción
    START TRANSACTION;
    
    -- Validar que el nombre de usuario no esté vacío
    IF p_nombre_usuario IS NULL OR p_nombre_usuario = '' THEN
        SET p_resultado = 'Error: Nombre de usuario no puede estar vacío';
        ROLLBACK;
        LEAVE PROC_LABEL;
    END IF;
    
    -- Validar email
    IF p_email IS NULL OR p_email NOT LIKE '%@%.%' THEN
        SET p_resultado = 'Error: Email inválido';
        ROLLBACK;
        LEAVE PROC_LABEL;
    END IF;
    
    -- Validar contraseña
    IF JSON_EXTRACT(fn_validar_password(p_password), '$.valida') = FALSE THEN
        SET p_resultado = CONCAT('Error: ', JSON_EXTRACT(fn_validar_password(p_password), '$.errores'));
        ROLLBACK;
        LEAVE PROC_LABEL;
    END IF;
    
    -- Verificar que el usuario no exista
    IF EXISTS(SELECT 1 FROM usuarios_app WHERE nombre_usuario = p_nombre_usuario OR email = p_email) THEN
        SET p_resultado = 'Error: Usuario o email ya existe en el sistema';
        ROLLBACK;
        LEAVE PROC_LABEL;
    END IF;
    
    -- Verificar que el rol existe
    IF NOT EXISTS(SELECT 1 FROM roles_app WHERE id_rol = p_id_rol) THEN
        SET p_resultado = 'Error: Rol especificado no existe';
        ROLLBACK;
        LEAVE PROC_LABEL;
    END IF;
    
    -- Insertar usuario
    INSERT INTO usuarios_app (nombre_usuario, email, nombres, apellidos, password_hash, id_rol, id_departamento, activo, bloqueado)
    VALUES (p_nombre_usuario, p_email, p_nombres, p_apellidos, fn_hash_password(p_password), p_id_rol, p_id_departamento, TRUE, FALSE);
    
    SET p_id_usuario = LAST_INSERT_ID();
    
        -- Registrar en auditoría (registrar usuario MySQL que ejecuta)
        INSERT INTO logs_auditoria (id_usuario_mysql, tipo_operacion, tabla_afectada, registro_id, datos_nuevos, id_usuario_app, ip_origen, descripcion)
        VALUES (CURRENT_USER(), 'INSERT', 'usuarios_app', p_id_usuario, 
            JSON_OBJECT('nombre_usuario', p_nombre_usuario, 'email', p_email, 'id_rol', p_id_rol),
            NULL, p_ip_origen,
            CONCAT('Nuevo usuario registrado: ', p_nombre_usuario));
    
    COMMIT;
    SET p_resultado = 'Éxito: Usuario registrado correctamente';
END$$

DELIMITER ;

DELIMITER $$

DELIMITER $$

CREATE PROCEDURE sp_bloquear_usuario(
    IN p_id_usuario INT,
    IN p_id_admin INT,
    IN p_razon VARCHAR(255),
    IN p_ip_origen VARCHAR(45),
    OUT p_resultado VARCHAR(255)
)
COMMENT 'Bloquea un usuario administrativamente (solo admin puede hacer esto)'
PROC_LABEL: BEGIN
    DECLARE v_es_admin BOOLEAN;
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_resultado = 'Error: Fallo al bloquear usuario';
    END;
    
    START TRANSACTION;
    
    -- Validar que quien bloquea es admin
    IF NOT fn_es_admin(p_id_admin) THEN
        ROLLBACK;
        SET p_resultado = 'Error: Solo administradores pueden bloquear usuarios';
        LEAVE PROC_LABEL;
    END IF;
    
    -- Validar que usuario existe
    IF NOT EXISTS(SELECT 1 FROM usuarios_app WHERE id_usuario = p_id_usuario) THEN
        ROLLBACK;
        SET p_resultado = 'Error: Usuario no existe';
        LEAVE PROC_LABEL;
    END IF;
    
    -- Bloquear usuario
    UPDATE usuarios_app SET bloqueado = TRUE WHERE id_usuario = p_id_usuario;
    
    -- Registrar en auditoría
        INSERT INTO logs_auditoria (id_usuario_mysql, tipo_operacion, registro_id, id_usuario_app, ip_origen, descripcion)
        VALUES (CURRENT_USER(), 'CAMBIO_PERMISOS', p_id_usuario, p_id_admin, p_ip_origen, 
            CONCAT('Usuario bloqueado. Razón: ', p_razon));
    
    COMMIT;
    SET p_resultado = CONCAT('Éxito: Usuario bloqueado. Razón registrada: ', p_razon);
END$$

DELIMITER ;

DELIMITER $$

CREATE PROCEDURE sp_crear_vacante(
    IN p_titulo VARCHAR(150),
    IN p_descripcion TEXT,
    IN p_id_departamento INT,
    IN p_salario_minimo DECIMAL(10,2),
    IN p_salario_maximo DECIMAL(10,2),
    IN p_requisitos TEXT,
    IN p_cantidad INT,
    IN p_id_usuario_creador INT,
    IN p_ip_origen VARCHAR(45),
    OUT p_id_vacante INT,
    OUT p_resultado VARCHAR(255)
)
COMMENT 'Crea nueva vacante (solo reclutadores y admins)'
PROC_LABEL: BEGIN
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_resultado = 'Error: No se pudo crear la vacante';
        SET p_id_vacante = NULL;
    END;
    
    START TRANSACTION;
    
    -- Validar que usuario es reclutador o admin
    IF NOT (fn_es_reclutador(p_id_usuario_creador) OR fn_es_admin(p_id_usuario_creador)) THEN
        ROLLBACK;
        SET p_resultado = 'Error: Solo reclutadores y admin pueden crear vacantes';
        LEAVE PROC_LABEL;
    END IF;
    
    -- Validar datos básicos
    IF p_titulo IS NULL OR p_titulo = '' THEN
        ROLLBACK;
        SET p_resultado = 'Error: Título de vacante no puede estar vacío';
        LEAVE PROC_LABEL;
    END IF;
    
    IF p_salario_minimo <= 0 OR p_salario_maximo <= 0 THEN
        ROLLBACK;
        SET p_resultado = 'Error: Salarios deben ser mayores a cero';
        LEAVE PROC_LABEL;
    END IF;
    
    IF p_salario_maximo < p_salario_minimo THEN
        ROLLBACK;
        SET p_resultado = 'Error: Salario máximo debe ser >= salario mínimo';
        LEAVE PROC_LABEL;
    END IF;
    
    -- Crear vacante
    INSERT INTO vacantes (titulo_vacante, descripcion, id_departamento, salario_minimo, 
                          salario_maximo, requisitos_minimos, cantidad_posiciones, id_usuario_creador)
    VALUES (p_titulo, p_descripcion, p_id_departamento, p_salario_minimo, 
            p_salario_maximo, p_requisitos, p_cantidad, p_id_usuario_creador);
    
    SET p_id_vacante = LAST_INSERT_ID();
    
    -- Registrar en auditoría
        INSERT INTO logs_auditoria (id_usuario_mysql, tipo_operacion, tabla_afectada, registro_id, datos_nuevos, 
                    id_usuario_app, ip_origen, descripcion)
        VALUES (CURRENT_USER(), 'INSERT', 'vacantes', p_id_vacante, 
            JSON_OBJECT('titulo', p_titulo, 'departamento', p_id_departamento, 'salarios', 
                   CONCAT(p_salario_minimo, '-', p_salario_maximo)),
            p_id_usuario_creador, p_ip_origen, 'Nueva vacante creada');
    
    COMMIT;
    SET p_resultado = 'Éxito: Vacante creada correctamente';
END$$

DELIMITER ;

DELIMITER $$

CREATE PROCEDURE sp_cerrar_vacante(
    IN p_id_vacante INT,
    IN p_id_usuario INT,
    IN p_ip_origen VARCHAR(45),
    OUT p_resultado VARCHAR(255)
)
COMMENT 'Cierra una vacante (solo reclutadores y admin)'
PROC_LABEL: BEGIN
    DECLARE v_estado_actual VARCHAR(50);
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_resultado = 'Error: No se pudo cerrar la vacante';
    END;
    
    START TRANSACTION;
    
    -- Validar permisos
    IF NOT (fn_es_reclutador(p_id_usuario) OR fn_es_admin(p_id_usuario)) THEN
        ROLLBACK;
        SET p_resultado = 'Error: Sin permiso para cerrar vacantes';
        LEAVE PROC_LABEL;
    END IF;
    
    -- Obtener estado actual
    SELECT estado_vacante INTO v_estado_actual FROM vacantes WHERE id_vacante = p_id_vacante;
    
    IF v_estado_actual IS NULL THEN
        ROLLBACK;
        SET p_resultado = 'Error: Vacante no existe';
        LEAVE PROC_LABEL;
    END IF;
    
    -- Cerrar vacante
    UPDATE vacantes 
    SET estado_vacante = 'cerrada', fecha_cierre = NOW()
    WHERE id_vacante = p_id_vacante;
    
    -- Registrar en auditoría
        INSERT INTO logs_auditoria (id_usuario_mysql, tipo_operacion, tabla_afectada, registro_id, datos_anteriores, 
                    datos_nuevos, id_usuario_app, ip_origen)
        VALUES (CURRENT_USER(), 'UPDATE', 'vacantes', p_id_vacante, 
            JSON_OBJECT('estado', v_estado_actual),
            JSON_OBJECT('estado', 'cerrada'),
            p_id_usuario, p_ip_origen);
    
    COMMIT;
    SET p_resultado = 'Éxito: Vacante cerrada correctamente';
END$$

DELIMITER ;

DELIMITER $$

CREATE PROCEDURE sp_crear_postulacion(
    IN p_id_vacante INT,
    IN p_id_postulante INT,
    IN p_ip_origen VARCHAR(45),
    OUT p_id_postulacion INT,
    OUT p_resultado VARCHAR(255)
)
COMMENT 'Crea nueva postulación a una vacante'
PROC_LABEL: BEGIN
    DECLARE v_vacante_activa BOOLEAN;
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_resultado = 'Error: No se pudo crear la postulación';
        SET p_id_postulacion = NULL;
    END;
    
    START TRANSACTION;
    
    -- Validar vacante activa
    IF NOT fn_validar_vacante_activa(p_id_vacante) THEN
        ROLLBACK;
        SET p_resultado = 'Error: Vacante no está activa';
        LEAVE PROC_LABEL;
    END IF;
    
    -- Validar que postulante existe
    IF NOT EXISTS(SELECT 1 FROM postulantes WHERE id_postulante = p_id_postulante) THEN
        ROLLBACK;
        SET p_resultado = 'Error: Postulante no existe';
        LEAVE PROC_LABEL;
    END IF;
    
    -- Validar que no existe postulación previa
    IF fn_existe_postulacion(p_id_vacante, p_id_postulante) THEN
        ROLLBACK;
        SET p_resultado = 'Error: Ya existe postulación para esta vacante';
        LEAVE PROC_LABEL;
    END IF;
    
    -- Crear postulación
    INSERT INTO postulaciones (id_vacante, id_postulante, estado_postulacion, activo)
    VALUES (p_id_vacante, p_id_postulante, 'pendiente', TRUE);
    
    SET p_id_postulacion = LAST_INSERT_ID();
    
    -- Registrar en auditoría
        INSERT INTO logs_auditoria (id_usuario_mysql, tipo_operacion, tabla_afectada, registro_id, datos_nuevos, 
                    id_usuario_app, ip_origen, descripcion)
        VALUES (CURRENT_USER(), 'INSERT', 'postulaciones', p_id_postulacion,
            JSON_OBJECT('vacante', p_id_vacante, 'postulante', p_id_postulante, 'estado', 'pendiente'),
            NULL, p_ip_origen, 'Nueva postulación creada');
    
    COMMIT;
    SET p_resultado = 'Éxito: Postulación registrada correctamente';
END$$

DELIMITER ;

DELIMITER $$

CREATE PROCEDURE sp_cambiar_estado_postulacion(
    IN p_id_postulacion INT,
    IN p_nuevo_estado VARCHAR(50),
    IN p_id_usuario INT,
    IN p_motivo TEXT,
    IN p_ip_origen VARCHAR(45),
    OUT p_resultado VARCHAR(255)
)
COMMENT 'Cambia el estado de una postulación con registro en historial'
PROC_LABEL: BEGIN
    DECLARE v_estado_anterior VARCHAR(50);
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_resultado = 'Error: No se pudo cambiar el estado';
    END;
    
    START TRANSACTION;
    
    -- Validar permisos
    IF NOT (fn_es_reclutador(p_id_usuario) OR fn_es_admin(p_id_usuario)) THEN
        ROLLBACK;
        SET p_resultado = 'Error: Sin permiso para cambiar estados';
        LEAVE PROC_LABEL;
    END IF;
    
    -- Obtener estado actual
    SELECT estado_postulacion INTO v_estado_anterior
    FROM postulaciones WHERE id_postulacion = p_id_postulacion;
    
    IF v_estado_anterior IS NULL THEN
        ROLLBACK;
        SET p_resultado = 'Error: Postulación no existe';
        LEAVE PROC_LABEL;
    END IF;
    
    -- Validar que es un estado válido
    IF p_nuevo_estado NOT IN ('pendiente', 'en_evaluacion', 'preseleccionado', 'entrevista', 'rechazado', 'contratado', 'desistio') THEN
        ROLLBACK;
        SET p_resultado = 'Error: Estado no válido';
        LEAVE PROC_LABEL;
    END IF;
    
    -- Cambiar estado
    UPDATE postulaciones 
    SET estado_postulacion = p_nuevo_estado, fecha_cambio_estado = NOW()
    WHERE id_postulacion = p_id_postulacion;
    
    -- Registrar en historial
    INSERT INTO historial_estados (id_postulacion, estado_anterior, estado_nuevo, 
                                   id_usuario_cambio, motivo_cambio)
    VALUES (p_id_postulacion, v_estado_anterior, p_nuevo_estado, p_id_usuario, p_motivo);
    
    -- Registrar en auditoría
        INSERT INTO logs_auditoria (id_usuario_mysql, tipo_operacion, tabla_afectada, registro_id, datos_anteriores, 
                    datos_nuevos, id_usuario_app, ip_origen, descripcion)
        VALUES (CURRENT_USER(), 'UPDATE', 'postulaciones', p_id_postulacion,
            JSON_OBJECT('estado', v_estado_anterior),
            JSON_OBJECT('estado', p_nuevo_estado),
            p_id_usuario, p_ip_origen, CONCAT('Cambio de estado a: ', p_nuevo_estado));
    
    COMMIT;
    SET p_resultado = CONCAT('Éxito: Estado cambiado de ', v_estado_anterior, ' a ', p_nuevo_estado);
END$$

DELIMITER ;

DELIMITER $$

CREATE PROCEDURE sp_generar_evaluacion(
    IN p_id_postulacion INT,
    IN p_score_experiencia DECIMAL(5,2),
    IN p_score_educacion DECIMAL(5,2),
    IN p_score_habilidades DECIMAL(5,2),
    IN p_score_disponibilidad DECIMAL(5,2),
    OUT p_id_evaluacion INT,
    OUT p_resultado VARCHAR(255)
)
COMMENT 'Genera evaluación automática de postulante'
PROC_LABEL: BEGIN
    DECLARE v_score_total DECIMAL(5,2);
    DECLARE v_recomendacion VARCHAR(255);
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_resultado = 'Error: No se pudo generar evaluación';
        SET p_id_evaluacion = NULL;
    END;
    
    START TRANSACTION;
    
    -- Validar que postulación existe
    IF NOT EXISTS(SELECT 1 FROM postulaciones WHERE id_postulacion = p_id_postulacion) THEN
        ROLLBACK;
        SET p_resultado = 'Error: Postulación no existe';
        LEAVE PROC_LABEL;
    END IF;
    
    -- Calcular score total
    SET v_score_total = fn_calcular_score(p_score_experiencia, p_score_educacion, 
                                          p_score_habilidades, p_score_disponibilidad);
    
    -- Determinar recomendación
    IF v_score_total >= 80 THEN
        SET v_recomendacion = 'ALTAMENTE RECOMENDADO - Pasar a entrevista';
    ELSEIF v_score_total >= 60 THEN
        SET v_recomendacion = 'RECOMENDADO - Considerar para entrevista';
    ELSEIF v_score_total >= 40 THEN
        SET v_recomendacion = 'REGULAR - Evaluar caso a caso';
    ELSE
        SET v_recomendacion = 'NO RECOMENDADO - No cumple requisitos mínimos';
    END IF;
    
    -- Insertar evaluación
    INSERT INTO evaluacion_ia (id_postulacion, score_experiencia, score_educacion, 
                               score_habilidades, score_disponibilidad, score_total, 
                               recomendacion_sistema)
    VALUES (p_id_postulacion, p_score_experiencia, p_score_educacion, 
            p_score_habilidades, p_score_disponibilidad, v_score_total, v_recomendacion);
    
    SET p_id_evaluacion = LAST_INSERT_ID();
    
    -- Actualizar postulación con score
    UPDATE postulaciones SET puntuacion_inicial = v_score_total WHERE id_postulacion = p_id_postulacion;
    
    COMMIT;
    SET p_resultado = CONCAT('Éxito: Evaluación generada. Score: ', ROUND(v_score_total, 2), '/100');
END$$

DELIMITER ;

DELIMITER $$

CREATE PROCEDURE sp_generar_ranking(
    IN p_id_vacante INT,
    OUT p_resultado VARCHAR(255)
)
COMMENT 'Genera ranking ordenado de postulantes para una vacante'
PROC_LABEL: BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_resultado = 'Error: No se pudo generar ranking';
    END;
    
    START TRANSACTION;
    
    -- Validar que vacante existe
    IF NOT EXISTS(SELECT 1 FROM vacantes WHERE id_vacante = p_id_vacante) THEN
        ROLLBACK;
        SET p_resultado = 'Error: Vacante no existe';
        LEAVE PROC_LABEL;
    END IF;
    
    -- El ranking se genera como vista, aquí simplemente registramos la acción
        INSERT INTO logs_auditoria (id_usuario_mysql, tipo_operacion, tabla_afectada, registro_id, descripcion)
        VALUES (CURRENT_USER(), 'SELECT', 'postulaciones', p_id_vacante, 
            CONCAT('Ranking generado para vacante: ', p_id_vacante));
    
    COMMIT;
    SET p_resultado = 'Éxito: Ranking generado correctamente';
END$$

DELIMITER ;

DELIMITER $$

CREATE PROCEDURE sp_registrar_log(
    IN p_tipo_operacion VARCHAR(100),
    IN p_tabla_afectada VARCHAR(100),
    IN p_registro_id INT,
    IN p_descripcion TEXT,
    IN p_id_usuario INT,
    IN p_ip_origen VARCHAR(45)
)
COMMENT 'Registra un log manual en la tabla de auditoría'
BEGIN
        INSERT INTO logs_auditoria (id_usuario_mysql, tipo_operacion, tabla_afectada, registro_id, descripcion, id_usuario_app, ip_origen)
        VALUES (CURRENT_USER(), p_tipo_operacion, p_tabla_afectada, p_registro_id, 
            p_descripcion, p_id_usuario, p_ip_origen);
END$$

DELIMITER ;

DELIMITER $$

CREATE PROCEDURE sp_eliminar_seguro(
    IN p_tabla_nombre VARCHAR(100),
    IN p_registro_id INT,
    IN p_id_usuario INT,
    IN p_ip_origen VARCHAR(45),
    OUT p_resultado VARCHAR(255)
)
COMMENT 'Eliminación lógica (soft delete) de registros para mantener auditoría'
PROC_LABEL: BEGIN
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_resultado = 'Error: No se pudo eliminar el registro';
    END;
    
    START TRANSACTION;
    
    -- Validar permisos
    IF NOT fn_es_admin(p_id_usuario) THEN
        ROLLBACK;
        SET p_resultado = 'Error: Solo administradores pueden eliminar datos';
        LEAVE PROC_LABEL;
    END IF;
    
    -- Según tabla
    CASE p_tabla_nombre
        WHEN 'usuarios_app' THEN
            UPDATE usuarios_app SET activo = FALSE WHERE id_usuario = p_registro_id;
        WHEN 'vacantes' THEN
            UPDATE vacantes SET estado_vacante = 'cerrada' WHERE id_vacante = p_registro_id;
        WHEN 'postulaciones' THEN
            UPDATE postulaciones SET activo = FALSE WHERE id_postulacion = p_registro_id;
        ELSE
            ROLLBACK;
            SET p_resultado = CONCAT('Error: Tabla no permitida para eliminación segura: ', p_tabla_nombre);
            LEAVE PROC_LABEL;
    END CASE;
    
    -- Registrar en auditoría
        INSERT INTO logs_auditoria (id_usuario_mysql, tipo_operacion, tabla_afectada, registro_id, id_usuario_app, ip_origen, descripcion)
        VALUES (CURRENT_USER(), 'DELETE', p_tabla_nombre, p_registro_id, p_id_usuario, p_ip_origen, 
            CONCAT('Eliminación lógica de registro en ', p_tabla_nombre));
    
    COMMIT;
    SET p_resultado = CONCAT('Éxito: Registro marcado como eliminado en ', p_tabla_nombre);
END$$

DELIMITER ;

DELIMITER $$

CREATE PROCEDURE sp_limpiar_logs_antiguos(
    IN p_dias_antiguedad INT,
    OUT p_registros_eliminados INT
)
COMMENT 'Elimina logs más antiguos que el número de días especificado'
PROC_LABEL: BEGIN
    DECLARE v_dias_retencion INT;
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_registros_eliminados = 0;
    END;
    
    START TRANSACTION;
    
    -- Obtener días de retención del sistema
    SELECT CAST(valor_parametro AS SIGNED) INTO v_dias_retencion
    FROM parametros_sistema WHERE nombre_parametro = 'dias_retencion_logs';
    
    -- Si se pasa parámetro, usar ese
    IF p_dias_antiguedad > 0 THEN
        SET v_dias_retencion = p_dias_antiguedad;
    END IF;
    
    -- Eliminar logs antiguos
    DELETE FROM logs_auditoria 
    WHERE fecha_hora < DATE_SUB(NOW(), INTERVAL v_dias_retencion DAY);
    
    SET p_registros_eliminados = ROW_COUNT();
    
    COMMIT;
END$$

DELIMITER ;

DELIMITER $$

CREATE PROCEDURE sp_reporte_general(
    OUT p_total_usuarios INT,
    OUT p_total_vacantes INT,
    OUT p_total_postulaciones INT,
    OUT p_postulantes_registrados INT,
    OUT p_vacantes_activas INT,
    OUT p_postulaciones_contratadas INT
)
COMMENT 'Genera estadísticas generales del sistema'
BEGIN
    SELECT COUNT(*) INTO p_total_usuarios FROM usuarios_app WHERE activo = TRUE;
    
    SELECT COUNT(*) INTO p_total_vacantes FROM vacantes;
    
    SELECT COUNT(*) INTO p_total_postulaciones FROM postulaciones;
    
    SELECT COUNT(*) INTO p_postulantes_registrados FROM postulantes;
    
    SELECT COUNT(*) INTO p_vacantes_activas FROM vacantes WHERE estado_vacante = 'activa';
    
    SELECT COUNT(*) INTO p_postulaciones_contratadas FROM postulaciones WHERE estado_postulacion = 'contratado';
END$$

DELIMITER ;

-- ============================================================================
-- PROCEDIMIENTO: sp_restaurar_vacante - Restaura una vacante cerrada
-- ============================================================================

DELIMITER $$

CREATE PROCEDURE sp_restaurar_vacante(
    IN p_id_vacante INT,
    IN p_id_usuario INT,
    IN p_ip_origen VARCHAR(45),
    OUT p_resultado VARCHAR(255)
)
COMMENT 'Restaura una vacante cerrada a estado activa (solo admin)'
PROC_LABEL: BEGIN
    DECLARE v_es_admin BOOLEAN;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_resultado = 'Error: No se pudo restaurar la vacante';
    END;
    START TRANSACTION;
    IF NOT fn_es_admin(p_id_usuario) THEN
        ROLLBACK;
        SET p_resultado = 'Error: Solo administradores pueden restaurar vacantes';
        LEAVE PROC_LABEL;
    END IF;
    IF NOT EXISTS(SELECT 1 FROM vacantes WHERE id_vacante = p_id_vacante) THEN
        ROLLBACK;
        SET p_resultado = 'Error: Vacante no existe';
        LEAVE PROC_LABEL;
    END IF;
    UPDATE vacantes SET estado_vacante = 'activa', fecha_cierre = NULL WHERE id_vacante = p_id_vacante;
    INSERT INTO logs_auditoria (id_usuario_mysql, tipo_operacion, tabla_afectada, registro_id, id_usuario_app, ip_origen, descripcion)
    VALUES (CURRENT_USER(), 'UPDATE', 'vacantes', p_id_vacante, p_id_usuario, p_ip_origen, 'Vacante restaurada a activa');
    COMMIT;
    SET p_resultado = 'Éxito: Vacante restaurada';
END$$

DELIMITER ;

-- ============================================================================
-- PROCEDIMIENTO: sp_reporte_departamento - Reporte por departamento
-- ============================================================================

DELIMITER $$

CREATE PROCEDURE sp_reporte_departamento(
    IN p_id_departamento INT,
    OUT p_total_vacantes INT,
    OUT p_vacantes_activas INT,
    OUT p_total_postulaciones INT,
    OUT p_total_contratados INT,
    OUT p_promedio_score DECIMAL(5,2)
)
COMMENT 'Genera métricas por departamento'
BEGIN
    SELECT COUNT(*) INTO p_total_vacantes FROM vacantes WHERE id_departamento = p_id_departamento;
    SELECT COUNT(*) INTO p_vacantes_activas FROM vacantes WHERE id_departamento = p_id_departamento AND estado_vacante = 'activa';
    SELECT COUNT(p.id_postulacion) INTO p_total_postulaciones FROM postulaciones p JOIN vacantes v ON p.id_vacante = v.id_vacante WHERE v.id_departamento = p_id_departamento;
    SELECT COUNT(p.id_postulacion) INTO p_total_contratados FROM postulaciones p JOIN vacantes v ON p.id_vacante = v.id_vacante WHERE v.id_departamento = p_id_departamento AND p.estado_postulacion = 'contratado';
    SELECT COALESCE(ROUND(AVG(p.puntuacion_inicial),2),0) INTO p_promedio_score FROM postulaciones p JOIN vacantes v ON p.id_vacante = v.id_vacante WHERE v.id_departamento = p_id_departamento;
END$$

DELIMITER ;

