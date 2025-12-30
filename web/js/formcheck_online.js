/**
 * Online Admission System - Form Validation JavaScript
 * Validates all forms before submission
 */

/**
 * Main form validation function
 * @param {HTMLFormElement} form - The form to validate
 * @returns {boolean} - True if form is valid, false otherwise
 */
function checkForm(form) {
    var isValid = true;
    var errorMessages = [];

    // Get form name to determine which validations to apply
    var formName = form.name;

    // Registration form validation
    if (formName === 'registrationForm' || formName === 'ADMRegistrationForm') {
        isValid = validateRegistrationForm(form, errorMessages);
    }
    // Login form validation
    else if (formName === 'loginForm') {
        isValid = validateLoginForm(form, errorMessages);
    }
    // General information form validation
    else if (formName === 'generalInfoForm' || formName === 'stdBasicInfoForm') {
        isValid = validateGeneralInfoForm(form, errorMessages);
    }
    // Educational details form validation
    else if (formName === 'eduDetailForm') {
        isValid = validateEduDetailForm(form, errorMessages);
    }

    // Display error messages if any
    if (!isValid && errorMessages.length > 0) {
        alert(errorMessages.join('\n'));
    }

    return isValid;
}

/**
 * Validate registration form
 */
function validateRegistrationForm(form, errors) {
    var valid = true;

    // Marksheet number
    var marksheetNo = form.marksheet_no || form.marksheetNo;
    if (marksheetNo && !marksheetNo.value.trim()) {
        errors.push("Please enter Marksheet Number");
        marksheetNo.focus();
        valid = false;
    }

    // Last name
    var lastName = form.last_name || form.lastName;
    if (lastName && !lastName.value.trim()) {
        errors.push("Please enter Last Name");
        if (valid) lastName.focus();
        valid = false;
    }

    // First name
    var firstName = form.first_name || form.firstName;
    if (firstName && !firstName.value.trim()) {
        errors.push("Please enter First Name");
        if (valid) firstName.focus();
        valid = false;
    }

    // Mobile number validation (10 digits)
    var mobileNo = form.mobile_no || form.mobileNo;
    if (mobileNo) {
        var mobileValue = mobileNo.value.trim();
        if (!mobileValue) {
            errors.push("Please enter Mobile Number");
            if (valid) mobileNo.focus();
            valid = false;
        } else if (!/^\d{10}$/.test(mobileValue)) {
            errors.push("Mobile Number must be exactly 10 digits");
            if (valid) mobileNo.focus();
            valid = false;
        }
    }

    // Email validation
    var email = form.email_id || form.emailId;
    if (email && email.value.trim()) {
        if (!validateEmail(email.value)) {
            errors.push("Please enter a valid Email ID");
            if (valid) email.focus();
            valid = false;
        }
    }

    return valid;
}

/**
 * Validate login form
 */
function validateLoginForm(form, errors) {
    var valid = true;

    var username = form.username;
    if (username && !username.value.trim()) {
        errors.push("Please enter Username (Marksheet Number)");
        username.focus();
        valid = false;
    }

    var password = form.password;
    if (password && !password.value.trim()) {
        errors.push("Please enter Password (Mobile Number)");
        if (valid) password.focus();
        valid = false;
    }

    return valid;
}

/**
 * Validate general information form
 */
function validateGeneralInfoForm(form, errors) {
    var valid = true;

    // Aadhar number (12 digits)
    var aadharNo = form.aadhar_no || form.aadharNo;
    if (aadharNo && aadharNo.value.trim()) {
        if (!/^\d{12}$/.test(aadharNo.value.trim())) {
            errors.push("Aadhar Number must be exactly 12 digits");
            if (valid) aadharNo.focus();
            valid = false;
        }
    }

    // Birth date validation
    var birthDate = form.birth_date || form.birthDate;
    if (birthDate) {
        var dateValue = birthDate.value.trim();
        if (!dateValue) {
            errors.push("Please enter Birth Date");
            if (valid) birthDate.focus();
            valid = false;
        } else if (!validateDate(dateValue)) {
            errors.push("Birth Date is not in proper format (YYYY-MM-DD or DD-MM-YYYY)");
            if (valid) birthDate.focus();
            valid = false;
        }
    }

    // Gender
    var gender = form.gender;
    if (gender) {
        var genderSelected = false;
        if (gender.length) {
            for (var i = 0; i < gender.length; i++) {
                if (gender[i].checked) {
                    genderSelected = true;
                    break;
                }
            }
        } else if (gender.checked) {
            genderSelected = true;
        }
        if (!genderSelected) {
            errors.push("Please select Gender");
            valid = false;
        }
    }

    // Caste
    var caste = form.caste;
    if (caste && !caste.value.trim()) {
        errors.push("Please enter Caste");
        if (valid) caste.focus();
        valid = false;
    }

    // Permanent address
    var permAddress = form.permanent_address || form.permanentAddress;
    if (permAddress && !permAddress.value.trim()) {
        errors.push("Please enter Permanent Address");
        if (valid) permAddress.focus();
        valid = false;
    }

    // Last college attended
    var lastCollege = form.last_college || form.lastCollege;
    if (lastCollege && !lastCollege.value.trim()) {
        errors.push("Please enter Last College Attended");
        if (valid) lastCollege.focus();
        valid = false;
    }

    return valid;
}

/**
 * Validate educational details form
 */
function validateEduDetailForm(form, errors) {
    var valid = true;

    // SSC Month Year validation (MM-YYYY format)
    var sscMonthYear = form.ssc_month_year || form.sscMonthYear;
    if (sscMonthYear && sscMonthYear.value.trim()) {
        if (!/^\d{2}-\d{4}$/.test(sscMonthYear.value.trim())) {
            errors.push("SSC Month/Year format should be MM-YYYY");
            if (valid) sscMonthYear.focus();
            valid = false;
        }
    }

    // SSC marks validation
    var sscMarksObtained = form.ssc_marks_obtained || form.sscMarksObtained;
    var sscMarksOutof = form.ssc_marks_outof || form.sscMarksOutof;
    if (sscMarksObtained && sscMarksOutof) {
        var obtained = parseInt(sscMarksObtained.value) || 0;
        var outof = parseInt(sscMarksOutof.value) || 0;
        if (obtained > outof) {
            errors.push("SSC Marks Obtained cannot be greater than Marks Out Of. Please fill in the correct marks.");
            if (valid) sscMarksObtained.focus();
            valid = false;
        }
    }

    // HSC Month Year validation
    var hscMonthYear = form.hsc_month_year || form.hscMonthYear;
    if (hscMonthYear && hscMonthYear.value.trim()) {
        if (!/^\d{2}-\d{4}$/.test(hscMonthYear.value.trim())) {
            errors.push("HSC Month/Year format should be MM-YYYY");
            if (valid) hscMonthYear.focus();
            valid = false;
        }
    }

    // HSC marks validation
    var hscMarksObtained = form.hsc_marks_obtained || form.hscMarksObtained;
    var hscMarksOutof = form.hsc_marks_outof || form.hscMarksOutof;
    if (hscMarksObtained && hscMarksOutof) {
        var hscObtained = parseInt(hscMarksObtained.value) || 0;
        var hscOutof = parseInt(hscMarksOutof.value) || 0;
        if (hscObtained > hscOutof) {
            errors.push("HSC Marks Obtained cannot be greater than Marks Out Of. Please fill in the correct marks.");
            if (valid) hscMarksObtained.focus();
            valid = false;
        }
    }

    return valid;
}

/**
 * Validate email format
 */
function validateEmail(email) {
    var emailPattern = /^[a-zA-Z0-9._-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;
    return emailPattern.test(email);
}

/**
 * Validate date format (YYYY-MM-DD or DD-MM-YYYY)
 */
function validateDate(dateString) {
    // Check for YYYY-MM-DD format
    var isoPattern = /^\d{4}-\d{2}-\d{2}$/;
    // Check for DD-MM-YYYY format
    var ddmmyyyyPattern = /^\d{2}-\d{2}-\d{4}$/;

    if (isoPattern.test(dateString)) {
        var parts = dateString.split('-');
        var year = parseInt(parts[0]);
        var month = parseInt(parts[1]);
        var day = parseInt(parts[2]);
        return isValidDateParts(year, month, day);
    } else if (ddmmyyyyPattern.test(dateString)) {
        var parts = dateString.split('-');
        var day = parseInt(parts[0]);
        var month = parseInt(parts[1]);
        var year = parseInt(parts[2]);
        return isValidDateParts(year, month, day);
    }

    return false;
}

/**
 * Check if date parts form a valid date
 */
function isValidDateParts(year, month, day) {
    if (month < 1 || month > 12) return false;
    if (day < 1 || day > 31) return false;
    if (year < 1900 || year > 2100) return false;

    // Check days in month
    var daysInMonth = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];

    // Check for leap year
    if ((year % 4 === 0 && year % 100 !== 0) || (year % 400 === 0)) {
        daysInMonth[1] = 29;
    }

    return day <= daysInMonth[month - 1];
}

/**
 * Validate mobile number (10 digits)
 */
function validateMobile(mobile) {
    return /^\d{10}$/.test(mobile);
}

/**
 * Validate file upload - check if file is selected
 */
function validateFileUpload(fileInput, allowedExtensions) {
    if (!fileInput.value) {
        return { valid: false, message: "Please select a file to upload" };
    }

    var fileName = fileInput.value.toLowerCase();
    var extension = fileName.substring(fileName.lastIndexOf('.') + 1);

    if (allowedExtensions && allowedExtensions.indexOf(extension) === -1) {
        return {
            valid: false,
            message: "Only " + allowedExtensions.join(', ').toUpperCase() + " files are allowed"
        };
    }

    return { valid: true };
}

/**
 * Check file size (max 30KB for photos)
 */
function checkFileSize(fileInput, maxSizeKB) {
    if (fileInput.files && fileInput.files[0]) {
        var fileSize = fileInput.files[0].size / 1024; // Convert to KB
        if (fileSize > maxSizeKB) {
            return {
                valid: false,
                message: "File size exceeds " + maxSizeKB + "KB limit"
            };
        }
    }
    return { valid: true };
}

/**
 * Copy permanent address to local address
 */
function copyPermanentToLocal() {
    var permAddress = document.getElementById('permanent_address') || document.getElementById('permanentAddress');
    var localAddress = document.getElementById('local_address') || document.getElementById('localAddress');

    if (permAddress && localAddress) {
        localAddress.value = permAddress.value;
    }

    // Copy city
    var permCity = document.getElementById('permanent_city') || document.getElementById('permanentCity');
    var localCity = document.getElementById('local_city') || document.getElementById('localCity');
    if (permCity && localCity) {
        localCity.value = permCity.value;
    }

    // Copy state
    var permState = document.getElementById('permanent_state') || document.getElementById('permanentState');
    var localState = document.getElementById('local_state') || document.getElementById('localState');
    if (permState && localState) {
        localState.value = permState.value;
    }

    // Copy pincode
    var permPincode = document.getElementById('permanent_pincode') || document.getElementById('permanentPincode');
    var localPincode = document.getElementById('local_pincode') || document.getElementById('localPincode');
    if (permPincode && localPincode) {
        localPincode.value = permPincode.value;
    }
}

/**
 * Copy permanent address to native address
 */
function copyPermanentToNative() {
    var permAddress = document.getElementById('permanent_address') || document.getElementById('permanentAddress');
    var nativeAddress = document.getElementById('native_address') || document.getElementById('nativeAddress');

    if (permAddress && nativeAddress) {
        nativeAddress.value = permAddress.value;
    }

    // Copy city
    var permCity = document.getElementById('permanent_city') || document.getElementById('permanentCity');
    var nativeCity = document.getElementById('native_city') || document.getElementById('nativeCity');
    if (permCity && nativeCity) {
        nativeCity.value = permCity.value;
    }

    // Copy state
    var permState = document.getElementById('permanent_state') || document.getElementById('permanentState');
    var nativeState = document.getElementById('native_state') || document.getElementById('nativeState');
    if (permState && nativeState) {
        nativeState.value = permState.value;
    }

    // Copy pincode
    var permPincode = document.getElementById('permanent_pincode') || document.getElementById('permanentPincode');
    var nativePincode = document.getElementById('native_pincode') || document.getElementById('nativePincode');
    if (permPincode && nativePincode) {
        nativePincode.value = permPincode.value;
    }
}

/**
 * Toggle visibility of voter details section
 */
function toggleVoterDetails() {
    var isVoter = document.querySelector('input[name="is_voter"]:checked') ||
                  document.querySelector('input[name="isVoter"]:checked');
    var voterDiv = document.getElementById('voterDetails') || document.getElementById('voter_details');

    if (voterDiv) {
        if (isVoter && isVoter.value === 'Yes') {
            voterDiv.style.display = 'block';
        } else {
            voterDiv.style.display = 'none';
        }
    }
}

/**
 * Toggle visibility of category certificate upload
 */
function toggleCategoryUpload() {
    var category = document.querySelector('input[name="category_group"]:checked') ||
                   document.querySelector('input[name="categoryGroup"]:checked');
    var certDiv = document.getElementById('categoryUpload') || document.getElementById('category_upload');

    if (certDiv && category) {
        if (category.value === 'B' || category.value === 'C') {
            certDiv.style.display = 'block';
        } else {
            certDiv.style.display = 'none';
        }
    }
}

/**
 * Toggle children count for female students
 */
function toggleChildrenCount() {
    var gender = document.querySelector('input[name="gender"]:checked');
    var childrenDiv = document.getElementById('childrenCount') || document.getElementById('children_count');

    if (childrenDiv && gender) {
        if (gender.value === 'Female') {
            childrenDiv.style.display = 'block';
        } else {
            childrenDiv.style.display = 'none';
        }
    }
}

/**
 * Clear form fields
 */
function clearForm(form) {
    if (confirm("Are you sure you want to clear all fields?")) {
        form.reset();
    }
}

/**
 * Show loading indicator
 */
function showLoading() {
    var loader = document.getElementById('loadingIndicator');
    if (loader) {
        loader.style.display = 'block';
    }
}

/**
 * Hide loading indicator
 */
function hideLoading() {
    var loader = document.getElementById('loadingIndicator');
    if (loader) {
        loader.style.display = 'none';
    }
}

/**
 * Confirm before proceeding
 */
function confirmProceed(message) {
    return confirm(message || "Please verify the correctness of the data before clicking submit. Do you want to proceed?");
}
