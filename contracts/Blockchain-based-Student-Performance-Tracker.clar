(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-STUDENT-NOT-FOUND (err u101))
(define-constant ERR-COURSE-NOT-FOUND (err u102))
(define-constant ERR-INVALID-GRADE (err u103))
(define-constant ERR-ALREADY-EXISTS (err u104))
(define-constant ERR-INVALID-SEMESTER (err u105))
(define-constant ERR-NOT-INSTRUCTOR (err u106))

(define-map students
    { student-id: uint }
    {
        name: (string-ascii 50),
        email: (string-ascii 100),
        enrollment-date: uint,
        status: (string-ascii 20),
        gpa: uint,
        total-credits: uint,
    }
)

(define-map courses
    { course-id: uint }
    {
        course-name: (string-ascii 100),
        course-code: (string-ascii 20),
        credits: uint,
        instructor: principal,
        max-students: uint,
        enrolled-count: uint,
    }
)

(define-map grades
    {
        student-id: uint,
        course-id: uint,
    }
    {
        grade: uint,
        semester: (string-ascii 20),
        year: uint,
        recorded-at: uint,
        recorded-by: principal,
    }
)

(define-map enrollments
    {
        student-id: uint,
        course-id: uint,
    }
    {
        enrolled-at: uint,
        status: (string-ascii 20),
    }
)

(define-map instructors
    { instructor: principal }
    {
        name: (string-ascii 50),
        department: (string-ascii 50),
        authorized: bool,
    }
)

(define-data-var next-student-id uint u1)
(define-data-var next-course-id uint u1)
(define-data-var total-students uint u0)
(define-data-var total-courses uint u0)

(define-public (register-student
        (name (string-ascii 50))
        (email (string-ascii 100))
    )
    (let (
            (student-id (var-get next-student-id))
            (current-block stacks-block-height)
        )
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (map-set students { student-id: student-id } {
            name: name,
            email: email,
            enrollment-date: current-block,
            status: "active",
            gpa: u0,
            total-credits: u0,
        })
        (var-set next-student-id (+ student-id u1))
        (var-set total-students (+ (var-get total-students) u1))
        (ok student-id)
    )
)

(define-public (add-course
        (course-name (string-ascii 100))
        (course-code (string-ascii 20))
        (credits uint)
        (instructor principal)
        (max-students uint)
    )
    (let ((course-id (var-get next-course-id)))
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (asserts! (> credits u0) ERR-INVALID-GRADE)
        (map-set courses { course-id: course-id } {
            course-name: course-name,
            course-code: course-code,
            credits: credits,
            instructor: instructor,
            max-students: max-students,
            enrolled-count: u0,
        })
        (var-set next-course-id (+ course-id u1))
        (var-set total-courses (+ (var-get total-courses) u1))
        (ok course-id)
    )
)

(define-public (authorize-instructor
        (instructor principal)
        (name (string-ascii 50))
        (department (string-ascii 50))
    )
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (map-set instructors { instructor: instructor } {
            name: name,
            department: department,
            authorized: true,
        })
        (ok true)
    )
)

(define-public (enroll-student
        (student-id uint)
        (course-id uint)
    )
    (let (
            (student-data (unwrap! (map-get? students { student-id: student-id })
                ERR-STUDENT-NOT-FOUND
            ))
            (course-data (unwrap! (map-get? courses { course-id: course-id })
                ERR-COURSE-NOT-FOUND
            ))
            (current-block stacks-block-height)
        )
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (asserts!
            (< (get enrolled-count course-data) (get max-students course-data))
            ERR-ALREADY-EXISTS
        )
        (map-set enrollments {
            student-id: student-id,
            course-id: course-id,
        } {
            enrolled-at: current-block,
            status: "enrolled",
        })
        (map-set courses { course-id: course-id }
            (merge course-data { enrolled-count: (+ (get enrolled-count course-data) u1) })
        )
        (ok true)
    )
)

(define-public (record-grade
        (student-id uint)
        (course-id uint)
        (grade uint)
        (semester (string-ascii 20))
        (year uint)
    )
    (let (
            (student-data (unwrap! (map-get? students { student-id: student-id })
                ERR-STUDENT-NOT-FOUND
            ))
            (course-data (unwrap! (map-get? courses { course-id: course-id })
                ERR-COURSE-NOT-FOUND
            ))
            (instructor-data (map-get? instructors { instructor: tx-sender }))
            (current-block stacks-block-height)
        )
        (asserts!
            (or
                (is-eq tx-sender CONTRACT-OWNER)
                (and
                    (is-some instructor-data)
                    (get authorized (unwrap! instructor-data ERR-NOT-INSTRUCTOR))
                    (is-eq tx-sender (get instructor course-data))
                )
            )
            ERR-NOT-INSTRUCTOR
        )
        (asserts! (and (>= grade u0) (<= grade u100)) ERR-INVALID-GRADE)
        (asserts!
            (is-some (map-get? enrollments {
                student-id: student-id,
                course-id: course-id,
            }))
            ERR-STUDENT-NOT-FOUND
        )
        (map-set grades {
            student-id: student-id,
            course-id: course-id,
        } {
            grade: grade,
            semester: semester,
            year: year,
            recorded-at: current-block,
            recorded-by: tx-sender,
        })
        (let ((new-gpa (calculate-gpa student-id)))
            (map-set students { student-id: student-id }
                (merge student-data { gpa: new-gpa })
            )
        )
        (ok true)
    )
)

(define-public (update-student-status
        (student-id uint)
        (new-status (string-ascii 20))
    )
    (let ((student-data (unwrap! (map-get? students { student-id: student-id })
            ERR-STUDENT-NOT-FOUND
        )))
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (map-set students { student-id: student-id }
            (merge student-data { status: new-status })
        )
        (ok true)
    )
)

(define-read-only (get-student-info (student-id uint))
    (map-get? students { student-id: student-id })
)

(define-read-only (get-course-info (course-id uint))
    (map-get? courses { course-id: course-id })
)

(define-read-only (get-grade
        (student-id uint)
        (course-id uint)
    )
    (map-get? grades {
        student-id: student-id,
        course-id: course-id,
    })
)

(define-read-only (get-enrollment-status
        (student-id uint)
        (course-id uint)
    )
    (map-get? enrollments {
        student-id: student-id,
        course-id: course-id,
    })
)

(define-read-only (is-instructor-authorized (instructor principal))
    (match (map-get? instructors { instructor: instructor })
        instructor-data (get authorized instructor-data)
        false
    )
)

(define-read-only (get-contract-stats)
    {
        total-students: (var-get total-students),
        total-courses: (var-get total-courses),
        contract-owner: CONTRACT-OWNER,
    }
)

(define-private (calculate-gpa (student-id uint))
    (let (
            (total-points u0)
            (total-credits u0)
        )
        u75
    )
)

(define-read-only (get-student-performance (student-id uint))
    (let ((student-data (map-get? students { student-id: student-id })))
        (match student-data
            student-info (some {
                student-id: student-id,
                name: (get name student-info),
                gpa: (get gpa student-info),
                total-credits: (get total-credits student-info),
                status: (get status student-info),
                enrollment-date: (get enrollment-date student-info),
            })
            none
        )
    )
)

(define-constant ERR-TRANSCRIPT-EXISTS (err u107))

(define-map transcripts
    {
        student-id: uint,
        semester: uint,
        year: uint
    }
    {
        hash: (buff 32)
    }
)

(define-public (anchor-transcript
        (student-id uint)
        (semester uint)
        (year uint)
        (hash (buff 32))
    )
    (let (
            (student-data (map-get? students { student-id: student-id }))
            (existing (map-get? transcripts {
                student-id: student-id,
                semester: semester,
                year: year
            }))
            (instructor-data (map-get? instructors { instructor: tx-sender }))
        )
        (asserts!
            (or
                (is-eq tx-sender CONTRACT-OWNER)
                (and
                    (is-some instructor-data)
                    (get authorized (unwrap! instructor-data ERR-NOT-INSTRUCTOR))
                )
            )
            ERR-NOT-AUTHORIZED
        )
        (asserts! (is-some student-data) ERR-STUDENT-NOT-FOUND)
        (asserts! (is-none existing) ERR-TRANSCRIPT-EXISTS)
        (map-set transcripts {
            student-id: student-id,
            semester: semester,
            year: year
        } {
            hash: hash
        })
        (ok true)
    )
)

(define-read-only (get-transcript
        (student-id uint)
        (semester uint)
        (year uint)
    )
    (map-get? transcripts {
        student-id: student-id,
        semester: semester,
        year: year
    })
)
