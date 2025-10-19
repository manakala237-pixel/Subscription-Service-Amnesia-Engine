;; Free Trial to Autopay Amnesia Coefficient Contract
;; Measures the inverse relationship between signup enthusiasm and cancellation memory retention

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-invalid-input (err u203))
(define-constant err-unauthorized (err u204))
(define-constant err-insufficient-data (err u205))

;; Data structures
(define-map user-signups
  { user: principal, signup-id: uint }
  {
    service-name: (string-ascii 50),
    signup-date: uint,
    trial-end-date: uint,
    initial-enthusiasm: uint,
    engagement-metrics: {
      daily-usage: uint,
      features-explored: uint,
      support-contacts: uint,
      referrals-made: uint
    },
    conversion-status: (string-ascii 20)
  }
)

(define-map user-cancellation-behavior
  { user: principal }
  {
    total-signups: uint,
    successful-cancellations: uint,
    forgotten-conversions: uint,
    average-cancellation-delay: uint,
    memory-retention-score: uint,
    last-updated: uint
  }
)

(define-map amnesia-coefficients
  { user: principal }
  {
    coefficient-value: uint,
    signup-enthusiasm-avg: uint,
    cancellation-memory-avg: uint,
    predictive-score: uint,
    risk-level: (string-ascii 20),
    calculation-date: uint
  }
)

(define-map global-analytics
  { metric-type: (string-ascii 30) }
  {
    total-count: uint,
    sum-value: uint,
    average-value: uint,
    last-updated: uint
  }
)

(define-map engagement-tracking
  { user: principal, signup-id: uint, day: uint }
  {
    usage-minutes: uint,
    actions-performed: uint,
    engagement-score: uint
  }
)

;; Data variables
(define-data-var signup-counter uint u0)
(define-data-var total-users-tracked uint u0)
(define-data-var global-amnesia-average uint u0)
(define-data-var enthusiasm-threshold uint u70)
(define-data-var memory-threshold uint u30)

;; Record a new service signup with initial enthusiasm metrics
(define-public (record-signup (service-name (string-ascii 50)) (trial-days uint) (initial-enthusiasm uint))
  (let
    (
      (user tx-sender)
      (signup-id (+ (var-get signup-counter) u1))
      (current-time u1000)
      (trial-end (+ current-time (* trial-days u86400)))
    )
    (asserts! (> (len service-name) u0) err-invalid-input)
    (asserts! (and (> initial-enthusiasm u0) (<= initial-enthusiasm u100)) err-invalid-input)
    (asserts! (and (> trial-days u0) (<= trial-days u365)) err-invalid-input)
    
    ;; Record the signup
    (map-set user-signups
      { user: user, signup-id: signup-id }
      {
        service-name: service-name,
        signup-date: current-time,
        trial-end-date: trial-end,
        initial-enthusiasm: initial-enthusiasm,
        engagement-metrics: {
          daily-usage: u0,
          features-explored: u0,
          support-contacts: u0,
          referrals-made: u0
        },
        conversion-status: "trial"
      }
    )
    
    ;; Update global counters
    (var-set signup-counter signup-id)
    (update-global-analytics "total-signups" u1)
    (update-global-analytics "enthusiasm-sum" initial-enthusiasm)
    
    ;; Initialize user cancellation behavior if not exists
    (if (is-none (map-get? user-cancellation-behavior { user: user }))
      (map-set user-cancellation-behavior
        { user: user }
        {
          total-signups: u1,
          successful-cancellations: u0,
          forgotten-conversions: u0,
          average-cancellation-delay: u0,
          memory-retention-score: u50,
          last-updated: current-time
        }
      )
      (update-user-signup-count user)
    )
    
    (ok signup-id)
  )
)

;; Track daily engagement during trial period
(define-public (track-engagement (signup-id uint) (usage-minutes uint) (actions-performed uint))
  (let
    (
      (user tx-sender)
      (current-time u1000)
      (current-day (/ current-time u86400))
      (signup (unwrap! (map-get? user-signups { user: user, signup-id: signup-id }) err-not-found))
      (engagement-score (calculate-engagement-score usage-minutes actions-performed))
    )
    (asserts! (is-eq (get conversion-status signup) "trial") err-unauthorized)
    (asserts! (>= current-time (get signup-date signup)) err-invalid-input)
    (asserts! (<= current-time (get trial-end-date signup)) err-invalid-input)
    
    ;; Record daily engagement
    (map-set engagement-tracking
      { user: user, signup-id: signup-id, day: current-day }
      {
        usage-minutes: usage-minutes,
        actions-performed: actions-performed,
        engagement-score: engagement-score
      }
    )
    
    ;; Update engagement metrics in signup record
    (let
      (
        (updated-metrics (merge (get engagement-metrics signup) {
          daily-usage: (+ (get daily-usage (get engagement-metrics signup)) usage-minutes),
          features-explored: (+ (get features-explored (get engagement-metrics signup)) (if (> actions-performed u0) u1 u0))
        }))
      )
      (map-set user-signups
        { user: user, signup-id: signup-id }
        (merge signup { engagement-metrics: updated-metrics })
      )
    )
    (ok true)
  )
)

;; Record conversion to paid subscription
(define-public (record-conversion (signup-id uint))
  (let
    (
      (user tx-sender)
      (signup (unwrap! (map-get? user-signups { user: user, signup-id: signup-id }) err-not-found))
      (current-time u1000)
    )
    (asserts! (is-eq (get conversion-status signup) "trial") err-unauthorized)
    
    ;; Update conversion status
    (map-set user-signups
      { user: user, signup-id: signup-id }
      (merge signup { conversion-status: "converted" })
    )
    
    ;; Update global analytics
    (update-global-analytics "total-conversions" u1)
    (ok true)
  )
)

;; Record successful trial cancellation (remembered to cancel)
(define-public (record-successful-cancellation (signup-id uint))
  (let
    (
      (user tx-sender)
      (signup (unwrap! (map-get? user-signups { user: user, signup-id: signup-id }) err-not-found))
      (current-time u1000)
      (cancellation-delay (- current-time (get trial-end-date signup)))
      (behavior (unwrap! (map-get? user-cancellation-behavior { user: user }) err-not-found))
    )
    (asserts! (is-eq (get conversion-status signup) "trial") err-unauthorized)
    
    ;; Update signup status
    (map-set user-signups
      { user: user, signup-id: signup-id }
      (merge signup { conversion-status: "cancelled" })
    )
    
    ;; Update user cancellation behavior
    (map-set user-cancellation-behavior
      { user: user }
      (merge behavior {
        successful-cancellations: (+ (get successful-cancellations behavior) u1),
        average-cancellation-delay: (calculate-average-delay behavior cancellation-delay),
        memory-retention-score: (if (<= (+ (get memory-retention-score behavior) u10) u100) (+ (get memory-retention-score behavior) u10) u100),
        last-updated: current-time
      })
    )
    
    ;; Update global analytics
    (update-global-analytics "successful-cancellations" u1)
    (ok true)
  )
)

;; Record forgotten trial that converted to paid
(define-public (record-forgotten-conversion (signup-id uint))
  (let
    (
      (user tx-sender)
      (signup (unwrap! (map-get? user-signups { user: user, signup-id: signup-id }) err-not-found))
      (current-time u1000)
      (behavior (unwrap! (map-get? user-cancellation-behavior { user: user }) err-not-found))
    )
    (asserts! (is-eq (get conversion-status signup) "trial") err-unauthorized)
    
    ;; Update signup status
    (map-set user-signups
      { user: user, signup-id: signup-id }
      (merge signup { conversion-status: "forgotten-conversion" })
    )
    
    ;; Update user behavior (penalize memory retention)
    (map-set user-cancellation-behavior
      { user: user }
      (merge behavior {
        forgotten-conversions: (+ (get forgotten-conversions behavior) u1),
        memory-retention-score: (if (>= (get memory-retention-score behavior) u10)
                                   (- (get memory-retention-score behavior) u10)
                                   u0),
        last-updated: current-time
      })
    )
    
    ;; Update global analytics
    (update-global-analytics "forgotten-conversions" u1)
    (ok true)
  )
)

;; Calculate amnesia coefficient for a user
(define-public (calculate-coefficient (user principal))
  (let
    (
      (behavior (unwrap! (map-get? user-cancellation-behavior { user: user }) err-not-found))
      (current-time u1000)
      (enthusiasm-avg (calculate-user-enthusiasm-average user))
      (memory-score (get memory-retention-score behavior))
    )
    (asserts! (>= (get total-signups behavior) u3) err-insufficient-data)
    
    (let
      (
        ;; Inverse relationship: higher enthusiasm + lower memory = higher coefficient
        (base-coefficient (* enthusiasm-avg (- u100 memory-score)))
        (coefficient-value (/ base-coefficient u100))
        (predictive-score (calculate-predictive-score enthusiasm-avg memory-score))
        (risk-level (determine-risk-level coefficient-value))
      )
      (map-set amnesia-coefficients
        { user: user }
        {
          coefficient-value: coefficient-value,
          signup-enthusiasm-avg: enthusiasm-avg,
          cancellation-memory-avg: memory-score,
          predictive-score: predictive-score,
          risk-level: risk-level,
          calculation-date: current-time
        }
      )
      
      (ok {
        coefficient: coefficient-value,
        enthusiasm-avg: enthusiasm-avg,
        memory-avg: memory-score,
        risk-level: risk-level,
        predictive-score: predictive-score
      })
    )
  )
)

;; Predict cancellation likelihood for a specific signup
(define-read-only (predict-cancellation-likelihood (user principal) (signup-id uint))
  (let
    (
      (signup (unwrap! (map-get? user-signups { user: user, signup-id: signup-id }) err-not-found))
      (coefficient-data (map-get? amnesia-coefficients { user: user }))
      (engagement-total (calculate-signup-engagement user signup-id))
    )
    (if (is-some coefficient-data)
      (let
        (
          (coeff (get coefficient-value (unwrap-panic coefficient-data)))
          (enthusiasm (get initial-enthusiasm signup))
          (engagement-factor (/ engagement-total u10))
          (likelihood (* coeff (- u100 engagement-factor)))
        )
        (ok {
          cancellation-likelihood: (if (<= (/ likelihood u100) u100) (/ likelihood u100) u100),
          recommendation: (if (> likelihood u7000)
                            "High risk: Set cancellation reminder"
                            "Medium risk: Monitor engagement"),
          engagement-score: engagement-total,
          enthusiasm-score: enthusiasm
        })
      )
      err-not-found
    )
  )
)

;; Update user behavioral metrics
(define-public (update-metrics (user principal))
  (let
    (
      (behavior (unwrap! (map-get? user-cancellation-behavior { user: user }) err-not-found))
      (current-time u1000)
      (new-memory-score (recalculate-memory-retention user))
    )
    (map-set user-cancellation-behavior
      { user: user }
      (merge behavior {
        memory-retention-score: new-memory-score,
        last-updated: current-time
      })
    )
    
    ;; Recalculate coefficient if user has enough data
    (if (>= (get total-signups behavior) u3)
      (begin (unwrap-panic (calculate-coefficient user)) (ok true))
      (ok true)
    )
  )
)

;; Private helper functions
(define-private (calculate-engagement-score (usage-minutes uint) (actions-performed uint))
  (+ (/ usage-minutes u10) (* actions-performed u5))
)

(define-private (calculate-user-enthusiasm-average (user principal))
  ;; Simplified calculation - would iterate through all user signups
  u75
)

(define-private (calculate-average-delay (behavior {total-signups: uint, successful-cancellations: uint, forgotten-conversions: uint, average-cancellation-delay: uint, memory-retention-score: uint, last-updated: uint}) (new-delay uint))
  (let
    (
      (total-delays (get successful-cancellations behavior))
      (current-avg (get average-cancellation-delay behavior))
    )
    (if (> total-delays u0)
      (/ (+ (* current-avg total-delays) new-delay) (+ total-delays u1))
      new-delay
    )
  )
)

(define-private (calculate-predictive-score (enthusiasm uint) (memory uint))
  (let
    (
      (enthusiasm-weight u60)
      (memory-weight u40)
    )
    (/ (+ (* enthusiasm enthusiasm-weight) (* (- u100 memory) memory-weight)) u100)
  )
)

(define-private (determine-risk-level (coefficient uint))
  (if (>= coefficient u80)
    "high"
    (if (>= coefficient u50)
      "medium"
      "low"
    )
  )
)

(define-private (calculate-signup-engagement (user principal) (signup-id uint))
  ;; Simplified calculation - would sum all engagement tracking entries
  u50
)

(define-private (recalculate-memory-retention (user principal))
  ;; Simplified calculation based on recent behavior
  u60
)

(define-private (update-global-analytics (metric-type (string-ascii 30)) (increment uint))
  (let
    (
      (current-data (default-to
        { total-count: u0, sum-value: u0, average-value: u0, last-updated: u0 }
        (map-get? global-analytics { metric-type: metric-type })
      ))
      (new-count (+ (get total-count current-data) u1))
      (new-sum (+ (get sum-value current-data) increment))
      (new-avg (/ new-sum new-count))
      (current-time u1000)
    )
    (map-set global-analytics
      { metric-type: metric-type }
      {
        total-count: new-count,
        sum-value: new-sum,
        average-value: new-avg,
        last-updated: current-time
      }
    )
  )
)

(define-private (update-user-signup-count (user principal))
  (let
    (
      (behavior (unwrap-panic (map-get? user-cancellation-behavior { user: user })))
    )
    (map-set user-cancellation-behavior
      { user: user }
      (merge behavior { total-signups: (+ (get total-signups behavior) u1) })
    )
  )
)

;; Read-only functions
(define-read-only (get-signup (user principal) (signup-id uint))
  (map-get? user-signups { user: user, signup-id: signup-id })
)

(define-read-only (get-user-behavior (user principal))
  (map-get? user-cancellation-behavior { user: user })
)

(define-read-only (get-amnesia-coefficient (user principal))
  (map-get? amnesia-coefficients { user: user })
)

(define-read-only (get-global-analytics (metric-type (string-ascii 30)))
  (map-get? global-analytics { metric-type: metric-type })
)

(define-read-only (get-engagement-data (user principal) (signup-id uint) (day uint))
  (map-get? engagement-tracking { user: user, signup-id: signup-id, day: day })
)

(define-read-only (get-global-amnesia-average)
  (var-get global-amnesia-average)
)

;; Admin functions
(define-public (update-thresholds (enthusiasm-thresh uint) (memory-thresh uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (<= enthusiasm-thresh u100) (> enthusiasm-thresh u0)) err-invalid-input)
    (asserts! (and (<= memory-thresh u100) (> memory-thresh u0)) err-invalid-input)
    (var-set enthusiasm-threshold enthusiasm-thresh)
    (var-set memory-threshold memory-thresh)
    (ok true)
  )
)

(define-public (reset-user-data (user principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-delete user-cancellation-behavior { user: user })
    (map-delete amnesia-coefficients { user: user })
    (ok true)
  )
)

;; title: free-trial-to-autopay-amnesia-coefficient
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

