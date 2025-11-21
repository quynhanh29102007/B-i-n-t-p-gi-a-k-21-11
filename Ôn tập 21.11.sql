create database training_management;
use training_management;

create table course (
course_id VARCHAR(10) primary key,
course_name VARCHAR(100),
category VARCHAR(100),
start_date DATE,
end_date DATE, 
fee DECIMAL
);
create table student (
student_id VARCHAR(10) primary key, 
student_full_name VARCHAR(150) not null,
student_email VARCHAR(255) unique,
student_phone VARCHAR(15) unique,
student_dob DATETIME,
gender ENUM('male', 'female', 'other')
);
create table enrollment (
enrollment_id INT auto_increment primary key,
student_id VARCHAR(10) not null,                   
course_id VARCHAR(10) not null, 
enroll_date date,
enrollment_status ENUM('confirmed', 'cancelled', 'pending'),
slot_count INT not null default(1),
foreign key (student_id) references student(student_id),
foreign key (course_id) references course(course_id)
);
create table payment (
payment_id int auto_increment primary key,
enrollment_id int not null,    -- Đơn đăng ký đã được thanh toán
payment_method ENUM('credit card', 'bank transfer', 'cash'), 
payment_amount DECIMAL,
payment_date date, 
payment_status ENUM('success', 'failed', 'pending'),
foreign key (enrollment_id) references enrollment(enrollment_id)
);
insert into course 
values ('C001', 'Web Development', 'Programming', '2025-07-01', '2025-08-01', 120.0),
('C002', 'Data Analysis', 'Data Science', '2025-07-10', '2025-08-15', 150.0),
('C003', 'Basic Photoshop', 'Design', '2025-07-05', '2025-07-30', 90.0),
('C004', 'Intro to Marketing', 'Marketing', '2025-07-12', '2025-08-20', 110.0),
('C005', 'Ecommer', 'Data Analysis', '2025-07-19', '2025-08-26', '200.0');
insert into student 
values ('S0001', 'Le Hoang Nam', 'nam.le@example.com', '0901001001', '1995-01-01', 'male'),
('S0002', 'Nguyen Minh Chau', 'chau.nguyen@example.com', '0902002002', '1996-02-02', 'female'),
('S0003', 'Pham Bao Anh', 'bao.pham@example.com', '0903003003', '1997-03-03', 'male'),
('S0004', 'Tran Kim Lien', 'lien.tran@example.com', '0904004004', '1998-04-04', 'female'),
('S0005', 'Hoang Tien Dat', 'dat.hoang@example.com', '0905005005', '1999-05-05', 'male'); 
insert into enrollment
values (1, 'S0001', 'C001', '2025-06-01', 'confirmed', 1),
(2, 'S0002', 'C002', '2025-06-02', 'pending', 2),
(3, 'S0003', 'C003', '2025-06-03', 'cancelled', 3),
(4, 'S0004', 'C004', '2025-06-04', 'confirmed', 1),
(5, 'S0005', 'C001', '2025-06-05', 'pending', 2);
insert into payment
values (1, 1, 'credit card', 120.0, '2025-06-01', 'success'),
(2, 2, 'bank transfer', 150.0,'2025-06-02', 'failed'),
(3, 3, 'cash', 90.0, '2025-06-03', 'pending'),
(4, 4, 'credit card', 110.0, '2025-06-04', 'success'),
(5, 5, 'cash', 200.0, '2025-06-05', 'pending');
-- 1. Cập nhật trạng thái 
set sql_safe_updates = 0;
update payment 
set payment_status = 'success' 
where payment_amount>0
and payment_method = 'credit card';

update payment 
set payment_status = 'pending'
where payment_method = 'bank transfer' 
and payment_amount<100;

update payment
set payment_status = 'success'
where payment_date<current_date; 

-- 2. Xóa các bản ghi trong bảng payment 
delete from payment 
where payment_status = 'pending' 
and payment_method = 'cash';

-- 3. Truy vấn dữ liệu  
select student_id, student_full_name, student_email, student_dob, gender
from student 
order by student_full_name ASC
limit 5;

select course_id, course_name, category
from course
order by fee DESC;

select s.student_id, s.student_full_name, e.course_id, e.enrollment_status
from student s
join enrollment e on e.student_id = s.student_id
where enrollment_status = 'Cancelled';

select e.course_id, e.student_id, c.course_name, e.slot_count
from enrollment e
join course c on e.course_id = c.course_id
where e.enrollment_status = 'confirmed' 
order by e.slot_count DESC; 

select e.course_id, s.student_full_name, c.course_name, e.slot_count
from enrollment e
join student s on e.student_id = s.student_id
join course c on e.course_id = c.course_id
where e.slot_count between 2 and 3
order by s.student_full_name;

select e.student_id, s.student_full_name, e.slot_count, p.payment_method
from student s
join enrollment e on s.student_id = e.student_id
join payment p on e.enrollment_id = p.enrollment_id
where e.slot_count>=2 
and p.payment_method = 'pending';

select s.student_id, s.student_full_name, p.payment_amount, p.payment_status
from student s
join enrollment e on s.student_id = e.student_id
join payment p on e.enrollment_id = p.enrollment_id
where p.payment_status = 'success';

select s.student_id, s.student_full_name, e.slot_count, e.enrollment_status
from student s
join enrollment e on s.student_id = e.student_id
where e.slot_count>1
order by e.slot_count DESC
limit 5;

select course_id, COUNT(*) AS total_enrollment
from enrollment
group by course_id
limit 1;

select s.student_id, s.student_full_name, s.student_dob, p.payment_status
from student s
join enrollment e on s.student_id = e.student_id
join payment p on e.enrollment_id = p.enrollment_id
where year(s.student_dob)<2000
and p.payment_status = 'success';