CREATE TABLE attendance
(
    attendance_id SERIAL PRIMARY KEY,
    emp_id INT,
    attendance_date DATE,
    status TEXT
);

INSERT INTO attendance(emp_id, attendance_date, status)
VALUES
(101,'2026-07-01','Present'),
(101,'2026-07-02','Absent'),
(101,'2026-07-03','Late'),
(101,'2026-07-04','Absent'),

(102,'2026-07-01','Present'),
(102,'2026-07-02','Present'),
(102,'2026-07-03','Late'),
(102,'2026-07-04','Present'),

(103,'2026-07-01','Absent'),
(103,'2026-07-02','Absent'),
(103,'2026-07-03','Absent'),
(103,'2026-07-04','Present');

SELECT * FROM attendance;

CREATE OR REPLACE PROCEDURE count_absent()
LANGUAGE plpgsql
AS
$$
DECLARE
    rec RECORD;
BEGIN
    FOR rec IN
        SELECT emp_id,
               COUNT(*) AS absent_days
        FROM attendance
        WHERE status='Absent'
        GROUP BY emp_id
    LOOP
        RAISE NOTICE 'Employee ID : %', rec.emp_id;
        RAISE NOTICE 'Absent Days : %', rec.absent_days;
    END LOOP;
END;
$$;

CALL count_absent();

CREATE OR REPLACE FUNCTION update_attendance()
RETURNS VOID
LANGUAGE plpgsql
AS
$$
BEGIN
    UPDATE attendance
    SET status='Present'
    WHERE status='Late';

    RAISE NOTICE 'Attendance Updated Successfully';
END;
$$;

SELECT update_attendance();

SELECT * FROM attendance;

SELECT
    emp_id,
    COUNT(*) AS absent_days,
    CASE
        WHEN COUNT(*) <= 2 THEN 'Good'
        WHEN COUNT(*) BETWEEN 3 AND 5 THEN 'Average'
        ELSE 'Poor'
    END AS attendance_summary
FROM attendance
WHERE status='Absent'


GROUP BY emp_id;

CREATE TABLE books
(
    book_id SERIAL PRIMARY KEY,
    title TEXT,
    author TEXT,
    copies INT
);

INSERT INTO books(title,author,copies)
VALUES
('Java Programming','James Gosling',10),
('Python Basics','Guido Van Rossum',5),
('Database Systems','Navathe',2),
('Operating System','Galvin',0),
('Computer Networks','Tanenbaum',7);

SELECT * FROM books;

ALTER TABLE books
ADD COLUMN status TEXT;

SELECT * FROM books;

CREATE OR REPLACE FUNCTION issue_book
(
    p_bookid INT
)
RETURNS VOID
LANGUAGE plpgsql
AS
$$
BEGIN

UPDATE books

SET copies=copies-1

WHERE book_id=p_bookid

AND copies>0;

RAISE NOTICE 'Book Issued';

END;
$$;

SELECT issue_book(1);

SELECT * FROM books;

CREATE OR REPLACE PROCEDURE update_status()
LANGUAGE plpgsql
AS
$$
DECLARE

rec RECORD;

BEGIN

FOR rec IN

SELECT * FROM books

LOOP

IF rec.copies=0 THEN

UPDATE books

SET status='Out of Stock'

WHERE book_id=rec.book_id;

END IF;

END LOOP;

RAISE NOTICE 'Status Updated';

END;
$$;

CALL update_status();

SELECT * FROM books;

SELECT

book_id,

title,

copies,

CASE

WHEN copies>5 THEN 'Available'

WHEN copies BETWEEN 1 AND 5 THEN 'Limited'

ELSE 'Out of Stock'

END AS availability

FROM books;

CREATE OR REPLACE FUNCTION check_book
(
p_bookid INT
)

RETURNS TEXT

LANGUAGE plpgsql

AS

$$

DECLARE

bookcopies INT;

BEGIN

SELECT copies

INTO bookcopies

FROM books

WHERE book_id=p_bookid;

IF bookcopies>0 THEN

RETURN 'Available';

ELSE

RETURN 'Not Available';

END IF;

END;

$$;

SELECT check_book(1);

SELECT check_book(4);

