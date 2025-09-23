# 📚 Blockchain-based Student Performance Tracker

A decentralized smart contract system built on Stacks blockchain for tracking and managing student academic performance with transparency and immutability.

## 🌟 Features

- **🎓 Student Management**: Register students with unique IDs and track their academic journey
- **👩‍🏫 Instructor Authorization**: Manage authorized instructors with department affiliations
- **📖 Course Management**: Create and manage courses with enrollment limits
- **📝 Grade Recording**: Secure and immutable grade recording system
- **📊 Performance Analytics**: Track GPA and academic progress
- **🔒 Access Control**: Role-based permissions for data integrity
- **⛓️ Blockchain Transparency**: All records stored immutably on Stacks blockchain

## 🏗️ Contract Architecture

### Data Maps

- **`students`**: Student profile information and academic metrics
- **`courses`**: Course details and enrollment management
- **`grades`**: Grade records with semester and year tracking
- **`enrollments`**: Student course enrollment status
- **`instructors`**: Authorized instructor information

### Key Functions

#### Public Functions

| Function | Description | Access |
|----------|-------------|--------|
| `register-student` | Register a new student | Owner only |
| `add-course` | Create a new course | Owner only |
| `authorize-instructor` | Authorize instructor | Owner only |
| `enroll-student` | Enroll student in course | Owner only |
| `record-grade` | Record student grade | Owner/Authorized Instructor |
| `update-student-status` | Update student status | Owner only |

#### Read-Only Functions

| Function | Description |
|----------|-------------|
| `get-student-info` | Retrieve student information |
| `get-course-info` | Get course details |
| `get-grade` | Fetch specific grade record |
| `get-enrollment-status` | Check enrollment status |
| `is-instructor-authorized` | Verify instructor authorization |
| `get-contract-stats` | Get contract statistics |
| `get-student-performance` | Get comprehensive student performance data |

## 🚀 Quick Start

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet/) installed
- [Node.js](https://nodejs.org/) for testing

### Installation

```bash
# Clone the repository
git clone https://github.com/your-username/Blockchain-based-Student-Performance-Tracker.git
cd Blockchain-based-Student-Performance-Tracker

# Install dependencies
npm install

# Check contract compilation
clarinet check
```

### Testing

```bash
# Run all tests
npm test

# Run tests with coverage
npm run test:coverage
```

## 📋 Usage Examples

### Registering a Student

```clarity
(contract-call? .student-performance-tracker register-student "John Doe" "john.doe@university.edu")
```

### Adding a Course

```clarity
(contract-call? .student-performance-tracker add-course "Introduction to Computer Science" "CS101" u3 'SP1A2B3C4D5E6F7G8H9J0K1L2M3N4P5Q6R7S8T9 u30)
```

### Recording a Grade

```clarity
(contract-call? .student-performance-tracker record-grade u1 u1 u85 "Fall" u2024)
```

### Retrieving Student Performance

```clarity
(contract-call? .student-performance-tracker get-student-performance u1)
```

## 🔐 Error Codes

| Code | Error | Description |
|------|-------|-------------|
| `u100` | `ERR-NOT-AUTHORIZED` | Caller not authorized for action |
| `u101` | `ERR-STUDENT-NOT-FOUND` | Student ID does not exist |
| `u102` | `ERR-COURSE-NOT-FOUND` | Course ID does not exist |
| `u103` | `ERR-INVALID-GRADE` | Grade value out of valid range (0-100) |
| `u104` | `ERR-ALREADY-EXISTS` | Resource already exists or capacity exceeded |
| `u105` | `ERR-INVALID-SEMESTER` | Invalid semester identifier |
| `u106` | `ERR-NOT-INSTRUCTOR` | Caller is not an authorized instructor |

## 🏛️ Contract Deployment

### Local Development

```bash
# Start local devnet
clarinet integrate

# Deploy contract
clarinet deploy --devnet
```

### Testnet Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet
```

## 🧪 Testing Strategy

The contract includes comprehensive tests covering:

- ✅ Student registration and management
- ✅ Course creation and enrollment
- ✅ Grade recording and validation
- ✅ Access control and authorization
- ✅ Error handling and edge cases
- ✅ Performance analytics

## 📊 Contract Statistics

Get real-time contract statistics:

```clarity
(contract-call? .student-performance-tracker get-contract-stats)
```

Returns:
- Total students registered
- Total courses created
- Contract owner address

## 🔄 Workflow

1. **Setup**: Deploy contract and authorize instructors
2. **Registration**: Register students and create courses
3. **Enrollment**: Enroll students in courses
4. **Assessment**: Instructors record grades
5. **Analysis**: Track performance and generate reports

## 🛡️ Security Features

- **Access Control**: Role-based permissions (Owner, Instructor, Student)
- **Data Validation**: Input sanitization and range checks
- **Immutable Records**: Blockchain-secured grade history
- **Transparent Operations**: All actions publicly verifiable


## 📜 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.


## 🎯 Roadmap

- [ ] 📱 Web interface for student/instructor interaction
- [ ] 📈 Advanced analytics and reporting
- [ ] 🏆 Achievement and certification system
- [ ] 🔗 Integration with existing LMS platforms
- [ ] 📚 Multi-institutional support

---

**Made with ❤️ for the future of education on blockchain**


