# CLAUDE.md - AI Assistant Instructions for Online Admission System

## Project Overview

This is a **Java Servlets and JSP** based Online Admission System for degree colleges. The system allows students to register, fill admission forms, upload documents, pay fees, and track their application status.

## Tech Stack

- **Backend**: Java Servlets, JSP, JDBC
- **Database**: PostgreSQL (two databases: `onlineadm` for student data, `admin` for master data)
- **Frontend**: HTML5, CSS3, JavaScript, AJAX
- **File Upload**: Apache Commons FileUpload
- **Email**: JavaMail API for notifications
- **Server**: GlassFish or Apache Tomcat

## Key Architecture Patterns

### MVC-like Separation
- **Model**: Java classes in `src/business/` package handle business logic
- **View**: JSP files in `web/jsp/` render the UI
- **Controller**: Servlet-like logic embedded in JSP scriptlets

### Database Access Pattern
- Use `DBConnection.getOnlineAdmConnection()` for student data (registration, forms, uploads)
- Use `DBConnection.getAdminConnection()` for master data (institutes, streams, URLs)
- Always close resources in `finally` blocks

### Session Management
Key session attributes used throughout:
- `userId` - Student's marksheet number (username)
- `userName` - Student's display name
- `instituteCode` - Selected institute code
- `formNo` - Generated application form number
- `userRole` - "student", "user", or "admin"

## File Structure

```
Project_ServletOnlineAdmissionSystem/
├── global.properties          # Database configuration
├── sql/create_database.sql    # Database schema
├── src/
│   ├── business/              # Business logic classes
│   │   ├── AdminController.java
│   │   ├── GenerateFormNumber.java
│   │   ├── UploadController.java
│   │   └── VerifyForm.java
│   └── databasefile/
│       └── DBConnection.java  # Database connections
├── web/
│   ├── css/style.css          # Main styles
│   ├── js/
│   │   ├── ajax.js            # AJAX utilities
│   │   └── formcheck_online.js # Form validation
│   ├── jsp/                   # JSP pages
│   │   ├── stdBasicInfo.jsp   # General info form
│   │   ├── degEduInfo.jsp     # Degree college edu details
│   │   ├── juniorEduInfo.jsp  # Junior college edu details
│   │   ├── pgEduInfo.jsp      # PG edu details
│   │   ├── course.jsp         # Course selection
│   │   ├── pay.jsp            # Payment gateway
│   │   ├── paySuccess.jsp     # Payment success
│   │   ├── payFail.jsp        # Payment failure
│   │   ├── print_dp.jsp       # Print application
│   │   ├── formStatus.jsp     # Student form status
│   │   ├── webFormList.jsp    # Admin form search
│   │   ├── verifyForm.jsp     # Verification handler
│   │   ├── rejectForm.jsp     # Rejection handler
│   │   ├── meritListCriteria.jsp # Merit list filters
│   │   └── meritList.jsp      # Merit list report
│   ├── WEB-INF/web.xml        # Deployment descriptor
│   └── *.jsp                  # Root-level JSP pages
└── README.md
```

## Key Workflows

### Student Registration Flow
1. `registration.jsp` - Student enters details
2. `valregistration.jsp` - Validates and stores in `std_registration`
3. Redirect to login

### Admission Form Flow
1. `login.jsp` -> `vallogin.jsp` -> `success.jsp`
2. `collegeSelection.jsp` - Select college and institute (cascading dropdown)
3. `agreement.jsp` - Accept terms
4. `stdBasicInfo.jsp` -> `insertBasic.jsp` - General information
5. `degEduInfo.jsp` (or junior/pg) -> `insertEdu.jsp` - Educational details
6. `course.jsp` - Select course and generate form number
7. `pay.jsp` -> `paySuccess.jsp` - Pay prospectus fee
8. `print_dp.jsp` - Print application form

### Admin Verification Flow
1. Login as user/admin role
2. `webFormList.jsp` - Search forms
3. View educational details page with verify/reject buttons
4. `verifyForm.jsp` or `rejectForm.jsp` - Update status and send email

## Important Classes

### GenerateFormNumber.java
Generates unique form numbers in format: `[COURSE_PREFIX]WEB[SEQUENTIAL_NUMBER]`

### VerifyForm.java
- `verify(request, response)` - Verifies form and sends email
- `reject(request, response)` - Rejects form with reason and sends email

### UploadController.java
Handles file uploads with validation:
- Photos: JPG/PNG, max 30KB
- Certificates: PDF, max 100KB

## Database Tables

### onlineadm database
- `std_registration` - Student credentials
- `std_general_info` - Personal details
- `edu_detail` - Educational marks and info
- `app_frm` - Application forms with status
- `upload_file` - Uploaded document paths

### admin database
- `institute_type` - College types
- `institute_master` - Individual institutes
- `streams` - Available courses per institute
- `get_url` - URL mapping for dynamic page loading

## Common Tasks

### Adding a New Institute
1. Insert into `institute_type` if new college type
2. Insert into `institute_master` with unique code
3. Insert into `get_url` for educational details page mapping
4. Insert into `streams` for available courses

### Modifying Form Fields
1. Add column to relevant table in SQL
2. Update the JSP form with new input field
3. Update the corresponding insert/update JSP
4. Update business classes if needed

### Email Configuration
Update SMTP settings in `VerifyForm.java`:
```java
private static final String SMTP_HOST = "smtp.gmail.com";
private static final String SMTP_PORT = "587";
private static final String EMAIL_FROM = "your_email@domain.com";
private static final String EMAIL_PASSWORD = "your_app_password";
```

## Security Notes

- Passwords stored as plain text (mobile numbers) - for production, implement hashing
- Payment gateway encryption key must be configured properly
- Session validation required on all protected pages
- File upload validation implemented for type and size

## Dependencies

Required JAR files in `WEB-INF/lib/`:
- `postgresql-42.x.x.jar` - PostgreSQL JDBC driver
- `commons-fileupload-1.x.jar` - File upload
- `commons-io-2.x.jar` - IO utilities
- `javax.mail.jar` - Email support
- `activation.jar` - JavaBeans Activation Framework
