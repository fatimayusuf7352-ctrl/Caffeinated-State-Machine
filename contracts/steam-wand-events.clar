;; Steam Wand Events Contract
;; Emits high-pressure event streams

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u300))
(define-constant err-invalid-pressure (err u301))
(define-constant err-event-not-found (err u302))
(define-constant err-stream-not-found (err u303))
(define-constant err-invalid-filter (err u304))
(define-constant err-stream-inactive (err u305))
(define-constant err-rate-limit (err u306))

;; Event types
(define-constant event-type-pressure-spike u1)
(define-constant event-type-temperature-change u2)
(define-constant event-type-flow-rate-change u3)
(define-constant event-type-system-alert u4)
(define-constant event-type-maintenance u5)

;; Pressure levels
(define-constant pressure-low u1)
(define-constant pressure-normal u2)
(define-constant pressure-high u3)
(define-constant pressure-critical u4)

;; Data Variables
(define-data-var total-events uint u0)
(define-data-var active-streams uint u0)
(define-data-var events-per-block uint u0)
(define-data-var max-events-per-block uint u100)
(define-data-var last-event-block uint u0)
(define-data-var total-subscribers uint u0)

;; Data Maps
(define-map events
  { event-id: uint }
  {
    event-type: uint,
    stream-id: (string-ascii 64),
    timestamp: uint,
    pressure-level: uint,
    temperature: uint,
    flow-rate: uint,
    metadata: (string-ascii 200)
  }
)

(define-map event-streams
  { stream-id: (string-ascii 64) }
  {
    name: (string-ascii 100),
    active: bool,
    event-count: uint,
    last-event-time: uint,
    subscriber-count: uint,
    max-pressure: uint,
    avg-pressure: uint
  }
)

(define-map subscribers
  { subscriber: principal, stream-id: (string-ascii 64) }
  {
    subscribed-at: uint,
    events-received: uint,
    last-event-id: uint,
    active: bool
  }
)

(define-map stream-filters
  { stream-id: (string-ascii 64), filter-id: uint }
  {
    event-type: uint,
    min-pressure: uint,
    max-pressure: uint,
    enabled: bool
  }
)

(define-map event-index
  { stream-id: (string-ascii 64), index: uint }
  { event-id: uint }
)

;; Private Functions
(define-private (is-owner)
  (is-eq tx-sender contract-owner)
)

(define-private (calculate-avg-pressure (current-avg uint) (new-pressure uint) (count uint))
  (if (is-eq count u0)
    new-pressure
    (/ (+ (* current-avg (- count u1)) new-pressure) count)
  )
)

(define-private (check-rate-limit)
  (if (is-eq stacks-block-height (var-get last-event-block))
    (< (var-get events-per-block) (var-get max-events-per-block))
    true
  )
)

;; Public Functions

;; Create a new event stream
(define-public (create-stream (stream-id (string-ascii 64)) (name (string-ascii 100)))
  (begin
    (asserts! (is-owner) err-owner-only)
    (asserts! (is-none (map-get? event-streams { stream-id: stream-id })) (err u307))
    
    (map-set event-streams
      { stream-id: stream-id }
      {
        name: name,
        active: true,
        event-count: u0,
        last-event-time: u0,
        subscriber-count: u0,
        max-pressure: u0,
        avg-pressure: u0
      }
    )
    
    (var-set active-streams (+ (var-get active-streams) u1))
    (ok true)
  )
)

;; Emit an event to a stream
(define-public (emit-event
  (stream-id (string-ascii 64))
  (event-type uint)
  (pressure-level uint)
  (temperature uint)
  (flow-rate uint)
  (metadata (string-ascii 200)))
  (let
    (
      (stream (unwrap! (map-get? event-streams { stream-id: stream-id }) err-stream-not-found))
      (event-id (var-get total-events))
    )
    (asserts! (get active stream) err-stream-inactive)
    (asserts! (check-rate-limit) err-rate-limit)
    (asserts! (and (>= pressure-level pressure-low) (<= pressure-level pressure-critical)) err-invalid-pressure)
    
    ;; Update rate limit tracking
    (if (is-eq stacks-block-height (var-get last-event-block))
      (var-set events-per-block (+ (var-get events-per-block) u1))
      (begin
        (var-set last-event-block stacks-block-height)
        (var-set events-per-block u1)
      )
    )
    
    ;; Create the event
    (map-set events
      { event-id: event-id }
      {
        event-type: event-type,
        stream-id: stream-id,
        timestamp: stacks-block-height,
        pressure-level: pressure-level,
        temperature: temperature,
        flow-rate: flow-rate,
        metadata: metadata
      }
    )
    
    ;; Update stream statistics
    (let
      (
        (new-count (+ (get event-count stream) u1))
        (new-max (if (> pressure-level (get max-pressure stream)) 
          pressure-level 
          (get max-pressure stream)))
        (new-avg (calculate-avg-pressure (get avg-pressure stream) pressure-level new-count))
      )
      
      (map-set event-streams
        { stream-id: stream-id }
        {
          name: (get name stream),
          active: true,
          event-count: new-count,
          last-event-time: stacks-block-height,
          subscriber-count: (get subscriber-count stream),
          max-pressure: new-max,
          avg-pressure: new-avg
        }
      )
      
      ;; Index the event for the stream
      (map-set event-index
        { stream-id: stream-id, index: (get event-count stream) }
        { event-id: event-id }
      )
    )
    
    (var-set total-events (+ event-id u1))
    (ok event-id)
  )
)

;; Subscribe to an event stream
(define-public (subscribe (stream-id (string-ascii 64)))
  (let
    (
      (stream (unwrap! (map-get? event-streams { stream-id: stream-id }) err-stream-not-found))
    )
    (asserts! (get active stream) err-stream-inactive)
    
    ;; Check if already subscribed
    (match (map-get? subscribers { subscriber: tx-sender, stream-id: stream-id })
      existing-sub
        ;; Reactivate if inactive
        (if (not (get active existing-sub))
          (begin
            (map-set subscribers
              { subscriber: tx-sender, stream-id: stream-id }
              (merge existing-sub { active: true })
            )
            (map-set event-streams
              { stream-id: stream-id }
              (merge stream { subscriber-count: (+ (get subscriber-count stream) u1) })
            )
            (var-set total-subscribers (+ (var-get total-subscribers) u1))
            (ok true)
          )
          (ok false)
        )
      ;; Create new subscription
      (begin
        (map-set subscribers
          { subscriber: tx-sender, stream-id: stream-id }
          {
            subscribed-at: stacks-block-height,
            events-received: u0,
            last-event-id: u0,
            active: true
          }
        )
        
        (map-set event-streams
          { stream-id: stream-id }
          (merge stream { subscriber-count: (+ (get subscriber-count stream) u1) })
        )
        
        (var-set total-subscribers (+ (var-get total-subscribers) u1))
        (ok true)
      )
    )
  )
)

;; Unsubscribe from an event stream
(define-public (unsubscribe (stream-id (string-ascii 64)))
  (let
    (
      (subscription (unwrap! (map-get? subscribers { subscriber: tx-sender, stream-id: stream-id }) (err u308)))
      (stream (unwrap! (map-get? event-streams { stream-id: stream-id }) err-stream-not-found))
    )
    (asserts! (get active subscription) (err u309))
    
    (map-set subscribers
      { subscriber: tx-sender, stream-id: stream-id }
      (merge subscription { active: false })
    )
    
    (map-set event-streams
      { stream-id: stream-id }
      (merge stream { subscriber-count: (if (> (get subscriber-count stream) u0)
        (- (get subscriber-count stream) u1)
        u0
      )})
    )
    
    (var-set total-subscribers (if (> (var-get total-subscribers) u0)
      (- (var-get total-subscribers) u1)
      u0
    ))
    
    (ok true)
  )
)

;; Toggle stream active status
(define-public (toggle-stream (stream-id (string-ascii 64)) (active bool))
  (let
    (
      (stream (unwrap! (map-get? event-streams { stream-id: stream-id }) err-stream-not-found))
    )
    (asserts! (is-owner) err-owner-only)
    
    (map-set event-streams
      { stream-id: stream-id }
      (merge stream { active: active })
    )
    
    (ok true)
  )
)

;; Set rate limit
(define-public (set-rate-limit (limit uint))
  (begin
    (asserts! (is-owner) err-owner-only)
    (var-set max-events-per-block limit)
    (ok true)
  )
)

;; Read-only Functions

(define-read-only (get-event (event-id uint))
  (ok (map-get? events { event-id: event-id }))
)

(define-read-only (get-stream (stream-id (string-ascii 64)))
  (ok (map-get? event-streams { stream-id: stream-id }))
)

(define-read-only (get-subscription (subscriber principal) (stream-id (string-ascii 64)))
  (ok (map-get? subscribers { subscriber: subscriber, stream-id: stream-id }))
)

(define-read-only (get-total-events)
  (ok (var-get total-events))
)

(define-read-only (get-active-streams)
  (ok (var-get active-streams))
)

(define-read-only (get-total-subscribers)
  (ok (var-get total-subscribers))
)

(define-read-only (get-stream-event-by-index (stream-id (string-ascii 64)) (index uint))
  (match (map-get? event-index { stream-id: stream-id, index: index })
    entry (ok (map-get? events { event-id: (get event-id entry) }))
    (ok none)
  )
)

(define-read-only (get-events-per-block)
  (ok (var-get events-per-block))
)

(define-read-only (get-max-events-per-block)
  (ok (var-get max-events-per-block))
)

;; title: steam-wand-events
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


