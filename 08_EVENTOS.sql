SET @old_scheduler := @@event_scheduler;
SET GLOBAL event_scheduler = ON;
DROP EVENT IF EXISTS ev_mark_en_evaluacion;
CREATE EVENT IF NOT EXISTS ev_mark_en_evaluacion
ON SCHEDULE EVERY 1 MINUTE
DO
    UPDATE postulaciones
    SET estado_postulacion = 'en_evaluacion'
    WHERE estado_postulacion = 'pendiente'
      AND TIMESTAMPDIFF(MINUTE, fecha_postulacion, NOW()) >= 1;
SET GLOBAL event_scheduler = @old_scheduler;