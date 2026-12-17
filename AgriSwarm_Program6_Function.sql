
USE agriswarm;


USE agriswarm;

DROP FUNCTION IF EXISTS Calculate_Chemical_Stock;

DELIMITER //

CREATE FUNCTION Calculate_Chemical_Stock(
    p_batch_id INT
)
RETURNS DECIMAL(9,2)
READS SQL DATA
BEGIN
    DECLARE v_quantity DECIMAL(9,2) DEFAULT 0;
    DECLARE v_expiry_date DATE;
    DECLARE v_not_found INT DEFAULT 0;
    DECLARE v_error INT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_not_found = 1;

    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
        SET v_error = 1;

    SELECT quantity_in_stock_litres, expiry_date
    INTO v_quantity, v_expiry_date
    FROM Chemical_Inventory
    WHERE chemical_batch_id = p_batch_id;

    IF v_error = 1 THEN
        RETURN -4.00;
    END IF;

    IF v_not_found = 1 THEN
        RETURN -1.00;
    END IF;

    IF v_expiry_date < CURDATE() THEN
        RETURN 0.00;
    END IF;

    RETURN v_quantity;

END //

DELIMITER ;


SELECT Calculate_Chemical_Stock(1)
AS Available_Stock_Litres;
