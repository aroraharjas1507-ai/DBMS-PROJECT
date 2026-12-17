
USE agriswarm;

DROP TRIGGER IF EXISTS Validate_Flight_Mission;

DELIMITER //

CREATE TRIGGER Validate_Flight_Mission
BEFORE UPDATE ON Flight_Mission
FOR EACH ROW
BEGIN
    IF NEW.mission_status = 'Completed'
       AND NEW.actual_end_time IS NULL THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Completed mission must have an actual end time.';

    END IF;

    IF NEW.actual_start_time IS NOT NULL
       AND NEW.actual_end_time IS NOT NULL
       AND NEW.actual_end_time < NEW.actual_start_time THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Mission end time cannot be earlier than start time.';

    END IF;

END //

DELIMITER ;


UPDATE Flight_Mission
SET mission_status = mission_status
WHERE mission_id = 1;


SELECT mission_id, mission_status,
       actual_start_time, actual_end_time
FROM Flight_Mission
WHERE mission_id = 1;
