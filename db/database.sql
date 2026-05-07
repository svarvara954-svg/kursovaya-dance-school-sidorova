CREATE DATABASE DanceSchoolDB
USE DanceSchoolDB

CREATE TABLE AuthorizationData (
    idAuthorizationData INT NOT NULL PRIMARY KEY IDENTITY(1,1),
    Login NVARCHAR(30) NOT NULL UNIQUE,
    Password NVARCHAR(30) NOT NULL
);

CREATE TABLE Status (
    idStatus INT NOT NULL PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(30) NOT NULL
);

CREATE TABLE Type (
    idType INT NOT NULL PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(30) NOT NULL
);

CREATE TABLE EventStatus (
    idEventStatus INT NOT NULL PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(50) NOT NULL
);

CREATE TABLE Category (
    idCategory INT NOT NULL PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(50) NOT NULL
);

CREATE TABLE Direction (
    idDirection INT NOT NULL PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(50) NOT NULL
);

CREATE TABLE AttendanceStatus (
    idAttendanceStatus INT NOT NULL PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(50) NOT NULL
);

CREATE TABLE Result (
    idResult INT NOT NULL PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(40) NOT NULL
);

CREATE TABLE Coach (
    idCoach INT NOT NULL PRIMARY KEY IDENTITY(1,1),
    idStatus INT NOT NULL,
    idDirection INT NOT NULL,
    idAuthorizationData INT NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    FirstName NVARCHAR(50) NOT NULL,
    MiddleName NVARCHAR(50) NULL,
    Phone NVARCHAR(20) NULL,
    Email NVARCHAR(100) NULL,
    HireDate DATE NOT NULL,
    Salary DECIMAL(10, 2) NULL,
    CONSTRAINT FK_Coach_Status FOREIGN KEY (idStatus) REFERENCES Status(idStatus),
    CONSTRAINT FK_Coach_Direction FOREIGN KEY (idDirection) REFERENCES Direction(idDirection),
    CONSTRAINT FK_Coach_AuthorizationData FOREIGN KEY (idAuthorizationData) REFERENCES AuthorizationData(idAuthorizationData)
);

CREATE TABLE [Group] (
    idGroup INT NOT NULL PRIMARY KEY IDENTITY(1,1),
    idCategory INT NOT NULL,
    idCoach INT NOT NULL,
    Name NVARCHAR(100) NOT NULL,
    CONSTRAINT FK_Group_Category FOREIGN KEY (idCategory) REFERENCES Category(idCategory),
    CONSTRAINT FK_Group_Coach FOREIGN KEY (idCoach) REFERENCES Coach(idCoach)
);

CREATE TABLE Student (
    idStudent INT NOT NULL PRIMARY KEY IDENTITY(1,1),
    idGroup INT NULL,
    LastName NVARCHAR(50) NOT NULL,
    FirstName NVARCHAR(50) NOT NULL,
    MiddleName NVARCHAR(50) NULL,
    BirthDate DATE NOT NULL,
    Phone NVARCHAR(20) NULL,
    Email NVARCHAR(100) NULL,
    EnrollmentDate DATE NOT NULL,
    SkillLevel NVARCHAR(100) NULL,
    ParentName NVARCHAR(150) NULL,
    ParentPhone NVARCHAR(20) NULL,
    CONSTRAINT FK_Student_Group FOREIGN KEY (idGroup) REFERENCES [Group](idGroup)
);

CREATE TABLE Schedule (
    idSchedule INT NOT NULL PRIMARY KEY IDENTITY(1,1),
    idStudent INT NOT NULL,
    ScheduleDate DATE NOT NULL,     
    StartTime TIME NOT NULL,         
    EndTime TIME NOT NULL,           
    Address NVARCHAR(200) NOT NULL,
    CONSTRAINT FK_Schedule_Student FOREIGN KEY (idStudent) REFERENCES Student(idStudent),
    CONSTRAINT CHK_StartTime_Valid CHECK (StartTime >= '08:00' AND StartTime <= '20:00'),
    CONSTRAINT CHK_EndTime_Valid CHECK (EndTime >= '08:00' AND EndTime <= '20:00'),
    CONSTRAINT CHK_TimeRange CHECK (StartTime < EndTime),
    CONSTRAINT CHK_MaxDuration CHECK (DATEDIFF(HOUR, StartTime, EndTime) <= 10)
);

CREATE TABLE Attendance (
    idAttendance INT NOT NULL PRIMARY KEY IDENTITY(1,1),
    idStudent INT NOT NULL,
    idSchedule INT NOT NULL,
    idAttendanceStatus INT NOT NULL,
    AttendanceDate DATE NOT NULL,
    CONSTRAINT FK_Attendance_Student FOREIGN KEY (idStudent) REFERENCES Student(idStudent),
    CONSTRAINT FK_Attendance_Schedule FOREIGN KEY (idSchedule) REFERENCES Schedule(idSchedule),
    CONSTRAINT FK_Attendance_AttendanceStatus FOREIGN KEY (idAttendanceStatus) REFERENCES AttendanceStatus(idAttendanceStatus),
    CONSTRAINT UQ_Attendance_Student_Date UNIQUE (idStudent, AttendanceDate)
);

CREATE TABLE Events (
    idEvent INT NOT NULL PRIMARY KEY IDENTITY(1,1),
    idCoach INT NOT NULL,
    idEventStatus INT NOT NULL,
    idType INT NOT NULL,
    Name NVARCHAR(100) NOT NULL,
    EventDate DATETIME NOT NULL,
    Location NVARCHAR(100) NOT NULL,
    CONSTRAINT FK_Events_Coach FOREIGN KEY (idCoach) REFERENCES Coach(idCoach),
    CONSTRAINT FK_Events_EventStatus FOREIGN KEY (idEventStatus) REFERENCES EventStatus(idEventStatus),
    CONSTRAINT FK_Events_Type FOREIGN KEY (idType) REFERENCES Type(idType),
    CONSTRAINT CHK_EventTime CHECK (DATEPART(HOUR, EventDate) >= 8 AND DATEPART(HOUR, EventDate) <= 20)
);

CREATE TABLE Participation (
    idParticipation INT NOT NULL PRIMARY KEY IDENTITY(1,1),
    idEvent INT NOT NULL,
    idStudent INT NOT NULL,
    idResult INT NULL,
    ParticipationDateTime DATETIME NOT NULL,
    idGroup INT NULL,
    CONSTRAINT FK_Participation_Events FOREIGN KEY (idEvent) REFERENCES Events(idEvent),
    CONSTRAINT FK_Participation_Student FOREIGN KEY (idStudent) REFERENCES Student(idStudent),
    CONSTRAINT FK_Participation_Result FOREIGN KEY (idResult) REFERENCES Result(idResult),
    CONSTRAINT FK_Participation_Group FOREIGN KEY (idGroup) REFERENCES [Group](idGroup)
);

CREATE TABLE Notes (
    idNote INT NOT NULL PRIMARY KEY IDENTITY(1,1),
    idCoach INT NOT NULL,
    idCategory INT NOT NULL,
    NoteText NVARCHAR(MAX) NOT NULL,
    CreatedDate DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Notes_Coach FOREIGN KEY (idCoach) REFERENCES Coach(idCoach),
    CONSTRAINT FK_Notes_Category FOREIGN KEY (idCategory) REFERENCES Category(idCategory)
);

CREATE INDEX IX_Schedule_Date ON Schedule(ScheduleDate);
CREATE INDEX IX_Attendance_Date ON Attendance(AttendanceDate);
CREATE INDEX IX_Events_Date ON Events(EventDate);

INSERT INTO Status (Name) VALUES ('Работает'), ('В отпуске'), ('Уволен');
INSERT INTO EventStatus (Name) VALUES ('Планируется'), ('Идет регистрация'), ('Проведено'), ('Отменено');
INSERT INTO Direction (Name) VALUES ('Современные танцы'), ('Бальные танцы'), ('Народные танцы'), ('Хип-хоп'), ('Джаз-модерн');
INSERT INTO AttendanceStatus (Name) VALUES ('Присутствовал'), ('Опоздал'), ('Отсутствовал по уважительной'), ('Отсутствовал без уважительной');

INSERT INTO Category (Name) VALUES 
('Дети 4-6 лет'),
('Дети 7-9 лет'),
('Дети 10-12 лет'),
('Подростки 13-15 лет'),
('Юниоры 16-18 лет');

INSERT INTO Result (Name) VALUES 
('Гран-При'),
('1 место'),
('2 место'),
('3 место'),
('Участие'),
('Без результата');

INSERT INTO Type (Name) VALUES 
('Конкурс'),
('Фестиваль'),
('Отчетный концерт'),
('Мастер-класс'),
('Открытый урок'),
('Соревнование'),
('Творческая встреча');

INSERT INTO AuthorizationData (Login, Password) VALUES 
('ivanov', '123'),
('petrova', '123'),
('sidorov', '123'),
('kozlov', '123'),
('morozova', '123');

INSERT INTO Coach (idStatus, idDirection, idAuthorizationData, LastName, FirstName, MiddleName, Phone, Email, HireDate, Salary) VALUES 
(1, 1, 1, 'Иванов', 'Алексей', 'Владимирович', '+7-999-111-11-11', 'ivanov@dance.ru', '2020-09-01', 55000),
(1, 2, 2, 'Петрова', 'Екатерина', 'Сергеевна', '+7-999-222-22-22', 'petrova@dance.ru', '2021-01-15', 60000),
(1, 3, 3, 'Сидоров', 'Дмитрий', 'Андреевич', '+7-999-333-33-33', 'sidorov@dance.ru', '2019-08-20', 52000),
(1, 4, 4, 'Козлова', 'Анна', 'Игоревна', '+7-999-444-44-44', 'kozlov@dance.ru', '2022-03-10', 48000),
(1, 5, 5, 'Морозова', 'Татьяна', 'Владимировна', '+7-999-555-55-55', 'morozova@dance.ru', '2020-11-01', 58000);

INSERT INTO [Group] (idCategory, idCoach, Name) VALUES 
(1, 1, 'Современные танцы - Малыши'),
(1, 2, 'Бальные танцы - Начинающие'),
(2, 3, 'Народные танцы - Детская'),
(2, 4, 'Хип-хоп - Kids'),
(3, 5, 'Джаз-модерн - Юниоры'),
(3, 1, 'Современные танцы - Средняя'),
(4, 2, 'Бальные танцы - Продвинутые'),
(4, 3, 'Народные танцы - Юношеская'),
(5, 4, 'Хип-хоп - Team'),
(5, 5, 'Джаз-модерн - Старшая'),
(3, 1, 'Street Dance - Микс'),
(4, 2, 'Латина - Дуэты');

INSERT INTO Student (idGroup, LastName, FirstName, MiddleName, BirthDate, Phone, Email, EnrollmentDate, SkillLevel, ParentName, ParentPhone) VALUES 
(1, 'Алексеева', 'София', 'Дмитриевна', '2019-05-12', '+7-916-111-11-11', 'alekseeva@mail.ru', '2024-09-01', 'Начинающий', 'Алексеева Ольга', '+7-916-111-11-10'),
(1, 'Белов', 'Артём', 'Игоревич', '2018-11-23', '+7-916-111-11-12', 'belov@mail.ru', '2024-09-01', 'Начинающий', 'Белова Ирина', '+7-916-111-11-13'),
(1, 'Волкова', 'Виктория', 'Андреевна', '2019-08-07', '+7-916-111-11-14', 'volkova@mail.ru', '2024-09-01', 'Средний', 'Волков Андрей', '+7-916-111-11-15'),
(1, 'Громов', 'Даниил', 'Павлович', '2020-01-15', '+7-916-111-11-16', 'gromov@mail.ru', '2025-01-10', 'Начинающий', 'Громова Мария', '+7-916-111-11-17'),
(2, 'Денисова', 'Полина', 'Максимовна', '2019-03-20', '+7-916-222-22-22', 'denisova@mail.ru', '2024-09-01', 'Начинающий', 'Денисов Максим', '+7-916-222-22-21'),
(2, 'Емельянов', 'Матвей', 'Сергеевич', '2018-09-10', '+7-916-222-22-23', 'emelyanov@mail.ru', '2024-09-01', 'Начинающий', 'Емельянова Светлана', '+7-916-222-22-24'),
(2, 'Жукова', 'Алиса', 'Романовна', '2019-12-01', '+7-916-222-22-25', 'zhukova@mail.ru', '2025-01-15', 'Начинающий', 'Жуков Роман', '+7-916-222-22-26'),
(3, 'Зайцев', 'Михаил', 'Алексеевич', '2016-06-18', '+7-916-333-33-33', 'zaitsev@mail.ru', '2023-09-01', 'Средний', 'Зайцева Елена', '+7-916-333-33-32'),
(3, 'Иванова', 'Варвара', 'Денисовна', '2017-02-28', '+7-916-333-33-34', 'ivanova_v@mail.ru', '2023-09-01', 'Средний', 'Иванов Денис', '+7-916-333-33-35'),
(3, 'Кузнецов', 'Тимофей', 'Витальевич', '2016-10-05', '+7-916-333-33-36', 'kuznetsov@mail.ru', '2024-01-10', 'Начинающий', 'Кузнецова Анна', '+7-916-333-33-37'),
(3, 'Лаврова', 'Ксения', 'Евгеньевна', '2017-07-12', '+7-916-333-33-38', 'lavrova@mail.ru', '2023-09-01', 'Средний', 'Лавров Евгений', '+7-916-333-33-39'),
(4, 'Морозов', 'Илья', 'Антонович', '2016-03-14', '+7-916-444-44-44', 'morozov@mail.ru', '2023-09-01', 'Средний', 'Морозова Татьяна', '+7-916-444-44-43'),
(4, 'Никонова', 'Арина', 'Игоревна', '2017-11-22', '+7-916-444-44-45', 'nikonova@mail.ru', '2024-09-01', 'Начинающий', 'Никонов Игорь', '+7-916-444-44-46'),
(4, 'Орлов', 'Роман', 'Сергеевич', '2016-08-30', '+7-916-444-44-47', 'orlov@mail.ru', '2023-09-01', 'Средний', 'Орлова Наталья', '+7-916-444-44-48'),
(4, 'Павлова', 'Ева', 'Андреевна', '2017-12-15', '+7-916-444-44-49', 'pavlova@mail.ru', '2024-01-20', 'Начинающий', 'Павлов Андрей', '+7-916-444-44-50'),
(5, 'Романов', 'Олег', 'Петрович', '2014-04-10', '+7-916-555-55-55', 'romanov@mail.ru', '2022-09-01', 'Продвинутый', 'Романова Светлана', '+7-916-555-55-54'),
(5, 'Соколова', 'Виолетта', 'Станиславовна', '2013-09-25', '+7-916-555-55-56', 'sokolova@mail.ru', '2022-09-01', 'Продвинутый', 'Соколов Станислав', '+7-916-555-55-57'),
(5, 'Титов', 'Глеб', 'Олегович', '2014-11-19', '+7-916-555-55-58', 'titov@mail.ru', '2023-01-15', 'Средний', 'Титова Мария', '+7-916-555-55-59'),
(5, 'Ушакова', 'Майя', 'Григорьевна', '2013-07-07', '+7-916-555-55-60', 'ushakova@mail.ru', '2022-09-01', 'Продвинутый', 'Ушаков Григорий', '+7-916-555-55-61'),
(6, 'Фёдоров', 'Арсений', 'Дмитриевич', '2014-02-14', '+7-916-666-66-66', 'fedorov@mail.ru', '2022-09-01', 'Средний', 'Фёдорова Ольга', '+7-916-666-66-65'),
(6, 'Харитонова', 'Лилия', 'Александровна', '2013-10-20', '+7-916-666-66-67', 'kharitonova@mail.ru', '2023-09-01', 'Средний', 'Харитонов Александр', '+7-916-666-66-68'),
(6, 'Цветкова', 'Маргарита', 'Владимировна', '2014-05-18', '+7-916-666-66-69', 'tsvetkova@mail.ru', '2022-09-01', 'Средний', 'Цветков Владимир', '+7-916-666-66-70'),
(7, 'Чернов', 'Егор', 'Анатольевич', '2011-08-12', '+7-916-777-77-77', 'chernov@mail.ru', '2020-09-01', 'Продвинутый', 'Чернова Светлана', '+7-916-777-77-76'),
(7, 'Широкова', 'Диана', 'Ильинична', '2010-12-05', '+7-916-777-77-78', 'shirokova@mail.ru', '2020-09-01', 'Продвинутый', 'Широков Илья', '+7-916-777-77-79'),
(7, 'Щербаков', 'Никита', 'Валерьевич', '2011-03-22', '+7-916-777-77-80', 'scherbakov@mail.ru', '2021-01-10', 'Средний', 'Щербакова Елена', '+7-916-777-77-81'),
(8, 'Абрамова', 'Таисия', 'Максимовна', '2010-06-15', '+7-916-888-88-88', 'abramova@mail.ru', '2020-09-01', 'Продвинутый', 'Абрамов Максим', '+7-916-888-88-87'),
(8, 'Богданов', 'Лев', 'Андреевич', '2011-09-30', '+7-916-888-88-89', 'bogdanov@mail.ru', '2021-09-01', 'Средний', 'Богданова Наталья', '+7-916-888-88-90'),
(8, 'Васильева', 'Анастасия', 'Сергеевна', '2010-11-11', '+7-916-888-88-91', 'vasilieva@mail.ru', '2020-09-01', 'Продвинутый', 'Васильев Сергей', '+7-916-888-88-92'),
(9, 'Гордеев', 'Александр', 'Юрьевич', '2007-04-25', '+7-916-999-99-99', 'gordeev@mail.ru', '2019-09-01', 'Профессионал', 'Гордеева Марина', '+7-916-999-99-98'),
(9, 'Данилова', 'Кристина', 'Дмитриевна', '2008-08-08', '+7-916-999-99-97', 'danilova@mail.ru', '2019-09-01', 'Профессионал', 'Данилов Дмитрий', '+7-916-999-99-96'),
(9, 'Ефремов', 'Павел', 'Витальевич', '2007-12-17', '+7-916-999-99-95', 'efremov@mail.ru', '2020-01-15', 'Продвинутый', 'Ефремова Вита', '+7-916-999-99-94'),
(10, 'Жданова', 'Валерия', 'Олеговна', '2007-02-28', '+7-916-000-00-01', 'zhdanova@mail.ru', '2019-09-01', 'Профессионал', 'Жданов Олег', '+7-916-000-00-02'),
(10, 'Зимин', 'Кирилл', 'Алексеевич', '2008-07-19', '+7-916-000-00-03', 'zimin@mail.ru', '2020-09-01', 'Продвинутый', 'Зимина Ольга', '+7-916-000-00-04');


INSERT INTO Schedule (IdStudent, ScheduleDate, StartTime, EndTime, Address) VALUES 
(1, '2026-04-15', '10:00', '11:00', 'Танцевальный зал №1'),
(1, '2026-04-22', '10:00', '11:00', 'Танцевальный зал №1'),
(2, '2026-04-15', '10:00', '11:00', 'Танцевальный зал №1'),
(3, '2026-04-16', '15:00', '16:30', 'Танцевальный зал №2'),
(4, '2026-04-16', '15:00', '16:30', 'Танцевальный зал №2'),
(17, '2026-04-17', '17:00', '19:00', 'Танцевальный зал №3'),
(17, '2026-04-24', '17:00', '19:00', 'Танцевальный зал №3'),
(18, '2026-04-18', '11:00', '13:00', 'Танцевальный зал №1'),
(19, '2026-04-18', '11:00', '13:00', 'Танцевальный зал №1'),
(20, '2026-04-17', '17:00', '19:00', 'Танцевальный зал №3'),
(32, '2026-04-19', '18:00', '20:00', 'Танцевальный зал №2'),
(33, '2026-04-19', '18:00', '20:00', 'Танцевальный зал №2');

INSERT INTO Attendance (IdStudent, IdSchedule, IdAttendanceStatus, AttendanceDate) VALUES 
(1, 1, 1, '2026-04-15'),
(2, 2, 1, '2026-04-15'),
(3, 3, 1, '2026-04-15'),
(4, 4, 1, '2026-04-15'),
(5, 5, 1, '2026-04-16'),
(6, 6, 2, '2026-04-16'),
(7, 7, 1, '2026-04-16'),
(8, 8, 3, '2026-04-16'),
(17, 9, 1, '2026-04-17'),
(18, 10, 1, '2026-04-17'),
(19, 11, 4, '2026-04-17'),
(20, 12, 1, '2026-04-17');

INSERT INTO Events (IdCoach, IdEventStatus, IdType, Name, EventDate, Location) VALUES 
(1, 2, 1, 'Танцевальный конкурс "Весенний ритм"', CONVERT(DATETIME, '2026-04-20 14:00:00', 120), 'ДК "Родина"'),
(2, 1, 2, 'Фестиваль современного танца', CONVERT(DATETIME, '2026-04-25 11:00:00', 120), 'Концертный зал "Заря"'),
(3, 3, 5, 'Открытый урок по народным танцам', CONVERT(DATETIME, '2026-04-18 16:00:00', 120), 'Танцевальная студия №3'),
(4, 2, 6, 'Хип-хоп баттл "Urban Fest"', CONVERT(DATETIME, '2026-04-28 15:00:00', 120), 'Клуб "Танцпол"'),
(1, 1, 1, 'Чемпионат по современным танцам', CONVERT(DATETIME, '2026-05-15 12:00:00', 120), 'Дворец спорта'),
(2, 1, 4, 'Мастер-класс по латине', CONVERT(DATETIME, '2026-05-10 10:00:00', 120), 'Студия "Танцующий город"'),
(3, 2, 2, 'Фестиваль народного творчества', CONVERT(DATETIME, '2026-05-22 13:00:00', 120), 'Парк культуры'),
(4, 1, 3, 'Отчетный концерт танцевальной студии', CONVERT(DATETIME, '2026-05-30 18:00:00', 120), 'Городской ДК'),
(5, 4, 7, 'Творческая встреча с хореографом', CONVERT(DATETIME, '2026-05-05 17:00:00', 120), 'Танцевальный зал №1');

INSERT INTO Participation (IdEvent, IdStudent, IdResult, ParticipationDateTime, IdGroup) VALUES 
(1, 17, 2, GETDATE(), 5),
(1, 18, 3, GETDATE(), 5),
(1, 19, 4, GETDATE(), 5),
(1, 20, 5, GETDATE(), 5),
(1, 21, 2, GETDATE(), 6),
(1, 22, 4, GETDATE(), 6),
(2, 32, 1, GETDATE(), 9),
(2, 33, 2, GETDATE(), 9),
(3, 9, 6, GETDATE(), 3),
(3, 10, 6, GETDATE(), 3),
(3, 11, 6, GETDATE(), 3),
(3, 12, 6, GETDATE(), 3),
(4, 13, 2, GETDATE(), 4),
(4, 14, 4, GETDATE(), 4),
(4, 15, 3, GETDATE(), 4),
(4, 16, 5, GETDATE(), 4),
(6, 5, 6, GETDATE(), 2),
(6, 6, 6, GETDATE(), 2),
(6, 7, 6, GETDATE(), 2),
(5, 1, 2, GETDATE(), 1),
(5, 2, 4, GETDATE(), 1),
(5, 3, 3, GETDATE(), 1),
(5, 4, 5, GETDATE(), 1);

INSERT INTO Notes (IdCoach, IdCategory, NoteText, CreatedDate) VALUES 
(1, 1, 'Алексеева София - очень талантливая девочка, нужно больше внимания', GETDATE()),
(1, 2, 'Белов Артём - хорошая растяжка, но слабая координация', GETDATE()),
(2, 3, 'Денисова Полина - пропустила 2 занятия, связаться с родителями', GETDATE()),
(2, 1, 'Жукова Алиса - отлично танцует, рекомендовать на сольный номер', GETDATE()),
(3, 4, 'Зайцев Михаил - нужно подобрать новый костюм', GETDATE()),
(3, 2, 'Иванова Варвара - лучшая в группе, готовить к конкурсу', GETDATE()),
(4, 5, 'Морозов Илья - агрессивная манера, нужно корректировать', GETDATE()),
(4, 3, 'Никонова Арина - новый ученик, хорошо влилась в коллектив', GETDATE()),
(5, 1, 'Романов Олег - готовим финальный номер на конкурс', GETDATE()),
(1, 4, 'Соколова Виолетта - отличный результат на конкурсе! Молодец!', GETDATE()),
(2, 2, 'Гордеев Александр - Гран-При на фестивале! Поздравляем!', GETDATE()),
(3, 5, 'Назначить дополнительные репетиции перед чемпионатом', GETDATE());