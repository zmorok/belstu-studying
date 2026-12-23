USE KMN;
GO

-- Создание и заполнение таблицы AUDITORIUM_TYPE
CREATE TABLE AUDITORIUM_TYPE (
    AUDITORIUM_TYPE CHAR(10) CONSTRAINT AUDITORIUM_TYPE_PK PRIMARY KEY,
    AUDITORIUM_TYPENAME VARCHAR(30)
);

INSERT INTO AUDITORIUM_TYPE (AUDITORIUM_TYPE, AUDITORIUM_TYPENAME) VALUES ('ЛК', 'Лекционная');
INSERT INTO AUDITORIUM_TYPE (AUDITORIUM_TYPE, AUDITORIUM_TYPENAME) VALUES ('ЛБ-К', 'Компьютерный класс');
INSERT INTO AUDITORIUM_TYPE (AUDITORIUM_TYPE, AUDITORIUM_TYPENAME) VALUES ('ЛК-К', 'Лекционная с уст. проектором');
INSERT INTO AUDITORIUM_TYPE (AUDITORIUM_TYPE, AUDITORIUM_TYPENAME) VALUES ('ЛБ-X', 'Химическая лаборатория');
INSERT INTO AUDITORIUM_TYPE (AUDITORIUM_TYPE, AUDITORIUM_TYPENAME) VALUES ('ЛБ-СК', 'Спец. компьютерный класс');

-- Создание и заполнение таблицы AUDITORIUM
CREATE TABLE AUDITORIUM (
    AUDITORIUM CHAR(20) CONSTRAINT AUDITORIUM_PK PRIMARY KEY,
    AUDITORIUM_TYPE CHAR(10) CONSTRAINT AUDITORIUM_AUDITORIUM_TYPE_FK FOREIGN KEY REFERENCES AUDITORIUM_TYPE(AUDITORIUM_TYPE),
    AUDITORIUM_CAPACITY INT CONSTRAINT AUDITORIUM_CAPACITY_CHECK DEFAULT 1 CHECK (AUDITORIUM_CAPACITY BETWEEN 1 AND 300), -- вместимость
    AUDITORIUM_NAME VARCHAR(50)
);

INSERT INTO AUDITORIUM (AUDITORIUM, AUDITORIUM_NAME, AUDITORIUM_TYPE, AUDITORIUM_CAPACITY) VALUES ('206-1', '206-1', 'ЛБ-К', 15);
INSERT INTO AUDITORIUM (AUDITORIUM, AUDITORIUM_NAME, AUDITORIUM_TYPE, AUDITORIUM_CAPACITY) VALUES ('301-1', '301-1', 'ЛБ-К', 15);
INSERT INTO AUDITORIUM (AUDITORIUM, AUDITORIUM_NAME, AUDITORIUM_TYPE, AUDITORIUM_CAPACITY) VALUES ('236-1', '236-1', 'ЛК', 60);
INSERT INTO AUDITORIUM (AUDITORIUM, AUDITORIUM_NAME, AUDITORIUM_TYPE, AUDITORIUM_CAPACITY) VALUES ('313-1', '313-1', 'ЛК-К', 60);
INSERT INTO AUDITORIUM (AUDITORIUM, AUDITORIUM_NAME, AUDITORIUM_TYPE, AUDITORIUM_CAPACITY) VALUES ('324-1', '324-1', 'ЛК-К', 50);
INSERT INTO AUDITORIUM (AUDITORIUM, AUDITORIUM_NAME, AUDITORIUM_TYPE, AUDITORIUM_CAPACITY) VALUES ('413-1', '413-1', 'ЛБ-К', 15);
INSERT INTO AUDITORIUM (AUDITORIUM, AUDITORIUM_NAME, AUDITORIUM_TYPE, AUDITORIUM_CAPACITY) VALUES ('423-1', '423-1', 'ЛБ-К', 90);
INSERT INTO AUDITORIUM (AUDITORIUM, AUDITORIUM_NAME, AUDITORIUM_TYPE, AUDITORIUM_CAPACITY) VALUES ('408-2', '408-2', 'ЛК', 90);

-- Создание и заполнение таблицы FACULTY
CREATE TABLE FACULTY (
    FACULTY CHAR(10) CONSTRAINT FACULTY_PK PRIMARY KEY,
    FACULTY_NAME VARCHAR(50) DEFAULT '???'
);

INSERT INTO FACULTY (FACULTY, FACULTY_NAME) VALUES ('ХТиТ', 'Химическая технология и техника');
INSERT INTO FACULTY (FACULTY, FACULTY_NAME) VALUES ('ЛХФ', 'Лесохозяйственный факультет');
INSERT INTO FACULTY (FACULTY, FACULTY_NAME) VALUES ('ИЭФ', 'Инженерно-экономический факультет');
INSERT INTO FACULTY (FACULTY, FACULTY_NAME) VALUES ('ТТЛП', 'Технология и техника лесной промышленности');
INSERT INTO FACULTY (FACULTY, FACULTY_NAME) VALUES ('ТОВ', 'Технология органических веществ');
INSERT INTO FACULTY (FACULTY, FACULTY_NAME) VALUES ('ИТ', 'Факультет информационных технологий');

-- Создание и заполнение таблицы PULPIT
CREATE TABLE PULPIT (
    PULPIT CHAR(20) CONSTRAINT PULPIT_PK PRIMARY KEY,
    PULPIT_NAME VARCHAR(100),
    FACULTY CHAR(10) CONSTRAINT PULPIT_FACULTY_FK FOREIGN KEY REFERENCES FACULTY(FACULTY)
);

INSERT INTO PULPIT (PULPIT, PULPIT_NAME, FACULTY) VALUES ('ИСиТ', 'Информационных систем и технологий', 'ИТ');
INSERT INTO PULPIT (PULPIT, PULPIT_NAME, FACULTY) VALUES ('ЛВ', 'Лесоводства', 'ЛХФ');
INSERT INTO PULPIT (PULPIT, PULPIT_NAME, FACULTY) VALUES ('ЛУ', 'Лесоустройства', 'ЛХФ');
INSERT INTO PULPIT (PULPIT, PULPIT_NAME, FACULTY) VALUES ('ЛЗиДВ', 'Лесозащиты и древесиноведения', 'ЛХФ');
INSERT INTO PULPIT (PULPIT, PULPIT_NAME, FACULTY) VALUES ('ЛКиП', 'Лесных культур и почвоведения', 'ЛХФ');
INSERT INTO PULPIT (PULPIT, PULPIT_NAME, FACULTY) VALUES ('ТиП', 'Туризма и природопользования', 'ЛХФ');
INSERT INTO PULPIT (PULPIT, PULPIT_NAME, FACULTY) VALUES ('ЛПиСПС', 'Ландшафтного проектирования и садово-паркового строительства', 'ЛХФ');
INSERT INTO PULPIT (PULPIT, PULPIT_NAME, FACULTY) VALUES ('ТЛ', 'Транспорта леса', 'ТТЛП');
INSERT INTO PULPIT (PULPIT, PULPIT_NAME, FACULTY) VALUES ('ЛМиЛЗ', 'Лесных машин и технологии лесозаготовок', 'ТТЛП');
INSERT INTO PULPIT (PULPIT, PULPIT_NAME, FACULTY) VALUES ('ТДП', 'Технологий деревообрабатывающих производств', 'ТТЛП');
INSERT INTO PULPIT (PULPIT, PULPIT_NAME, FACULTY) VALUES ('ТиДИД', 'Технологии и дизайна изделий из древесины', 'ТТЛП');
INSERT INTO PULPIT (PULPIT, PULPIT_NAME, FACULTY) VALUES ('ОХ', 'Органической химии', 'ТОВ');
INSERT INTO PULPIT (PULPIT, PULPIT_NAME, FACULTY) VALUES ('ХПД', 'Химической переработки древесины', 'ТОВ');
INSERT INTO PULPIT (PULPIT, PULPIT_NAME, FACULTY) VALUES ('ТНВиОХТ', 'Технологии неорганических веществ и общей химической технологии', 'ХТиТ');
INSERT INTO PULPIT (PULPIT, PULPIT_NAME, FACULTY) VALUES ('ПиАХП', 'Процессов и аппаратов химических производств', 'ХТиТ');
INSERT INTO PULPIT (PULPIT, PULPIT_NAME, FACULTY) VALUES ('ЭТиМ', 'Экономической теории и маркетинга', 'ИЭФ');
INSERT INTO PULPIT (PULPIT, PULPIT_NAME, FACULTY) VALUES ('МиЭП', 'Менеджмента и экономики природопользования', 'ИЭФ');
INSERT INTO PULPIT (PULPIT, PULPIT_NAME, FACULTY) VALUES ('СБУАиА', 'Статистики, бухгалтерского учета, анализа и аудита', 'ИЭФ');

-- Создание и заполнение таблицы TEACHER
CREATE TABLE TEACHER (
    TEACHER CHAR(10) CONSTRAINT TEACHER_PK PRIMARY KEY,
    TEACHER_NAME VARCHAR(100),
    GENDER CHAR(1) CHECK (GENDER IN ('м', 'ж')),
    PULPIT CHAR(20) CONSTRAINT TEACHER_PULPIT_FK FOREIGN KEY REFERENCES PULPIT(PULPIT)
);

INSERT INTO TEACHER (TEACHER, TEACHER_NAME, GENDER, PULPIT) VALUES ('СМЛВ', 'Смелов Владимир Владиславович', 'м', 'ИСиТ');

INSERT INTO TEACHER (TEACHER, TEACHER_NAME, GENDER, PULPIT) VALUES ('УРБ', 'Урбанович Павел Павлович', 'м', 'ИСиТ');
INSERT INTO TEACHER (TEACHER, TEACHER_NAME, GENDER, PULPIT) VALUES ('ГРН', 'Гурин Николай Иванович', 'м', 'ИСиТ');
INSERT INTO TEACHER (TEACHER, TEACHER_NAME, GENDER, PULPIT) VALUES ('ЖЛК', 'Жиляк Надежда Александровна', 'ж', 'ИСиТ');
INSERT INTO TEACHER (TEACHER, TEACHER_NAME, GENDER, PULPIT) VALUES ('МРЗ', 'Мороз Елена Станиславовна', 'ж', 'ИСиТ');


INSERT INTO TEACHER (TEACHER, TEACHER_NAME, GENDER, PULPIT) VALUES ('НВРВ', 'Неверов Александр Васильевич', 'м', 'МиЭП');
INSERT INTO TEACHER (TEACHER, TEACHER_NAME, GENDER, PULPIT) VALUES ('РВКЧ', 'Ровкач Андрей Иванович', 'м', 'ЛВ');
INSERT INTO TEACHER (TEACHER, TEACHER_NAME, GENDER, PULPIT) VALUES ('ДМДК', 'Демидко Марина Николаевна', 'ж', 'ЛПиСПС');
INSERT INTO TEACHER (TEACHER, TEACHER_NAME, GENDER, PULPIT) VALUES ('БРГ', 'Бурганская Татьяна Минаевна', 'ж', 'ЛПиСПС');
INSERT INTO TEACHER (TEACHER, TEACHER_NAME, GENDER, PULPIT) VALUES ('РЖК', 'Рожков Леонид Николаевич', 'м', 'ЛВ');
INSERT INTO TEACHER (TEACHER, TEACHER_NAME, GENDER, PULPIT) VALUES ('ЗВГЦВ', 'Звягинцев Вячеслав Борисович', 'м', 'ЛЗиДВ');
INSERT INTO TEACHER (TEACHER, TEACHER_NAME, GENDER, PULPIT) VALUES ('БЗБРДВ', 'Безбородов Владимир Степанович', 'м', 'ОХ');
INSERT INTO TEACHER (TEACHER, TEACHER_NAME, GENDER, PULPIT) VALUES ('НСКВЦ', 'Насковец Михаил Трофимович', 'м', 'ТЛ');

-- Создание и заполнение таблицы SUBJECT
CREATE TABLE SUBJECT (
    SUBJECT CHAR(10) CONSTRAINT SUBJECT_PK PRIMARY KEY,
    SUBJECT_NAME VARCHAR(100) UNIQUE,
    PULPIT CHAR(20) CONSTRAINT SUBJECT_PULPIT_FK FOREIGN KEY REFERENCES PULPIT(PULPIT)
);

INSERT INTO SUBJECT (SUBJECT, SUBJECT_NAME, PULPIT) VALUES ('СУБД', 'Системы управления базами данных', 'ИСиТ');
INSERT INTO SUBJECT (SUBJECT, SUBJECT_NAME, PULPIT) VALUES ('БД', 'Базы данных', 'ИСиТ');
INSERT INTO SUBJECT (SUBJECT, SUBJECT_NAME, PULPIT) VALUES ('ИНФ', 'Информационные технологии', 'ИСиТ');
INSERT INTO SUBJECT (SUBJECT, SUBJECT_NAME, PULPIT) VALUES ('ОАиП', 'Основы алгоритмизации и программирования', 'ИСиТ');
INSERT INTO SUBJECT (SUBJECT, SUBJECT_NAME, PULPIT) VALUES ('ПЗ', 'Представление знаний в компьютерных системах', 'ИСиТ');
INSERT INTO SUBJECT (SUBJECT, SUBJECT_NAME, PULPIT) VALUES ('ПСП', 'Программирование сетевых приложений', 'ИСиТ');
INSERT INTO SUBJECT (SUBJECT, SUBJECT_NAME, PULPIT) VALUES ('МСОИ', 'Моделирование систем обработки информации', 'ИСиТ');
INSERT INTO SUBJECT (SUBJECT, SUBJECT_NAME, PULPIT) VALUES ('ПИС', 'Проектирование информационных систем', 'ИСиТ');
INSERT INTO SUBJECT (SUBJECT, SUBJECT_NAME, PULPIT) VALUES ('КГ', 'Компьютерная геометрия', 'ИСиТ');

INSERT INTO SUBJECT (SUBJECT, SUBJECT_NAME, PULPIT) VALUES ('КМС', 'Компьютерные мультимедийные системы', 'ИСиТ');

INSERT INTO SUBJECT (SUBJECT, SUBJECT_NAME, PULPIT) VALUES ('ДМ', 'Дискретная математика', 'ИСиТ');
INSERT INTO SUBJECT (SUBJECT, SUBJECT_NAME, PULPIT) VALUES ('МП', 'Математическое программирование', 'ИСиТ');
INSERT INTO SUBJECT (SUBJECT, SUBJECT_NAME, PULPIT) VALUES ('ЛЭВМ', 'Логические основы ЭВМ', 'ИСиТ');
INSERT INTO SUBJECT (SUBJECT, SUBJECT_NAME, PULPIT) VALUES ('ООП', 'Объектно-ориентированное программирование', 'ИСиТ');
INSERT INTO SUBJECT (SUBJECT, SUBJECT_NAME, PULPIT) VALUES ('ЭП', 'Экономика природопользования', 'МиЭП');
INSERT INTO SUBJECT (SUBJECT, SUBJECT_NAME, PULPIT) VALUES ('ЭТ', 'Экономическая теория', 'ЭТиМ');

INSERT INTO SUBJECT (SUBJECT, SUBJECT_NAME, PULPIT) VALUES ('ОСПиЛПХ', 'Основы садово-паркового и лесопаркового хозяйства', 'ЛПиСПС');
INSERT INTO SUBJECT (SUBJECT, SUBJECT_NAME, PULPIT) VALUES ('ИГ', 'Инженерная геодезия', 'ЛУ');
INSERT INTO SUBJECT (SUBJECT, SUBJECT_NAME, PULPIT) VALUES ('ЛВ', 'Лесоводство', 'ЛЗиДВ');
INSERT INTO SUBJECT (SUBJECT, SUBJECT_NAME, PULPIT) VALUES ('ОХ', 'Органическая химия', 'ОХ');

INSERT INTO SUBJECT (SUBJECT, SUBJECT_NAME, PULPIT) VALUES ('ВТЛ', 'Водный транспорт леса', 'ТЛ');
INSERT INTO SUBJECT (SUBJECT, SUBJECT_NAME, PULPIT) VALUES ('ТиОЛ', 'Технология и оборудование лесозаготовок', 'ЛМиЛЗ');
INSERT INTO SUBJECT (SUBJECT, SUBJECT_NAME, PULPIT) VALUES ('ТОПИ', 'Технология обогащения полезных ископаемых', 'ТНВиОХТ');