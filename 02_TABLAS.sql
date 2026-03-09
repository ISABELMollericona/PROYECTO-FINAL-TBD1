-- ============================================================================
-- TABLAS - ESTRUCTURA DE BASE DE DATOS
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

-- ============================================================================
-- TABLA: USUARIOS_APP (usuarios internos de la aplicación)
-- ============================================================================
CREATE TABLE IF NOT EXISTS usuarios_app (
    id_usuario INT PRIMARY KEY AUTO_INCREMENT COMMENT 'Identificador único del usuario en la app',
    nombre_usuario VARCHAR(50) NOT NULL UNIQUE COMMENT 'Login del usuario',
    email VARCHAR(100) UNIQUE COMMENT 'Correo del usuario',
    nombres VARCHAR(100) COMMENT 'Nombres del usuario',
    apellidos VARCHAR(100) COMMENT 'Apellidos del usuario',
    password_hash VARBINARY(64) COMMENT 'Hash de contraseña (SHA2/argon2 según implementación)',
    id_rol INT COMMENT 'Rol asignado en la aplicación',
    id_departamento INT COMMENT 'Departamento asociado',
    activo BOOLEAN NOT NULL DEFAULT TRUE COMMENT 'Indica si el usuario está activo',
    bloqueado BOOLEAN NOT NULL DEFAULT FALSE COMMENT 'Indica si el usuario está bloqueado por seguridad',
    intentos_fallidos INT NOT NULL DEFAULT 0 COMMENT 'Conteo de intentos fallidos',
    fecha_ultimo_login TIMESTAMP NULL COMMENT 'Último login exitoso',
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha de creación del registro',
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    FOREIGN KEY (id_rol) REFERENCES roles_app(id_rol) ON DELETE SET NULL ON UPDATE CASCADE,
    FOREIGN KEY (id_departamento) REFERENCES departamentos(id_departamento) ON DELETE SET NULL ON UPDATE CASCADE,

    INDEX idx_nombre_usuario (nombre_usuario),
    INDEX idx_email (email),
    INDEX idx_rol (id_rol)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE utf8mb4_unicode_ci
COMMENT = 'Usuarios internos de la aplicación con control de roles y estado';

-- ============================================================================
-- TABLA: DEPARTAMENTOS
-- ============================================================================
CREATE TABLE IF NOT EXISTS departamentos (
    id_departamento INT PRIMARY KEY AUTO_INCREMENT COMMENT 'Identificador único del departamento',
    nombre_departamento VARCHAR(100) NOT NULL UNIQUE COMMENT 'Nombre del departamento',
    descripcion TEXT COMMENT 'Descripción del departamento',
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE utf8mb4_unicode_ci
COMMENT = 'Departamentos de la organización';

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

CREATE TABLE postulantes (
    id_postulante INT PRIMARY KEY AUTO_INCREMENT COMMENT 'Identificador único del postulante',
    id_usuario INT NOT NULL UNIQUE COMMENT 'Relación con tabla usuarios_app',
    cedula VARCHAR(20) NOT NULL UNIQUE COMMENT 'Cédula de identidad del postulante',
    telefono VARCHAR(20) COMMENT 'Teléfono de contacto (encriptado en aplicación) (DEPRECADO)',
    telefono_enc VARBINARY(256) COMMENT 'Teléfono cifrado con AES_ENCRYPT',
    ciudad VARCHAR(100) COMMENT 'Ciudad de procedencia',
    disponibilidad ENUM('inmediata', '2_semanas', '1_mes', 'no_disponible') DEFAULT 'no_disponible' COMMENT 'Disponibilidad para trabajar',
    experiencia_anos INT DEFAULT 0 CHECK (experiencia_anos >= 0) COMMENT 'Años de experiencia laboral',
    nivel_educacion ENUM('primaria', 'secundaria', 'tecnico', 'licenciatura', 'maestria', 'doctorado') COMMENT 'Nivel educativo',
    archivo_cv VARCHAR(255) COMMENT 'Ruta del archivo CV encriptada (DEPRECADO)',
    archivo_cv_enc LONGBLOB COMMENT 'Archivo CV cifrado con AES_ENCRYPT',
    pretension_salarial DECIMAL(10,2) COMMENT 'Pretensión salarial del postulante',
    perfil_completado BOOLEAN DEFAULT FALSE COMMENT 'Indica si el perfil está completo',
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (id_usuario) REFERENCES usuarios_app(id_usuario) ON DELETE CASCADE ON UPDATE CASCADE,
    
    UNIQUE KEY uk_cedula (cedula),
    INDEX idx_disponibilidad (disponibilidad),
    INDEX idx_nivel_educacion (nivel_educacion),
    CHECK (cedula != '')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE utf8mb4_unicode_ci 
COMMENT = 'Información de postulantes registrados en el sistema';

CREATE TABLE postulaciones (
    id_postulacion INT PRIMARY KEY AUTO_INCREMENT COMMENT 'Identificador único de postulación',
    id_vacante INT NOT NULL COMMENT 'Vacante a la que se postula',
    id_postulante INT NOT NULL COMMENT 'Postulante que se postula',
    estado_postulacion ENUM('pendiente', 'en_evaluacion', 'preseleccionado', 'entrevista', 'rechazado', 'contratado', 'desistio') 
        NOT NULL DEFAULT 'pendiente' COMMENT 'Estado actual de la postulación',
    fecha_postulacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha de postulación',
    fecha_cambio_estado TIMESTAMP NULL COMMENT 'Última fecha de cambio de estado',
    puntuacion_inicial DECIMAL(5,2) DEFAULT 0 CHECK (puntuacion_inicial >= 0 AND puntuacion_inicial <= 100) COMMENT 'Puntuación IA inicial (0-100)',
    fecha_entrevista TIMESTAMP NULL COMMENT 'Fecha programada para entrevista',
    comentarios_reclutador LONGTEXT COMMENT 'Comentarios del reclutador',
    id_evaluador INT COMMENT 'Usuario que evalúa (reclutador)',
    activo BOOLEAN DEFAULT TRUE COMMENT 'Indica si la postulación está activa',
    
    FOREIGN KEY (id_vacante) REFERENCES vacantes(id_vacante) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (id_postulante) REFERENCES postulantes(id_postulante) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (id_evaluador) REFERENCES usuarios_app(id_usuario) ON DELETE SET NULL ON UPDATE CASCADE,
    
    UNIQUE KEY uk_postulacion_unica (id_vacante, id_postulante),
    INDEX idx_vacante (id_vacante),
    INDEX idx_postulante (id_postulante),
    INDEX idx_estado (estado_postulacion),
    INDEX idx_fecha_postulacion (fecha_postulacion),
    INDEX idx_puntuacion (puntuacion_inicial)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE utf8mb4_unicode_ci 
COMMENT = 'Registro de postulaciones a vacantes';

CREATE TABLE evaluacion_ia (
    id_evaluacion INT PRIMARY KEY AUTO_INCREMENT COMMENT 'Identificador único de evaluación',
    id_postulacion INT NOT NULL COMMENT 'Postulación evaluada',
    fecha_evaluacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha de evaluación',
    score_experiencia DECIMAL(5,2) CHECK (score_experiencia >= 0 AND score_experiencia <= 100) COMMENT 'Puntuación por experiencia',
    score_educacion DECIMAL(5,2) CHECK (score_educacion >= 0 AND score_educacion <= 100) COMMENT 'Puntuación por educación',
    score_habilidades DECIMAL(5,2) CHECK (score_habilidades >= 0 AND score_habilidades <= 100) COMMENT 'Puntuación por habilidades',
    score_disponibilidad DECIMAL(5,2) CHECK (score_disponibilidad >= 0 AND score_disponibilidad <= 100) COMMENT 'Puntuación por disponibilidad',
    score_total DECIMAL(5,2) CHECK (score_total >= 0 AND score_total <= 100) COMMENT 'Puntuación total calculada',
    motivo_rechazo VARCHAR(255) COMMENT 'Motivo si fue rechazado',
    recomendacion_sistema VARCHAR(255) COMMENT 'Recomendación del sistema',
    
    FOREIGN KEY (id_postulacion) REFERENCES postulaciones(id_postulacion) ON DELETE CASCADE ON UPDATE CASCADE,
    
    INDEX idx_postulacion (id_postulacion),
    INDEX idx_fecha (fecha_evaluacion),
    INDEX idx_score_total (score_total)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE utf8mb4_unicode_ci 
COMMENT = 'Evaluaciones automáticas realizadas por IA';

CREATE TABLE historial_estados (
    id_historial INT PRIMARY KEY AUTO_INCREMENT COMMENT 'Identificador único del historial',
    id_postulacion INT NOT NULL COMMENT 'Postulación cuyo estado se registra',
    estado_anterior ENUM('pendiente', 'en_evaluacion', 'preseleccionado', 'entrevista', 'rechazado', 'contratado', 'desistio') COMMENT 'Estado anterior',
    estado_nuevo ENUM('pendiente', 'en_evaluacion', 'preseleccionado', 'entrevista', 'rechazado', 'contratado', 'desistio') NOT NULL COMMENT 'Nuevo estado',
    id_usuario_cambio INT COMMENT 'Usuario que realizó el cambio',
    fecha_cambio TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    motivo_cambio TEXT COMMENT 'Justificación del cambio',
    
    FOREIGN KEY (id_postulacion) REFERENCES postulaciones(id_postulacion) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (id_usuario_cambio) REFERENCES usuarios_app(id_usuario) ON DELETE SET NULL ON UPDATE CASCADE,
    
    INDEX idx_postulacion (id_postulacion),
    INDEX idx_fecha (fecha_cambio),
    INDEX idx_usuario (id_usuario_cambio)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE utf8mb4_unicode_ci 
COMMENT = 'Historial de cambios de estado de postulaciones';

CREATE TABLE logs_auditoria (
    id_log INT PRIMARY KEY AUTO_INCREMENT COMMENT 'Identificador único del log',
    id_usuario_mysql VARCHAR(100) COMMENT 'Usuario MySQL que ejecutó la operación',
    id_usuario_app INT COMMENT 'Usuario de aplicación que generó la operación',
    tipo_operacion ENUM('INSERT', 'UPDATE', 'DELETE', 'SELECT', 'LOGIN', 'LOGOUT', 'CAMBIO_CONTRASENA', 'CAMBIO_PERMISOS', 'BACKUP', 'RESTAURACION') 
        NOT NULL COMMENT 'Tipo de operación realizada',
    tabla_afectada VARCHAR(100) COMMENT 'Tabla sobre la que se realizó la operación',
    registro_id INT COMMENT 'ID del registro afectado',
    datos_anteriores JSON COMMENT 'Datos anteriores (formato JSON)',
    datos_nuevos JSON COMMENT 'Datos nuevos (formato JSON)',
    ip_origen VARCHAR(45) COMMENT 'IP desde donde se realizó la operación',
    fecha_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha y hora de la operación',
    descripcion TEXT COMMENT 'Descripción detallada de la operación',
    
    FOREIGN KEY (id_usuario_app) REFERENCES usuarios_app(id_usuario) ON DELETE SET NULL ON UPDATE CASCADE,
    
    INDEX idx_usuario_app (id_usuario_app),
    INDEX idx_tipo_operacion (tipo_operacion),
    INDEX idx_tabla (tabla_afectada),
    INDEX idx_fecha (fecha_hora),
    INDEX idx_usuario_mysql (id_usuario_mysql)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE utf8mb4_unicode_ci 
COMMENT = 'Auditoría completa de todas las operaciones realizadas en el sistema';

-- ============================================================================
-- TABLA: INTENTOS_LOGIN
-- ============================================================================
CREATE TABLE IF NOT EXISTS intentos_login (
    id_intento INT PRIMARY KEY AUTO_INCREMENT COMMENT 'ID del intento de login',
    id_usuario INT COMMENT 'ID del usuario (0 si desconocido)',
    fecha_intento TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha/hora del intento',
    exitoso BOOLEAN NOT NULL DEFAULT FALSE COMMENT 'Si el intento fue exitoso',
    ip_origen VARCHAR(45) COMMENT 'IP desde donde se intentó el login',
    detalle VARCHAR(255) COMMENT 'Mensaje adicional o motivo del fallo',

    FOREIGN KEY (id_usuario) REFERENCES usuarios_app(id_usuario) ON DELETE SET NULL ON UPDATE CASCADE,

    INDEX idx_usuario_intento (id_usuario),
    INDEX idx_fecha_intento (fecha_intento)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE utf8mb4_unicode_ci
COMMENT = 'Registro de intentos de autenticación para auditoría y bloqueo de usuarios';

