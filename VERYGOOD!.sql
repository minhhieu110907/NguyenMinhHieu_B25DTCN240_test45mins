CREATE DATABASE StudentDB;
USE StudentDB;

-- 1. Bảng Khoa
CREATE TABLE Department (
    DeptID VARCHAR(5) PRIMARY KEY,
    DeptName VARCHAR(50) NOT NULL
);

-- 2. Bảng SinhVien
CREATE TABLE Student (
    StudentID VARCHAR(6) PRIMARY KEY,
    FullName VARCHAR(50),
    Gender VARCHAR(10),
    BirthDate DATE,
    DeptID VARCHAR(5),
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

-- 3. Bảng MonHoc
CREATE TABLE Course (
    CourseID VARCHAR(6) PRIMARY KEY,
    CourseName VARCHAR(50),
    Credits INT
);

-- 4. Bảng DangKy
CREATE TABLE Enrollment (
    StudentID VARCHAR(6),
    CourseID VARCHAR(6),
    Score DECIMAL(4,2), 
    PRIMARY KEY (StudentID, CourseID),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);

-- Chèn dữ liệu mẫu
INSERT INTO Department VALUES
('IT','Information Technology'),
('BA','Business Administration'),
('ACC','Accounting');

INSERT INTO Student VALUES
('S00001','Nguyen An','Male','2003-05-10','IT'),
('S00002','Tran Binh','Male','2003-06-15','IT'),
('S00003','Le Hoa','Female','2003-08-20','BA'),
('S00004','Pham Minh','Male','2002-12-12','ACC'),
('S00005','Vo Lan','Female','2003-03-01','IT'),
('S00006','Do Hung','Male','2002-11-11','BA'),
('S00007','Nguyen Mai','Female','2003-07-07','ACC'),
('S00008','Tran Phuc','Male','2003-09-09','IT');


INSERT INTO Enrollment VALUES
('S00001', '1', 98),
('S00005', '2', 96),
('S00003', '2', 92),
('S00002', '1', 72),
('S00006', '3', 78),
('S00004', '4', 76),
('S00007', '3', 70),
('S00008', '2', 84);

INSERT INTO Course VALUES
('1', 'Môn A', 3),
('2', 'Môn B', 4),
('3', 'Môn C', 5),
('4', 'Môn D', 2);


-- Tạo View ViewStudentBasic hiển thị: StudentID, FullName, và DeptName. Sau đó viết lệnh truy vấn toàn bộ dữ liệu từ View này.
CREATE VIEW ViewStudentBasic AS 
SELECT s.StudentID, s.FullName, d.DeptName
FROM Student s
JOIN Department d ON s.DeptID = d.DeptID;

SELECT * FROM ViewStudentBasic;

-- Tạo một Regular Index tên là idxFullName cho cột FullName của bảng Student.
CREATE INDEX idxFullName ON Student(FullName);

-- Viết Stored Procedure GetStudentsIT (không có tham số).
DELIMITER //
CREATE PROCEDURE GetStudentsIT ()
BEGIN 
	SELECT s.*, d.DeptName
    FROM Student s
    JOIN Department d ON s.DeptID = d.DeptID
    WHERE d.DeptName = 'Information Technology';
END //
DELIMITER ;

CALL GetStudentsIT ();

-- Tạo View ViewStudentCountByDept hiển thị: DeptName, TotalStudents (số lượng sinh viên của mỗi khoa).
CREATE VIEW ViewStudentCountByDept AS 
SELECT d.DeptName, COUNT(s.StudentID) AS TotalStudents
FROM Student s
JOIN Department d ON s.DeptID = d.DeptID
GROUP BY d.DeptID;

-- LẤY KHOA NHIỀU SINH VIÊN NHẤT
SELECT v.DeptName, v.TotalStudents 
FROM ViewStudentCountByDept v 
ORDER BY v.TotalStudents DESC
LIMIT 1;


/* 
●	Viết Stored Procedure GetTopScoreStudent với tham số: IN varCourseID VARCHAR(6).
●	Chức năng: Hiển thị sinh viên có điểm cao nhất trong môn học được truyền vào.
●	b) Gọi thủ tục trên để tìm sinh viên có điểm cao nhất môn "Database Systems" (C00001).
*/

DELIMITER //
CREATE PROCEDURE GetTopScoreStudent (IN varCourseID VARCHAR(6))
BEGIN 
	SELECT s.*, e.score
    FROM Enrollment e
    JOIN Student s ON s.StudentID = e.StudentID
    WHERE e.score = (
		SELECT MAX(Score)
        FROM Enrollment
        WHERE CourseID = varCourseID
    );
    
END //
DELIMITER ;

CALL GetTopScoreStudent (C00001);






CREATE VIEW ViewITEnrollmentDB AS
SELECT s.*, d.DeptName
    FROM Student s
    JOIN Department d ON s.DeptID = d.DeptID
    JOIN Enrollment e ON e.StudentID = s.StudentID
    WHERE d.DeptName = 'Information Technology' AND e.CourseID = 'C00001';

DELIMITER //
CREATE PROCEDURE UpdateScoreITDB (IN varStudentID VARCHAR(6), INOUT inoutNewScore DECIMAL(4,2))
BEGIN
	IF inoutNewScore > 10 THEN 
		SET inoutNewScore = 10
	END IF;
END //
DELIMITER ;
