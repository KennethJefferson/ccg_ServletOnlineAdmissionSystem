# Online Admission System

A comprehensive web-based admission management system for degree colleges built using Java Servlets and JSP.

## Overview

This system allows students who have passed HSC (12th Standard) to apply for admission to various degree colleges online. Students can complete their admission forms, upload required documents, pay prospectus fees, and track their application status through this portal.

## Features

### Student Features
- **Registration & Authentication**
  - Secure registration with marksheet number as username
  - Mobile number as password for easy remembrance
  - Forgot password/username recovery

- **Multi-Institute Support**
  - Cascading dropdown for college and institute selection
  - Different educational detail forms for Junior, Degree, and PG colleges

- **Form Management**
  - General information form with address details
  - Educational details form with mark entry
  - Category-based document requirements

- **Document Upload**
  - Passport photo upload (JPG/PNG, max 30KB)
  - Certificate upload (PDF format, max 100KB)
  - SSC, HSC, Caste, and other certificate uploads

- **Course Selection & Form Generation**
  - Dynamic course listing based on institute
  - Automatic unique form number generation

- **Payment Integration**
  - SBI/Bank payment gateway integration
  - Order number generation
  - Transaction tracking and status updates
  - Payment success/failure handling

- **Print & Reports**
  - Print application form with all details
  - Form status tracking for students

### Admin Features
- **Form Verification**
  - Search forms by form number, marksheet, or name
  - Verify or reject applications with reasons
  - Email notifications to students

- **Merit List Generation**
  - Filter by institute, course, category, student type
  - Marks conversion to standard 650 scale
  - Export to CSV functionality
  - Print-ready reports

## Technology Stack

- **Backend**: Java Servlets, JSP, JDBC
- **Database**: PostgreSQL (dual database architecture)
- **Frontend**: HTML5, CSS3, JavaScript
- **AJAX**: XMLHttpRequest for cascading dropdowns
- **File Upload**: Apache Commons FileUpload
- **Email**: JavaMail API for notifications
- **Server**: GlassFish or Apache Tomcat

## Project Structure

```
Project_ServletOnlineAdmissionSystem/
├── global.properties              # Database configuration
├── sql/
│   └── create_database.sql        # Database schema
├── src/
│   ├── business/
│   │   ├── AdminController.java   # Authentication & validation
│   │   ├── GenerateFormNumber.java # Form number generation
│   │   ├── UploadController.java  # File upload handling
│   │   └── VerifyForm.java        # Verification with email
│   └── databasefile/
│       └── DBConnection.java      # Database connections
├── web/
│   ├── css/style.css              # Stylesheets
│   ├── js/
│   │   ├── ajax.js                # AJAX utilities
│   │   └── formcheck_online.js    # Form validation
│   ├── jsp/
│   │   ├── stdBasicInfo.jsp       # General info form
│   │   ├── insertBasic.jsp        # Save general info
│   │   ├── degEduInfo.jsp         # Degree college edu details
│   │   ├── juniorEduInfo.jsp      # Junior college edu details
│   │   ├── pgEduInfo.jsp          # PG edu details
│   │   ├── insertEdu.jsp          # Save edu details
│   │   ├── upload.jsp             # File upload popup
│   │   ├── course.jsp             # Course selection
│   │   ├── pay.jsp                # Payment gateway
│   │   ├── paySuccess.jsp         # Payment success
│   │   ├── payFail.jsp            # Payment failure
│   │   ├── print_dp.jsp           # Print application
│   │   ├── formStatus.jsp         # Student form status
│   │   ├── webFormList.jsp        # Admin form search
│   │   ├── verifyForm.jsp         # Verification handler
│   │   ├── rejectForm.jsp         # Rejection handler
│   │   ├── meritListCriteria.jsp  # Merit list filters
│   │   └── meritList.jsp          # Merit list report
│   ├── WEB-INF/
│   │   └── web.xml                # Deployment descriptor
│   ├── index.jsp                  # Landing page
│   ├── registration.jsp           # Student registration
│   ├── login.jsp                  # Student login
│   ├── collegeSelection.jsp       # College/Institute selection
│   ├── agreement.jsp              # Agreement/Instructions
│   ├── menuHover.jsp              # Navigation menu
│   └── logout.jsp                 # Logout handler
├── CLAUDE.md                      # AI assistant instructions
├── USAGE.md                       # Detailed usage guide
├── CHANGELOG.md                   # Version history
└── README.md                      # This file
```

## Database Setup

1. Install PostgreSQL and create two databases:
   ```sql
   CREATE DATABASE onlineadm;
   CREATE DATABASE admin;
   ```

2. Run the SQL script:
   ```bash
   psql -U postgres -f sql/create_database.sql
   ```

3. Update `global.properties` with your database credentials:
   ```properties
   jdbc_driver=org.postgresql.Driver
   onlineadm_db_url=jdbc:postgresql://localhost:5432/onlineadm
   onlineadm_db_user=postgres
   onlineadm_db_password=your_password
   admin_db_url=jdbc:postgresql://localhost:5432/admin
   admin_db_user=postgres
   admin_db_password=your_password
   ```

## Required Libraries

Add these JAR files to `WEB-INF/lib/`:

| Library | Version | Purpose |
|---------|---------|---------|
| postgresql | 42.x.x | PostgreSQL JDBC Driver |
| commons-fileupload | 1.x | File upload support |
| commons-io | 2.x | IO utilities |
| javax.mail | 1.6.x | Email notifications |
| activation | 1.1.x | JavaBeans Activation |

## Deployment

1. Build the project using your IDE (NetBeans/Eclipse)
2. Deploy WAR file to GlassFish or Tomcat server
3. Access at `http://localhost:8080/OnlineAdmission/`

## User Flow

### Student Journey
1. **Registration** - Register with marksheet number and personal details
2. **Login** - Uses marksheet number as username, mobile as password
3. **College Selection** - Select college and institute (cascading dropdown)
4. **Agreement** - Read and accept terms
5. **General Info** - Fill personal and address details
6. **Educational Details** - Fill SSC/HSC marks, upload documents
7. **Course Selection** - Select desired course, generate form number
8. **Payment** - Pay prospectus fee (Rs. 100)
9. **Print Form** - Take printout for college visit

### Admin Journey
1. **Login** - Login with admin credentials
2. **Search Forms** - Find applications by form number/marksheet/name
3. **Verify/Reject** - Review and update application status
4. **Generate Merit List** - Create reports with various filters

## Configuration

### Email Configuration (VerifyForm.java)
```java
private static final String SMTP_HOST = "smtp.gmail.com";
private static final String SMTP_PORT = "587";
private static final String EMAIL_FROM = "your_email@domain.com";
private static final String EMAIL_PASSWORD = "your_app_password";
```

### Payment Gateway (pay.jsp)
```java
String merchantId = "YOUR_MERCHANT_ID";
String merchantKey = "YOUR_ENCRYPTION_KEY";
```

## Project Status

**COMPLETE** - All features implemented:
- Student Registration & Login
- College/Institute Selection
- General Information Form
- Educational Details Form
- Document Upload
- Course Selection
- Form Number Generation
- Payment Gateway Integration
- Print Application Form
- Form Status Tracking
- Admin Verification/Rejection
- Email Notifications
- Merit List Generation

## Documentation

- **CLAUDE.md** - AI assistant instructions for development
- **USAGE.md** - Detailed step-by-step usage guide
- **CHANGELOG.md** - Version history and changes

## License

Educational Project - For learning purposes only.

## Credits

Based on Java Servlets Complete Course Bundle curriculum - Online Admission System Case Study.
