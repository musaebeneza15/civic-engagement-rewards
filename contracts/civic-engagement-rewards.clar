;; Civic Engagement Rewards Program
;; A tokenized system that rewards citizens for verified community participation

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-not-authorized (err u100))
(define-constant err-already-registered (err u101))
(define-constant err-not-registered (err u102))
(define-constant err-activity-not-found (err u103))
(define-constant err-already-completed (err u104))
(define-constant err-invalid-amount (err u105))
(define-constant err-not-active (err u106))
(define-constant err-validator-not-found (err u107))
(define-constant err-invalid-activity (err u108))
(define-constant err-transfer-failed (err u109))

(define-constant max-reward-per-activity u1000)
(define-constant min-reward-per-activity u10)

;; Data Variables
(define-data-var total-participants uint u0)
(define-data-var total-activities uint u0)
(define-data-var total-tokens-distributed uint u0)
(define-data-var activity-counter uint u0)
(define-data-var program-active bool true)

;; Data Maps

;; Participant registry
(define-map participants
  principal
  {
    registered-at: uint,
    total-rewards: uint,
    activities-completed: uint,
    is-active: bool
  }
)

;; Civic activities registry
(define-map activities
  uint
  {
    name: (string-ascii 50),
    description: (string-ascii 200),
    reward-amount: uint,
    is-active: bool,
    total-completions: uint,
    created-at: uint
  }
)

;; Activity completions tracking
(define-map activity-completions
  { participant: principal, activity-id: uint }
  {
    completed-at: uint,
    reward-given: uint,
    verified-by: principal
  }
)

;; Authorized validators
(define-map validators
  principal
  {
    authorized-at: uint,
    is-active: bool,
    verifications-count: uint
  }
)

;; Activity name to ID mapping for lookups
(define-map activity-names
  (string-ascii 50)
  uint
)

;; Read-only functions

(define-read-only (get-participant (participant principal))
  (map-get? participants participant)
)

(define-read-only (get-activity (activity-id uint))
  (map-get? activities activity-id)
)

(define-read-only (get-activity-by-name (name (string-ascii 50)))
  (match (map-get? activity-names name)
    activity-id (map-get? activities activity-id)
    none
  )
)

(define-read-only (get-completion (participant principal) (activity-id uint))
  (map-get? activity-completions { participant: participant, activity-id: activity-id })
)

(define-read-only (is-validator (validator principal))
  (match (map-get? validators validator)
    validator-data (get is-active validator-data)
    false
  )
)

(define-read-only (get-validator-info (validator principal))
  (map-get? validators validator)
)

(define-read-only (get-total-participants)
  (var-get total-participants)
)

(define-read-only (get-total-activities)
  (var-get total-activities)
)

(define-read-only (get-total-tokens-distributed)
  (var-get total-tokens-distributed)
)

(define-read-only (is-program-active)
  (var-get program-active)
)

(define-read-only (has-completed-activity (participant principal) (activity-id uint))
  (is-some (map-get? activity-completions { participant: participant, activity-id: activity-id }))
)

(define-read-only (get-participant-rewards (participant principal))
  (match (map-get? participants participant)
    participant-data (ok (get total-rewards participant-data))
    err-not-registered
  )
)

(define-read-only (is-participant-active (participant principal))
  (match (map-get? participants participant)
    participant-data (get is-active participant-data)
    false
  )
)

;; Public functions

;; Participant registration
(define-public (register-participant)
  (let
    (
      (participant tx-sender)
    )
    (asserts! (is-none (map-get? participants participant)) err-already-registered)
    (map-set participants
      participant
      {
        registered-at: stacks-block-height,
        total-rewards: u0,
        activities-completed: u0,
        is-active: true
      }
    )
    (var-set total-participants (+ (var-get total-participants) u1))
    (ok true)
  )
)

;; Register a new civic activity (admin only)
(define-public (register-activity (name (string-ascii 50)) (description (string-ascii 200)) (reward-amount uint))
  (let
    (
      (activity-id (+ (var-get activity-counter) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-not-authorized)
    (asserts! (and (>= reward-amount min-reward-per-activity) (<= reward-amount max-reward-per-activity)) err-invalid-amount)
    (asserts! (is-none (map-get? activity-names name)) err-invalid-activity)
    
    (map-set activities
      activity-id
      {
        name: name,
        description: description,
        reward-amount: reward-amount,
        is-active: true,
        total-completions: u0,
        created-at: stacks-block-height
      }
    )
    (map-set activity-names name activity-id)
    (var-set activity-counter activity-id)
    (var-set total-activities (+ (var-get total-activities) u1))
    (ok activity-id)
  )
)

;; Authorize a validator (admin only)
(define-public (authorize-validator (validator principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-not-authorized)
    (map-set validators
      validator
      {
        authorized-at: stacks-block-height,
        is-active: true,
        verifications-count: u0
      }
    )
    (ok true)
  )
)

;; Revoke validator authorization (admin only)
(define-public (revoke-validator (validator principal))
  (let
    (
      (validator-data (unwrap! (map-get? validators validator) err-validator-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-not-authorized)
    (map-set validators
      validator
      (merge validator-data { is-active: false })
    )
    (ok true)
  )
)

;; Verify and reward civic activity participation
(define-public (verify-participation (participant principal) (activity-id uint))
  (let
    (
      (validator tx-sender)
      (participant-data (unwrap! (map-get? participants participant) err-not-registered))
      (activity-data (unwrap! (map-get? activities activity-id) err-activity-not-found))
      (validator-data (unwrap! (map-get? validators validator) err-not-authorized))
      (reward-amount (get reward-amount activity-data))
    )
    ;; Validate preconditions
    (asserts! (get is-active validator-data) err-not-authorized)
    (asserts! (get is-active participant-data) err-not-active)
    (asserts! (get is-active activity-data) err-not-active)
    (asserts! (is-none (map-get? activity-completions { participant: participant, activity-id: activity-id })) err-already-completed)
    
    ;; Record completion
    (map-set activity-completions
      { participant: participant, activity-id: activity-id }
      {
        completed-at: stacks-block-height,
        reward-given: reward-amount,
        verified-by: validator
      }
    )
    
    ;; Update participant data
    (map-set participants
      participant
      (merge participant-data
        {
          total-rewards: (+ (get total-rewards participant-data) reward-amount),
          activities-completed: (+ (get activities-completed participant-data) u1)
        }
      )
    )
    
    ;; Update activity data
    (map-set activities
      activity-id
      (merge activity-data
        {
          total-completions: (+ (get total-completions activity-data) u1)
        }
      )
    )
    
    ;; Update validator stats
    (map-set validators
      validator
      (merge validator-data
        {
          verifications-count: (+ (get verifications-count validator-data) u1)
        }
      )
    )
    
    ;; Update global stats
    (var-set total-tokens-distributed (+ (var-get total-tokens-distributed) reward-amount))
    
    (ok reward-amount)
  )
)

;; Update activity reward amount (admin only)
(define-public (update-activity-reward (activity-id uint) (new-reward uint))
  (let
    (
      (activity-data (unwrap! (map-get? activities activity-id) err-activity-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-not-authorized)
    (asserts! (and (>= new-reward min-reward-per-activity) (<= new-reward max-reward-per-activity)) err-invalid-amount)
    
    (map-set activities
      activity-id
      (merge activity-data { reward-amount: new-reward })
    )
    (ok true)
  )
)

;; Deactivate an activity (admin only)
(define-public (deactivate-activity (activity-id uint))
  (let
    (
      (activity-data (unwrap! (map-get? activities activity-id) err-activity-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-not-authorized)
    (map-set activities
      activity-id
      (merge activity-data { is-active: false })
    )
    (ok true)
  )
)

;; Reactivate an activity (admin only)
(define-public (reactivate-activity (activity-id uint))
  (let
    (
      (activity-data (unwrap! (map-get? activities activity-id) err-activity-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-not-authorized)
    (map-set activities
      activity-id
      (merge activity-data { is-active: true })
    )
    (ok true)
  )
)

;; Suspend a participant (admin only)
(define-public (suspend-participant (participant principal))
  (let
    (
      (participant-data (unwrap! (map-get? participants participant) err-not-registered))
    )
    (asserts! (is-eq tx-sender contract-owner) err-not-authorized)
    (map-set participants
      participant
      (merge participant-data { is-active: false })
    )
    (ok true)
  )
)

;; Reactivate a participant (admin only)
(define-public (reactivate-participant (participant principal))
  (let
    (
      (participant-data (unwrap! (map-get? participants participant) err-not-registered))
    )
    (asserts! (is-eq tx-sender contract-owner) err-not-authorized)
    (map-set participants
      participant
      (merge participant-data { is-active: true })
    )
    (ok true)
  )
)

;; Toggle program active status (admin only)
(define-public (set-program-status (active bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-not-authorized)
    (var-set program-active active)
    (ok true)
  )
)

;; Batch verify multiple participants for same activity
(define-public (batch-verify-participation (participants-list (list 10 principal)) (activity-id uint))
  (begin
    (asserts! (is-validator tx-sender) err-not-authorized)
    (ok (map verify-single-participant participants-list))
  )
)

;; Helper function for batch verification
(define-private (verify-single-participant (participant principal))
  (match (map-get? participants participant)
    participant-data
      (if (is-none (map-get? activity-completions { participant: participant, activity-id: u1 }))
        true
        false
      )
    false
  )
)

;; title: civic-engagement-rewards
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

