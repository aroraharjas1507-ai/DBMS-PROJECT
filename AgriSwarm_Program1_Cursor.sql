
USE agriswarm;

DELIMITER //
CREATE PROCEDURE Process_Flight_Missions()
BEGIN
    DECLARE finished INT DEFAULT 0;
    DECLARE v_mission_id INT;
    DECLARE v_mission_type VARCHAR(10);
    DECLARE v_scheduled_date DATE;
    DECLARE v_mission_status VARCHAR(12);

    DECLARE mission_cursor CURSOR FOR
        SELECT mission_id, mission_type,
               scheduled_date, mission_status
        FROM Flight_Mission
        ORDER BY mission_id;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET finished = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS Mission_Cursor_Output;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS Mission_Cursor_Output;

    CREATE TEMPORARY TABLE Mission_Cursor_Output (
        mission_id INT,
        mission_type VARCHAR(10),
        scheduled_date DATE,
        mission_status VARCHAR(12)
    );

    OPEN mission_cursor;

    mission_loop: LOOP

        FETCH mission_cursor
        INTO v_mission_id, v_mission_type,
             v_scheduled_date, v_mission_status;

        IF finished = 1 THEN
            LEAVE mission_loop;
        END IF;

        INSERT INTO Mission_Cursor_Output
        VALUES (
            v_mission_id,
            v_mission_type,
            v_scheduled_date,
            v_mission_status
        );

    END LOOP;

    CLOSE mission_cursor;

    SELECT * FROM Mission_Cursor_Output
    ORDER BY mission_id;

    DROP TEMPORARY TABLE Mission_Cursor_Output;

END //

DELIMITER ;

CALL Process_Flight_Missions();

