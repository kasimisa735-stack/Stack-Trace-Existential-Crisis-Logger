;; title: error-at-line-1-in-minified-code
;; version: 1.0.0
;; summary: Grief counseling for minified code debugging
;; description: Provides tracking and emotional support when production errors point to bundle.min.js:1:847362

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-input (err u102))
(define-constant err-already-resolved (err u103))
(define-constant err-unauthorized (err u104))

(define-constant max-emotional-impact u10)
(define-constant max-description-length u500)
(define-constant counseling-threshold u7)

;; data vars
(define-data-var error-counter uint u0)
(define-data-var total-emotional-damage uint u0)
(define-data-var total-hours-lost uint u0)
(define-data-var community-solidarity-score uint u0)

;; data maps
(define-map errors
  { error-id: uint }
  {
    reporter: principal,
    file-location: (string-ascii 200),
    error-message: (string-utf8 500),
    emotional-impact: uint,
    time-spent-minutes: uint,
    is-resolved: bool,
    resolution-strategy: (optional (string-utf8 500)),
    block-height: uint,
    support-count: uint,
    timestamp: uint
  }
)

(define-map developer-stats
  { developer: principal }
  {
    total-errors: uint,
    total-time-lost: uint,
    cumulative-impact: uint,
    resolved-count: uint,
    sanity-level: uint,
    badges-earned: uint
  }
)

(define-map support-sessions
  { error-id: uint, supporter: principal }
  {
    support-message: (string-utf8 200),
    empathy-level: uint,
    given-at: uint
  }
)

(define-map error-tags
  { error-id: uint, tag: (string-ascii 50) }
  { tagged-at: uint }
)

;; private functions
(define-private (is-valid-emotional-impact (impact uint))
  (and (> impact u0) (<= impact max-emotional-impact))
)

(define-private (calculate-sanity-level (total-impact uint) (resolved-count uint))
  (let
    (
      (base-sanity u100)
      (impact-penalty (/ total-impact u10))
      (resolution-bonus (* resolved-count u5))
    )
    (if (>= base-sanity (+ impact-penalty (- resolution-bonus)))
      (- (+ base-sanity resolution-bonus) impact-penalty)
      u0
    )
  )
)

(define-private (update-community-solidarity)
  (let
    (
      (current-score (var-get community-solidarity-score))
    )
    (var-set community-solidarity-score (+ current-score u1))
  )
)

(define-private (award-badge (developer principal) (error-count uint))
  (let
    (
      (stats (default-to 
        { total-errors: u0, total-time-lost: u0, cumulative-impact: u0, 
          resolved-count: u0, sanity-level: u100, badges-earned: u0 }
        (map-get? developer-stats { developer: developer })
      ))
    )
    (if (or (is-eq error-count u10) (is-eq error-count u50) (is-eq error-count u100))
      (map-set developer-stats 
        { developer: developer }
        (merge stats { badges-earned: (+ (get badges-earned stats) u1) })
      )
      true
    )
  )
)

;; public functions
(define-public (log-error 
  (file-location (string-ascii 200)) 
  (error-message (string-utf8 500))
  (emotional-impact uint)
  (time-spent-minutes uint)
)
  (let
    (
      (error-id (+ (var-get error-counter) u1))
      (current-stats (default-to
        { total-errors: u0, total-time-lost: u0, cumulative-impact: u0,
          resolved-count: u0, sanity-level: u100, badges-earned: u0 }
        (map-get? developer-stats { developer: tx-sender })
      ))
    )
    (asserts! (is-valid-emotional-impact emotional-impact) err-invalid-input)
    (asserts! (> (len file-location) u0) err-invalid-input)
    (asserts! (> (len error-message) u0) err-invalid-input)
    
    (map-set errors
      { error-id: error-id }
      {
        reporter: tx-sender,
        file-location: file-location,
        error-message: error-message,
        emotional-impact: emotional-impact,
        time-spent-minutes: time-spent-minutes,
        is-resolved: false,
        resolution-strategy: none,
        block-height: stacks-block-height,
        support-count: u0,
        timestamp: stacks-block-height
      }
    )
    
    (var-set error-counter error-id)
    (var-set total-emotional-damage (+ (var-get total-emotional-damage) emotional-impact))
    (var-set total-hours-lost (+ (var-get total-hours-lost) (/ time-spent-minutes u60)))
    
    (map-set developer-stats
      { developer: tx-sender }
      {
        total-errors: (+ (get total-errors current-stats) u1),
        total-time-lost: (+ (get total-time-lost current-stats) time-spent-minutes),
        cumulative-impact: (+ (get cumulative-impact current-stats) emotional-impact),
        resolved-count: (get resolved-count current-stats),
        sanity-level: (calculate-sanity-level 
          (+ (get cumulative-impact current-stats) emotional-impact)
          (get resolved-count current-stats)
        ),
        badges-earned: (get badges-earned current-stats)
      }
    )
    
    (award-badge tx-sender (+ (get total-errors current-stats) u1))
    (ok error-id)
  )
)

(define-public (resolve-error (error-id uint) (resolution-strategy (string-utf8 500)))
  (let
    (
      (error-data (unwrap! (map-get? errors { error-id: error-id }) err-not-found))
      (reporter (get reporter error-data))
      (current-stats (unwrap! (map-get? developer-stats { developer: reporter }) err-not-found))
    )
    (asserts! (is-eq tx-sender reporter) err-unauthorized)
    (asserts! (not (get is-resolved error-data)) err-already-resolved)
    (asserts! (> (len resolution-strategy) u0) err-invalid-input)
    
    (map-set errors
      { error-id: error-id }
      (merge error-data { 
        is-resolved: true,
        resolution-strategy: (some resolution-strategy)
      })
    )
    
    (map-set developer-stats
      { developer: reporter }
      (merge current-stats {
        resolved-count: (+ (get resolved-count current-stats) u1),
        sanity-level: (calculate-sanity-level
          (get cumulative-impact current-stats)
          (+ (get resolved-count current-stats) u1)
        )
      })
    )
    
    (ok true)
  )
)

(define-public (offer-support 
  (error-id uint)
  (support-message (string-utf8 200))
  (empathy-level uint)
)
  (let
    (
      (error-data (unwrap! (map-get? errors { error-id: error-id }) err-not-found))
    )
    (asserts! (> (len support-message) u0) err-invalid-input)
    (asserts! (and (> empathy-level u0) (<= empathy-level u10)) err-invalid-input)
    
    (map-set support-sessions
      { error-id: error-id, supporter: tx-sender }
      {
        support-message: support-message,
        empathy-level: empathy-level,
        given-at: stacks-block-height
      }
    )
    
    (map-set errors
      { error-id: error-id }
      (merge error-data { support-count: (+ (get support-count error-data) u1) })
    )
    
    (update-community-solidarity)
    (ok true)
  )
)

(define-public (tag-error (error-id uint) (tag (string-ascii 50)))
  (let
    (
      (error-data (unwrap! (map-get? errors { error-id: error-id }) err-not-found))
    )
    (asserts! (> (len tag) u0) err-invalid-input)
    
    (map-set error-tags
      { error-id: error-id, tag: tag }
      { tagged-at: stacks-block-height }
    )
    
    (ok true)
  )
)

;; read only functions
(define-read-only (get-error (error-id uint))
  (ok (map-get? errors { error-id: error-id }))
)

(define-read-only (get-developer-stats (developer principal))
  (ok (map-get? developer-stats { developer: developer }))
)

(define-read-only (get-support-session (error-id uint) (supporter principal))
  (ok (map-get? support-sessions { error-id: error-id, supporter: supporter }))
)

(define-read-only (get-error-tag (error-id uint) (tag (string-ascii 50)))
  (ok (map-get? error-tags { error-id: error-id, tag: tag }))
)

(define-read-only (get-total-errors)
  (ok (var-get error-counter))
)

(define-read-only (get-total-emotional-damage)
  (ok (var-get total-emotional-damage))
)

(define-read-only (get-total-hours-lost)
  (ok (var-get total-hours-lost))
)

(define-read-only (get-community-solidarity-score)
  (ok (var-get community-solidarity-score))
)

(define-read-only (needs-counseling (error-id uint))
  (match (map-get? errors { error-id: error-id })
    error-data (ok (>= (get emotional-impact error-data) counseling-threshold))
    err-not-found
  )
)

(define-read-only (get-contract-stats)
  (ok {
    total-errors: (var-get error-counter),
    total-emotional-damage: (var-get total-emotional-damage),
    total-hours-lost: (var-get total-hours-lost),
    community-solidarity: (var-get community-solidarity-score)
  })
)

