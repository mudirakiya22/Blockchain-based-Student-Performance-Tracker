(define-constant err-unauthorized (err u100))
(define-constant err-course-not-found (err u101))
(define-constant err-invalid-score (err u102))
(define-constant err-already-issued (err u103))
(define-constant err-not-issued (err u104))

(define-data-var next-course-id uint u1)

(define-map courses
  { id: uint }
  {
    instructor: principal,
    name: (string-utf8 64),
    passing: uint,
  }
)

(define-map certificates
  {
    course: uint,
    student: principal,
  }
  {
    score: uint,
    issued-at: uint,
    issuer: principal,
  }
)

(define-public (create-course
    (name (string-utf8 64))
    (passing uint)
  )
  (let ((id (var-get next-course-id)))
    (begin
      (var-set next-course-id (+ id u1))
      (map-set courses { id: id } {
        instructor: tx-sender,
        name: name,
        passing: passing,
      })
      (ok id)
    )
  )
)

(define-public (set-passing-score
    (course-id uint)
    (new-passing uint)
  )
  (match (map-get? courses { id: course-id })
    course (if (is-eq tx-sender (get instructor course))
      (begin
        (map-set courses { id: course-id } {
          instructor: (get instructor course),
          name: (get name course),
          passing: new-passing,
        })
        (ok true)
      )
      err-unauthorized
    )
    err-course-not-found
  )
)

(define-public (issue-certificate
    (course-id uint)
    (student principal)
    (score uint)
  )
  (match (map-get? courses { id: course-id })
    course (if (is-eq tx-sender (get instructor course))
      (if (>= score (get passing course))
        (if (is-some (map-get? certificates {
            course: course-id,
            student: student,
          }))
          err-already-issued
          (begin
            (map-set certificates {
              course: course-id,
              student: student,
            } {
              score: score,
              issued-at: stacks-block-height,
              issuer: tx-sender,
            })
            (ok true)
          )
        )
        err-invalid-score
      )
      err-unauthorized
    )
    err-course-not-found
  )
)

(define-public (revoke-certificate
    (course-id uint)
    (student principal)
  )
  (match (map-get? courses { id: course-id })
    course (if (is-eq tx-sender (get instructor course))
      (if (is-some (map-get? certificates {
          course: course-id,
          student: student,
        }))
        (begin
          (map-delete certificates {
            course: course-id,
            student: student,
          })
          (ok true)
        )
        err-not-issued
      )
      err-unauthorized
    )
    err-course-not-found
  )
)

(define-read-only (get-course (course-id uint))
  (map-get? courses { id: course-id })
)

(define-read-only (course-exists? (course-id uint))
  (is-some (map-get? courses { id: course-id }))
)

(define-read-only (has-certificate
    (course-id uint)
    (student principal)
  )
  (is-some (map-get? certificates {
    course: course-id,
    student: student,
  }))
)

(define-read-only (get-certificate
    (course-id uint)
    (student principal)
  )
  (map-get? certificates {
    course: course-id,
    student: student,
  })
)
