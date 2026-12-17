
USE agriswarm;

DROP TRIGGER IF EXISTS Validate_Drone_Battery;

DELIMITER //

CREATE TRIGGER Validate_Drone_Battery
BEFORE UPDATE ON Drone_Unit
FOR EACH ROW
BEGIN

    IF NEW.current_battery_pct IS NULL
       OR NEW.current_battery_pct < 0
       OR NEW.current_battery_pct > 100 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Invalid battery percentage. Enter a value between 0 and 100.';

    END IF;
END //

DELIMITER ;


UPDATE Drone_Unit
SET current_battery_pct = 90
WHERE drone_id = 1;

SELECT drone_id, current_battery_pct, drone_status
FROM Drone_Unit
WHERE drone_id = 1;
