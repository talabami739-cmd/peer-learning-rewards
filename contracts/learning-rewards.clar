;; Peer Learning Reward System - LearnFi
;; A decentralized platform that rewards mentors for teaching others

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-session-not-active (err u105))
(define-constant err-session-already-completed (err u106))
(define-constant err-insufficient-balance (err u107))
(define-constant err-not-mentor (err u108))
(define-constant err-mentor-not-available (err u109))
(define-constant err-invalid-rating (err u110))
(define-constant err-session-not-completed (err u111))
(define-constant err-already-rated (err u112))

;; Token configuration
(define-constant base-reward u1000)
(define-constant rating-bonus u200)
(define-constant reputation-multiplier u100)

;; Data Variables
(define-data-var session-id-nonce uint u0)
(define-data-var total-mentors uint u0)
(define-data-var total-sessions uint u0)
(define-data-var total-rewards-distributed uint u0)

;; Data Maps

;; Mentor registry
(define-map mentors
  principal
  {
    is-active: bool,
    expertise: (string-ascii 100),
    total-sessions: uint,
    total-rating: uint,
    rating-count: uint,
    reputation-score: uint,
    joined-at: uint,
    total-earned: uint
  }
)

;; Session tracking
(define-map sessions
  uint
  {
    mentor: principal,
    learner: principal,
    topic: (string-ascii 100),
    duration: uint,
    reward-amount: uint,
    status: (string-ascii 20),
    created-at: uint,
    completed-at: uint,
    rating: uint,
    is-rated: bool
  }
)

;; User reward balances
(define-map reward-balances
  principal
  uint
)

;; User session history
(define-map user-session-count
  principal
  uint
)

;; Mentor availability
(define-map mentor-availability
  principal
  bool
)

;; Private Functions

;; Calculate session reward based on duration and mentor reputation
(define-private (calculate-reward (duration uint) (reputation uint))
  (let
    (
      (base-amount (* base-reward duration))
      (reputation-bonus (/ (* reputation reputation-multiplier) u100))
    )
    (+ base-amount reputation-bonus)
  )
)

;; Calculate average rating for a mentor
(define-private (calculate-average-rating (total-rating uint) (rating-count uint))
  (if (is-eq rating-count u0)
    u0
    (/ total-rating rating-count)
  )
)

;; Update reputation score based on ratings
(define-private (update-reputation (session-count uint) (average-rating uint))
  (let
    (
      (session-weight (* session-count u10))
      (rating-weight (* average-rating u20))
    )
    (+ session-weight rating-weight)
  )
)

;; Read-Only Functions

;; Get mentor information
(define-read-only (get-mentor-info (mentor principal))
  (ok (map-get? mentors mentor))
)

;; Get session information
(define-read-only (get-session-info (session-id uint))
  (ok (map-get? sessions session-id))
)

;; Get user reward balance
(define-read-only (get-user-balance (user principal))
  (ok (default-to u0 (map-get? reward-balances user)))
)

;; Get mentor statistics
(define-read-only (get-mentor-stats (mentor principal))
  (match (map-get? mentors mentor)
    mentor-data
    (ok {
      total-sessions: (get total-sessions mentor-data),
      average-rating: (calculate-average-rating 
        (get total-rating mentor-data) 
        (get rating-count mentor-data)
      ),
      reputation-score: (get reputation-score mentor-data),
      total-earned: (get total-earned mentor-data),
      is-active: (get is-active mentor-data)
    })
    err-not-found
  )
)

;; Get platform statistics
(define-read-only (get-platform-stats)
  (ok {
    total-mentors: (var-get total-mentors),
    total-sessions: (var-get total-sessions),
    total-rewards-distributed: (var-get total-rewards-distributed)
  })
)

;; Get user session count
(define-read-only (get-user-session-count (user principal))
  (ok (default-to u0 (map-get? user-session-count user)))
)

;; Check if user is a registered mentor
(define-read-only (is-registered-mentor (user principal))
  (is-some (map-get? mentors user))
)

;; Check mentor availability
(define-read-only (is-mentor-available (mentor principal))
  (match (map-get? mentors mentor)
    mentor-data
    (ok (get is-active mentor-data))
    err-not-found
  )
)

;; Public Functions

;; Register as a mentor
(define-public (register-mentor (expertise (string-ascii 100)))
  (let
    (
      (caller tx-sender)
    )
    (asserts! (> (len expertise) u0) err-invalid-input)
    (asserts! (is-none (map-get? mentors caller)) err-already-exists)
    
    (map-set mentors caller {
      is-active: true,
      expertise: expertise,
      total-sessions: u0,
      total-rating: u0,
      rating-count: u0,
      reputation-score: u0,
      joined-at: stacks-block-height,
      total-earned: u0
    })
    
    (var-set total-mentors (+ (var-get total-mentors) u1))
    (ok true)
  )
)

;; Update mentor status (active/inactive)
(define-public (update-mentor-status (is-active bool))
  (let
    (
      (caller tx-sender)
    )
    (match (map-get? mentors caller)
      mentor-data
      (begin
        (map-set mentors caller 
          (merge mentor-data { is-active: is-active })
        )
        (ok true)
      )
      err-not-mentor
    )
  )
)

;; Create a new learning session
(define-public (create-session (mentor principal) (topic (string-ascii 100)) (duration uint))
  (let
    (
      (caller tx-sender)
      (session-id (var-get session-id-nonce))
    )
    (asserts! (> (len topic) u0) err-invalid-input)
    (asserts! (> duration u0) err-invalid-input)
    (asserts! (not (is-eq caller mentor)) err-invalid-input)
    
    (match (map-get? mentors mentor)
      mentor-data
      (begin
        (asserts! (get is-active mentor-data) err-mentor-not-available)
        
        (let
          (
            (reward (calculate-reward duration (get reputation-score mentor-data)))
          )
          (map-set sessions session-id {
            mentor: mentor,
            learner: caller,
            topic: topic,
            duration: duration,
            reward-amount: reward,
            status: "active",
            created-at: stacks-block-height,
            completed-at: u0,
            rating: u0,
            is-rated: false
          })
          
          (var-set session-id-nonce (+ session-id u1))
          (var-set total-sessions (+ (var-get total-sessions) u1))
          
          ;; Update user session count
          (map-set user-session-count caller 
            (+ (default-to u0 (map-get? user-session-count caller)) u1)
          )
          
          (ok session-id)
        )
      )
      err-not-mentor
    )
  )
)

;; Complete a session (called by learner)
(define-public (complete-session (session-id uint))
  (let
    (
      (caller tx-sender)
    )
    (match (map-get? sessions session-id)
      session-data
      (begin
        (asserts! (is-eq caller (get learner session-data)) err-unauthorized)
        (asserts! (is-eq (get status session-data) "active") err-session-not-active)
        
        (let
          (
            (mentor (get mentor session-data))
            (reward (get reward-amount session-data))
          )
          ;; Update session status
          (map-set sessions session-id 
            (merge session-data { 
              status: "completed",
              completed-at: stacks-block-height
            })
          )
          
          ;; Add rewards to mentor balance
          (map-set reward-balances mentor
            (+ (default-to u0 (map-get? reward-balances mentor)) reward)
          )
          
          ;; Update mentor stats
          (match (map-get? mentors mentor)
            mentor-info
            (map-set mentors mentor
              (merge mentor-info {
                total-sessions: (+ (get total-sessions mentor-info) u1)
              })
            )
            false
          )
          
          (ok true)
        )
      )
      err-not-found
    )
  )
)

;; Rate a mentor after session completion
(define-public (rate-mentor (session-id uint) (rating uint))
  (let
    (
      (caller tx-sender)
    )
    (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-rating)
    
    (match (map-get? sessions session-id)
      session-data
      (begin
        (asserts! (is-eq caller (get learner session-data)) err-unauthorized)
        (asserts! (is-eq (get status session-data) "completed") err-session-not-completed)
        (asserts! (not (get is-rated session-data)) err-already-rated)
        
        (let
          (
            (mentor (get mentor session-data))
          )
          ;; Update session with rating
          (map-set sessions session-id 
            (merge session-data { 
              rating: rating,
              is-rated: true
            })
          )
          
          ;; Update mentor rating stats
          (match (map-get? mentors mentor)
            mentor-info
            (let
              (
                (new-total-rating (+ (get total-rating mentor-info) rating))
                (new-rating-count (+ (get rating-count mentor-info) u1))
                (new-average (calculate-average-rating new-total-rating new-rating-count))
                (new-reputation (update-reputation (get total-sessions mentor-info) new-average))
              )
              (map-set mentors mentor
                (merge mentor-info {
                  total-rating: new-total-rating,
                  rating-count: new-rating-count,
                  reputation-score: new-reputation
                })
              )
              
              ;; Bonus for high ratings
              (if (>= rating u4)
                (map-set reward-balances mentor
                  (+ (default-to u0 (map-get? reward-balances mentor)) rating-bonus)
                )
                true
              )
              
              (ok true)
            )
            err-not-mentor
          )
        )
      )
      err-not-found
    )
  )
)

;; Claim accumulated rewards
(define-public (claim-rewards)
  (let
    (
      (caller tx-sender)
      (balance (default-to u0 (map-get? reward-balances caller)))
    )
    (asserts! (> balance u0) err-insufficient-balance)
    
    ;; Update total earned for mentors
    (match (map-get? mentors caller)
      mentor-data
      (map-set mentors caller
        (merge mentor-data {
          total-earned: (+ (get total-earned mentor-data) balance)
        })
      )
      true
    )
    
    ;; Reset balance
    (map-set reward-balances caller u0)
    
    ;; Update platform stats
    (var-set total-rewards-distributed 
      (+ (var-get total-rewards-distributed) balance)
    )
    
    (ok balance)
  )
)

