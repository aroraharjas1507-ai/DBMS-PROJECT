
USE agriswarm;

DROP PROCEDURE IF EXISTS Update_Drone_Battery;

DELIMITER //

CREATE PROCEDURE Update_Drone_Battery(
    IN p_drone_id INT,
    IN p_battery_level DECIMAL(5,2)
)
BEGIN
    DECLARE v_drone_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;


    IF p_battery_level IS NULL
       OR p_battery_level < 0
       OR p_battery_level > 100 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Invalid battery level. Enter a value from 0 to 100.';

    END IF;

    SELECT COUNT(*)
    INTO v_drone_count
    FROM Drone_Unit
    WHERE drone_id = p_drone_id;

    IF v_drone_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Drone ID does not exist.';
    END IF;

    UPDATE Drone_Unit
    SET current_battery_pct = p_battery_level
    WHERE drone_id = p_drone_id;

    COMMIT;

    SELECT drone_id, current_battery_pct
    FROM Drone_Unit
    WHERE drone_id = p_drone_id;

END //

DELIMITER ;

CALL Update_Drone_Battery(1, 85.00);