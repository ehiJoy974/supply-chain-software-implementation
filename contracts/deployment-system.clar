;; Supply Chain Software Deployment System

(define-map implementation-projects
  { project-id: uint }
  {
    client: principal,
    software-type: (string-ascii 50),
    start-date: uint,
    phase: (string-ascii 30),
    status: (string-ascii 20)
  }
)

(define-map needs-assessments
  { project-id: uint }
  {
    requirements: (string-ascii 300),
    business-processes: (string-ascii 200),
    assessment-date: uint,
    approved: bool
  }
)

(define-map vendor-selections
  { project-id: uint }
  {
    vendor-name: (string-ascii 100),
    solution: (string-ascii 100),
    selection-criteria: (string-ascii 200),
    contract-value: uint,
    selected-date: uint
  }
)

(define-map system-configurations
  { project-id: uint, config-id: uint }
  {
    module-name: (string-ascii 50),
    settings: (string-ascii 300),
    configured-by: principal,
    config-date: uint,
    tested: bool
  }
)

(define-map training-sessions
  { session-id: uint }
  {
    project-id: uint,
    topic: (string-ascii 100),
    participants: uint,
    session-date: uint,
    completed: bool
  }
)

(define-data-var project-counter uint u0)
(define-data-var session-counter uint u0)

(define-constant err-not-found (err u100))
(define-constant err-unauthorized (err u101))
(define-constant err-invalid (err u102))

(define-public (create-implementation-project
  (software-type (string-ascii 50))
  (start-date uint))
  (let ((new-id (+ (var-get project-counter) u1)))
    (map-set implementation-projects { project-id: new-id }
      { client: tx-sender, software-type: software-type, start-date: start-date, phase: "assessment", status: "active" })
    (var-set project-counter new-id)
    (ok new-id)
  )
)

(define-public (submit-needs-assessment
  (project-id uint)
  (requirements (string-ascii 300))
  (business-processes (string-ascii 200))
  (assessment-date uint))
  (let ((proj (unwrap! (map-get? implementation-projects { project-id: project-id }) err-not-found)))
    (asserts! (is-eq (get client proj) tx-sender) err-unauthorized)
    (map-set needs-assessments { project-id: project-id }
      { requirements: requirements, business-processes: business-processes, assessment-date: assessment-date, approved: false })
    (ok true)
  )
)

(define-public (approve-assessment (project-id uint))
  (let 
    (
      (assessment (unwrap! (map-get? needs-assessments { project-id: project-id }) err-not-found))
      (proj (unwrap! (map-get? implementation-projects { project-id: project-id }) err-not-found))
    )
    (map-set needs-assessments { project-id: project-id } (merge assessment { approved: true }))
    (map-set implementation-projects { project-id: project-id } (merge proj { phase: "vendor-selection" }))
    (ok true)
  )
)

(define-public (select-vendor
  (project-id uint)
  (vendor-name (string-ascii 100))
  (solution (string-ascii 100))
  (selection-criteria (string-ascii 200))
  (contract-value uint)
  (selected-date uint))
  (let ((proj (unwrap! (map-get? implementation-projects { project-id: project-id }) err-not-found)))
    (asserts! (is-eq (get client proj) tx-sender) err-unauthorized)
    (map-set vendor-selections { project-id: project-id }
      { vendor-name: vendor-name, solution: solution, selection-criteria: selection-criteria, contract-value: contract-value, selected-date: selected-date })
    (map-set implementation-projects { project-id: project-id } (merge proj { phase: "configuration" }))
    (ok true)
  )
)

(define-public (add-configuration
  (project-id uint)
  (config-id uint)
  (module-name (string-ascii 50))
  (settings (string-ascii 300))
  (config-date uint))
  (let ((proj (unwrap! (map-get? implementation-projects { project-id: project-id }) err-not-found)))
    (map-set system-configurations { project-id: project-id, config-id: config-id }
      { module-name: module-name, settings: settings, configured-by: tx-sender, config-date: config-date, tested: false })
    (ok true)
  )
)

(define-public (mark-config-tested
  (project-id uint)
  (config-id uint))
  (let ((config (unwrap! (map-get? system-configurations { project-id: project-id, config-id: config-id }) err-not-found)))
    (map-set system-configurations { project-id: project-id, config-id: config-id } (merge config { tested: true }))
    (ok true)
  )
)

(define-public (create-training-session
  (project-id uint)
  (topic (string-ascii 100))
  (participants uint)
  (session-date uint))
  (let 
    (
      (proj (unwrap! (map-get? implementation-projects { project-id: project-id }) err-not-found))
      (new-id (+ (var-get session-counter) u1))
    )
    (map-set training-sessions { session-id: new-id }
      { project-id: project-id, topic: topic, participants: participants, session-date: session-date, completed: false })
    (var-set session-counter new-id)
    (ok new-id)
  )
)

(define-public (complete-training (session-id uint))
  (let ((session (unwrap! (map-get? training-sessions { session-id: session-id }) err-not-found)))
    (map-set training-sessions { session-id: session-id } (merge session { completed: true }))
    (ok true)
  )
)

(define-public (advance-to-training (project-id uint))
  (let ((proj (unwrap! (map-get? implementation-projects { project-id: project-id }) err-not-found)))
    (asserts! (is-eq (get client proj) tx-sender) err-unauthorized)
    (map-set implementation-projects { project-id: project-id } (merge proj { phase: "training" }))
    (ok true)
  )
)

(define-read-only (get-project (project-id uint))
  (map-get? implementation-projects { project-id: project-id })
)

(define-read-only (get-assessment (project-id uint))
  (map-get? needs-assessments { project-id: project-id })
)

(define-read-only (get-vendor (project-id uint))
  (map-get? vendor-selections { project-id: project-id })
)

(define-read-only (get-configuration (project-id uint) (config-id uint))
  (map-get? system-configurations { project-id: project-id, config-id: config-id })
)

(define-read-only (get-training (session-id uint))
  (map-get? training-sessions { session-id: session-id })
)


;; title: deployment-system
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

