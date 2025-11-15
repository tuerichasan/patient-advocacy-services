
(define-constant err-unauthorized (err u100))
(define-constant err-not-found (err u102))

(define-data-var patient-count uint u0)
(define-data-var appeal-count uint u0)
(define-data-var session-count uint u0)

(define-map patients
  { id: uint }
  {
    name: (string-ascii 128),
    coordinator: principal,
    support-tier: uint
  }
)

(define-map appeals
  { id: uint }
  {
    patient-id: uint,
    carrier: (string-ascii 64),
    amount: uint,
    status: (string-ascii 32)
  }
)

(define-map sessions
  { id: uint }
  {
    patient-id: uint,
    provider: principal,
    duration: uint
  }
)

(define-public (register-patient (name (string-ascii 128)) (coordinator principal))
  (let ((id (var-get patient-count)))
    (map-set patients { id: id } { name: name, coordinator: coordinator, support-tier: u0 })
    (var-set patient-count (+ id u1))
    (ok id)
  )
)

(define-public (file-appeal (patient-id uint) (carrier (string-ascii 64)) (amount uint))
  (let ((id (var-get appeal-count)))
    (if (is-some (map-get? patients { id: patient-id }))
      (begin
        (map-set appeals { id: id } { patient-id: patient-id, carrier: carrier, amount: amount, status: "filed" })
        (var-set appeal-count (+ id u1))
        (ok id)
      )
      err-not-found
    )
  )
)

(define-public (log-session (patient-id uint) (provider principal) (duration uint))
  (let ((id (var-get session-count)))
    (if (is-some (map-get? patients { id: patient-id }))
      (begin
        (map-set sessions { id: id } { patient-id: patient-id, provider: provider, duration: duration })
        (var-set session-count (+ id u1))
        (ok id)
      )
      err-not-found
    )
  )
)

(define-read-only (get-patient (id uint))
  (map-get? patients { id: id })
)

(define-read-only (get-appeal (id uint))
  (map-get? appeals { id: id })
)

(define-read-only (get-session (id uint))
  (map-get? sessions { id: id })
)

