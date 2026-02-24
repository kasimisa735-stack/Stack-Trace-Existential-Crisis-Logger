;; title: null-pointer-inception-tracker
;; version: 1.0.0
;; summary: Nested exception hierarchy tracker
;; description: Counts nested exceptions where the real error is buried 12 levels deep

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-depth (err u202))
(define-constant err-invalid-input (err u203))
(define-constant err-unauthorized (err u204))
(define-constant err-stack-overflow (err u205))

(define-constant max-nesting-depth u50)
(define-constant critical-depth-threshold u12)
(define-constant max-stack-frames u100)
(define-constant sanity-critical-threshold u20)

;; data vars
(define-data-var exception-counter uint u0)
(define-data-var deepest-exception uint u0)
(define-data-var total-debugging-hours uint u0)
(define-data-var total-stack-frames-traversed uint u0)
(define-data-var psychological-toll-index uint u0)

;; data maps
(define-map exceptions
  { exception-id: uint }
  {
    tracker: principal,
    nesting-depth: uint,
    root-cause: (string-utf8 500),
    surface-error: (string-utf8 500),
    time-to-root: uint,
    stack-frames: uint,
    is-resolved: bool,
    learning-documented: bool,
    block-height: uint,
    sanity-damage: uint
  }
)

(define-map exception-layers
  { exception-id: uint, layer: uint }
  {
    exception-type: (string-ascii 100),
    exception-message: (string-utf8 300),
    file-location: (string-ascii 200),
    line-number: uint,
    confusion-level: uint
  }
)

(define-map tracker-stats
  { tracker: principal }
  {
    total-exceptions: uint,
    deepest-encountered: uint,
    total-time-invested: uint,
    total-layers-traversed: uint,
    mental-fortitude: uint,
    expertise-level: uint,
    war-stories: uint
  }
)

(define-map exception-patterns
  { pattern-id: uint }
  {
    pattern-name: (string-ascii 100),
    common-depth: uint,
    occurrence-count: uint,
    difficulty-rating: uint,
    created-by: principal
  }
)

(define-map root-cause-catalog
  { exception-id: uint }
  {
    actual-cause: (string-utf8 500),
    misleading-indicators: (string-utf8 500),
    time-wasted: uint,
    lessons-learned: (string-utf8 500)
  }
)

;; private functions
(define-private (is-valid-depth (depth uint))
  (and (> depth u0) (<= depth max-nesting-depth))
)

(define-private (calculate-sanity-damage (depth uint) (time-spent uint))
  (let
    (
      (depth-factor (/ (* depth u100) max-nesting-depth))
      (time-factor (/ time-spent u10))
    )
    (+ depth-factor time-factor)
  )
)

(define-private (calculate-mental-fortitude (total-exceptions uint) (deepest uint))
  (let
    (
      (base-fortitude u100)
      (experience-bonus (* total-exceptions u2))
      (depth-penalty (/ deepest u2))
    )
    (if (>= (+ base-fortitude experience-bonus) depth-penalty)
      (- (+ base-fortitude experience-bonus) depth-penalty)
      u0
    )
  )
)

(define-private (calculate-expertise (total-exceptions uint) (total-layers uint))
  (let
    (
      (exception-score (/ total-exceptions u5))
      (layer-score (/ total-layers u20))
    )
    (if (> (+ exception-score layer-score) u100)
      u100
      (+ exception-score layer-score)
    )
  )
)

(define-private (update-psychological-toll (damage uint))
  (let
    (
      (current-toll (var-get psychological-toll-index))
    )
    (var-set psychological-toll-index (+ current-toll damage))
  )
)

(define-private (is-critical-depth (depth uint))
  (>= depth critical-depth-threshold)
)

(define-private (award-war-story (tracker principal) (depth uint))
  (if (is-critical-depth depth)
    (let
      (
        (stats (default-to
          { total-exceptions: u0, deepest-encountered: u0, total-time-invested: u0,
            total-layers-traversed: u0, mental-fortitude: u100, expertise-level: u0, war-stories: u0 }
          (map-get? tracker-stats { tracker: tracker })
        ))
      )
      (map-set tracker-stats
        { tracker: tracker }
        (merge stats { war-stories: (+ (get war-stories stats) u1) })
      )
    )
    true
  )
)

;; public functions
(define-public (track-exception
  (nesting-depth uint)
  (root-cause (string-utf8 500))
  (surface-error (string-utf8 500))
  (time-to-root uint)
  (stack-frames uint)
)
  (let
    (
      (exception-id (+ (var-get exception-counter) u1))
      (sanity-damage (calculate-sanity-damage nesting-depth time-to-root))
      (current-stats (default-to
        { total-exceptions: u0, deepest-encountered: u0, total-time-invested: u0,
          total-layers-traversed: u0, mental-fortitude: u100, expertise-level: u0, war-stories: u0 }
        (map-get? tracker-stats { tracker: tx-sender })
      ))
    )
    (asserts! (is-valid-depth nesting-depth) err-invalid-depth)
    (asserts! (> (len root-cause) u0) err-invalid-input)
    (asserts! (> (len surface-error) u0) err-invalid-input)
    (asserts! (<= stack-frames max-stack-frames) err-stack-overflow)
    
    (map-set exceptions
      { exception-id: exception-id }
      {
        tracker: tx-sender,
        nesting-depth: nesting-depth,
        root-cause: root-cause,
        surface-error: surface-error,
        time-to-root: time-to-root,
        stack-frames: stack-frames,
        is-resolved: false,
        learning-documented: false,
        block-height: stacks-block-height,
        sanity-damage: sanity-damage
      }
    )
    
    (var-set exception-counter exception-id)
    (var-set total-debugging-hours (+ (var-get total-debugging-hours) (/ time-to-root u60)))
    (var-set total-stack-frames-traversed (+ (var-get total-stack-frames-traversed) stack-frames))
    
    (if (> nesting-depth (var-get deepest-exception))
      (var-set deepest-exception nesting-depth)
      true
    )
    
    (let
      (
        (new-deepest (if (> nesting-depth (get deepest-encountered current-stats))
          nesting-depth
          (get deepest-encountered current-stats)
        ))
      )
      (map-set tracker-stats
        { tracker: tx-sender }
        {
          total-exceptions: (+ (get total-exceptions current-stats) u1),
          deepest-encountered: new-deepest,
          total-time-invested: (+ (get total-time-invested current-stats) time-to-root),
          total-layers-traversed: (+ (get total-layers-traversed current-stats) nesting-depth),
          mental-fortitude: (calculate-mental-fortitude
            (+ (get total-exceptions current-stats) u1)
            new-deepest
          ),
          expertise-level: (calculate-expertise
            (+ (get total-exceptions current-stats) u1)
            (+ (get total-layers-traversed current-stats) nesting-depth)
          ),
          war-stories: (get war-stories current-stats)
        }
      )
    )
    
    (update-psychological-toll sanity-damage)
    (award-war-story tx-sender nesting-depth)
    (ok exception-id)
  )
)

(define-public (add-exception-layer
  (exception-id uint)
  (layer uint)
  (exception-type (string-ascii 100))
  (exception-message (string-utf8 300))
  (file-location (string-ascii 200))
  (line-number uint)
  (confusion-level uint)
)
  (let
    (
      (exception-data (unwrap! (map-get? exceptions { exception-id: exception-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get tracker exception-data)) err-unauthorized)
    (asserts! (<= layer (get nesting-depth exception-data)) err-invalid-depth)
    (asserts! (> (len exception-type) u0) err-invalid-input)
    (asserts! (<= confusion-level u10) err-invalid-input)
    
    (map-set exception-layers
      { exception-id: exception-id, layer: layer }
      {
        exception-type: exception-type,
        exception-message: exception-message,
        file-location: file-location,
        line-number: line-number,
        confusion-level: confusion-level
      }
    )
    
    (ok true)
  )
)

(define-public (document-root-cause
  (exception-id uint)
  (actual-cause (string-utf8 500))
  (misleading-indicators (string-utf8 500))
  (time-wasted uint)
  (lessons-learned (string-utf8 500))
)
  (let
    (
      (exception-data (unwrap! (map-get? exceptions { exception-id: exception-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get tracker exception-data)) err-unauthorized)
    (asserts! (> (len actual-cause) u0) err-invalid-input)
    (asserts! (> (len lessons-learned) u0) err-invalid-input)
    
    (map-set root-cause-catalog
      { exception-id: exception-id }
      {
        actual-cause: actual-cause,
        misleading-indicators: misleading-indicators,
        time-wasted: time-wasted,
        lessons-learned: lessons-learned
      }
    )
    
    (map-set exceptions
      { exception-id: exception-id }
      (merge exception-data { 
        learning-documented: true,
        is-resolved: true
      })
    )
    
    (ok true)
  )
)

(define-public (create-exception-pattern
  (pattern-name (string-ascii 100))
  (common-depth uint)
  (difficulty-rating uint)
)
  (let
    (
      (pattern-id (+ (var-get exception-counter) u1000))
    )
    (asserts! (> (len pattern-name) u0) err-invalid-input)
    (asserts! (is-valid-depth common-depth) err-invalid-depth)
    (asserts! (<= difficulty-rating u10) err-invalid-input)
    
    (map-set exception-patterns
      { pattern-id: pattern-id }
      {
        pattern-name: pattern-name,
        common-depth: common-depth,
        occurrence-count: u1,
        difficulty-rating: difficulty-rating,
        created-by: tx-sender
      }
    )
    
    (ok pattern-id)
  )
)

;; read only functions
(define-read-only (get-exception (exception-id uint))
  (ok (map-get? exceptions { exception-id: exception-id }))
)

(define-read-only (get-exception-layer (exception-id uint) (layer uint))
  (ok (map-get? exception-layers { exception-id: exception-id, layer: layer }))
)

(define-read-only (get-tracker-stats (tracker principal))
  (ok (map-get? tracker-stats { tracker: tracker }))
)

(define-read-only (get-root-cause-documentation (exception-id uint))
  (ok (map-get? root-cause-catalog { exception-id: exception-id }))
)

(define-read-only (get-exception-pattern (pattern-id uint))
  (ok (map-get? exception-patterns { pattern-id: pattern-id }))
)

(define-read-only (get-total-exceptions)
  (ok (var-get exception-counter))
)

(define-read-only (get-deepest-exception)
  (ok (var-get deepest-exception))
)

(define-read-only (get-total-debugging-hours)
  (ok (var-get total-debugging-hours))
)

(define-read-only (get-psychological-toll)
  (ok (var-get psychological-toll-index))
)

(define-read-only (is-critical-exception (exception-id uint))
  (match (map-get? exceptions { exception-id: exception-id })
    exception-data (ok (is-critical-depth (get nesting-depth exception-data)))
    err-not-found
  )
)

(define-read-only (get-global-stats)
  (ok {
    total-exceptions: (var-get exception-counter),
    deepest-exception: (var-get deepest-exception),
    total-debugging-hours: (var-get total-debugging-hours),
    total-stack-frames: (var-get total-stack-frames-traversed),
    psychological-toll: (var-get psychological-toll-index)
  })
)

