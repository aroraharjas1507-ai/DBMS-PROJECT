
USE agriswarm;

DROP FUNCTION IF EXISTS Calculate_Mission_Duration;

DELIMITER //

CREATE FUNCTION Calculate_Mission_Duration(
    p_mission_id INT
)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_start_time DATETIME;
    DECLARE v_end_time DATETIME;
    DECLARE v_duration INT DEFAULT 0;
    DECLARE v_not_found INT DEFAULT 0;
    DECLARE v_error INT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_not_found = 1;

    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
        SET v_error = 1;

    SELECT actual_start_time, actual_end_time
    INTO v_start_time, v_end_time
    FROM Flight_Mission
    WHERE mission_id = p_mission_id;

    IF v_error = 1 THEN
        RETURN -4;
    END IF;

    -- Check whether mission exists
    IF v_not_found = 1 THEN
        RETURN -1;
    END IF;

    IF v_start_time IS NULL OR v_end_time IS NULL THEN
        RETURN -2;
    END IF;

    IF v_end_time < v_start_time THEN
        RETURN -3;
    END IF;

    SET v_duration =
        TIMESTAMPDIFF(MINUTE, v_start_time, v_end_time);

    RETURN v_duration;

END //

DELIMITER ;

SELECT Calculate_Mission_Duration(1)
AS Mission_Duration_Minutes;
