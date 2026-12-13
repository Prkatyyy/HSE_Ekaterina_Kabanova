USE hse_university;


SELECT * FROM student_groups;
SELECT * FROM subjects;
SELECT * FROM teachers;
SELECT * FROM students;
SELECT * FROM grades;
SELECT * FROM course_enrollments ORDER BY id;

-- Запрос 1: Список студентов, записанных на предмет (например, высшая математика)
SELECT DISTINCT
    s.last_name,
    s.first_name,
    s.middle_name,
    sub.name AS subject_name,
    ce.academic_year,
    ce.semester
FROM students s
JOIN course_enrollments ce ON s.id = ce.student_id
JOIN subjects sub ON ce.subject_id = sub.id
WHERE sub.name = 'Высшая математика'
ORDER BY s.last_name;

-- Запрос 2: Список предметов преподавателя
SELECT DISTINCT
    t.last_name,
    t.first_name,
    t.middle_name,
    sub.name AS subject_name,
    ce.academic_year,
    ce.semester
FROM teachers t
JOIN course_enrollments ce ON t.id = ce.teacher_id
JOIN subjects sub ON ce.subject_id = sub.id
WHERE t.last_name = 'Петров' AND t.first_name = 'Иван'
ORDER BY sub.name, ce.academic_year ASC, ce.semester ASC;

-- Запрос 3: Средний балл студента по всем предметам
SELECT
    s.last_name,
    s.first_name,
    ROUND(AVG(g.grade), 2) AS average_grade
FROM grades g
JOIN students s ON g.student_id = s.id
WHERE s.last_name = 'Смирнова' AND s.first_name = 'Анна'
GROUP BY s.id, s.last_name, s.first_name;

-- Запрос 4: Рейтинг преподавателей по средней оценке студентов
SELECT
    t.last_name,
    t.first_name,
    t.middle_name,
    ROUND(AVG(g.grade), 2) AS average_students_grade
FROM teachers t
JOIN grades g ON t.id = g.teacher_id
GROUP BY t.id, t.last_name, t.first_name, t.middle_name
ORDER BY average_students_grade DESC;

-- Запрос 5: Список преподавателей, которые преподавали более 3 предметов за последний год ;
SELECT
    t.last_name,
    t.first_name,
    t.middle_name,
    COUNT(DISTINCT ce.subject_id) AS subjects_count
FROM teachers t
JOIN course_enrollments ce ON t.id = ce.teacher_id
WHERE academic_year = '2023-2024'
GROUP BY t.id, t.last_name, t.first_name, t.middle_name
HAVING COUNT(DISTINCT ce.subject_id) > 3
ORDER BY subjects_count DESC;

-- Запрос 6: Список студентов, которые имеют средний балл выше 4 по математическим предметам, но ниже 3 по гуманитарным
SELECT
    s.last_name,
    s.first_name,
    math.avg_math,
    hum.avg_humanities
FROM students s
-- Подзапрос 1: средний балл по математике для каждого студента
JOIN (
    SELECT student_id, ROUND(AVG(g.grade), 2) AS avg_math
    FROM grades g
    JOIN subjects sub ON g.subject_id = sub.id
    WHERE sub.category = 'Math'
    GROUP BY student_id
) math ON s.id = math.student_id
-- Подзапрос 2: средний балл по гуманитарным для каждого студента
JOIN (
    SELECT student_id, ROUND(AVG(g.grade), 2) AS avg_humanities
    FROM grades g
    JOIN subjects sub ON g.subject_id = sub.id
    WHERE sub.category = 'Humanities'
    GROUP BY student_id
) hum ON s.id = hum.student_id
-- Фильтр по условиям задания
WHERE math.avg_math > 4 AND hum.avg_humanities < 3;

-- Запрос 7: Определить предметы, по которым больше всего двоек в текущем семестре
SELECT
    sub.name,
    COUNT(g.grade) AS amount_of_two
FROM subjects sub
JOIN grades g ON sub.id = g.subject_id
WHERE grade = 2
    AND g.academic_year = '2023-2024'
    AND g.semester = 2
GROUP BY sub.id, sub.name
ORDER BY amount_of_two DESC;

-- Запрос 8: Выводить студентов, которые получили высший балл по всем своим экзаменам, и преподавателей, которые вели эти предметы;
SELECT DISTINCT
    s.last_name AS student_last_name,
    s.first_name AS student_first_name,
    t.last_name AS teacher_last_name,
    t.first_name AS teacher_first_name,
    sub.name AS subject_name
FROM grades g
JOIN students s ON s.id = g.student_id
JOIN teachers t ON t.id = g.teacher_id
JOIN subjects sub ON g.subject_id = sub.id
WHERE s.id IN (
    -- Подзапрос: находим студентов, у которых все оценки = 5
    SELECT student_id
    FROM grades
    GROUP BY student_id
    HAVING MIN(grade) = 5
);

-- Запрос 9: Просматривать изменение среднего балла студента по годам обучения;
SELECT
    s.last_name,
    s.first_name,
    g.academic_year,
    ROUND(AVG(g.grade), 2) AS avg_grade
FROM grades g
JOIN students s ON g.student_id = s.id
WHERE s.last_name = 'Смирнова' AND s.first_name = 'Анна'
GROUP BY s.id, s.last_name, s.first_name, g.academic_year
ORDER BY s.id, g.academic_year;

-- Запрос 10: Определить группы, в которых средний балл выше, чем в других, по аналогичным предметам, чтобы выявить лучшие методики преподавания или особенности состава группы.
SELECT DISTINCT
    sg.name,
    ROUND(AVG(g.grade), 2) AS avg_group_grade,
    sub.name as subject_name
FROM students s
JOIN grades g ON g.student_id = s.id
JOIN subjects sub ON g.subject_id = sub.id
JOIN student_groups sg ON s.group_id = sg.id
GROUP BY sg.id, sg.name, sub.id, sub.name
ORDER BY subject_name, avg_group_grade DESC;

-- Вставка данных о новом студенте
INSERT INTO students (last_name, first_name, middle_name, birth_date, email, phone, group_id) VALUES
    ('Василькова',    'Лариса',  'Евгеньевна',  '2003-07-12', 'vasilkova@hse.ru',    '+7-901-134-41-199', 1);

INSERT INTO grades (student_id, teacher_id, subject_id, grade, grade_date, academic_year, semester) VALUES
    (8, 1, 1, 5, '2026-09-15', '2026-2027', 1),
    (8, 2, 4, 4, '2026-11-20', '2026-2027', 1),
    (8, 1, 1, 5, '2026-09-15', '2026-2027', 1),
    (8, 2, 4, 3, '2026-11-20', '2026-2027', 1),
    (8, 1, 1, 4, '2026-09-15', '2026-2027', 1),
    (8, 3, 7, 5, '2026-12-05', '2026-2027', 1);

SELECT * FROM students;
SELECT * FROM grades;

INSERT IGNORE INTO course_enrollments (student_id, subject_id, teacher_id, academic_year, semester)
SELECT DISTINCT student_id, subject_id, teacher_id, academic_year, semester
FROM grades
WHERE student_id = 8;

SELECT * FROM course_enrollments ORDER BY id;

-- Обновление контактной информации преподавателя
SELECT * FROM teachers;

-- Обновление по id (Выбрана транзакция, чтобы можно было откатить)
START TRANSACTION;

UPDATE teachers
SET email = 'petrov_new@hse.ru',
    phone = '+7-900-999-99-99'
WHERE id = 1;

SELECT * FROM teachers WHERE id = 1;

COMMIT;

ROLLBACK;

-- Обновление по ФИО
START TRANSACTION;

UPDATE teachers
SET email = 'petrov_new@hse.ru',
    phone = '+7-900-999-99-99'
WHERE last_name = 'Петров' AND first_name = 'Иван' AND middle_name = 'Сергеевич';

SELECT * FROM teachers WHERE last_name = 'Петров' AND first_name = 'Иван' AND middle_name = 'Сергеевич';

COMMIT;

ROLLBACK;

-- Удаление записи о предмете, который больше не преподают в учебном заведении
SELECT * FROM subjects

DELETE FROM subjects WHERE id = 5;

-- Проверка: предмет удалён, а все оценки по нему удалились автоматически
SELECT * FROM grades WHERE subject_id = 5; 

-- Вставка новой записи об оценке, выставленной студенту по определённому предмету, с указанием даты, преподавателя и полученной оценки

INSERT INTO grades (student_id, teacher_id, subject_id, grade, grade_date, academic_year, semester)
VALUES (1, 1, 1, 5, '2026-12-12', '2026-2027', 1);

-- Проверка
SELECT * FROM grades WHERE student_id = 1 AND subject_id = 1 ORDER BY grade_date DESC LIMIT 1;