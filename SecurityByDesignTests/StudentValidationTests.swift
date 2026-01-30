import XCTest
@testable import SecurityByDesign

final class StudentValidationTests: XCTestCase {
    
    // MARK: - 1. Testy Poprawnych Danych
    
    func testValidStudent() throws {
        let validStudent = Student(
            firstName: "Jan",
            lastName: "Kowalski",
            pesel: "92071234567",
            email: "jan.kowalski@example.com",
            address: "ul. Główna 123",
            city: "Warszawa",
            postalCode: "00-001",
            phoneNumber: "123456789",
            dateOfBirth: Date()
        )
        
        XCTAssertNoThrow(try StudentValidator.validate(validStudent))
    }
    
    func testValidStudentWithPolishCharacters() throws {
        let validStudent = Student(
            firstName: "Łukasz",
            lastName: "Żółtkowski",
            pesel: "85021098765",
            email: "lukasz.zoltkowski@test.pl",
            address: "ul. Świętokrzyska 45",
            city: "Gdańsk",
            postalCode: "80-123",
            phoneNumber: "+48123456789",
            dateOfBirth: Date()
        )
        
        XCTAssertNoThrow(try StudentValidator.validate(validStudent))
    }
    
    func testValidStudentWithHyphenatedNames() throws {
        let validStudent = Student(
            firstName: "Anna-Maria",
            lastName: "Nowak-Kowalska",
            pesel: "99123145678",
            email: "anna.maria@example.com",
            address: "Al. Jerozolimskie 100",
            city: "Kraków",
            postalCode: "30-024",
            phoneNumber: "987654321",
            dateOfBirth: Date()
        )
        
        XCTAssertNoThrow(try StudentValidator.validate(validStudent))
    }
    
    // MARK: - 2. Testy Niepoprawnych Danych
    
    func testEmptyFirstName() {
        let student = Student(
            firstName: "",
            lastName: "Kowalski",
            pesel: "92071234567",
            email: "test@example.com",
            address: "ul. Testowa 1",
            city: "Warszawa",
            postalCode: "00-001",
            phoneNumber: "123456789"
        )
        
        XCTAssertThrowsError(try StudentValidator.validate(student)) { error in
            XCTAssertTrue(error is ValidationError)
            if case ValidationError.emptyFirstName = error {
                XCTAssertTrue(true)
            } else {
                XCTFail("Expected emptyFirstName error")
            }
        }
    }
    
    func testEmptyLastName() {
        let student = Student(
            firstName: "Jan",
            lastName: "",
            pesel: "92071234567",
            email: "test@example.com",
            address: "ul. Testowa 1",
            city: "Warszawa",
            postalCode: "00-001",
            phoneNumber: "123456789"
        )
        
        XCTAssertThrowsError(try StudentValidator.validate(student)) { error in
            XCTAssertTrue(error is ValidationError)
            if case ValidationError.emptyLastName = error {
                XCTAssertTrue(true)
            } else {
                XCTFail("Expected emptyLastName error")
            }
        }
    }
    
    func testInvalidPESEL_TooShort() {
        let student = Student(
            firstName: "Jan",
            lastName: "Kowalski",
            pesel: "1234567",
            email: "test@example.com",
            address: "ul. Testowa 1",
            city: "Warszawa",
            postalCode: "00-001",
            phoneNumber: "123456789"
        )
        
        XCTAssertThrowsError(try StudentValidator.validate(student)) { error in
            if case ValidationError.invalidPESEL = error {
                XCTAssertTrue(true)
            } else {
                XCTFail("Expected invalidPESEL error")
            }
        }
    }
    
    func testInvalidPESEL_TooLong() {
        let student = Student(
            firstName: "Jan",
            lastName: "Kowalski",
            pesel: "123456789012345",
            email: "test@example.com",
            address: "ul. Testowa 1",
            city: "Warszawa",
            postalCode: "00-001",
            phoneNumber: "123456789"
        )
        
        XCTAssertThrowsError(try StudentValidator.validate(student)) { error in
            if case ValidationError.invalidPESEL = error {
                XCTAssertTrue(true)
            } else {
                XCTFail("Expected invalidPESEL error")
            }
        }
    }
    
    func testInvalidPESEL_WithLetters() {
        let student = Student(
            firstName: "Jan",
            lastName: "Kowalski",
            pesel: "9207123ABC7",
            email: "test@example.com",
            address: "ul. Testowa 1",
            city: "Warszawa",
            postalCode: "00-001",
            phoneNumber: "123456789"
        )
        
        XCTAssertThrowsError(try StudentValidator.validate(student)) { error in
            if case ValidationError.invalidPESEL = error {
                XCTAssertTrue(true)
            } else {
                XCTFail("Expected invalidPESEL error")
            }
        }
    }
    
    func testInvalidEmail_NoAtSign() {
        let student = Student(
            firstName: "Jan",
            lastName: "Kowalski",
            pesel: "92071234567",
            email: "testexample.com",
            address: "ul. Testowa 1",
            city: "Warszawa",
            postalCode: "00-001",
            phoneNumber: "123456789"
        )
        
        XCTAssertThrowsError(try StudentValidator.validate(student)) { error in
            if case ValidationError.invalidEmail = error {
                XCTAssertTrue(true)
            } else {
                XCTFail("Expected invalidEmail error")
            }
        }
    }
    
    func testInvalidEmail_NoDomain() {
        let student = Student(
            firstName: "Jan",
            lastName: "Kowalski",
            pesel: "92071234567",
            email: "test@",
            address: "ul. Testowa 1",
            city: ": "00-001",
            phoneNumber: