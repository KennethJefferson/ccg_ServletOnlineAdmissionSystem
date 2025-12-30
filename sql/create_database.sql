-- Online Admission System Database Setup
-- PostgreSQL Database Creation Script

-- Create the main database for student data
CREATE DATABASE onlineadm;

-- Create the admin database for master data
CREATE DATABASE admin;

-- Connect to onlineadm database and create tables
\c onlineadm;

-- Student Registration Table
-- Stores authentication credentials and basic registration info
CREATE TABLE std_registration (
    marksheet_no VARCHAR(50) PRIMARY KEY,
    last_name VARCHAR(100) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    middle_name VARCHAR(100),
    father_name VARCHAR(100),
    mother_name VARCHAR(100),
    mobile_no VARCHAR(15) NOT NULL,
    email_id VARCHAR(100),
    registration_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_marksheet PRIMARY KEY (marksheet_no)
);

-- Student General Information Table
-- Stores detailed personal information
CREATE TABLE std_general_info (
    marksheet_no VARCHAR(50) PRIMARY KEY,
    aadhar_no VARCHAR(12),
    grn_no VARCHAR(50),
    student_id VARCHAR(50),
    permanent_address TEXT,
    permanent_city VARCHAR(100),
    permanent_state VARCHAR(100),
    permanent_pincode VARCHAR(10),
    local_address TEXT,
    local_city VARCHAR(100),
    local_state VARCHAR(100),
    local_pincode VARCHAR(10),
    native_address TEXT,
    native_city VARCHAR(100),
    native_state VARCHAR(100),
    native_pincode VARCHAR(10),
    birth_date DATE,
    birth_place VARCHAR(100),
    gender VARCHAR(10),
    no_of_children INTEGER DEFAULT 0,
    caste VARCHAR(50),
    sub_caste VARCHAR(50),
    religion VARCHAR(50),
    nationality VARCHAR(50) DEFAULT 'Indian',
    mother_tongue VARCHAR(50),
    parent_mobile VARCHAR(15),
    parent_email VARCHAR(100),
    last_college_attended VARCHAR(200),
    is_maharashtra_student VARCHAR(5) DEFAULT 'Yes',
    is_voter VARCHAR(5) DEFAULT 'No',
    voter_state VARCHAR(100),
    voter_district VARCHAR(100),
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    modified_date TIMESTAMP,
    CONSTRAINT fk_general_reg FOREIGN KEY (marksheet_no) REFERENCES std_registration(marksheet_no)
);

-- Educational Details Table
-- Stores academic information (varies by institute type)
CREATE TABLE edu_detail (
    marksheet_no VARCHAR(50),
    form_no VARCHAR(50),
    institute_code VARCHAR(20),
    pre_enrollment_no VARCHAR(50),
    ssc_month_year VARCHAR(20),
    ssc_certificate_no VARCHAR(50),
    ssc_marks_obtained INTEGER,
    ssc_marks_outof INTEGER,
    ssc_percentage DECIMAL(5,2),
    ssc_first_attempt VARCHAR(5),
    hsc_month_year VARCHAR(20),
    hsc_certificate_no VARCHAR(50),
    hsc_marks_obtained INTEGER,
    hsc_marks_outof INTEGER,
    hsc_percentage DECIMAL(5,2),
    hsc_first_attempt VARCHAR(5),
    hsc_stream VARCHAR(50),
    category_group VARCHAR(10),
    sub_category VARCHAR(50),
    maths_marks INTEGER,
    science_marks INTEGER,
    english_marks INTEGER,
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    modified_date TIMESTAMP,
    PRIMARY KEY (marksheet_no, form_no),
    CONSTRAINT fk_edu_reg FOREIGN KEY (marksheet_no) REFERENCES std_registration(marksheet_no)
);

-- Application Form Table
-- Stores course selection and form status
CREATE TABLE app_frm (
    form_no VARCHAR(50) PRIMARY KEY,
    marksheet_no VARCHAR(50) NOT NULL,
    institute_code VARCHAR(20) NOT NULL,
    course_name VARCHAR(100),
    application_form_no VARCHAR(50),
    serial_no INTEGER,
    verified VARCHAR(20) DEFAULT 'Pending',
    verification_remarks TEXT,
    application_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    payment_status VARCHAR(20) DEFAULT 'Pending',
    payment_date TIMESTAMP,
    transaction_id VARCHAR(100),
    CONSTRAINT fk_app_reg FOREIGN KEY (marksheet_no) REFERENCES std_registration(marksheet_no)
);

-- Upload File Table
-- Stores paths to uploaded documents
CREATE TABLE upload_file (
    marksheet_no VARCHAR(50) PRIMARY KEY,
    institute_code VARCHAR(20),
    img_name VARCHAR(255),
    ssc_certificate VARCHAR(255),
    hsc_certificate VARCHAR(255),
    caste_certificate VARCHAR(255),
    sports_certificate VARCHAR(255),
    domicile_certificate VARCHAR(255),
    income_certificate VARCHAR(255),
    leaving_certificate VARCHAR(255),
    upload_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_upload_reg FOREIGN KEY (marksheet_no) REFERENCES std_registration(marksheet_no)
);

-- Connect to admin database and create master tables
\c admin;

-- Institute Type Table
-- Groups institutes under colleges
CREATE TABLE institute_type (
    institute_type VARCHAR(10) PRIMARY KEY,
    institute_name VARCHAR(200) NOT NULL,
    description TEXT,
    is_active VARCHAR(5) DEFAULT 'Yes'
);

-- Institute Master Table
-- Details of individual institutes
CREATE TABLE institute_master (
    institute_code VARCHAR(20) PRIMARY KEY,
    institute_type VARCHAR(10) NOT NULL,
    institute_name VARCHAR(200) NOT NULL,
    address TEXT,
    city VARCHAR(100),
    contact_no VARCHAR(15),
    email VARCHAR(100),
    is_active VARCHAR(5) DEFAULT 'Yes',
    CONSTRAINT fk_inst_type FOREIGN KEY (institute_type) REFERENCES institute_type(institute_type)
);

-- Streams Table
-- Available streams/courses for each institute
CREATE TABLE streams (
    stream_code VARCHAR(20) PRIMARY KEY,
    institute_code VARCHAR(20) NOT NULL,
    stream_name VARCHAR(100) NOT NULL,
    year_name VARCHAR(50),
    intake_capacity INTEGER,
    is_active VARCHAR(5) DEFAULT 'Yes',
    CONSTRAINT fk_stream_inst FOREIGN KEY (institute_code) REFERENCES institute_master(institute_code)
);

-- URL Mapping Table
-- Maps institutes to their specific JSP pages
CREATE TABLE get_url (
    institute_code VARCHAR(20) PRIMARY KEY,
    url_name VARCHAR(255) NOT NULL,
    description TEXT,
    CONSTRAINT fk_url_inst FOREIGN KEY (institute_code) REFERENCES institute_master(institute_code)
);

-- Insert sample data for institute types (colleges)
INSERT INTO institute_type (institute_type, institute_name, description) VALUES
('A', 'Arts and Commerce College', 'Arts and Commerce streams'),
('B', 'Science College', 'Science and Technology streams'),
('C', 'Post Graduation College', 'Post Graduate programs');

-- Insert sample institutes
INSERT INTO institute_master (institute_code, institute_type, institute_name, city) VALUES
('10', 'A', 'Junior Arts College', 'Mumbai'),
('20', 'A', 'Degree Arts College', 'Mumbai'),
('30', 'B', 'Degree Science College', 'Mumbai'),
('40', 'B', 'Junior Science College', 'Mumbai'),
('50', 'C', 'PG Science College', 'Mumbai');

-- Insert URL mappings for educational details pages
INSERT INTO get_url (institute_code, url_name, description) VALUES
('10', 'jsp/juniorEduInfo.jsp', 'Junior College Educational Details'),
('20', 'jsp/degEduInfo.jsp', 'Degree College Educational Details'),
('30', 'jsp/degEduInfo.jsp', 'Degree Science Educational Details'),
('40', 'jsp/juniorEduInfo.jsp', 'Junior Science Educational Details'),
('50', 'jsp/pgEduInfo.jsp', 'Post Graduate Educational Details');

-- Insert sample streams
INSERT INTO streams (stream_code, institute_code, stream_name, year_name) VALUES
('ARTS1', '20', 'B.A. First Year', 'First Year'),
('ARTS2', '20', 'B.A. Second Year', 'Second Year'),
('ARTS3', '20', 'B.A. Third Year', 'Third Year'),
('COM1', '20', 'B.Com First Year', 'First Year'),
('SCI1', '30', 'B.Sc First Year', 'First Year'),
('SCI2', '30', 'B.Sc Second Year', 'Second Year');
