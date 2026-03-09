-- ============================================================================
-- VISTAS - VISTAS SEGURAS Y REPORTES
-- ============================================================================

CREATE VIEW vista_vacantes_activas AS
SELECT 
    id_vacante,
    titulo_vacante,
    v.descripcion AS descripcion,
    d.nombre_departamento,
    salario_minimo,
    salario_maximo,
    cantidad_posiciones,
    v.fecha_creacion AS fecha_creacion
FROM vacantes v
JOIN departamentos d ON v.id_departamento = d.id_departamento
WHERE v.estado_vacante = 'activa'
ORDER BY v.fecha_creacion DESC;

CREATE VIEW vista_ranking_publico AS
SELECT 
    v.id_vacante,
    v.titulo_vacante,
    d.nombre_departamento,
    COUNT(p.id_postulacion) as total_postulaciones,
    ROUND(AVG(p.puntuacion_inicial), 2) as promedio_score,
    MAX(p.puntuacion_inicial) as score_maximo,
    COUNT(CASE WHEN p.estado_postulacion = 'contratado' THEN 1 END) as contratados
FROM vacantes v
LEFT JOIN departamentos d ON v.id_departamento = d.id_departamento
LEFT JOIN postulaciones p ON v.id_vacante = p.id_vacante
WHERE v.estado_vacante != 'cerrada'
GROUP BY v.id_vacante, v.titulo_vacante, d.nombre_departamento
ORDER BY total_postulaciones DESC;

CREATE VIEW vista_ranking_admin AS
SELECT 
    p.id_postulacion,
    v.titulo_vacante,
    p2.id_usuario,
    ua.nombres,
    ua.apellidos,
    ua.email,
    p.estado_postulacion,
    p.puntuacion_inicial as score,
    e.score_experiencia,
    e.score_educacion,
    e.score_habilidades,
    e.score_disponibilidad,
    e.recomendacion_sistema,
    p.fecha_postulacion,
    p.fecha_entrevista
FROM postulaciones p
JOIN vacantes v ON p.id_vacante = v.id_vacante
JOIN postulantes p2 ON p.id_postulante = p2.id_postulante
JOIN usuarios_app ua ON p2.id_usuario = ua.id_usuario
LEFT JOIN evaluacion_ia e ON p.id_postulacion = e.id_postulacion
ORDER BY v.id_vacante, p.puntuacion_inicial DESC;

CREATE VIEW vista_auditoria AS
SELECT 
    id_log,
    tipo_operacion,
    tabla_afectada,
    registro_id,
    id_usuario_mysql,
    ua.nombres,
    ua.apellidos,
    ip_origen,
    fecha_hora,
    descripcion
FROM logs_auditoria la
LEFT JOIN usuarios_app ua ON la.id_usuario_app = ua.id_usuario
WHERE fecha_hora >= DATE_SUB(NOW(), INTERVAL 90 DAY)
ORDER BY fecha_hora DESC;

CREATE VIEW vista_reporte_general AS
SELECT 
    'Total Usuarios Activos' as metrica,
    COUNT(DISTINCT id_usuario) as valor
FROM usuarios_app
WHERE activo = TRUE AND bloqueado = FALSE

UNION ALL

SELECT 
    'Total Vacantes Abiertas' as metrica,
    COUNT(*) as valor
FROM vacantes
WHERE estado_vacante = 'activa'

UNION ALL

SELECT 
    'Total Postulaciones' as metrica,
    COUNT(*) as valor
FROM postulaciones

UNION ALL

SELECT 
    'Postulantes Registrados' as metrica,
    COUNT(*) as valor
FROM postulantes

UNION ALL

SELECT 
    'Postulaciones Contratadas' as metrica,
    COUNT(*) as valor
FROM postulaciones
WHERE estado_postulacion = 'contratado'

UNION ALL

SELECT 
    'Postulaciones Rechazadas' as metrica,
    COUNT(*) as valor
FROM postulaciones
WHERE estado_postulacion = 'rechazado';

