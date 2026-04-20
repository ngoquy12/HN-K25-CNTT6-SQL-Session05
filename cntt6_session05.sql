CREATE DATABASE CNTT6_Session05;

USE CNTT6_Session05;

-- Tạo bảng Phòng Ban trước
CREATE TABLE departments (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL,
    location VARCHAR(100)
);

-- Tạo bảng Nhân Viên sau (có khóa ngoại tham chiếu đến departments)
CREATE TABLE employees (
    employee_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    salary DECIMAL(10, 2),
    status VARCHAR(20) DEFAULT 'active',
    department_id INT,
    CONSTRAINT fk_dept FOREIGN KEY (department_id) REFERENCES departments(department_id)
);

-- Thêm dữ liệu vào bảng departments
INSERT INTO departments (department_id, department_name, location) VALUES
(10, 'IT Development', 'Hanoi'),
(20, 'Human Resources', 'Da Nang'),
(30, 'Sales & Marketing', 'HCM City'),
(40, 'R&D', 'Hanoi');

-- Thêm dữ liệu vào bảng employees
INSERT INTO employees (full_name, salary, status, department_id) VALUES
('Nguyen Van A', 15000, 'active', 10),
('Tran Thi B', 25000, 'active', 10),
('Le Van C', 12000, 'inactive', 10),
('Pham Minh D', 30000, 'active', 20),
('Hoang Lan E', 18000, 'active', 30),
('Do Hung F', 45000, 'active', 10),
('Bui Bich G', 22000, 'active', 30),
('Dang Van H', 10000, 'inactive', 20);

-- Tính tổng lương của các nhân viên đang làm việc (active) theo từng phòng ban.
-- Chỉ lấy những phòng ban có tổng lương lớn hơn 35,000. Sắp xếp kết quả từ cao xuống thấp
-- và chỉ lấy 2 phòng ban đứng đầu.

SELECT department_id, salary
FROM employees
WHERE status = 'active'
GROUP BY department_id, salary
HAVING sum(salary) > 15000
ORDER BY salary DESC
LIMIT 2 OFFSET 4;

-- Toán tử AND. Ví dụ: Lấy ra danh sách các nhân viên ngừng hoạt động và có lương > 30000
SELECT * FROM employees
WHERE status = 'inactive' AND salary > 10000;

-- Toán tử OR. Ví dụ: Lấy ra danh sách các nhân viên ngừng hoạt động hoặc có lương > 30000
SELECT * FROM employees
WHERE status = 'inactive' OR salary > 30000;

-- Câu lệnh AS (Alias)
-- Lấy dữ liệu từ bảng employees và đặt tên là tiếng việt
select employee_id AS 'Mã nhân viên', full_name AS 'Họ và tên', salary AS 'Lương'
from employees;

select d.department_id, d.department_name from departments AS d;

-- Câu lệnh CASE
select e.employee_id,
	e.full_name,
    e.status,
    CASE
		e.status 
			WHEN 'active' THEN 'Đang hoạt động'
            WHEN 'inactive' THEN 'Ngừng hoạt động'
	END as 'Trạng thái tiếng việt'
from employees e;

-- Lấy ra thêm 1 cột 'Đánh giá', nếu lương của nhân viên > 35000 thì hiển thị là "Cao", 
-- ngược lại sẽ là "Trung Bình"

CREATE TABLE Orders (
    order_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NULL COMMENT 'Khóa ngoại liên kết bảng Users. Cho phép NULL đối với đơn ảo do hệ thống tự sinh.',
    total_amount DECIMAL(15, 2) NOT NULL COMMENT 'Tổng giá trị thanh toán của đơn hàng.',
    status VARCHAR(50) NOT NULL DEFAULT 'PENDING' COMMENT 'Trạng thái: PENDING, SUCCESS, CANCELLED, ...',
    note TEXT NULL COMMENT 'Ghi chú của khách hàng hoặc admin (VD: "giao gấp", "hàng dễ vỡ").',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Thời gian tạo đơn',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Thời gian cập nhật cuối'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


select 
	order_id,
    user_id,
    total_amount,
    status,
	note,
    -- Tạo cột ảo tên là Alert_Level
    CASE
		WHEN total_amount > 4000000 THEN 'Nguy hiểm'
        ELSE 'Binh thường'
	END AS Alert_Level
 from orders
where total_amount between 2000000 and  5000000 and 
status <> 'CANCELLED' and (note like '%gấp%' or user_id is null)
order by total_amount ASC
limit 20 offset 40;

-- Nếu ở client, cố tình truyền lên page = 0 hoặc page = -5
-- thì lúc này ở tầng backend cần phải gán mặc định page = 1
