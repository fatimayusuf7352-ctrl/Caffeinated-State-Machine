;; Jitter Detector Contract
;; Monitors over-caffeination levels in production

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-level (err u101))
(define-constant err-invalid-threshold (err u102))
(define-constant err-system-not-found (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-invalid-duration (err u105))
(define-constant err-no-readings (err u106))

;; Jitter levels
(define-constant jitter-level-normal u0)
(define-constant jitter-level-mild u1)
(define-constant jitter-level-moderate u2)
(define-constant jitter-level-severe u3)
(define-constant jitter-level-critical u4)

;; Data Variables
(define-data-var global-threshold uint u75)
(define-data-var monitoring-enabled bool true)
(define-data-var alert-count uint u0)
(define-data-var total-systems uint u0)

;; Data Maps
(define-map systems
  { system-id: (string-ascii 64) }
  {
    caffeine-level: uint,
    jitter-level: uint,
    last-updated: uint,
    status: (string-ascii 20),
    alert-threshold: uint,
    readings-count: uint
  }
)

(define-map system-history
  { system-id: (string-ascii 64), timestamp: uint }
  {
    caffeine-level: uint,
    jitter-level: uint,
    event-type: (string-ascii 30)
  }
)

(define-map alert-log
  { alert-id: uint }
  {
    system-id: (string-ascii 64),
    timestamp: uint,
    jitter-level: uint,
    message: (string-ascii 100)
  }
)

;; Private Functions
(define-private (calculate-jitter-level (caffeine-level uint))
  (if (<= caffeine-level u25)
    jitter-level-normal
    (if (<= caffeine-level u50)
      jitter-level-mild
      (if (<= caffeine-level u75)
        jitter-level-moderate
        (if (<= caffeine-level u90)
          jitter-level-severe
          jitter-level-critical
        )
      )
    )
  )
)

(define-private (is-owner)
  (is-eq tx-sender contract-owner)
)

;; Public Functions

;; Register a new system for monitoring
(define-public (register-system (system-id (string-ascii 64)) (threshold uint))
  (begin
    (asserts! (is-owner) err-owner-only)
    (asserts! (and (> threshold u0) (<= threshold u100)) err-invalid-threshold)
    (asserts! (is-none (map-get? systems { system-id: system-id })) err-already-exists)
    
    (map-set systems
      { system-id: system-id }
      {
        caffeine-level: u0,
        jitter-level: jitter-level-normal,
        last-updated: stacks-block-height,
        status: "active",
        alert-threshold: threshold,
        readings-count: u0
      }
    )
    
    (var-set total-systems (+ (var-get total-systems) u1))
    (ok true)
  )
)

;; Update caffeine level for a system
(define-public (update-caffeine-level (system-id (string-ascii 64)) (level uint))
  (let
    (
      (system (unwrap! (map-get? systems { system-id: system-id }) err-system-not-found))
    )
    (asserts! (and (>= level u0) (<= level u100)) err-invalid-level)
    (asserts! (var-get monitoring-enabled) (err u107))
    
    (let
      (
        (new-jitter-level (calculate-jitter-level level))
        (current-readings (get readings-count system))
      )
      
      ;; Update system data
      (map-set systems
        { system-id: system-id }
        {
          caffeine-level: level,
          jitter-level: new-jitter-level,
          last-updated: stacks-block-height,
          status: (if (>= level (get alert-threshold system)) "warning" "active"),
          alert-threshold: (get alert-threshold system),
          readings-count: (+ current-readings u1)
        }
      )
      
      ;; Log to history
      (map-set system-history
        { system-id: system-id, timestamp: stacks-block-height }
        {
          caffeine-level: level,
          jitter-level: new-jitter-level,
          event-type: "level-update"
        }
      )
      
      ;; Create alert if threshold exceeded
      (if (>= level (get alert-threshold system))
        (begin
          (map-set alert-log
            { alert-id: (var-get alert-count) }
            {
              system-id: system-id,
              timestamp: stacks-block-height,
              jitter-level: new-jitter-level,
              message: "Caffeine threshold exceeded"
            }
          )
          (var-set alert-count (+ (var-get alert-count) u1))
        )
        true
      )
      
      (ok new-jitter-level)
    )
  )
)

;; Set global threshold
(define-public (set-global-threshold (threshold uint))
  (begin
    (asserts! (is-owner) err-owner-only)
    (asserts! (and (> threshold u0) (<= threshold u100)) err-invalid-threshold)
    (var-set global-threshold threshold)
    (ok true)
  )
)

;; Toggle monitoring
(define-public (toggle-monitoring (enabled bool))
  (begin
    (asserts! (is-owner) err-owner-only)
    (var-set monitoring-enabled enabled)
    (ok enabled)
  )
)

;; Update alert threshold for a specific system
(define-public (update-system-threshold (system-id (string-ascii 64)) (threshold uint))
  (let
    (
      (system (unwrap! (map-get? systems { system-id: system-id }) err-system-not-found))
    )
    (asserts! (is-owner) err-owner-only)
    (asserts! (and (> threshold u0) (<= threshold u100)) err-invalid-threshold)
    
    (map-set systems
      { system-id: system-id }
      (merge system { alert-threshold: threshold })
    )
    (ok true)
  )
)

;; Read-only Functions

(define-read-only (get-system-status (system-id (string-ascii 64)))
  (ok (map-get? systems { system-id: system-id }))
)

(define-read-only (get-caffeine-level (system-id (string-ascii 64)))
  (ok (get caffeine-level (default-to 
    { caffeine-level: u0, jitter-level: u0, last-updated: u0, status: "", alert-threshold: u0, readings-count: u0 }
    (map-get? systems { system-id: system-id })
  )))
)

(define-read-only (get-jitter-level (system-id (string-ascii 64)))
  (ok (get jitter-level (default-to 
    { caffeine-level: u0, jitter-level: u0, last-updated: u0, status: "", alert-threshold: u0, readings-count: u0 }
    (map-get? systems { system-id: system-id })
  )))
)

(define-read-only (get-global-threshold)
  (ok (var-get global-threshold))
)

(define-read-only (is-monitoring-enabled)
  (ok (var-get monitoring-enabled))
)

(define-read-only (get-alert-count)
  (ok (var-get alert-count))
)

(define-read-only (get-total-systems)
  (ok (var-get total-systems))
)

(define-read-only (get-alert (alert-id uint))
  (ok (map-get? alert-log { alert-id: alert-id }))
)

(define-read-only (get-history-entry (system-id (string-ascii 64)) (timestamp uint))
  (ok (map-get? system-history { system-id: system-id, timestamp: timestamp }))
)

(define-read-only (get-system-readings-count (system-id (string-ascii 64)))
  (ok (get readings-count (default-to 
    { caffeine-level: u0, jitter-level: u0, last-updated: u0, status: "", alert-threshold: u0, readings-count: u0 }
    (map-get? systems { system-id: system-id })
  )))
)

;; title: jitter-detector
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


