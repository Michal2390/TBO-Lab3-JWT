import Foundation

enum ValidationError: Error, LocalizedError {
    case emptyFirstName
    case emptyLastName
    case invalidPESEL
    case invalidEmail
    case invalidPhoneNumber
    case invalidPostalCode
    case fieldTooLong(field: String, maxLength: Int)
    case invalidCharacters(field: String)
    case sqlInjectionDetected(field: String)
    case xssDetected(field: String)
    
    var errorDescription: String? {
        switch self {
        case .emptyFirstName:
            return "First name cannot be empty"
        case .emptyLastName:
            return "Last name cannot be empty"
        case .invalidPESEL:
            return "PESEL must be exactly 11 digits"
        case .invalidEmail:
            return "Invalid email format"
        case .invalidPhoneNumber:
            return "Invalid phone number format"
        case .invalidPostalCode:
            return "Invalid postal code format (expected: XX-XXX)"
        case .fieldTooLong(let field, let maxLength):
            return "\(field) exceeds maximum length of \(maxLength)"
        case .invalidCharacters(let field):
            return "\(field) contains invalid characters"
        case .sqlInjectionDetected(let field):
            return "Potential SQL injection detected in \(field)"
        case .xssDetected(let field):
            return "Potential XSS attack detected in \(field)"
        }
    }
}

class StudentValidator {
    
    static let maxFieldLength = 255
    static let maxNameLength = 100
    
    static func validate(_ student: Student) throws {
        try validateFirstName(student.firstName)
        try validateLastName(student.lastName)
        try validatePESEL(student.pesel)
        try validateEmail(student.email)
        try validatePhoneNumber(student.phoneNumber)
        try validatePostalCode(student.postalCode)
        try validateAddress(student.address)
        try validateCity(student.city)
        
        try detectSQLInjection(in: student)
        try detectXSS(in: student)
    }
    
    static func validateFirstName(_ firstName: String) throws {
        if firstName.trimmingCharacters(in: .whitespaces).isEmpty {
            throw ValidationError.emptyFirstName
        }
        
        if firstName.count > maxNameLength {
            throw ValidationError.fieldTooLong(field: "First name", maxLength: maxNameLength)
        }
        
        let validPattern = "^[a-zA-ZąćęłńóśźżĄĆĘŁŃÓŚŹŻ\\s-]+$"
        if !NSPredicate(format: "SELF MATCHES %@", validPattern).evaluate(with: firstName) {
            throw ValidationError.invalidCharacters(field: "First name")
        }
    }
    
    static func validateLastName(_ lastName: String) throws {
        if lastName.trimmingCharacters(in: .whitespaces).isEmpty {
            throw ValidationError.emptyLastName
        }
        
        if lastName.count > maxNameLength {
            throw ValidationError.fieldTooLong(field: "Last name", maxLength: maxNameLength)
        }
        
        let validPattern = "^[a-zA-ZąćęłńóśźżĄĆĘŁŃÓŚŹŻ\\s-]+$"
        if !NSPredicate(format: "SELF MATCHES %@", validPattern).evaluate(with: lastName) {
            throw ValidationError.invalidCharacters(field: "Last name")
        }
    }
    
    static func validatePESEL(_ pesel: String) throws {
        let digitsOnly = pesel.filter { $0.isNumber }
        
        if digitsOnly.count != 11 {
            throw ValidationError.invalidPESEL
        }
        
        if pesel != digitsOnly {
            throw ValidationError.invalidPESEL
        }
    }
    
    static func validateEmail(_ email: String) throws {
        let emailPattern = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}$"
        if !NSPredicate(format: "SELF MATCHES %@", emailPattern).evaluate(with: email) {
            throw ValidationError.invalidEmail
        }
        
        if email.count > maxFieldLength {
            throw ValidationError.fieldTooLong(field: "Email", maxLength: maxFieldLength)
        }
    }
    
    static func validatePhoneNumber(_ phoneNumber: String) throws {
        let digitsOnly = phoneNumber.filter { $0.isNumber }
        
        if digitsOnly.count < 9 || digitsOnly.count > 15 {
            throw ValidationError.invalidPhoneNumber
        }
    }
    
    static func validatePostalCode(_ postalCode: String) throws {
        let postalPattern = "^[0-9]{2}-[0-9]{3}$"
        if !NSPredicate(format: "SELF MATCHES %@", postalPattern).evaluate(with: postalCode) {
            throw ValidationError.invalidPostalCode
        }
    }
    
    static func validateAddress(_ address: String) throws {
        if address.count > maxFieldLength {
            throw ValidationError.fieldTooLong(field: "Address", maxLength: maxFieldLength)
        }
    }
    
    static func validateCity(_ city: String) throws {
        if city.count > maxNameLength {
            throw ValidationError.fieldTooLong(field: "City", maxLength: maxNameLength)
        }
    }
    
    static func detectSQLInjection(in student: Student) throws {
        let sqlPatterns = [
            "(?i)(SELECT|INSERT|UPDATE|DELETE|DROP|CREATE|ALTER|EXEC|EXECUTE)",
            "(?i)(UNION|JOIN)",
            "(?i)(--|#|/\\*|\\*/)",
            "(?i)(OR\\s+1\\s*=\\s*1)",
            "(?i)(OR\\s+'[^']*'\\s*=\\s*'[^']*')",
            "';",
            "' OR '",
            "1=1",
            "admin'--"
        ]
        
        let fields: [(String, String)] = [
            ("firstName", student.firstName),
            ("lastName", student.lastName),
            ("email", student.email),
            ("address", student.address),
            ("city", student.city)
        ]
        
        for (fieldName, value) in fields {
            for pattern in sqlPatterns {
                if value.range(of: pattern, options: .regularExpression) != nil {
                    throw ValidationError.sqlInjectionDetected(field: fieldName)
                }
            }
        }
    }
    
    static func detectXSS(in student: Student) throws {
        let xssPatterns = [
            "(?i)<script[^>]*>",
            "(?i)</script>",
            "(?i)javascript:",
            "(?i)onerror\\s*=",
            "(?i)onload\\s*=",
            "(?i)onclick\\s*=",
            "(?i)<iframe",
            "(?i)<embed",
            "(?i)<object",
            "(?i)eval\\(",
            "(?i)alert\\("
        ]
        
        let fields: [(String, String)] = [
            ("firstName", student.firstName),
            ("lastName", student.lastName),
            ("email", student.email),
            ("address", student.address),
            ("city", student.city)
        ]
        
        for (fieldName, value) in fields {
            for pattern in xssPatterns {
                if value.range(of: pattern, options: .regularExpression) != nil {
                    throw ValidationError.xssDetected(field: fieldName)
                }
            }
        }
    }
}