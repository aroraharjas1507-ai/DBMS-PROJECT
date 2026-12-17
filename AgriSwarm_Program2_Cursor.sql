
USE agriswarm;

DELIMITER //

CREATE PROCEDURE Process_Soil_Readings()
BEGIN
    DECLARE finished INT DEFAULT 0;

    DECLARE v_sensor_id INT;
    DECLARE v_reading_seq INT;
    DECLARE v_reading_date DATETIME;
    DECLARE v_moisture DECIMAL(5,2);
    DECLARE v_ph DECIMAL(4,2);
    DECLARE v_nitrogen DECIMAL(7,2);
    DECLARE v_temperature DECIMAL(5,2);


    DECLARE sensor_cursor CURSOR FOR
        SELECT sensor_node_id, reading_seq,
               reading_date, moisture_pct,
               ph_level, nitrogen_ppm, temperature_c
        FROM Soil_Sensor_Reading
        ORDER BY sensor_node_id, reading_seq;


    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET finished = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS Sensor_Cursor_Output;
        RESIGNAL;
    END;


    DROP TEMPORARY TABLE IF EXISTS Sensor_Cursor_Output;

    CREATE TEMPORARY TABLE Sensor_Cursor_Output (
        sensor_node_id INT,
        reading_seq INT,
        reading_date DATETIME,
        moisture_pct DECIMAL(5,2),
        ph_level DECIMAL(4,2),
        nitrogen_ppm DECIMAL(7,2),
        temperature_c DECIMAL(5,2)
    );

    OPEN sensor_cursor;

    sensor_loop: LOOP


        FETCH sensor_cursor
        INTO v_sensor_id, v_reading_seq,
             v_reading_date, v_moisture,
             v_ph, v_nitrogen, v_temperature;

        IF finished = 1 THEN
            LEAVE sensor_loop;
        END IF;

        INSERT INTO Sensor_Cursor_Output
        VALUES (
            v_sensor_id,
            v_reading_seq,
            v_reading_date,
            v_moisture,
            v_ph,
            v_nitrogen,
            v_temperature
        );

    END LOOP;


    CLOSE sensor_cursor;


    SELECT * FROM Sensor_Cursor_Output
    ORDER BY sensor_node_id, reading_seq;

    DROP TEMPORARY TABLE Sensor_Cursor_Output;

END //

DELIMITER ;


CALL Process_Soil_Readings();
