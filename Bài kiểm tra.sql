CREATE DATABASE StudentManagement;
USE StudentManagement;

-- I. Cấu trúc DATABASE
CREATE TABLE students(
	student_id VARCHAR(5) PRIMARY KEY,
	full_name VARCHAR(50) NOT NULL,
	total_debt DECIMAL(10,2) DEFAULT 0
);

CREATE TABLE subjects(
	subject_id VARCHAR(5) PRIMARY KEY,
	subject_name VARCHAR(50) NOT NULL,
	credits INT CHECK (credits > 0)
);

CREATE TABLE grades(
	student_id VARCHAR(5),
	subject_id VARCHAR(5),
	score DECIMAL(4,2) CHECK (score BETWEEN 0 AND 10),
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id)
);

CREATE TABLE grade_log(
	log_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(5),
    old_score DECIMAL(4,2),
    new_score DECIMAL(4,2),
    change_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students(student_id)
);

INSERT INTO students(student_id, full_name, total_debt)
	VALUES
		(
			'SV01', 'Nghiêm Đình Bình', 5000000
		),
        (
			'SV03', 'Nguyễn Minh Đức', 3000000
		),
        (
			'SV04', 'Lê Tiến Thịnh', 1500000
		),
        (
			'SV05', 'Đặng Việt Dũng', 2000000
		),
        (
			'SV06', 'Nguyễn Minh Hiển', 4000000
		);

INSERT INTO subjects(subject_id, subject_name, credits)
	VALUES
		('SJ01', 'Database', 2),
        ('SJ02', 'Lập Trình C', 4),
        ('SJ03', 'HTML và CSS', 2),
        ('SJ04', 'JavaScript', 4),
        ('SJ05', 'Python', 4);

INSERT INTO grades(student_id, subject_id, score)
	VALUES
		('SV01', 'SJ01', 7),
        ('SV02', 'SJ05', 9.5),
        ('SV03', 'SJ02', 8),
        ('SV04', 'SJ04', 5),
        ('SV05', 'SJ03', 10);

-- II. Nội dung yêu cầu
-- A. Cơ bản

-- C1
DELIMITER //
CREATE TRIGGER tg_check_score
BEFORE INSERT ON grades
FOR EACH ROW
BEGIN
	IF NEW.score < 0 THEN
		SET NEW.score = 0;
	ELSEIF NEW.score > 10 THEN
		SET NEW.score = 10;
	END IF;
END // 
DELIMITER ;

-- C2
START TRANSACTION;

INSERT INTO students(student_id, full_name)
VALUES ('SV02', 'Ha Bich Ngoc');

UPDATE students
SET total_debt = 5000000
WHERE student_id = 'SV02';

COMMIT;

-- B. Khá
-- C3
DELIMITER //
CREATE TRIGGER tg_log_grade_update
AFTER UPDATE ON grades
FOR EACH ROW
BEGIN
	INSERT INTO grade_log(student_id, old_score, new_score, change_date)
		VALUES(
			NEW.student_id,
            OLd.score,
            NEW.score,
            NOW()
        );
END // 
DELIMITER ;

-- C4
DELIMITER //

CREATE PROCEDURE sp_pay_tuition()
BEGIN
	DECLARE v_totalDebt DECIMAL(10,2);

	START TRANSACTION;

	UPDATE students
	SET total_debt = total_debt - 2000000
	WHERE student_id = 'SV01';

	SELECT total_debt INTO v_totalDebt
	FROM students
	WHERE student_id = 'SV01';

	IF v_totalDebt < 0 THEN
		ROLLBACK;
	ELSE
		COMMIT;
	END IF;
END //

DELIMITER ;

-- C5

DELIMITER //

CREATE TRIGGER tg_prevent_pass_update
BEFORE UPDATE ON grades
FOR EACH ROW
BEGIN
	IF OLD.score >= 4.0 THEN
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'Sinh viên đã qua môn, không được sửa điểm';
	END IF;
END //

DELIMITER ;

