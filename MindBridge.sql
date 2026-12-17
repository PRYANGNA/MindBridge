CREATE DATABASE mindBridge;
Use mindBridge;
CREATE TABLE Student (
    student_id VARCHAR(30) PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    middle_name VARCHAR(50),
    last_name VARCHAR(50) NOT NULL,
    date_of_birth DATE NOT NULL,
    academic_year VARCHAR(20) NOT NULL,
    program VARCHAR(100) NOT NULL,
    institutional_email VARCHAR(100) UNIQUE NOT NULL,
    contact_number VARCHAR(20) NOT NULL,
    current_risk_level VARCHAR(20) DEFAULT 'Low' CHECK (current_risk_level IN ('Low', 'Moderate', 'High', 'Critical'))
);
DESC Student;
CREATE TABLE Counsellor (
    counsellor_id VARCHAR(30) PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    middle_name VARCHAR(50),
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    contact_number VARCHAR(20) NOT NULL,
    max_caseload TINYINT NOT NULL CHECK (max_caseload > 0),
    availability_status VARCHAR(20) DEFAULT 'Available' CHECK (availability_status IN ('Available', 'Busy', 'On Leave'))
);
DESC Counsellor;
-- 3. Counsellor Specialties Table (Multivalued Attribute)
CREATE TABLE Counsellor_Specialties (
    counsellor_id VARCHAR(30),
    specialty VARCHAR(100) NOT NULL,
    PRIMARY KEY (counsellor_id, specialty),
    FOREIGN KEY (counsellor_id) REFERENCES Counsellor(counsellor_id) ON DELETE CASCADE
);
DESC Counsellor_Specialties;

-- 4. Assessment Template Table
CREATE TABLE Assessment_Template (
    template_id VARCHAR(30) PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    assessment_type VARCHAR(50) NOT NULL,
    version VARCHAR(20) NOT NULL,
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    active_status VARCHAR(20) DEFAULT 'Active' CHECK (active_status IN ('Active', 'Inactive', 'Archived'))
);
DESC Assessment_Template;

-- 5. Assessment Question Table (Weak Entity dependent on Assessment Template)
CREATE TABLE Assessment_Question (
    template_id VARCHAR(30),
    question_number SMALLINT,
    question_text TEXT NOT NULL,
    weightage DECIMAL(5,2) NOT NULL CHECK (weightage >= 0),
    category_tag VARCHAR(50) NOT NULL,
    PRIMARY KEY (template_id, question_number),
    FOREIGN KEY (template_id) REFERENCES Assessment_Template(template_id) ON DELETE CASCADE
);
DESC Assessment_Question;
-- 6. Student Assessment Instance Table
CREATE TABLE Student_Assessment_Instance (
    instance_id VARCHAR(30) PRIMARY KEY,
    student_id VARCHAR(30) NOT NULL,
    template_id VARCHAR(30) NOT NULL,
    start_date_time TIMESTAMP NOT NULL,
    completion_date_time TIMESTAMP,
    total_score DECIMAL(5,2) CHECK (total_score >= 0),
    risk_level VARCHAR(20) CHECK (risk_level IN ('Low', 'Moderate', 'High', 'Critical')),
    status VARCHAR(30) DEFAULT 'In Progress' CHECK (status IN ('In Progress', 'Completed', 'Incomplete', 'Reviewed')),
    FOREIGN KEY (student_id) REFERENCES Student(student_id) ON DELETE CASCADE,
    FOREIGN KEY (template_id) REFERENCES Assessment_Template(template_id) ON DELETE RESTRICT
);
DESC Student_Assessment_Instance;
-- 7. Question Response Table
CREATE TABLE Question_Response (
    response_id VARCHAR(30) PRIMARY KEY,
    instance_id VARCHAR(30) NOT NULL,
    template_id VARCHAR(30) NOT NULL,
    question_number SMALLINT NOT NULL,
    selected_option_value VARCHAR(100) NOT NULL,
    response_time_seconds SMALLINT CHECK (response_time_seconds >= 0),
    response_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (instance_id) REFERENCES Student_Assessment_Instance(instance_id) ON DELETE CASCADE,
    FOREIGN KEY (template_id, question_number) REFERENCES Assessment_Question(template_id, question_number) ON DELETE CASCADE
);
DESC Question_Response;

-- 8. Wellbeing Concern Table
CREATE TABLE Wellbeing_Concern (
    concern_id VARCHAR(30) PRIMARY KEY,
    concern_name VARCHAR(100) NOT NULL,
    description TEXT,
    severity_level VARCHAR(20) NOT NULL CHECK (severity_level IN ('Mild', 'Moderate', 'Severe', 'Extreme')),
    support_priority VARCHAR(20) NOT NULL CHECK (support_priority IN ('Low', 'Medium', 'High', 'Urgent')),
    threshold_value DECIMAL(5,2) NOT NULL,
    active_status VARCHAR(20) DEFAULT 'Active' CHECK (active_status IN ('Active', 'Inactive'))
);
DESC Wellbeing_Concern;
-- 9. Psychoeducational Resource Table
CREATE TABLE Psychoeducational_Resource (
    resource_id VARCHAR(30) PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    media_type VARCHAR(50) NOT NULL CHECK (media_type IN ('Article', 'Video', 'Audio', 'Workbook', 'Interactive')),
    content_reference TEXT NOT NULL,
    resource_status VARCHAR(20) DEFAULT 'Active' CHECK (resource_status IN ('Active', 'Archived')),
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
DESC Psychoeducational_Resource;
-- 10. Concern Resource Association Table (Associative Entity)
CREATE TABLE Concern_Resource (
    concern_id VARCHAR(30),
    resource_id VARCHAR(30),
    relevance_level VARCHAR(20) NOT NULL CHECK (relevance_level IN ('Low', 'Medium', 'High')),
    priority VARCHAR(20) NOT NULL CHECK (priority IN ('Low', 'Medium', 'High')),
    association_status VARCHAR(20) DEFAULT 'Active',
    PRIMARY KEY (concern_id, resource_id),
    FOREIGN KEY (concern_id) REFERENCES Wellbeing_Concern(concern_id) ON DELETE CASCADE,
    FOREIGN KEY (resource_id) REFERENCES Psychoeducational_Resource(resource_id) ON DELETE CASCADE
);
DESC Concern_Resource;

-- 11. Triage Escalation Table
CREATE TABLE Triage_Escalation (
    escalation_id VARCHAR(30) PRIMARY KEY,
    student_id VARCHAR(30) NOT NULL,
    instance_id VARCHAR(30),
    trigger_type VARCHAR(50) NOT NULL,
    calculated_risk_score DECIMAL(5,2) NOT NULL CHECK (calculated_risk_score >= 0),
    escalation_priority VARCHAR(20) NOT NULL CHECK (escalation_priority IN ('Low', 'Medium', 'High', 'Urgent')),
    escalation_status VARCHAR(20) DEFAULT 'Open' CHECK (escalation_status IN ('Open', 'Under Review', 'Resolved', 'Dismissed')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    resolution_date TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES Student(student_id) ON DELETE CASCADE,
    FOREIGN KEY (instance_id) REFERENCES Student_Assessment_Instance(instance_id) ON DELETE SET NULL
);
DESC Triage_Escalation;

-- 12. Resource Recommendation Table
CREATE TABLE Resource_Recommendation (
    recommendation_id VARCHAR(30) PRIMARY KEY,
    student_id VARCHAR(30) NOT NULL,
    resource_id VARCHAR(30) NOT NULL,
    concern_id VARCHAR(30) NOT NULL,
    recommendation_reason TEXT NOT NULL,
    confidence_score DECIMAL(5,2) NOT NULL CHECK (confidence_score BETWEEN 0 AND 100),
    generated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    view_status VARCHAR(20) DEFAULT 'Unviewed' CHECK (view_status IN ('Unviewed', 'Viewed')),
    response_status VARCHAR(20) DEFAULT 'Pending' CHECK (response_status IN ('Pending', 'Accepted', 'Completed', 'Dismissed')),
    FOREIGN KEY (student_id) REFERENCES Student(student_id) ON DELETE CASCADE,
    FOREIGN KEY (resource_id) REFERENCES Psychoeducational_Resource(resource_id) ON DELETE CASCADE,
    FOREIGN KEY (concern_id) REFERENCES Wellbeing_Concern(concern_id) ON DELETE CASCADE
);
DESC Resource_Recommendation;

-- 13. Booking Table
CREATE TABLE Booking (
    booking_id VARCHAR(30) PRIMARY KEY,
    student_id VARCHAR(30) NOT NULL,
    counsellor_id VARCHAR(30) NOT NULL,
    booking_date DATE NOT NULL,
    scheduled_start TIMESTAMP NOT NULL,
    scheduled_end TIMESTAMP NOT NULL,
    booking_status VARCHAR(30) DEFAULT 'Requested' CHECK (booking_status IN ('Requested', 'Confirmed', 'Cancelled', 'Completed')),
    urgency_level VARCHAR(20) NOT NULL CHECK (urgency_level IN ('Standard', 'High', 'Urgent')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES Student(student_id) ON DELETE CASCADE,
    FOREIGN KEY (counsellor_id) REFERENCES Counsellor(counsellor_id) ON DELETE CASCADE,
    CONSTRAINT chk_booking_time CHECK (scheduled_end > scheduled_start)
);
DESC Booking;

-- 14. Counselling Session Table (1:1 with Booking)
CREATE TABLE Counselling_Session (
    session_id VARCHAR(30) PRIMARY KEY,
    booking_id VARCHAR(30) UNIQUE NOT NULL,
    session_date TIMESTAMP NOT NULL,
    session_duration SMALLINT NOT NULL CHECK (session_duration > 0), -- in minutes
    session_summary TEXT NOT NULL,
    follow_up_required VARCHAR(10) NOT NULL CHECK (follow_up_required IN ('Yes', 'No')),
    follow_up_date DATE,
    FOREIGN KEY (booking_id) REFERENCES Booking(booking_id) ON DELETE CASCADE
);
DESC Counselling_Session;

-- 15. Support Program Table
CREATE TABLE Support_Program (
    program_id VARCHAR(30) PRIMARY KEY,
    program_title VARCHAR(150) NOT NULL,
    description TEXT,
    program_type VARCHAR(50) NOT NULL,
    max_seats SMALLINT NOT NULL CHECK (max_seats > 0),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    program_status VARCHAR(30) DEFAULT 'Upcoming' CHECK (program_status IN ('Upcoming', 'Ongoing', 'Completed', 'Cancelled')),
    CONSTRAINT chk_program_dates CHECK (end_date > start_date)
);
DESC Support_Program;

-- 16. Program Enrollment Table (Associative Entity for Student - Support Program M:N)
CREATE TABLE Program_Enrollment (
    enrollment_id VARCHAR(30) PRIMARY KEY,
    student_id VARCHAR(30) NOT NULL,
    program_id VARCHAR(30) NOT NULL,
    enrollment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    enrollment_status VARCHAR(30) DEFAULT 'Active' CHECK (enrollment_status IN ('Active', 'Withdrawn', 'Completed')),
    completion_date DATE,
    participation_status VARCHAR(30) DEFAULT 'Enrolled' CHECK (participation_status IN ('Enrolled', 'Active', 'Dropped', 'Finished')),
    FOREIGN KEY (student_id) REFERENCES Student(student_id) ON DELETE CASCADE,
    FOREIGN KEY (program_id) REFERENCES Support_Program(program_id) ON DELETE CASCADE
);
DESC Program_Enrollment;
  

-- Normalization 
DROP DATABASE IF EXISTS mindBridge_Phase3;
CREATE DATABASE mindBridge_Phase3;
USE mindBridge_Phase3;
CREATE TABLE Student (
    student_id           VARCHAR(30)  NOT NULL,
    first_name           VARCHAR(50)  NOT NULL,
    middle_name          VARCHAR(50),
    last_name            VARCHAR(50)  NOT NULL,
    date_of_birth        DATE         NOT NULL,
    academic_year        VARCHAR(20)  NOT NULL,
    program              VARCHAR(100) NOT NULL,
    institutional_email  VARCHAR(100) NOT NULL,
    contact_number       VARCHAR(20)  NOT NULL,
    current_risk_level   VARCHAR(20)  NOT NULL DEFAULT 'Low',
    CONSTRAINT pk_student        PRIMARY KEY (student_id),
    CONSTRAINT uq_student_email  UNIQUE (institutional_email),
    CONSTRAINT ck_student_risk   CHECK (current_risk_level IN ('Low','Moderate','High','Critical'))
);
desc student;
CREATE TABLE Counsellor (
    counsellor_id        VARCHAR(30)  NOT NULL,
    first_name           VARCHAR(50)  NOT NULL,
    middle_name          VARCHAR(50),
    last_name            VARCHAR(50)  NOT NULL,
    email                VARCHAR(100) NOT NULL,
    contact_number       VARCHAR(20)  NOT NULL,
    max_caseload         TINYINT      NOT NULL,
    availability_status  VARCHAR(20)  NOT NULL DEFAULT 'Available',
    CONSTRAINT pk_counsellor        PRIMARY KEY (counsellor_id),
    CONSTRAINT uq_counsellor_email  UNIQUE (email),
    CONSTRAINT ck_counsellor_load   CHECK (max_caseload > 0),
    CONSTRAINT ck_counsellor_avail  CHECK (availability_status IN ('Available','Busy','On Leave'))
);
desc Counsellor;
CREATE TABLE Counsellor_Specialties (
    counsellor_id  VARCHAR(30)  NOT NULL,
    specialty      VARCHAR(100) NOT NULL,
    CONSTRAINT pk_cns_specialties PRIMARY KEY (counsellor_id, specialty),
    CONSTRAINT fk_cns_spec_counsellor FOREIGN KEY (counsellor_id)
        REFERENCES Counsellor (counsellor_id)
        ON UPDATE CASCADE ON DELETE CASCADE
);
DESC Counsellor_Specialties;
CREATE TABLE Assessment_Template (
    template_id      VARCHAR(30)  NOT NULL,
    title            VARCHAR(150) NOT NULL,
    description      TEXT,
    assessment_type  VARCHAR(50)  NOT NULL,
    version          VARCHAR(20)  NOT NULL,
    created_date     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    active_status    VARCHAR(20)  NOT NULL DEFAULT 'Active',
    CONSTRAINT pk_template        PRIMARY KEY (template_id),
    CONSTRAINT ck_template_status CHECK (active_status IN ('Active','Inactive','Archived'))
);
DESC assessment_template;
CREATE TABLE Assessment_Question (
    template_id      VARCHAR(30)   NOT NULL,
    question_number  SMALLINT      NOT NULL,
    question_text    TEXT          NOT NULL,
    weightage        DECIMAL(5,2)  NOT NULL,
    category_tag     VARCHAR(50)   NOT NULL,
    CONSTRAINT pk_question PRIMARY KEY (template_id, question_number),
    CONSTRAINT fk_question_template FOREIGN KEY (template_id)
        REFERENCES Assessment_Template (template_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT ck_question_weight CHECK (weightage >= 0),
    CONSTRAINT ck_question_number CHECK (question_number > 0)
);
desc assessment_question;
CREATE TABLE Student_Assessment_Instance (
    instance_id           VARCHAR(30)   NOT NULL,
    student_id            VARCHAR(30)   NOT NULL,
    template_id           VARCHAR(30)   NOT NULL,
    start_date_time       TIMESTAMP     NOT NULL,
    completion_date_time  TIMESTAMP     NULL,
    total_score           DECIMAL(5,2),
    risk_level            VARCHAR(20),
    status                VARCHAR(30)   NOT NULL DEFAULT 'In Progress',
    CONSTRAINT pk_instance PRIMARY KEY (instance_id),
    CONSTRAINT fk_instance_student FOREIGN KEY (student_id)
        REFERENCES Student (student_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_instance_template FOREIGN KEY (template_id)
        REFERENCES Assessment_Template (template_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT ck_instance_score  CHECK (total_score IS NULL OR total_score >= 0),
    CONSTRAINT ck_instance_risk   CHECK (risk_level IS NULL OR risk_level IN ('Low','Moderate','High','Critical')),
    CONSTRAINT ck_instance_status CHECK (status IN ('In Progress','Completed','Incomplete','Expired')),
    CONSTRAINT ck_instance_times  CHECK (completion_date_time IS NULL OR completion_date_time >= start_date_time)
);
desc Student_Assessment_Instance;
CREATE TABLE Question_Response (
    response_id            VARCHAR(30)   NOT NULL,
    instance_id            VARCHAR(30)   NOT NULL,
    question_number        SMALLINT      NOT NULL,
    selected_option_value  VARCHAR(100)  NOT NULL,
    response_time_seconds  SMALLINT,
    response_timestamp     TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_response PRIMARY KEY (response_id),
    CONSTRAINT fk_response_instance FOREIGN KEY (instance_id)
        REFERENCES Student_Assessment_Instance (instance_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT ck_response_time CHECK (response_time_seconds IS NULL OR response_time_seconds >= 0)
);
desc question_response;
CREATE TABLE Wellbeing_Concern (
    concern_id        VARCHAR(30)   NOT NULL,
    concern_name      VARCHAR(100)  NOT NULL,
    description       TEXT,
    severity_level    VARCHAR(20)   NOT NULL,
    support_priority  VARCHAR(20)   NOT NULL,
    threshold_value   DECIMAL(5,2)  NOT NULL,
    active_status     VARCHAR(20)   NOT NULL DEFAULT 'Active',
    CONSTRAINT pk_concern PRIMARY KEY (concern_id),
    CONSTRAINT ck_concern_severity CHECK (severity_level IN ('Mild','Moderate','Severe','Extreme')),
    CONSTRAINT ck_concern_priority CHECK (support_priority IN ('Low','Medium','High','Urgent')),
    CONSTRAINT ck_concern_status   CHECK (active_status IN ('Active','Inactive'))
);
desc wellbeing_concern;
CREATE TABLE Psychoeducational_Resource (
    resource_id        VARCHAR(30)   NOT NULL,
    title              VARCHAR(150)  NOT NULL,
    description        TEXT,
    media_type         VARCHAR(50)   NOT NULL,
    content_reference  TEXT          NOT NULL,
    resource_status    VARCHAR(20)   NOT NULL DEFAULT 'Active',
    created_date       TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_resource PRIMARY KEY (resource_id),
    CONSTRAINT ck_resource_media  CHECK (media_type IN ('Article','Video','Audio','Workbook','Interactive')),
    CONSTRAINT ck_resource_status CHECK (resource_status IN ('Active','Archived'))
);
desc Psychoeducational_Resource;
CREATE TABLE Concern_Resource (
    concern_id          VARCHAR(30)  NOT NULL,
    resource_id         VARCHAR(30)  NOT NULL,
    relevance_level     VARCHAR(20)  NOT NULL,
    priority            VARCHAR(20)  NOT NULL,
    association_status  VARCHAR(20)  NOT NULL DEFAULT 'Active',
    CONSTRAINT pk_concern_resource PRIMARY KEY (concern_id, resource_id),
    CONSTRAINT fk_cr_concern FOREIGN KEY (concern_id)
        REFERENCES Wellbeing_Concern (concern_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_cr_resource FOREIGN KEY (resource_id)
        REFERENCES Psychoeducational_Resource (resource_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT ck_cr_relevance CHECK (relevance_level IN ('Low','Medium','High')),
    CONSTRAINT ck_cr_priority  CHECK (priority IN ('Low','Medium','High')),
    CONSTRAINT ck_cr_status    CHECK (association_status IN ('Active','Inactive'))
);
desc concern_resource;
CREATE TABLE Triage_Escalation (
    escalation_id          VARCHAR(30)   NOT NULL,
    instance_id            VARCHAR(30)   NOT NULL,
    trigger_type           VARCHAR(50)   NOT NULL,
    calculated_risk_score  DECIMAL(5,2)  NOT NULL,
    escalation_priority    VARCHAR(20)   NOT NULL,
    escalation_status      VARCHAR(20)   NOT NULL DEFAULT 'Open',
    created_at             TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    resolution_date        TIMESTAMP     NULL,
    CONSTRAINT pk_escalation PRIMARY KEY (escalation_id),
    CONSTRAINT fk_escalation_instance FOREIGN KEY (instance_id)
        REFERENCES Student_Assessment_Instance (instance_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT ck_escalation_score    CHECK (calculated_risk_score >= 0),
    CONSTRAINT ck_escalation_priority CHECK (escalation_priority IN ('Low','Medium','High','Urgent')),
    CONSTRAINT ck_escalation_status   CHECK (escalation_status IN ('Open','In Progress','Resolved','Closed')),
    CONSTRAINT ck_escalation_dates    CHECK (resolution_date IS NULL OR resolution_date >= created_at)
);
desc triage_escalation;
CREATE TABLE Resource_Recommendation (
    recommendation_id      VARCHAR(30)   NOT NULL,
    student_id             VARCHAR(30)   NOT NULL,
    resource_id            VARCHAR(30)   NOT NULL,
    concern_id             VARCHAR(30)   NOT NULL,
    recommendation_reason  TEXT          NOT NULL,
    confidence_score       DECIMAL(5,2)  NOT NULL,
    generated_at           TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    view_status            VARCHAR(20)   NOT NULL DEFAULT 'Unviewed',
    response_status        VARCHAR(20)   NOT NULL DEFAULT 'Pending',
    CONSTRAINT pk_recommendation PRIMARY KEY (recommendation_id),
    CONSTRAINT fk_rec_student FOREIGN KEY (student_id)
        REFERENCES Student (student_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_rec_resource FOREIGN KEY (resource_id)
        REFERENCES Psychoeducational_Resource (resource_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_rec_concern FOREIGN KEY (concern_id)
        REFERENCES Wellbeing_Concern (concern_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT ck_rec_confidence CHECK (confidence_score BETWEEN 0 AND 100),
    CONSTRAINT ck_rec_view       CHECK (view_status IN ('Unviewed','Viewed','Dismissed')),
    CONSTRAINT ck_rec_response   CHECK (response_status IN ('Pending','Accepted','Completed','Dismissed'))
);
desc resource_recommendation;
CREATE TABLE Booking (
    booking_id       VARCHAR(30)  NOT NULL,
    student_id       VARCHAR(30)  NOT NULL,
    counsellor_id    VARCHAR(30)  NOT NULL,
    booking_date     DATE         NOT NULL,
    scheduled_start  TIMESTAMP    NOT NULL,
    scheduled_end    TIMESTAMP    NOT NULL,
    booking_status   VARCHAR(30)  NOT NULL DEFAULT 'Requested',
    urgency_level    VARCHAR(20)  NOT NULL,
    created_at       TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_booking PRIMARY KEY (booking_id),
    CONSTRAINT fk_booking_student FOREIGN KEY (student_id)
        REFERENCES Student (student_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_booking_counsellor FOREIGN KEY (counsellor_id)
        REFERENCES Counsellor (counsellor_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT ck_booking_time    CHECK (scheduled_end > scheduled_start),
    CONSTRAINT ck_booking_status  CHECK (booking_status IN ('Requested','Scheduled','Cancelled','Completed','No Show')),
    CONSTRAINT ck_booking_urgency CHECK (urgency_level IN ('Standard','High','Urgent'))
);
desc booking;
CREATE TABLE Counselling_Session (
    session_id          VARCHAR(30)  NOT NULL,
    booking_id          VARCHAR(30)  NOT NULL,
    session_date        TIMESTAMP    NOT NULL,
    session_duration    SMALLINT     NOT NULL,
    session_summary     TEXT         NOT NULL,
    follow_up_required  VARCHAR(10)  NOT NULL,
    follow_up_date      DATE         NULL,
    CONSTRAINT pk_session PRIMARY KEY (session_id),
    CONSTRAINT uq_session_booking UNIQUE (booking_id),
    CONSTRAINT fk_session_booking FOREIGN KEY (booking_id)
        REFERENCES Booking (booking_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT ck_session_duration CHECK (session_duration > 0),
    CONSTRAINT ck_session_followup CHECK (follow_up_required IN ('Yes','No')),
    CONSTRAINT ck_session_followup_date CHECK (follow_up_required = 'Yes' OR follow_up_date IS NULL)
);
desc counselling_session;
CREATE TABLE Support_Program (
    program_id      VARCHAR(30)   NOT NULL,
    program_title   VARCHAR(150)  NOT NULL,
    description     TEXT,
    program_type    VARCHAR(50)   NOT NULL,
    max_seats       SMALLINT      NOT NULL,
    start_date      DATE          NOT NULL,
    end_date        DATE          NOT NULL,
    program_status  VARCHAR(30)   NOT NULL DEFAULT 'Upcoming',
    CONSTRAINT pk_program PRIMARY KEY (program_id),
    CONSTRAINT ck_program_seats  CHECK (max_seats > 0),
    CONSTRAINT ck_program_dates  CHECK (end_date > start_date),
    CONSTRAINT ck_program_status CHECK (program_status IN ('Upcoming','Active','Completed','Cancelled'))
);
desc support_program;
CREATE TABLE Program_Enrollment (
    enrollment_id         VARCHAR(30)  NOT NULL,
    student_id            VARCHAR(30)  NOT NULL,
    program_id            VARCHAR(30)  NOT NULL,
    enrollment_date       TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    enrollment_status     VARCHAR(30)  NOT NULL DEFAULT 'Active',
    completion_date       DATE         NULL,
    participation_status  VARCHAR(30)  NOT NULL DEFAULT 'Enrolled',
    CONSTRAINT pk_enrollment PRIMARY KEY (enrollment_id),
    CONSTRAINT fk_enrollment_student FOREIGN KEY (student_id)
        REFERENCES Student (student_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_enrollment_program FOREIGN KEY (program_id)
        REFERENCES Support_Program (program_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT ck_enrollment_status CHECK (enrollment_status IN ('Active','Withdrawn','Completed','Cancelled')),
    CONSTRAINT ck_enrollment_part   CHECK (participation_status IN ('Enrolled','Active','Dropped','Finished'))
);
desc program_enrollment;
INSERT INTO Student VALUES
('STU001','Aarav',NULL,'Sharma','2005-03-14','2nd Year','B.Tech Computer Science',
    'aarav.sharma@mindbridge.edu.in','+91-9810011001','High'),
('STU002','Diya','K.','Verma','2004-11-02','3rd Year','B.A. Psychology','diya.verma@mindbridge.edu.in',
    '+91-9810011002','Moderate'),
('STU003','Rohan',NULL,'Mehta','2006-01-20','1st Year','B.Com (Hons)','rohan.mehta@mindbridge.edu.in',
    '+91-9810011003','Critical'),
('STU004','Ananya','S.','Iyer','2003-07-08','4th Year','M.B.A.','ananya.iyer@mindbridge.edu.in',
    '+91-9810011004','Low'),
('STU005','Kabir',NULL,'Singh','2004-09-25','3rd Year','B.Sc Biotechnology','kabir.singh@mindbridge.edu.in',
    '+91-9810011005','Moderate');
INSERT INTO Counsellor VALUES
('COU001','Meera',NULL,'Kapoor','meera.kapoor@mindbridge.edu.in','+91-9820022001',12,'Available'),
('COU002','Sanjay','R.','Malhotra','sanjay.malhotra@mindbridge.edu.in','+91-9820022002',10,'Available'),
('COU003','Priya',NULL,'Nair','priya.nair@mindbridge.edu.in','+91-9820022003',8,'Busy'),
('COU004','Imran',NULL,'Qureshi','imran.qureshi@mindbridge.edu.in','+91-9820022004',10,'On Leave');
INSERT INTO Counsellor_Specialties VALUES
('COU001','Anxiety Disorders'),
('COU001','Cognitive Behavioural Therapy'),
('COU002','Depression'),
('COU002','Crisis Intervention'),
('COU003','Academic Stress'),
('COU003','Career Counselling'),
('COU004','Sleep Disorders');
INSERT INTO Assessment_Template VALUES
('TPL001','PHQ-9 Depression Screening','Nine-item screening for depressive symptoms over the last two weeks.',
    'Depression','1.0','2026-01-10 09:00:00','Active'),
('TPL002','GAD-7 Anxiety Screening','Seven-item screening for generalised anxiety.',
    'Anxiety','1.0','2026-01-10 09:30:00','Active'),
('TPL003','Perceived Stress Scale','Ten-item scale measuring how stressful situations are perceived.',
    'Stress','2.1','2026-02-01 10:00:00','Active'),
('TPL004','Academic Burnout Inventory','Inventory measuring exhaustion and disengagement from studies.',
    'Burnout','1.0','2026-03-15 11:00:00','Active');

select * from assessment_template;
INSERT INTO Assessment_Question VALUES
('TPL001',1,'Little interest or pleasure in doing things',1.00,'Mood'),
('TPL001',2,'Feeling down, depressed or hopeless',1.00,'Mood'),
('TPL001',3,'Trouble falling asleep, staying asleep, or sleeping too much',1.00,'Sleep'),
('TPL001',4,'Thoughts of harming yourself in some way',3.00,'Safety'),
('TPL002',1,'Feeling nervous, anxious or on edge',1.00,'Anxiety'),
('TPL002',2,'Not being able to stop or control worrying',1.00,'Anxiety'),
('TPL002',3,'Trouble relaxing',1.00,'Anxiety'),
('TPL003',1,'Upset because of something that happened unexpectedly',1.00,'Stress'),
('TPL003',2,'Felt unable to control the important things in life',1.50,'Stress'),
('TPL004',1,'Feeling emotionally drained by studies',1.00,'Burnout');
INSERT INTO Student_Assessment_Instance VALUES
('INS001','STU001','TPL001','2026-10-05 10:00:00','2026-10-05 10:08:00',14.00,'High','Completed'),
('INS002','STU002','TPL002','2026-10-06 14:00:00','2026-10-06 14:05:00',9.00,'Moderate','Completed'),
('INS003','STU003','TPL001','2026-10-07 09:30:00','2026-10-07 09:41:00',22.00,'Critical','Completed'),
('INS004','STU004','TPL003','2026-10-08 16:00:00','2026-10-08 16:12:00',6.00,'Low','Completed'),
('INS005','STU001','TPL002','2026-11-03 11:00:00',NULL,NULL,NULL,'In Progress');

select * from student_assessment_instance;
INSERT INTO Question_Response VALUES
('RSP001','INS001',1,'More than half the days',9,'2026-10-05 10:01:00'),
('RSP002','INS001',2,'Nearly every day',11,'2026-10-05 10:02:00'),
('RSP003','INS001',3,'Several days',8,'2026-10-05 10:03:00'),
('RSP004','INS001',4,'Several days',15,'2026-10-05 10:05:00'),
('RSP005','INS002',1,'More than half the days',7,'2026-10-06 14:01:00'),
('RSP006','INS002',2,'Several days',10,'2026-10-06 14:02:00'),
('RSP007','INS003',1,'Nearly every day',6,'2026-10-07 09:32:00'),
('RSP008','INS003',4,'Nearly every day',20,'2026-10-07 09:36:00'),
('RSP009','INS004',1,'Sometimes',9,'2026-10-08 16:02:00'),
('RSP010','INS005',1,'Several days',5,'2026-11-03 11:01:00');
select * from question_response;
INSERT INTO Wellbeing_Concern VALUES
('CON001','Depressive Symptoms','Persistent low mood, loss of interest or hopelessness.',
    'Severe','Urgent',15.00,'Active'),
('CON002','Anxiety','Excessive worry, restlessness or tension.','Moderate','High',10.00,'Active'),
('CON003','Academic Stress','Pressure related to exams, deadlines and workload.','Mild','Medium',8.00,'Active'),
('CON004','Sleep Disturbance','Insomnia or irregular sleep affecting daily functioning.',
    'Moderate','Medium',9.00,'Active'),
('CON005','Social Isolation','Withdrawal from peers and campus life.','Mild','Low',7.00,'Inactive');
INSERT INTO Psychoeducational_Resource VALUES
('RES001','Understanding Low Mood','Introductory article on recognising and coping with depressive symptoms.',
    'Article','https://resources.mindbridge.edu.in/low-mood','Active','2026-02-01 10:00:00'),
('RES002','5-Minute Guided Breathing','Audio-guided breathing exercise for acute anxiety.',
    'Audio','https://resources.mindbridge.edu.in/breathing','Active','2026-02-05 10:00:00'),
('RES003','Exam Stress Management Workbook','Workbook with planning and relaxation exercises.',
    'Workbook','https://resources.mindbridge.edu.in/exam-stress','Active','2026-02-10 10:00:00'),
('RES004','Sleep Hygiene Video Guide','Video guide to building healthy sleep routines.',
    'Video','https://resources.mindbridge.edu.in/sleep','Active','2026-02-15 10:00:00'),
('RES005','Peer Connection Toolkit','Interactive toolkit for rebuilding social support.',
    'Interactive','https://resources.mindbridge.edu.in/peer-toolkit','Active','2026-02-20 10:00:00');
INSERT INTO Concern_Resource VALUES
('CON001','RES001','High','High','Active'),
('CON001','RES002','Medium','Medium','Active'),
('CON002','RES002','High','High','Active'),
('CON003','RES003','High','High','Active'),
('CON003','RES002','Low','Low','Active'),
('CON004','RES004','High','Medium','Active'),
('CON005','RES005','High','Medium','Inactive');
INSERT INTO Triage_Escalation VALUES
('ESC001','INS001','Score Threshold',14.00,'High','In Progress','2026-10-05 10:09:00',NULL),
('ESC002','INS003','Critical Item Response',22.00,'Urgent','Open','2026-10-07 09:42:00',NULL),
('ESC003','INS003','Score Threshold',22.00,'Urgent','Resolved','2026-10-07 09:42:30','2026-10-09 15:00:00'),
('ESC004','INS002','Score Threshold',9.00,'Medium','Closed','2026-10-06 14:06:00','2026-10-08 12:00:00');
INSERT INTO Resource_Recommendation VALUES
('REC001','STU001','RES001','CON001','High PHQ-9 score indicates depressive symptoms',
    88.50,'2026-10-05 10:10:00','Viewed','Accepted'),
('REC002','STU002','RES002','CON002','Moderate GAD-7 score indicates anxiety',76.00,
    '2026-10-06 14:06:00','Viewed','Completed'),
('REC003','STU003','RES001','CON001','Critical PHQ-9 score; foundational psychoeducation',
    91.25,'2026-10-07 09:45:00','Unviewed','Pending'),
('REC004','STU004','RES003','CON003','Perceived stress linked to final-year workload',
    64.00,'2026-10-08 16:15:00','Viewed','Dismissed'),
('REC005','STU005','RES004','CON004','Sleep difficulties reported during booking intake',
    70.50,'2026-10-12 12:00:00','Unviewed','Pending');
INSERT INTO Booking VALUES
('BKG001','STU003','COU002','2026-10-08','2026-10-08 10:00:00','2026-10-08 11:00:00',
    'Completed','Urgent','2026-10-07 09:50:00'),
('BKG002','STU001','COU001','2026-10-09','2026-10-09 15:00:00','2026-10-09 16:00:00',
    'Completed','High','2026-10-06 18:00:00'),
('BKG003','STU002','COU003','2026-10-13','2026-10-14 11:00:00','2026-10-14 12:00:00',
    'Scheduled','Standard','2026-10-10 12:00:00'),
('BKG004','STU004','COU003','2026-10-15','2026-10-15 14:00:00','2026-10-15 15:00:00',
    'Cancelled','Standard','2026-10-11 09:00:00'),
('BKG005','STU005','COU001','2026-10-16','2026-10-16 16:00:00','2026-10-16 17:00:00',
    'Completed','Standard','2026-10-12 12:30:00');
INSERT INTO Counselling_Session VALUES
('SES001','BKG001','2026-10-08 10:00:00',55,'Initial crisis assessment; safety plan created.',
    'Yes','2026-10-15'),
('SES002','BKG002','2026-10-09 15:05:00',50,'Discussed low mood and sleep; introduced behavioural activation.',
    'Yes','2026-10-23'),
('SES003','BKG005','2026-10-16 16:00:00',45,'Sleep hygiene counselling; no further follow-up needed.',
    'No',NULL);
INSERT INTO Support_Program VALUES
('PRG001','Mindfulness for Students','Eight-week guided mindfulness programme.','Workshop',
    30,'2026-09-01','2026-10-27','Active'),
('PRG002','Peer Support Circle','Weekly facilitated peer support groups.','Support Group',
    15,'2026-10-01','2026-12-15','Active'),
('PRG003','Exam Anxiety Bootcamp','Skills programme before end-semester exams.','Workshop',
    40,'2026-11-20','2026-12-05','Upcoming'),
('PRG004','Sleep Better Challenge','Four-week sleep hygiene challenge.','Challenge',
    25,'2026-08-01','2026-08-29','Completed');
INSERT INTO Program_Enrollment VALUES
('ENR001','STU001','PRG001','2026-09-01 09:00:00','Active',NULL,'Active'),
('ENR002','STU002','PRG002','2026-10-02 10:00:00','Active',NULL,'Enrolled'),
('ENR003','STU003','PRG002','2026-10-02 10:30:00','Active',NULL,'Active'),
('ENR004','STU005','PRG004','2026-08-01 09:00:00','Completed','2026-08-29','Finished'),
('ENR005','STU004','PRG003','2026-11-05 12:00:00','Active',NULL,'Enrolled');

select * from program_enrollment;
SELECT constraint_type, COUNT(*) AS total
FROM information_schema.table_constraints
WHERE table_schema = 'mindbridge_phase3'
GROUP BY constraint_type;
SELECT s.student_id,
       CONCAT(s.first_name, ' ', s.last_name) AS student_name,
       i.instance_id,
       t.title        AS assessment,
       i.total_score,
       i.risk_level,
       i.status
FROM Student s
JOIN Student_Assessment_Instance i ON i.student_id  = s.student_id
JOIN Assessment_Template         t ON t.template_id = i.template_id
ORDER BY s.student_id, i.instance_id;


SELECT r.response_id,
       i.instance_id,
       t.title            AS assessment,
       q.question_number,
       q.question_text,
       r.selected_option_value
FROM Question_Response r
JOIN Student_Assessment_Instance i ON i.instance_id    = r.instance_id
JOIN Assessment_Question         q ON q.template_id    = i.template_id
                                  AND q.question_number = r.question_number
JOIN Assessment_Template         t ON t.template_id    = q.template_id
ORDER BY r.response_id;
SELECT rr.recommendation_id,
       s.student_id,
       c.concern_name,
       p.title            AS resource_title,
       p.media_type,
       cr.relevance_level,
       rr.confidence_score,
       rr.response_status
FROM Resource_Recommendation rr
JOIN Student                    s  ON s.student_id  = rr.student_id
JOIN Wellbeing_Concern          c  ON c.concern_id  = rr.concern_id
JOIN Psychoeducational_Resource p  ON p.resource_id = rr.resource_id
JOIN Concern_Resource           cr ON cr.concern_id = rr.concern_id
                                  AND cr.resource_id = rr.resource_id
ORDER BY rr.recommendation_id;
SELECT b.booking_id,
       CONCAT(s.first_name, ' ', s.last_name)  AS student_name,
       CONCAT(c.first_name, ' ', c.last_name)  AS counsellor_name,
       b.booking_status,
       cs.session_id,
       cs.session_duration,
       cs.follow_up_required
FROM Booking b
JOIN Student    s  ON s.student_id    = b.student_id
JOIN Counsellor c  ON c.counsellor_id = b.counsellor_id
LEFT JOIN Counselling_Session cs ON cs.booking_id = b.booking_id
ORDER BY b.booking_id;
SELECT c.counsellor_id,
       CONCAT(c.first_name, ' ', c.last_name) AS counsellor_name,
       cs.specialty,
       c.availability_status
FROM Counsellor c
JOIN Counsellor_Specialties cs ON cs.counsellor_id = c.counsellor_id
ORDER BY c.counsellor_id, cs.specialty;
SELECT sp.program_id,
       sp.program_title,
       sp.max_seats,
       COUNT(pe.enrollment_id)             AS enrolled,
       sp.max_seats - COUNT(pe.enrollment_id) AS seats_left
FROM Support_Program sp
LEFT JOIN Program_Enrollment pe ON pe.program_id = sp.program_id
GROUP BY sp.program_id, sp.program_title, sp.max_seats
ORDER BY sp.program_id;
SELECT c.counsellor_id,
       CONCAT(c.first_name, ' ', c.last_name) AS counsellor_name,
       c.max_caseload,
       COUNT(b.booking_id) AS active_bookings
FROM Counsellor c
LEFT JOIN Booking b ON b.counsellor_id = c.counsellor_id
                   AND b.booking_status <> 'Cancelled'
GROUP BY c.counsellor_id, c.first_name, c.last_name, c.max_caseload
ORDER BY c.counsellor_id;
SELECT 'Question_Response' AS fragment_check,
       (SELECT COUNT(*) FROM Question_Response) AS rows_before,
       (SELECT COUNT(*)
        FROM Question_Response r
        JOIN Student_Assessment_Instance i ON i.instance_id = r.instance_id
        JOIN Assessment_Question q ON q.template_id = i.template_id
                                  AND q.question_number = r.question_number) AS rows_after_join
UNION ALL
SELECT 'Triage_Escalation',
       (SELECT COUNT(*) FROM Triage_Escalation),
       (SELECT COUNT(*)
        FROM Triage_Escalation e
        JOIN Student_Assessment_Instance i ON i.instance_id = e.instance_id
        JOIN Student s ON s.student_id = i.student_id)
UNION ALL
SELECT 'Counselling_Session',
       (SELECT COUNT(*) FROM Counselling_Session),
       (SELECT COUNT(*)
        FROM Counselling_Session cs
        JOIN Booking b ON b.booking_id = cs.booking_id
        JOIN Student s ON s.student_id = b.student_id
        JOIN Counsellor c ON c.counsellor_id = b.counsellor_id)
UNION ALL
SELECT 'Resource_Recommendation',
       (SELECT COUNT(*) FROM Resource_Recommendation),
       (SELECT COUNT(*)
        FROM Resource_Recommendation rr
        JOIN Student s ON s.student_id = rr.student_id
        JOIN Psychoeducational_Resource p ON p.resource_id = rr.resource_id
        JOIN Wellbeing_Concern c ON c.concern_id = rr.concern_id)
UNION ALL
SELECT 'Program_Enrollment',
       (SELECT COUNT(*) FROM Program_Enrollment),
       (SELECT COUNT(*)
        FROM Program_Enrollment pe
        JOIN Student s ON s.student_id = pe.student_id
        JOIN Support_Program sp ON sp.program_id = pe.program_id);
-- phase 4
delimiter $$
CREATE FUNCTION fn_derive_risk_level(
    p_total_score    DECIMAL(5,2),
    p_critical_item  TINYINT
)
RETURNS VARCHAR(20)
DETERMINISTIC
BEGIN
    DECLARE v_level VARCHAR(20);
 
    IF p_total_score IS NULL THEN
        RETURN NULL;
    END IF;
 
    SET v_level = CASE
                      WHEN p_total_score >= 20 THEN 'Critical'
                      WHEN p_total_score >= 12 THEN 'High'
                      WHEN p_total_score >= 8  THEN 'Moderate'
                      ELSE 'Low'
                  END;
 
    IF p_critical_item = 1 AND v_level IN ('Low', 'Moderate') THEN
        SET v_level = 'High';
    END IF;
 
    RETURN v_level;
END $$
delimiter ;
select fn_derive_risk_level(6,0) as res1 ,fn_derive_risk_level(9,0) as res2 ,
fn_derive_risk_level(14,0) as fun3, fn_derive_risk_level(22,0) as res4 ,fn_derive_risk_level(4,1) as res5;
delimiter $$
CREATE FUNCTION fn_counsellor_open_slots(p_counsellor_id VARCHAR(30))
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_max    INT;
    DECLARE v_active INT;
 
    SET v_max = (SELECT max_caseload
                 FROM   Counsellor
                 WHERE  counsellor_id = p_counsellor_id);
 
    IF v_max IS NULL THEN
        RETURN NULL;
    END IF;
 
    SET v_active = (SELECT COUNT(*)
                    FROM   Booking
                    WHERE  counsellor_id = p_counsellor_id
                      AND  booking_status IN ('Requested', 'Scheduled'));
 
    RETURN GREATEST(v_max - v_active, 0);
END $$
DELIMITER ;
SELECT counsellor_id, max_caseload, fn_counsellor_open_slots(counsellor_id) FROM Counsellor;
DELIMITER $$
CREATE PROCEDURE sp_complete_assessment(IN p_instance_id VARCHAR(30))
BEGIN
    DECLARE v_status    VARCHAR(30);
    DECLARE v_responses INT           DEFAULT 0;
    DECLARE v_score     DECIMAL(5,2)  DEFAULT 0;
    DECLARE v_critical  TINYINT       DEFAULT 0;
    DECLARE v_risk      VARCHAR(20);
 
    SET v_status = (SELECT status
                    FROM   Student_Assessment_Instance
                    WHERE  instance_id = p_instance_id);
 
    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Assessment instance not found';
    END IF;
 
    IF v_status <> 'In Progress' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only an In Progress assessment can be completed';
    END IF;
 
    -- Score = SUM(option points x question weightage).
    -- A Safety-category question answered above 0 sets the critical flag.
    SELECT COUNT(*),
           COALESCE(SUM(sc.points * sc.weightage), 0),
           COALESCE(MAX(CASE WHEN sc.category_tag = 'Safety' AND sc.points > 0
                             THEN 1 ELSE 0 END), 0)
    INTO   v_responses, v_score, v_critical
    FROM  (SELECT q.weightage,
                  q.category_tag,
                  CASE r.selected_option_value
                      WHEN 'Not at all'               THEN 0
                      WHEN 'Never'                    THEN 0
                      WHEN 'Several days'             THEN 1
                      WHEN 'Sometimes'                THEN 1
                      WHEN 'More than half the days'  THEN 2
                      WHEN 'Fairly often'             THEN 2
                      WHEN 'Nearly every day'         THEN 3
                      WHEN 'Very often'               THEN 3
                      ELSE 0
                  END AS points
           FROM   Question_Response r
           JOIN   Student_Assessment_Instance i ON i.instance_id    = r.instance_id
           JOIN   Assessment_Question q         ON q.template_id    = i.template_id
                                               AND q.question_number = r.question_number
           WHERE  r.instance_id = p_instance_id) AS sc;
 
    IF v_responses = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot complete an assessment that has no responses';
    END IF;
 
    SET v_risk = fn_derive_risk_level(v_score, v_critical);
 
    UPDATE Student_Assessment_Instance
    SET    total_score           = v_score,
           risk_level            = v_risk,
           status                = 'Completed',
           completion_date_time  = GREATEST(NOW(), start_date_time)
    WHERE  instance_id = p_instance_id;
 
    SELECT p_instance_id AS instance_id,
           v_score       AS total_score,
           v_critical    AS critical_item_flag,
           v_risk        AS risk_level;
END $$
SELECT template_id, question_number, question_text, weightage, category_tag FROM Assessment_Question
WHERE template_id = 'TPL001'
ORDER BY question_number;
INSERT INTO Student_Assessment_Instance
(instance_id, student_id, template_id, start_date_time, status)
VALUES
('INS006', 'STU005', 'TPL001', NOW(), 'In Progress');
INSERT INTO Question_Response
(response_id, instance_id, question_number,
 selected_option_value, response_time_seconds)
VALUES
('RSP006A', 'INS006', 1, 'Not at all', 10),
('RSP006B', 'INS006', 2, 'Several days', 12),
('RSP006C', 'INS006', 5, 'Several days', 15);
CALL sp_complete_assessment('INS006');
DELIMITER $$
CREATE PROCEDURE sp_recommend_resources(
    IN  p_student_id  VARCHAR(30),
    IN  p_concern_id  VARCHAR(30),
    OUT p_created     INT
)
BEGIN
    DECLARE v_base            INT DEFAULT 0;
    DECLARE v_concern_status  VARCHAR(20);
 
    SET p_created = 0;
 
    IF NOT EXISTS (SELECT 1 FROM Student WHERE student_id = p_student_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Student not found';
    END IF;
 
    SET v_concern_status = (SELECT active_status
                            FROM   Wellbeing_Concern
                            WHERE  concern_id = p_concern_id);
 
    IF v_concern_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Wellbeing concern not found';
    ELSEIF v_concern_status <> 'Active' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Wellbeing concern is not active';
    END IF;
 
    -- Next free number; IDs follow the 3-digit convention REC001, REC002 ...
    SET v_base = (SELECT COALESCE(MAX(CAST(SUBSTRING(recommendation_id, 4) AS UNSIGNED)), 0)
                  FROM   Resource_Recommendation);
 
    INSERT INTO Resource_Recommendation
           (recommendation_id, student_id, resource_id, concern_id,
            recommendation_reason, confidence_score)
    SELECT CONCAT('REC', LPAD(v_base + ROW_NUMBER() OVER (
                              ORDER BY FIELD(cr.priority, 'High', 'Medium', 'Low'),
                                       cr.resource_id), 3, '0')),
           p_student_id,
           cr.resource_id,
           cr.concern_id,
           CONCAT('Matched to concern: ', c.concern_name,
                  ' (relevance: ', cr.relevance_level, ')'),
           CASE cr.relevance_level
               WHEN 'High'   THEN 90.00
               WHEN 'Medium' THEN 75.00
               ELSE 60.00
           END
    FROM   Concern_Resource cr
    JOIN   Wellbeing_Concern c          ON c.concern_id  = cr.concern_id
    JOIN   Psychoeducational_Resource p ON p.resource_id = cr.resource_id
    WHERE  cr.concern_id        = p_concern_id
      AND  cr.association_status = 'Active'
      AND  p.resource_status     = 'Active'
      AND  NOT EXISTS (SELECT 1
                       FROM   Resource_Recommendation rr
                       WHERE  rr.student_id      = p_student_id
                         AND  rr.resource_id     = cr.resource_id
                         AND  rr.concern_id      = cr.concern_id
                         AND  rr.response_status <> 'Dismissed');
 
    SET p_created = ROW_COUNT();
END $$
SET @recs = 0;
CALL sp_recommend_resources('STU003', 'CON001', @recs);

SELECT *
FROM Triage_Escalation
WHERE escalation_id = 'ESC005';
SELECT
    e.escalation_id,
    e.escalation_status,
    e.created_at,
    i.student_id,
    t.assessment_type
FROM Triage_Escalation e
JOIN Student_Assessment_Instance i
    ON e.instance_id = i.instance_id
JOIN Assessment_Template t
    ON i.template_id = t.template_id
WHERE e.escalation_id = 'ESC005';
SELECT *
FROM Booking
WHERE student_id = 'STU005';
SELECT *
FROM Student_Assessment_Instance
WHERE instance_id = 'INS006';
SET @assigned = 0;
SET @unassigned = 0;

CALL sp_assign_counsellors_to_escalations(@assigned, @unassigned);
SELECT @assigned AS assigned, @unassigned AS unassigned;
SELECT
    r.response_id,
    r.question_number,
    q.question_text,
    r.selected_option_value,
    q.weightage,
    q.category_tag
FROM Question_Response r
JOIN Student_Assessment_Instance i
    ON i.instance_id = r.instance_id
JOIN Assessment_Question q
    ON q.template_id = i.template_id
    AND q.question_number = r.question_number
WHERE r.instance_id = 'INS006';
SELECT *
FROM Triage_Escalation
WHERE instance_id = 'INS006';
SELECT
    question_number,
    question_text,
    weightage,
    category_tag
FROM Assessment_Question
WHERE template_id = 'TPL001'
ORDER BY question_number;
SELECT *
FROM Question_Response
WHERE response_id = 'RSP006C';
SELECT *
FROM Question_Response
WHERE instance_id = 'INS006'
ORDER BY question_number;
UPDATE Question_Response
SET question_number = 4
WHERE response_id = 'RSP006C'
  AND instance_id = 'INS006';
  SELECT *
FROM Question_Response
WHERE instance_id = 'INS006'
ORDER BY question_number;
UPDATE Student_Assessment_Instance
SET status = 'In Progress'
WHERE instance_id = 'INS006';
CALL sp_complete_assessment('INS006');
SELECT *
FROM Triage_Escalation
WHERE instance_id = 'INS006';
SET @assigned = 0;
SET @unassigned = 0;

CALL sp_assign_counsellors_to_escalations(@assigned, @unassigned);

SELECT
    @assigned AS assigned,
    @unassigned AS unassigned;
    SELECT *
FROM Triage_Escalation
WHERE instance_id = 'INS006';
DROP TRIGGER IF EXISTS trg_instance_after_update;
DELIMITER $$
CREATE TRIGGER trg_instance_after_update
AFTER UPDATE ON Student_Assessment_Instance
FOR EACH ROW
BEGIN
    DECLARE v_next      INT;
    DECLARE v_current   VARCHAR(20);
    DECLARE v_open_esc  INT;
 
    IF OLD.status <> 'Completed'
       AND NEW.status = 'Completed'
       AND NEW.risk_level IS NOT NULL THEN
 
        -- (a) raise an escalation for High / Critical results
        IF NEW.risk_level IN ('High', 'Critical') AND NEW.total_score IS NOT NULL THEN
            SET v_next = (SELECT COALESCE(MAX(CAST(SUBSTRING(escalation_id, 4) AS UNSIGNED)), 0) + 1
                          FROM   Triage_Escalation);
 
            INSERT INTO Triage_Escalation
                   (escalation_id, instance_id, trigger_type, calculated_risk_score,
                    escalation_priority, escalation_status)
            VALUES (CONCAT('ESC', LPAD(v_next, 3, '0')),
                    NEW.instance_id,
                    IF(fn_derive_risk_level(NEW.total_score, 0) = NEW.risk_level,
                       'Score Threshold', 'Critical Item Response'),
                    NEW.total_score,
                    IF(NEW.risk_level = 'Critical', 'Urgent', 'High'),
                    'Open');
        END IF;
 
        -- (b) keep the student's current risk level up to date
        SET v_current  = (SELECT current_risk_level
                          FROM   Student
                          WHERE  student_id = NEW.student_id);
 
        SET v_open_esc = (SELECT COUNT(*)
                          FROM   Triage_Escalation e
                          JOIN   Student_Assessment_Instance i ON i.instance_id = e.instance_id
                          WHERE  i.student_id = NEW.student_id
                            AND  e.escalation_status IN ('Open', 'In Progress'));
 
        IF FIELD(NEW.risk_level, 'Low', 'Moderate', 'High', 'Critical')
             >= FIELD(v_current,  'Low', 'Moderate', 'High', 'Critical')
           OR v_open_esc = 0 THEN
            UPDATE Student
            SET    current_risk_level = NEW.risk_level
            WHERE  student_id = NEW.student_id;
        END IF;
    END IF;
END $$
DELIMITER ;
SHOW TRIGGERS
WHERE `Table` = 'Student_Assessment_Instance';
SHOW CREATE TRIGGER trg_instance_after_update;
UPDATE Student_Assessment_Instance
SET status = 'In Progress'
WHERE instance_id = 'INS006';
CALL sp_complete_assessment('INS006');
SELECT *
FROM Triage_Escalation
WHERE instance_id = 'INS006';

SELECT student_id, current_risk_level
FROM Student
WHERE student_id = 'STU005';
DELIMITER ;
DELIMITER $$
CREATE TRIGGER trg_booking_before_insert
BEFORE INSERT ON Booking
FOR EACH ROW
BEGIN
    DECLARE v_availability VARCHAR(20);
 
    IF NEW.booking_status IN ('Requested', 'Scheduled') THEN
 
        SET v_availability = (SELECT availability_status
                              FROM   Counsellor
                              WHERE  counsellor_id = NEW.counsellor_id);
 
        IF v_availability = 'On Leave' THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Counsellor is on leave and cannot take new bookings';
        END IF;
 
        IF fn_counsellor_open_slots(NEW.counsellor_id) = 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Counsellor has reached the maximum caseload';
        END IF;
 
        IF EXISTS (SELECT 1
                   FROM   Booking b
                   WHERE  b.counsellor_id  = NEW.counsellor_id
                     AND  b.booking_status IN ('Requested', 'Scheduled')
                     AND  NEW.scheduled_start < b.scheduled_end
                     AND  NEW.scheduled_end   > b.scheduled_start) THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Counsellor already has a booking that overlaps this time slot';
        END IF;
    END IF;
END $$
DELIMITER ;
DESCRIBE Booking;
SELECT counsellor_id, availability_status
FROM Counsellor
WHERE counsellor_id = 'COU004';
SELECT booking_id
FROM Booking
WHERE booking_id = 'BKGTEST01';
INSERT INTO Booking
(booking_id, student_id, counsellor_id, booking_date,
 scheduled_start, scheduled_end, booking_status, urgency_level)
VALUES
('BKGTEST01', 'STU005', 'COU004', '2026-12-01',
 '2026-12-01 11:00:00', '2026-12-01 12:00:00',
 'Requested', 'High');
 INSERT INTO Booking
(booking_id, student_id, counsellor_id, booking_date,
 scheduled_start, scheduled_end, booking_status, urgency_level)
VALUES
('BKGTEST02', 'STU005', 'COU003', '2026-10-14',
 '2026-10-14 11:30:00', '2026-10-14 12:30:00',
 'Requested', 'High');
drop procedure if exists sp_assign_counsellors_to_escalations;
 DELIMITER $$
CREATE PROCEDURE sp_assign_counsellors_to_escalations(
    OUT p_assigned    INT,
    OUT p_unassigned  INT
)
BEGIN
    DECLARE v_done        TINYINT DEFAULT 0;
    DECLARE v_esc         VARCHAR(30);
    DECLARE v_student     VARCHAR(30);
    DECLARE v_type         VARCHAR(50);
    DECLARE v_created     DATETIME;
    DECLARE v_priority    VARCHAR(20);
    DECLARE v_counsellor  VARCHAR(30);
    DECLARE v_next        INT;
    DECLARE v_slot        DATETIME;
 
    DECLARE cur_open_escalations CURSOR FOR
        SELECT e.escalation_id, i.student_id, t.assessment_type,
               e.created_at, e.escalation_priority
        FROM   Triage_Escalation e
        JOIN   Student_Assessment_Instance i ON i.instance_id = e.instance_id
        JOIN   Assessment_Template t         ON t.template_id = i.template_id
        WHERE  e.escalation_status = 'Open'
          AND  NOT EXISTS (SELECT 1
                           FROM   Booking b
                           WHERE  b.student_id     = i.student_id
                             AND  b.created_at    >= e.created_at
                             AND  b.booking_status <> 'Cancelled')
        ORDER BY FIELD(e.escalation_priority, 'Urgent', 'High', 'Medium', 'Low'),
                 e.created_at;
 
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
 
    SET p_assigned   = 0;
    SET p_unassigned = 0;
 
    OPEN cur_open_escalations;
 
    esc_loop: LOOP
        FETCH cur_open_escalations
         INTO v_esc, v_student, v_type, v_created, v_priority;
 
        IF v_done = 1 THEN
            LEAVE esc_loop;
        END IF;
 
        -- Inner block: any error (e.g. booking trigger rejects the slot)
        -- counts as "unassigned" and the loop carries on with the next row.
        BEGIN
            DECLARE EXIT HANDLER FOR SQLEXCEPTION
                SET p_unassigned = p_unassigned + 1;
 
            -- Scalar subquery (not SELECT INTO) so "no counsellor" gives
            -- NULL instead of raising NOT FOUND and ending the loop.
            SET v_counsellor =
                (SELECT c.counsellor_id
                 FROM   Counsellor c
                 WHERE  c.availability_status <> 'On Leave'
                   AND  fn_counsellor_open_slots(c.counsellor_id) > 0
                 ORDER BY EXISTS (SELECT 1
                                  FROM   Counsellor_Specialties s
                                  WHERE  s.counsellor_id = c.counsellor_id
                                    AND  s.specialty LIKE CONCAT('%', v_type, '%')) DESC,
                          fn_counsellor_open_slots(c.counsellor_id) DESC,
                          c.counsellor_id
                 LIMIT 1);
 
            IF v_counsellor IS NULL THEN
                SET p_unassigned = p_unassigned + 1;
            ELSE
                SET v_next = (SELECT COALESCE(MAX(CAST(SUBSTRING(booking_id, 4) AS UNSIGNED)), 0) + 1
                              FROM   Booking);
 
                -- Next day, one-hour slot starting 09:00..16:00. The start
                -- hour moves with each assignment so two cases that pick the
                -- same counsellor do not collide.
                SET v_slot = TIMESTAMP(DATE_ADD(DATE(v_created), INTERVAL 1 DAY),
                                       MAKETIME(9 + MOD(p_assigned, 8), 0, 0));
 
                INSERT INTO Booking
                       (booking_id, student_id, counsellor_id, booking_date,
                        scheduled_start, scheduled_end, booking_status, urgency_level)
                VALUES (CONCAT('BKG', LPAD(v_next, 3, '0')),
                        v_student,
                        v_counsellor,
                        DATE(v_slot),
                        v_slot,
                        DATE_ADD(v_slot, INTERVAL 1 HOUR),
                        'Requested',
                        CASE v_priority
                            WHEN 'Urgent' THEN 'Urgent'
                            WHEN 'High'   THEN 'High'
                            ELSE 'Standard'
                        END);
 
                UPDATE Triage_Escalation
                SET    escalation_status = 'In Progress'
                WHERE  escalation_id = v_esc;
 
                SET p_assigned = p_assigned + 1;
            END IF;
        END;
    END LOOP esc_loop;
 
    CLOSE cur_open_escalations;
END $$
delimiter ;
SET @assigned = 0;
SET @unassigned = 0;

CALL sp_assign_counsellors_to_escalations(@assigned, @unassigned);

SELECT @assigned AS assigned, @unassigned AS unassigned;
SELECT escalation_id, escalation_status
FROM Triage_Escalation
ORDER BY escalation_id;
SELECT booking_id, student_id, counsellor_id,
       scheduled_start, scheduled_end, booking_status
FROM Booking
WHERE booking_id >= 'BKG006'
ORDER BY booking_id;
SELECT booking_id, student_id, counsellor_id, created_at
FROM Booking
WHERE booking_id IN ('BKG006', 'BKG007');
SELECT TABLE_NAME, ENGINE
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME IN ('Booking', 'Triage_Escalation');
  SELECT escalation_id, instance_id, escalation_status, created_at
FROM Triage_Escalation
ORDER BY escalation_id;
-- for ss
START TRANSACTION;

UPDATE Booking
SET booking_status = 'Cancelled'
WHERE booking_id IN ('BKG006', 'BKG007');

UPDATE Triage_Escalation
SET escalation_status = 'Open'
WHERE escalation_id IN ('ESC005', 'ESC006');

SET @assigned = 0;
SET @unassigned = 0;

CALL sp_assign_counsellors_to_escalations(@assigned, @unassigned);

SELECT @assigned AS assigned, @unassigned AS unassigned;

ROLLBACK;
SELECT session_id, booking_id, follow_up_required, follow_up_date
FROM Counselling_Session
WHERE session_id IN ('SES001', 'SES002');
SELECT booking_id, student_id, counsellor_id,
       scheduled_start, scheduled_end, booking_status
FROM Booking
WHERE booking_id IN ('BKG001', 'BKG002');
DELIMITER $$
CREATE PROCEDURE sp_schedule_followups(
    IN  p_as_of       DATE,
    IN  p_days_ahead  INT,
    OUT p_created     INT,
    OUT p_skipped     INT
)
BEGIN
    DECLARE v_done        TINYINT DEFAULT 0;
    DECLARE v_student     VARCHAR(30);
    DECLARE v_counsellor  VARCHAR(30);
    DECLARE v_followup    DATE;
    DECLARE v_next        INT;
 
    DECLARE cur_followups CURSOR FOR
        SELECT b.student_id, b.counsellor_id, cs.follow_up_date
        FROM   Counselling_Session cs
        JOIN   Booking b ON b.booking_id = cs.booking_id
        WHERE  cs.follow_up_required = 'Yes'
          AND  cs.follow_up_date BETWEEN p_as_of
                                     AND DATE_ADD(p_as_of, INTERVAL p_days_ahead DAY)
          AND  NOT EXISTS (SELECT 1
                           FROM   Booking nb
                           WHERE  nb.student_id     = b.student_id
                             AND  nb.counsellor_id  = b.counsellor_id
                             AND  DATE(nb.scheduled_start) = cs.follow_up_date
                             AND  nb.booking_status <> 'Cancelled')
        ORDER BY cs.follow_up_date;
 
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
 
    SET p_created = 0;
    SET p_skipped = 0;
 
    OPEN cur_followups;
 
    followup_loop: LOOP
        FETCH cur_followups INTO v_student, v_counsellor, v_followup;
 
        IF v_done = 1 THEN
            LEAVE followup_loop;
        END IF;
 
        BEGIN
            -- trg_booking_before_insert raises an error when the counsellor
            -- cannot take the booking; count it and move to the next row.
            DECLARE EXIT HANDLER FOR SQLEXCEPTION
                SET p_skipped = p_skipped + 1;
 
            SET v_next = (SELECT COALESCE(MAX(CAST(SUBSTRING(booking_id, 4) AS UNSIGNED)), 0) + 1
                          FROM   Booking);
 
            INSERT INTO Booking
                   (booking_id, student_id, counsellor_id, booking_date,
                    scheduled_start, scheduled_end, booking_status, urgency_level)
            VALUES (CONCAT('BKG', LPAD(v_next, 3, '0')),
                    v_student,
                    v_counsellor,
                    v_followup,
                    TIMESTAMP(v_followup, '10:00:00'),
                    TIMESTAMP(v_followup, '11:00:00'),
                    'Requested',
                    'Standard');
 
            SET p_created = p_created + 1;
        END;
    END LOOP followup_loop;
 
    CLOSE cur_followups;
END $$
DELIMITER ;
SET @created = 0;
SET @skipped = 0;
CALL sp_schedule_followups('2026-10-10', 14, @created, @skipped);
SELECT @created AS created, @skipped AS skipped;
SELECT booking_id, student_id, counsellor_id,
       booking_date, scheduled_start, scheduled_end,
       booking_status, urgency_level
FROM Booking
WHERE booking_date IN ('2026-10-15', '2026-10-23')
ORDER BY booking_date;











