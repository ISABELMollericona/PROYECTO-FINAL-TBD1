-- ============================================================================
-- DATOS INICIALES - REGISTROS POR DEFECTO
-- ============================================================================

INSERT IGNORE INTO parametros_sistema (nombre_parametro, valor_parametro, tipo_dato, descripcion, modificable) VALUES
('max_intentos_login', '5', 'INT', 'Máximo número de intentos fallidos de login antes de bloqueo', TRUE),
('duracion_sesion_minutos', '480', 'INT', 'Duración de sesión en minutos (480 = 8 horas)', TRUE),
('min_longitud_password', '8', 'INT', 'Longitud mínima de contraseña', TRUE),
('dias_retencion_logs', '90', 'INT', 'Días que se retienen los logs de auditoría', TRUE),
('requiere_mayuscula_password', 'true', 'BOOLEAN', 'Requerir mayúscula en contraseña', TRUE),
('requiere_numero_password', 'true', 'BOOLEAN', 'Requerir número en contraseña', TRUE),
('requiere_caracter_especial_password', 'true', 'BOOLEAN', 'Requerir carácter especial en contraseña', TRUE);

