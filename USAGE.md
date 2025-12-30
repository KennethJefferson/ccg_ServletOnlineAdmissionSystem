# Online Admission System - Usage Guide

## Quick Start

### 1. Prerequisites

- Java JDK 8 or higher
- PostgreSQL 10 or higher
- GlassFish Server 5.x or Apache Tomcat 9.x
- NetBeans IDE (recommended) or Eclipse

### 2. Database Setup

1. Install PostgreSQL and start the server

2. Create the databases:
```sql
CREATE DATABASE onlineadm;
CREATE DATABASE admin;
```

3. Run the SQL script:
```bash
psql -U postgres -f sql/create_database.sql
```

4. Update `global.properties` with your database credentials:
```properties
jdbc_driver=org.postgresql.Driver
onlineadm_db_url=jdbc:postgresql://localhost:5432/onlineadm
onlineadm_db_user=postgres
onlineadm_db_password=your_password
admin_db_url=jdbc:postgresql://localhost:5432/admin
admin_db_user=postgres
admin_db_password=your_password
```

### 3. Required Libraries

Add these JAR files to your project's `WEB-INF/lib/` folder:

| Library | Purpose | Download |
|---------|---------|----------|
| postgresql-42.x.x.jar | PostgreSQL JDBC Driver | [Maven Central](https://mvnrepository.com/artifact/org.postgresql/postgresql) |
| commons-fileupload-1.x.jar | File Upload Support | [Apache Commons](https://commons.apache.org/proper/commons-fileupload/) |
| commons-io-2.x.jar | IO Utilities | [Apache Commons](https://commons.apache.org/proper/commons-io/) |
| javax.mail.jar | Email Notifications | [Oracle](https://javaee.github.io/javamail/) |
| activation.jar | JavaBeans Activation | [Maven Central](https://mvnrepository.com/artifact/javax.activation/activation) |

### 4. Deployment

1. Build the project in your IDE
2. Deploy WAR file to GlassFish/Tomcat
3. Access at `http://localhost:8080/OnlineAdmission/`

---

## User Workflows

### Student Registration

1. Navigate to **Registration** page
2. Enter:
   - Marksheet Number (SSC/10th grade) - This becomes your username
   - First Name, Last Name, Middle Name
   - Father's Name, Mother's Name
   - Mobile Number - This becomes your password
   - Email Address
3. Click **Register**
4. You'll receive a confirmation message

### Student Login & Form Submission

1. **Login**
   - Username: Your Marksheet Number
   - Password: Your Mobile Number

2. **Select College & Institute**
   - Choose college type from dropdown
   - Select specific institute (cascading dropdown)
   - Click **Continue**

3. **Accept Agreement**
   - Read the terms and instructions
   - Click **I Agree**

4. **Fill General Information**
   - Personal details (Aadhar, GRN, DOB, etc.)
   - Address details (Local, Permanent, Native)
   - Category information
   - Click **Save & Next**

5. **Fill Educational Details**
   - SSC/HSC marks and certificate numbers
   - Upload photo (JPG/PNG, max 30KB)
   - Upload certificates (PDF, max 100KB each)
   - Click **Save & Next**

6. **Select Course**
   - Choose desired course from dropdown
   - Click **Submit & Generate Form**
   - Note down your Form Number

7. **Pay Prospectus Fee**
   - Select payment method
   - Click **Pay Now** (Rs. 100)
   - Complete payment on bank portal

8. **Print Application Form**
   - Click **Print Form**
   - Take printout for college visit

### Checking Form Status

1. Login to the portal
2. Navigate to **Form Status** tab
3. View current status:
   - **Pending** - Awaiting verification
   - **Verified** - Eligible for merit list
   - **Rejected** - See reason and resubmit

---

## Admin Workflows

### Form Verification

1. **Login as Admin/User**
   - Use admin credentials

2. **Search for Forms**
   - Navigate to **Web Form List**
   - Search by Form Number, Marksheet Number, or Name
   - Click on student link to view details

3. **Verify or Reject**
   - Review student details and documents
   - Click **Verify Form** if correct
   - Or enter rejection reason and click **Reject Form**
   - Student receives email notification

### Generate Merit List

1. Navigate to **Merit List Criteria**
2. Select filters:
   - College/Institute Type
   - Institute
   - Course/Stream
   - Category (Open, SC, ST, OBC, etc.)
   - Student Type (Regular, Repeater, CAP)
3. Click **Generate Merit List**
4. View, print, or export results

---

## File Upload Guidelines

### Photo Upload
- **Format**: JPG, JPEG, or PNG
- **Size**: Maximum 30KB
- **Dimensions**: Passport size recommended
- **Requirements**: Clear, recent photo with white background

### Certificate Upload
- **Format**: PDF only
- **Size**: Maximum 100KB per file
- **Required Documents**:
  - SSC Marksheet
  - HSC Marksheet (for Degree/PG)
  - Caste Certificate (if applicable)
  - Leaving Certificate

---

## Troubleshooting

### Database Connection Error
- Verify PostgreSQL is running
- Check `global.properties` credentials
- Ensure JDBC driver is in classpath

### File Upload Fails
- Check file size limits
- Verify file format (JPG/PNG for photos, PDF for certificates)
- Ensure `uploads` folder exists and is writable

### Email Not Sending
- Configure SMTP settings in `VerifyForm.java`
- Use app-specific password for Gmail
- Check firewall/proxy settings

### Form Number Not Generating
- Ensure educational details are saved
- Check for duplicate form for same course
- Verify database connection

---

## Contact & Support

- **Email**: support@onlineadmission.edu
- **Helpline**: 1800-XXX-XXXX
- **Working Hours**: 9 AM - 6 PM (Monday - Saturday)
