CREATE DATABASE RikkeiClinicDB;
USE RikkeiClinicDB;

DELIMITER //

CREATE PROCEDURE GetPatientDebt(
    IN p_patient_id INT,
    IN p_phone VARCHAR(15),
    OUT p_total_debt DECIMAL(18,2),
    OUT p_status_message VARCHAR(255)
)
BEGIN
    -- Mặc định giá trị ban đầu
    declare v_found int default 0;
    SET p_total_debt = 0;

    -- 1. Chặn Kịch bản 1: Cả hai đều trống
    IF p_patient_id IS NULL AND (p_phone IS NULL OR p_phone = '') THEN
        SET p_status_message = 'Lỗi: Vui lòng nhập ID hoặc Số điện thoại để tra cứu.';
    ELSE
        -- 2. Thực hiện truy vấn tìm kiếm
        -- Ưu tiên tìm theo ID trước, sau đó mới đến Phone
        SELECT i.total_due, 1 INTO p_total_debt, v_found
        FROM Patients p
        JOIN Patient_Invoices i ON p.patient_id = i.patient_id
        WHERE (p_patient_id IS NOT NULL AND p.patient_id = p_patient_id)
           OR (p_patient_id IS NULL AND p.phone = p_phone)
        LIMIT 1;

        -- 3. Kiểm tra kết quả (Xử lý Kịch bản 2)
        IF v_found = 1 THEN
            SET p_status_message = 'Tìm thấy thông tin công nợ.';
        ELSE
            SET p_total_debt = 0;
            SET p_status_message = 'Không tìm thấy thông tin bệnh nhân trong hệ thống.';
        END IF;
    END IF;
END //

DELIMITER ;

-- (1) Chi truyền ID
CALL GetPatientDebt(1, NULL, @debt, @msg);
SELECT @debt AS Debt, @msg AS Message;

-- (2) Chi truyền Phone
CALL GetPatientDebt(NULL, '0912222333', @debt, @msg);
SELECT @debt AS Debt, @msg AS Message;

-- (3) Truyền NULL cả 2 (Kịch bản 1)
CALL GetPatientDebt(NULL, NULL, @debt, @msg);
SELECT @debt AS Debt, @msg AS Message;

-- (4) Truyền dữ liệu không tồn tại (Kịch bản 2)
CALL GetPatientDebt(999, NULL, @debt, @msg);
SELECT @debt AS Debt, @msg AS Message;