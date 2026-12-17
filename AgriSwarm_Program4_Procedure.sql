
USE agriswarm;

DROP PROCEDURE IF EXISTS Update_Mission_Status;

DELIMITER //

CREATE PROCEDURE Update_Mission_Status(
    IN p_mission_id INT,
    IN p_new_status VARCHAR(12)
)
BEGIN
    DECLARE v_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_new_status IS NULL OR
       p_new_status NOT IN
       ('Planned', 'In Progress', 'Completed') THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid mission status.';
    END IF;

    SELECT COUNT(*)
    INTO v_count
    FROM Flight_Mission
    WHERE mission_id = p_mission_id;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Mission ID does not exist.';
    END IF;

    UPDATE Flight_Mission
    SET mission_status = p_new_status
    WHERE mission_id = p_mission_id;

    COMMIT;

    SELECT mission_id, mission_type,
           scheduled_date, mission_status
    FROM Flight_Mission
    WHERE mission_id = p_mission_id;

END //

DELIMITER ;

CALL Update_Mission_Status(1, 'Completed');
