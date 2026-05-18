USE RikkeiClinicDB;

DROP PROCEDURE IF EXISTS DispenseMedicine;

DELIMITER //

CREATE PROCEDURE DispenseMedicine(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    OUT p_status_message VARCHAR(255)
)
BEGIN
    DECLARE v_current_stock INT;
    DECLARE v_medicine_price DECIMAL(18,2);
    DECLARE v_total_cost DECIMAL(18,2);
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_status_message = 'Lỗi: Hệ thống gặp sự cố bất ngờ trong quá trình cấp phát!';
    END;

    START TRANSACTION;

    SELECT stock, price INTO v_current_stock, v_medicine_price
    FROM Medicines
    WHERE medicine_id = p_medicine_id;

    IF v_current_stock IS NULL THEN
        ROLLBACK;
        SET p_status_message = 'Lỗi: Mã thuốc không tồn tại trên hệ thống.';
    
    ELSEIF p_quantity > v_current_stock THEN
        ROLLBACK;
        SET p_status_message = 'Lỗi: Số lượng tồn kho không đủ';
        
    ELSE
        UPDATE Medicines
        SET stock = stock - p_quantity
        WHERE medicine_id = p_medicine_id;

        SET v_total_cost = p_quantity * v_medicine_price;

        UPDATE Patient_Invoices
        SET total_due = total_due + v_total_cost,
            last_updated = CURRENT_TIMESTAMP
        WHERE patient_id = p_patient_id;

        COMMIT;
        SET p_status_message = 'Đã cấp phát thành công';
    END IF;

END //

DELIMITER ;
CALL DispenseMedicine(1, 2, 2, @msg);
SELECT @msg AS `Thông báo hệ thống`;

SELECT stock FROM Medicines WHERE medicine_id = 2;
SELECT total_due FROM Patient_Invoices WHERE patient_id = 1;

CALL DispenseMedicine(1, 2, 10, @msg);
SELECT @msg AS `Thông báo hệ thống`;

SELECT stock FROM Medicines WHERE medicine_id = 2;
SELECT total_due FROM Patient_Invoices WHERE patient_id = 1;