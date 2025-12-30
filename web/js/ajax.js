/**
 * AJAX Helper Functions for Online Admission System
 * Provides cascading dropdown functionality and async data loading
 */

// Global AJAX request handler
var AjaxHelper = {
    // Base URL for AJAX requests
    baseUrl: '',

    // Create XMLHttpRequest object
    createRequest: function() {
        var xhr = null;
        try {
            xhr = new XMLHttpRequest();
        } catch (e) {
            try {
                xhr = new ActiveXObject("Msxml2.XMLHTTP");
            } catch (e) {
                try {
                    xhr = new ActiveXObject("Microsoft.XMLHTTP");
                } catch (e) {
                    alert("Your browser does not support AJAX!");
                    return null;
                }
            }
        }
        return xhr;
    },

    // Generic GET request
    get: function(url, callback, errorCallback) {
        var xhr = this.createRequest();
        if (!xhr) return;

        xhr.open('GET', this.baseUrl + url, true);
        xhr.setRequestHeader('Content-Type', 'application/json');

        xhr.onreadystatechange = function() {
            if (xhr.readyState === 4) {
                if (xhr.status === 200) {
                    try {
                        var data = JSON.parse(xhr.responseText);
                        if (callback) callback(data);
                    } catch (e) {
                        if (callback) callback(xhr.responseText);
                    }
                } else {
                    if (errorCallback) {
                        errorCallback(xhr.status, xhr.statusText);
                    } else {
                        console.error('AJAX Error:', xhr.status, xhr.statusText);
                    }
                }
            }
        };

        xhr.send();
    },

    // Generic POST request
    post: function(url, data, callback, errorCallback) {
        var xhr = this.createRequest();
        if (!xhr) return;

        xhr.open('POST', this.baseUrl + url, true);
        xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');

        xhr.onreadystatechange = function() {
            if (xhr.readyState === 4) {
                if (xhr.status === 200) {
                    try {
                        var response = JSON.parse(xhr.responseText);
                        if (callback) callback(response);
                    } catch (e) {
                        if (callback) callback(xhr.responseText);
                    }
                } else {
                    if (errorCallback) {
                        errorCallback(xhr.status, xhr.statusText);
                    } else {
                        console.error('AJAX Error:', xhr.status, xhr.statusText);
                    }
                }
            }
        };

        // Convert object to URL-encoded string
        var params = [];
        for (var key in data) {
            if (data.hasOwnProperty(key)) {
                params.push(encodeURIComponent(key) + '=' + encodeURIComponent(data[key]));
            }
        }

        xhr.send(params.join('&'));
    }
};

/**
 * Cascading Dropdown Functions
 * Used for College -> Institute -> Stream selection
 */

// Load institutes based on college/institute type selection
function loadInstitutes(instituteType, targetSelectId) {
    var targetSelect = document.getElementById(targetSelectId || 'institute');

    // Reset the dropdown
    targetSelect.innerHTML = '<option value="">Loading...</option>';

    // Clear dependent dropdowns
    var streamSelect = document.getElementById('stream');
    if (streamSelect) {
        streamSelect.innerHTML = '<option value="">-- Select Stream --</option>';
    }

    if (!instituteType) {
        targetSelect.innerHTML = '<option value="">-- Select Institute --</option>';
        return;
    }

    // Make AJAX call
    AjaxHelper.get('getInstitutes.jsp?instituteType=' + encodeURIComponent(instituteType),
        function(data) {
            targetSelect.innerHTML = '<option value="">-- Select Institute --</option>';

            if (Array.isArray(data)) {
                for (var i = 0; i < data.length; i++) {
                    var option = document.createElement('option');
                    option.value = data[i].code;
                    option.text = data[i].name;
                    targetSelect.appendChild(option);
                }
            } else if (typeof data === 'string') {
                // Handle plain text response (legacy support)
                var lines = data.trim().split('\n');
                for (var i = 0; i < lines.length; i++) {
                    var parts = lines[i].split('|');
                    if (parts.length >= 2) {
                        var option = document.createElement('option');
                        option.value = parts[0];
                        option.text = parts[1];
                        targetSelect.appendChild(option);
                    }
                }
            }
        },
        function(status, statusText) {
            targetSelect.innerHTML = '<option value="">Error loading institutes</option>';
            console.error('Failed to load institutes:', status, statusText);
        }
    );
}

// Load streams/courses based on institute selection
function loadStreams(instituteCode, targetSelectId) {
    var targetSelect = document.getElementById(targetSelectId || 'stream');

    // Reset the dropdown
    targetSelect.innerHTML = '<option value="">Loading...</option>';

    if (!instituteCode) {
        targetSelect.innerHTML = '<option value="">-- Select Stream --</option>';
        return;
    }

    // Make AJAX call
    AjaxHelper.get('getStreams.jsp?instituteCode=' + encodeURIComponent(instituteCode),
        function(data) {
            targetSelect.innerHTML = '<option value="">-- Select Stream --</option>';

            if (Array.isArray(data)) {
                for (var i = 0; i < data.length; i++) {
                    var option = document.createElement('option');
                    option.value = data[i].code;
                    option.text = data[i].name + (data[i].year ? ' - ' + data[i].year : '');
                    targetSelect.appendChild(option);
                }
            } else if (typeof data === 'string') {
                // Handle plain text response (legacy support)
                var lines = data.trim().split('\n');
                for (var i = 0; i < lines.length; i++) {
                    var parts = lines[i].split('|');
                    if (parts.length >= 2) {
                        var option = document.createElement('option');
                        option.value = parts[0];
                        option.text = parts[1];
                        targetSelect.appendChild(option);
                    }
                }
            }
        },
        function(status, statusText) {
            targetSelect.innerHTML = '<option value="">Error loading streams</option>';
            console.error('Failed to load streams:', status, statusText);
        }
    );
}

/**
 * File Upload Status Update
 * Called from upload popup to update parent form
 */
function updateUploadStatus(fileType, status) {
    // Find the status element for this file type
    var statusElement = document.getElementById(fileType + '_status');
    var btnElement = document.getElementById(fileType + '_btn');

    if (statusElement) {
        if (status === 'uploaded') {
            statusElement.innerHTML = '<span style="color: green;">&#10003; Uploaded</span>';
            statusElement.className = 'upload-status uploaded';
        } else if (status === 'error') {
            statusElement.innerHTML = '<span style="color: red;">&#10007; Failed</span>';
            statusElement.className = 'upload-status error';
        } else {
            statusElement.innerHTML = '<span style="color: orange;">Pending</span>';
            statusElement.className = 'upload-status pending';
        }
    }

    if (btnElement) {
        if (status === 'uploaded') {
            btnElement.value = 'Re-upload';
            btnElement.classList.add('uploaded');
        }
    }
}

/**
 * Open file upload popup
 * @param {string} fileType - Type of file being uploaded (photo, ssc, hsc, etc.)
 * @param {string} title - Title for the popup window
 */
function openUploadPopup(fileType, title) {
    var url = 'jsp/upload.jsp?fileType=' + encodeURIComponent(fileType) +
              '&title=' + encodeURIComponent(title || 'Upload File');

    var width = 450;
    var height = 350;
    var left = (screen.width - width) / 2;
    var top = (screen.height - height) / 2;

    var features = 'width=' + width +
                   ',height=' + height +
                   ',left=' + left +
                   ',top=' + top +
                   ',resizable=no,scrollbars=no';

    var popup = window.open(url, 'uploadPopup', features);

    if (popup) {
        popup.focus();
    } else {
        alert('Please allow popups for this website to upload files.');
    }

    return false;
}

/**
 * View uploaded file in new window
 * @param {string} fileName - Name of the file to view
 */
function viewUploadedFile(fileName) {
    if (!fileName || fileName === '') {
        alert('No file uploaded yet.');
        return false;
    }

    var url = 'uploads/' + encodeURIComponent(fileName);
    window.open(url, '_blank');
    return false;
}

/**
 * Copy address fields
 * Used for copying local address to permanent/native address
 */
function copyAddress(fromPrefix, toPrefix) {
    var fields = ['address', 'city', 'state', 'pincode'];

    for (var i = 0; i < fields.length; i++) {
        var fromField = document.getElementById(fromPrefix + '_' + fields[i]);
        var toField = document.getElementById(toPrefix + '_' + fields[i]);

        if (fromField && toField) {
            toField.value = fromField.value;
        }
    }
}

/**
 * Form Validation Helpers
 */
var FormValidator = {
    // Validate email format
    isValidEmail: function(email) {
        var re = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
        return re.test(email);
    },

    // Validate phone number (10 digits)
    isValidPhone: function(phone) {
        var re = /^[0-9]{10}$/;
        return re.test(phone);
    },

    // Validate marks (obtained should not exceed total)
    isValidMarks: function(obtained, total) {
        obtained = parseInt(obtained);
        total = parseInt(total);
        return !isNaN(obtained) && !isNaN(total) && obtained >= 0 && obtained <= total;
    },

    // Validate date format (DD-MM-YYYY)
    isValidDate: function(dateStr) {
        var re = /^\d{2}-\d{2}-\d{4}$/;
        if (!re.test(dateStr)) return false;

        var parts = dateStr.split('-');
        var day = parseInt(parts[0], 10);
        var month = parseInt(parts[1], 10);
        var year = parseInt(parts[2], 10);

        if (year < 1900 || year > 2100) return false;
        if (month < 1 || month > 12) return false;

        var daysInMonth = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
        if (year % 400 === 0 || (year % 100 !== 0 && year % 4 === 0)) {
            daysInMonth[1] = 29;
        }

        return day > 0 && day <= daysInMonth[month - 1];
    },

    // Validate Aadhar number (12 digits)
    isValidAadhar: function(aadhar) {
        var re = /^[0-9]{12}$/;
        return re.test(aadhar);
    },

    // Validate pincode (6 digits)
    isValidPincode: function(pincode) {
        var re = /^[0-9]{6}$/;
        return re.test(pincode);
    }
};

/**
 * Utility Functions
 */

// Show loading indicator
function showLoading(elementId) {
    var element = document.getElementById(elementId);
    if (element) {
        element.innerHTML = '<div class="loading">Loading...</div>';
        element.style.display = 'block';
    }
}

// Hide loading indicator
function hideLoading(elementId) {
    var element = document.getElementById(elementId);
    if (element) {
        element.style.display = 'none';
    }
}

// Show alert message
function showAlert(message, type) {
    type = type || 'info';
    var alertDiv = document.createElement('div');
    alertDiv.className = 'alert alert-' + type;
    alertDiv.innerHTML = message;

    // Insert at top of container
    var container = document.querySelector('.container');
    if (container) {
        container.insertBefore(alertDiv, container.firstChild);

        // Auto-remove after 5 seconds
        setTimeout(function() {
            alertDiv.remove();
        }, 5000);
    }
}

// Confirm action
function confirmAction(message, callback) {
    if (confirm(message)) {
        if (callback) callback();
        return true;
    }
    return false;
}

// Document ready handler
function onDocumentReady(callback) {
    if (document.readyState === 'complete' || document.readyState === 'interactive') {
        setTimeout(callback, 1);
    } else {
        document.addEventListener('DOMContentLoaded', callback);
    }
}
