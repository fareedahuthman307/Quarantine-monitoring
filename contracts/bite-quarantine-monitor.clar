;; Bite Quarantine Monitor Contract
;; Manages animal quarantine for bite incidents and rabies prevention

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-invalid-status (err u105))
(define-constant err-quarantine-not-complete (err u106))
(define-constant err-already-released (err u107))
(define-constant err-insufficient-examinations (err u108))
(define-constant err-health-concern (err u109))

;; Standard quarantine period in blocks (10 days)
(define-constant standard-quarantine-period u1440)

;; Data Variables
(define-data-var case-counter uint u0)
(define-data-var examination-counter uint u0)
(define-data-var health-log-counter uint u0)
(define-data-var violation-counter uint u0)
(define-data-var system-active bool true)

;; Data Maps

;; Quarantine Cases
(define-map quarantine-cases
  { case-id: uint }
  {
    animal-type: (string-ascii 30),
    animal-name: (string-ascii 50),
    owner-name: (string-ascii 100),
    owner-contact: (string-ascii 100),
    incident-date: uint,
    incident-location: (string-ascii 150),
    bite-severity: (string-ascii 20),
    victim-info: (string-ascii 100),
    quarantine-start: uint,
    quarantine-end: uint,
    status: (string-ascii 20),
    registered-by: principal,
    current-location: (string-ascii 150),
    vaccination-status: (string-ascii 50)
  }
)

;; Veterinary Examinations
(define-map veterinary-examinations
  { examination-id: uint }
  {
    case-id: uint,
    examination-date: uint,
    veterinarian: principal,
    health-status: (string-ascii 30),
    clinical-signs: (string-ascii 200),
    temperature: uint,
    weight: uint,
    behavioral-notes: (string-ascii 200),
    cleared-for-release: bool,
    next-exam-date: uint
  }
)

;; Health Status Logs
(define-map health-status-logs
  { log-id: uint }
  {
    case-id: uint,
    log-date: uint,
    observer: principal,
    health-observation: (string-ascii 200),
    symptoms-noted: (string-ascii 200),
    activity-level: (string-ascii 30),
    appetite-status: (string-ascii 30),
    concerns-raised: bool
  }
)

;; Release Records
(define-map release-records
  { case-id: uint }
  {
    release-date: uint,
    released-by: principal,
    veterinary-clearance: bool,
    final-health-status: (string-ascii 50),
    release-conditions: (string-ascii 200),
    certificate-issued: bool
  }
)

;; Violation Records
(define-map violation-records
  { violation-id: uint }
  {
    case-id: uint,
    violation-date: uint,
    violation-type: (string-ascii 50),
    description: (string-ascii 200),
    documented-by: principal,
    resolved: bool
  }
)

;; Authorized Personnel
(define-map authorized-users
  { user: principal }
  {
    role: (string-ascii 30),
    jurisdiction: (string-ascii 50),
    authorized-at: uint,
    is-active: bool
  }
)

;; Case Examination Count
(define-map case-examination-count
  { case-id: uint }
  { count: uint }
)

;; Authorization Functions

(define-read-only (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

(define-read-only (is-authorized (user principal))
  (match (map-get? authorized-users { user: user })
    auth-data (get is-active auth-data)
    false
  )
)

(define-public (authorize-user (user principal) (role (string-ascii 30)) (jurisdiction (string-ascii 50)))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (ok (map-set authorized-users
      { user: user }
      {
        role: role,
        jurisdiction: jurisdiction,
        authorized-at: block-height,
        is-active: true
      }
    ))
  )
)

(define-public (revoke-authorization (user principal))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (match (map-get? authorized-users { user: user })
      auth-data (ok (map-set authorized-users
        { user: user }
        (merge auth-data { is-active: false })
      ))
      err-not-found
    )
  )
)

;; Case Management Functions

(define-public (register-quarantine-case
  (animal-type (string-ascii 30))
  (animal-name (string-ascii 50))
  (owner-name (string-ascii 100))
  (owner-contact (string-ascii 100))
  (incident-location (string-ascii 150))
  (bite-severity (string-ascii 20))
  (victim-info (string-ascii 100))
  (current-location (string-ascii 150))
  (vaccination-status (string-ascii 50))
  )
  (let
    (
      (case-id (+ (var-get case-counter) u1))
      (quarantine-end (+ block-height standard-quarantine-period))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (var-set case-counter case-id)
    (map-set case-examination-count { case-id: case-id } { count: u0 })
    (ok (map-set quarantine-cases
      { case-id: case-id }
      {
        animal-type: animal-type,
        animal-name: animal-name,
        owner-name: owner-name,
        owner-contact: owner-contact,
        incident-date: block-height,
        incident-location: incident-location,
        bite-severity: bite-severity,
        victim-info: victim-info,
        quarantine-start: block-height,
        quarantine-end: quarantine-end,
        status: "ACTIVE",
        registered-by: tx-sender,
        current-location: current-location,
        vaccination-status: vaccination-status
      }
    ))
  )
)

(define-public (record-veterinary-examination
  (case-id uint)
  (health-status (string-ascii 30))
  (clinical-signs (string-ascii 200))
  (temperature uint)
  (weight uint)
  (behavioral-notes (string-ascii 200))
  (cleared-for-release bool)
  (next-exam-date uint)
  )
  (let
    (
      (examination-id (+ (var-get examination-counter) u1))
      (case-data (unwrap! (map-get? quarantine-cases { case-id: case-id }) err-not-found))
      (exam-count-data (unwrap! (map-get? case-examination-count { case-id: case-id }) err-not-found))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (asserts! (is-eq (get status case-data) "ACTIVE") err-invalid-status)
    (var-set examination-counter examination-id)
    (map-set case-examination-count
      { case-id: case-id }
      { count: (+ (get count exam-count-data) u1) }
    )
    (ok (map-set veterinary-examinations
      { examination-id: examination-id }
      {
        case-id: case-id,
        examination-date: block-height,
        veterinarian: tx-sender,
        health-status: health-status,
        clinical-signs: clinical-signs,
        temperature: temperature,
        weight: weight,
        behavioral-notes: behavioral-notes,
        cleared-for-release: cleared-for-release,
        next-exam-date: next-exam-date
      }
    ))
  )
)

(define-public (update-health-status
  (case-id uint)
  (health-observation (string-ascii 200))
  (symptoms-noted (string-ascii 200))
  (activity-level (string-ascii 30))
  (appetite-status (string-ascii 30))
  (concerns-raised bool)
  )
  (let
    (
      (log-id (+ (var-get health-log-counter) u1))
      (case-data (unwrap! (map-get? quarantine-cases { case-id: case-id }) err-not-found))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (asserts! (is-eq (get status case-data) "ACTIVE") err-invalid-status)
    (var-set health-log-counter log-id)
    (ok (map-set health-status-logs
      { log-id: log-id }
      {
        case-id: case-id,
        log-date: block-height,
        observer: tx-sender,
        health-observation: health-observation,
        symptoms-noted: symptoms-noted,
        activity-level: activity-level,
        appetite-status: appetite-status,
        concerns-raised: concerns-raised
      }
    ))
  )
)

(define-public (extend-quarantine-period (case-id uint) (additional-blocks uint) (reason (string-ascii 200)))
  (let
    (
      (case-data (unwrap! (map-get? quarantine-cases { case-id: case-id }) err-not-found))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (asserts! (is-eq (get status case-data) "ACTIVE") err-invalid-status)
    (asserts! (> additional-blocks u0) err-invalid-input)
    (ok (map-set quarantine-cases
      { case-id: case-id }
      (merge case-data {
        quarantine-end: (+ (get quarantine-end case-data) additional-blocks)
      })
    ))
  )
)

(define-public (process-release (case-id uint) (veterinary-clearance bool) (release-conditions (string-ascii 200)))
  (let
    (
      (case-data (unwrap! (map-get? quarantine-cases { case-id: case-id }) err-not-found))
      (exam-count-data (unwrap! (map-get? case-examination-count { case-id: case-id }) err-not-found))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (asserts! (is-eq (get status case-data) "ACTIVE") err-invalid-status)
    (asserts! (>= block-height (get quarantine-end case-data)) err-quarantine-not-complete)
    (asserts! (>= (get count exam-count-data) u2) err-insufficient-examinations)
    (asserts! veterinary-clearance err-health-concern)
    
    ;; Update case status
    (map-set quarantine-cases
      { case-id: case-id }
      (merge case-data { status: "RELEASED" })
    )
    
    ;; Create release record
    (ok (map-set release-records
      { case-id: case-id }
      {
        release-date: block-height,
        released-by: tx-sender,
        veterinary-clearance: veterinary-clearance,
        final-health-status: "CLEARED",
        release-conditions: release-conditions,
        certificate-issued: true
      }
    ))
  )
)

(define-public (document-violation
  (case-id uint)
  (violation-type (string-ascii 50))
  (description (string-ascii 200))
  )
  (let
    (
      (violation-id (+ (var-get violation-counter) u1))
      (case-data (unwrap! (map-get? quarantine-cases { case-id: case-id }) err-not-found))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (var-set violation-counter violation-id)
    (ok (map-set violation-records
      { violation-id: violation-id }
      {
        case-id: case-id,
        violation-date: block-height,
        violation-type: violation-type,
        description: description,
        documented-by: tx-sender,
        resolved: false
      }
    ))
  )
)

(define-public (resolve-violation (violation-id uint))
  (let
    (
      (violation-data (unwrap! (map-get? violation-records { violation-id: violation-id }) err-not-found))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (ok (map-set violation-records
      { violation-id: violation-id }
      (merge violation-data { resolved: true })
    ))
  )
)

;; Read-Only Functions

(define-read-only (get-case-details (case-id uint))
  (map-get? quarantine-cases { case-id: case-id })
)

(define-read-only (get-examination-record (examination-id uint))
  (map-get? veterinary-examinations { examination-id: examination-id })
)

(define-read-only (get-health-log (log-id uint))
  (map-get? health-status-logs { log-id: log-id })
)

(define-read-only (get-release-record (case-id uint))
  (map-get? release-records { case-id: case-id })
)

(define-read-only (get-violation-record (violation-id uint))
  (map-get? violation-records { violation-id: violation-id })
)

(define-read-only (get-user-authorization (user principal))
  (map-get? authorized-users { user: user })
)

(define-read-only (check-quarantine-status (case-id uint))
  (match (map-get? quarantine-cases { case-id: case-id })
    case-data (ok {
      status: (get status case-data),
      quarantine-end: (get quarantine-end case-data),
      is-complete: (>= block-height (get quarantine-end case-data)),
      days-remaining: (if (>= block-height (get quarantine-end case-data))
        u0
        (- (get quarantine-end case-data) block-height)
      )
    })
    err-not-found
  )
)

(define-read-only (verify-release-eligibility (case-id uint))
  (match (map-get? quarantine-cases { case-id: case-id })
    case-data
      (match (map-get? case-examination-count { case-id: case-id })
        exam-count
          (ok {
            eligible: (and
              (is-eq (get status case-data) "ACTIVE")
              (>= block-height (get quarantine-end case-data))
              (>= (get count exam-count) u2)
            ),
            quarantine-complete: (>= block-height (get quarantine-end case-data)),
            examination-count: (get count exam-count),
            minimum-exams-met: (>= (get count exam-count) u2)
          })
        err-not-found
      )
    err-not-found
  )
)

(define-read-only (get-case-examination-count (case-id uint))
  (match (map-get? case-examination-count { case-id: case-id })
    data (ok (get count data))
    err-not-found
  )
)

(define-read-only (get-system-stats)
  {
    total-cases: (var-get case-counter),
    total-examinations: (var-get examination-counter),
    total-health-logs: (var-get health-log-counter),
    total-violations: (var-get violation-counter),
    system-active: (var-get system-active)
  }
)

(define-read-only (calculate-quarantine-remaining (case-id uint))
  (match (map-get? quarantine-cases { case-id: case-id })
    case-data
      (if (>= block-height (get quarantine-end case-data))
        (ok u0)
        (ok (- (get quarantine-end case-data) block-height))
      )
    err-not-found
  )
)


;; title: bite-quarantine-monitor
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

