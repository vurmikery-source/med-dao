;; MedDAO - Decentralized Medical Second Opinions Platform
;; A blockchain-based system for tokenizing specialist medical consultations

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-invalid-status (err u105))
(define-constant err-not-verified (err u106))
(define-constant err-already-verified (err u107))
(define-constant err-insufficient-payment (err u108))
(define-constant err-consultation-expired (err u109))
(define-constant err-invalid-rating (err u110))
(define-constant err-already-reviewed (err u111))
(define-constant err-transfer-failed (err u112))
(define-constant err-invalid-params (err u113))
(define-constant err-consultation-not-completed (err u114))

;; Consultation status constants
(define-constant status-pending u1)
(define-constant status-active u2)
(define-constant status-completed u3)
(define-constant status-disputed u4)
(define-constant status-cancelled u5)
(define-constant status-refunded u6)

;; Platform configuration
(define-constant platform-fee-percentage u5) ;; 5% platform fee
(define-constant consultation-timeout-blocks u4320) ;; Approximately 30 days
(define-constant min-consultation-fee u1000000) ;; Minimum 1 STX
(define-constant max-rating u5)

;; Data Variables
(define-data-var admin-address principal contract-owner)
(define-data-var total-specialists uint u0)
(define-data-var total-consultations uint u0)
(define-data-var total-reviews uint u0)
(define-data-var platform-fee-collected uint u0)
(define-data-var contract-paused bool false)

;; Data Maps

;; Specialist profiles
(define-map specialists
  principal
  {
    name: (string-ascii 100),
    specialization: (string-ascii 100),
    credentials: (string-ascii 200),
    consultation-fee: uint,
    is-verified: bool,
    is-active: bool,
    total-consultations: uint,
    completed-consultations: uint,
    reputation-score: uint,
    total-rating-points: uint,
    registered-at-block: uint
  }
)

;; Consultation records
(define-map consultations
  uint
  {
    consultation-id: uint,
    patient: principal,
    specialist: principal,
    medical-case-reference: (string-ascii 200),
    consultation-response: (string-ascii 500),
    payment-amount: uint,
    platform-fee: uint,
    status: uint,
    created-at-block: uint,
    accepted-at-block: uint,
    completed-at-block: uint,
    expiry-block: uint,
    is-disputed: bool
  }
)

;; Patient consultation history
(define-map patient-consultations
  { patient: principal, index: uint }
  uint
)

(define-map patient-consultation-count
  principal
  uint
)

;; Specialist consultation history
(define-map specialist-consultations
  { specialist: principal, index: uint }
  uint
)

(define-map specialist-consultation-count
  principal
  uint
)

;; Reviews
(define-map reviews
  uint
  {
    review-id: uint,
    consultation-id: uint,
    patient: principal,
    specialist: principal,
    rating: uint,
    comment: (string-ascii 500),
    created-at-block: uint
  }
)

;; Track if consultation has been reviewed
(define-map consultation-reviewed
  uint
  bool
)

;; Dispute records
(define-map disputes
  uint
  {
    consultation-id: uint,
    raised-by: principal,
    reason: (string-ascii 500),
    is-resolved: bool,
    resolution: (string-ascii 500),
    resolved-at-block: uint,
    refund-issued: bool
  }
)

;; Private Functions

;; Calculate platform fee
(define-private (calculate-platform-fee (amount uint))
  (/ (* amount platform-fee-percentage) u100)
)

;; Calculate specialist payment (amount minus platform fee)
(define-private (calculate-specialist-payment (amount uint))
  (- amount (calculate-platform-fee amount))
)

;; Update specialist reputation
(define-private (update-specialist-reputation (specialist principal) (rating uint))
  (match (map-get? specialists specialist)
    specialist-data
      (let
        (
          (new-total-points (+ (get total-rating-points specialist-data) rating))
          (new-completed (+ (get completed-consultations specialist-data) u1))
          (new-reputation (/ new-total-points new-completed))
        )
        (map-set specialists specialist
          (merge specialist-data {
            completed-consultations: new-completed,
            total-rating-points: new-total-points,
            reputation-score: new-reputation
          })
        )
        (ok true)
      )
    err-not-found
  )
)

;; Read-Only Functions

;; Get specialist profile
(define-read-only (get-specialist (specialist principal))
  (ok (map-get? specialists specialist))
)

;; Get consultation details
(define-read-only (get-consultation (consultation-id uint))
  (ok (map-get? consultations consultation-id))
)

;; Get review details
(define-read-only (get-review (review-id uint))
  (ok (map-get? reviews review-id))
)

;; Get platform statistics
(define-read-only (get-platform-stats)
  (ok {
    total-specialists: (var-get total-specialists),
    total-consultations: (var-get total-consultations),
    total-reviews: (var-get total-reviews),
    platform-fee-collected: (var-get platform-fee-collected),
    contract-paused: (var-get contract-paused)
  })
)

;; Get patient consultation count
(define-read-only (get-patient-consultation-count (patient principal))
  (ok (default-to u0 (map-get? patient-consultation-count patient)))
)

;; Get specialist consultation count
(define-read-only (get-specialist-consultation-count (specialist principal))
  (ok (default-to u0 (map-get? specialist-consultation-count specialist)))
)

;; Get patient consultation by index
(define-read-only (get-patient-consultation-by-index (patient principal) (index uint))
  (ok (map-get? patient-consultations { patient: patient, index: index }))
)

;; Get specialist consultation by index
(define-read-only (get-specialist-consultation-by-index (specialist principal) (index uint))
  (ok (map-get? specialist-consultations { specialist: specialist, index: index }))
)

;; Check if consultation is reviewed
(define-read-only (is-consultation-reviewed (consultation-id uint))
  (ok (default-to false (map-get? consultation-reviewed consultation-id)))
)

;; Get admin address
(define-read-only (get-admin)
  (ok (var-get admin-address))
)

;; Public Functions

;; Admin: Update admin address
(define-public (update-admin (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender (var-get admin-address)) err-owner-only)
    (var-set admin-address new-admin)
    (ok true)
  )
)

;; Admin: Pause/unpause contract
(define-public (set-contract-paused (paused bool))
  (begin
    (asserts! (is-eq tx-sender (var-get admin-address)) err-owner-only)
    (var-set contract-paused paused)
    (ok true)
  )
)

;; Admin: Verify specialist
(define-public (verify-specialist (specialist principal))
  (let
    (
      (specialist-data (unwrap! (map-get? specialists specialist) err-not-found))
    )
    (asserts! (is-eq tx-sender (var-get admin-address)) err-owner-only)
    (asserts! (not (get is-verified specialist-data)) err-already-verified)
    (map-set specialists specialist
      (merge specialist-data { is-verified: true })
    )
    (ok true)
  )
)

;; Admin: Withdraw platform fees
(define-public (withdraw-platform-fees (amount uint))
  (let
    (
      (total-fees (var-get platform-fee-collected))
    )
    (asserts! (is-eq tx-sender (var-get admin-address)) err-owner-only)
    (asserts! (<= amount total-fees) err-invalid-amount)
    (match (stx-transfer? amount (as-contract tx-sender) (var-get admin-address))
      success
        (begin
          (var-set platform-fee-collected (- total-fees amount))
          (ok true)
        )
      error err-transfer-failed
    )
  )
)

;; Register as a specialist
(define-public (register-specialist
    (name (string-ascii 100))
    (specialization (string-ascii 100))
    (credentials (string-ascii 200))
    (consultation-fee uint)
  )
  (let
    (
      (current-block stacks-block-height)
    )
    (asserts! (not (var-get contract-paused)) err-invalid-status)
    (asserts! (is-none (map-get? specialists tx-sender)) err-already-exists)
    (asserts! (>= consultation-fee min-consultation-fee) err-invalid-amount)
    (map-set specialists tx-sender {
      name: name,
      specialization: specialization,
      credentials: credentials,
      consultation-fee: consultation-fee,
      is-verified: false,
      is-active: true,
      total-consultations: u0,
      completed-consultations: u0,
      reputation-score: u0,
      total-rating-points: u0,
      registered-at-block: current-block
    })
    (var-set total-specialists (+ (var-get total-specialists) u1))
    (ok true)
  )
)

;; Update specialist profile
(define-public (update-specialist-profile
    (name (string-ascii 100))
    (specialization (string-ascii 100))
    (consultation-fee uint)
    (is-active bool)
  )
  (let
    (
      (specialist-data (unwrap! (map-get? specialists tx-sender) err-not-found))
    )
    (asserts! (>= consultation-fee min-consultation-fee) err-invalid-amount)
    (map-set specialists tx-sender
      (merge specialist-data {
        name: name,
        specialization: specialization,
        consultation-fee: consultation-fee,
        is-active: is-active
      })
    )
    (ok true)
  )
)

;; Request a consultation
(define-public (request-consultation
    (specialist principal)
    (medical-case-reference (string-ascii 200))
  )
  (let
    (
      (specialist-data (unwrap! (map-get? specialists specialist) err-not-found))
      (consultation-fee (get consultation-fee specialist-data))
      (platform-fee (calculate-platform-fee consultation-fee))
      (consultation-id (+ (var-get total-consultations) u1))
      (patient-count (default-to u0 (map-get? patient-consultation-count tx-sender)))
      (current-block stacks-block-height)
    )
    (asserts! (not (var-get contract-paused)) err-invalid-status)
    (asserts! (get is-verified specialist-data) err-not-verified)
    (asserts! (get is-active specialist-data) err-invalid-status)
    (asserts! (not (is-eq tx-sender specialist)) err-invalid-params)
    
    ;; Transfer payment to contract
    (unwrap! (stx-transfer? consultation-fee tx-sender (as-contract tx-sender)) err-transfer-failed)
    
    ;; Create consultation record
    (map-set consultations consultation-id {
      consultation-id: consultation-id,
      patient: tx-sender,
      specialist: specialist,
      medical-case-reference: medical-case-reference,
      consultation-response: "",
      payment-amount: consultation-fee,
      platform-fee: platform-fee,
      status: status-pending,
      created-at-block: current-block,
      accepted-at-block: u0,
      completed-at-block: u0,
      expiry-block: (+ current-block consultation-timeout-blocks),
      is-disputed: false
    })
    
    ;; Update patient consultation history
    (map-set patient-consultations { patient: tx-sender, index: patient-count } consultation-id)
    (map-set patient-consultation-count tx-sender (+ patient-count u1))
    
    ;; Update counters
    (var-set total-consultations consultation-id)
    
    ;; Update specialist total consultations
    (map-set specialists specialist
      (merge specialist-data {
        total-consultations: (+ (get total-consultations specialist-data) u1)
      })
    )
    
    (ok consultation-id)
  )
)

;; Accept consultation request
(define-public (accept-consultation (consultation-id uint))
  (let
    (
      (consultation (unwrap! (map-get? consultations consultation-id) err-not-found))
      (specialist-count (default-to u0 (map-get? specialist-consultation-count tx-sender)))
      (current-block stacks-block-height)
    )
    (asserts! (not (var-get contract-paused)) err-invalid-status)
    (asserts! (is-eq tx-sender (get specialist consultation)) err-unauthorized)
    (asserts! (is-eq (get status consultation) status-pending) err-invalid-status)
    (asserts! (< current-block (get expiry-block consultation)) err-consultation-expired)
    
    ;; Update consultation status
    (map-set consultations consultation-id
      (merge consultation {
        status: status-active,
        accepted-at-block: current-block
      })
    )
    
    ;; Update specialist consultation history
    (map-set specialist-consultations { specialist: tx-sender, index: specialist-count } consultation-id)
    (map-set specialist-consultation-count tx-sender (+ specialist-count u1))
    
    (ok true)
  )
)

;; Complete consultation and deliver response
(define-public (complete-consultation
    (consultation-id uint)
    (consultation-response (string-ascii 500))
  )
  (let
    (
      (consultation (unwrap! (map-get? consultations consultation-id) err-not-found))
      (payment-amount (get payment-amount consultation))
      (platform-fee (get platform-fee consultation))
      (specialist-payment (calculate-specialist-payment payment-amount))
      (current-block stacks-block-height)
    )
    (asserts! (not (var-get contract-paused)) err-invalid-status)
    (asserts! (is-eq tx-sender (get specialist consultation)) err-unauthorized)
    (asserts! (is-eq (get status consultation) status-active) err-invalid-status)
    
    ;; Transfer payment to specialist
    (unwrap! (as-contract (stx-transfer? specialist-payment tx-sender (get specialist consultation))) err-transfer-failed)
    
    ;; Update platform fees
    (var-set platform-fee-collected (+ (var-get platform-fee-collected) platform-fee))
    
    ;; Update consultation record
    (map-set consultations consultation-id
      (merge consultation {
        consultation-response: consultation-response,
        status: status-completed,
        completed-at-block: current-block
      })
    )
    
    (ok true)
  )
)

;; Cancel consultation (patient only, before acceptance)
(define-public (cancel-consultation (consultation-id uint))
  (let
    (
      (consultation (unwrap! (map-get? consultations consultation-id) err-not-found))
      (payment-amount (get payment-amount consultation))
    )
    (asserts! (is-eq tx-sender (get patient consultation)) err-unauthorized)
    (asserts! (is-eq (get status consultation) status-pending) err-invalid-status)
    
    ;; Refund patient
    (unwrap! (as-contract (stx-transfer? payment-amount tx-sender (get patient consultation))) err-transfer-failed)
    
    ;; Update consultation status
    (map-set consultations consultation-id
      (merge consultation { status: status-cancelled })
    )
    
    (ok true)
  )
)

;; Submit review for completed consultation
(define-public (submit-review
    (consultation-id uint)
    (rating uint)
    (comment (string-ascii 500))
  )
  (let
    (
      (consultation (unwrap! (map-get? consultations consultation-id) err-not-found))
      (review-id (+ (var-get total-reviews) u1))
      (already-reviewed (default-to false (map-get? consultation-reviewed consultation-id)))
      (current-block stacks-block-height)
    )
    (asserts! (not (var-get contract-paused)) err-invalid-status)
    (asserts! (is-eq tx-sender (get patient consultation)) err-unauthorized)
    (asserts! (is-eq (get status consultation) status-completed) err-consultation-not-completed)
    (asserts! (not already-reviewed) err-already-reviewed)
    (asserts! (and (>= rating u1) (<= rating max-rating)) err-invalid-rating)
    
    ;; Create review record
    (map-set reviews review-id {
      review-id: review-id,
      consultation-id: consultation-id,
      patient: tx-sender,
      specialist: (get specialist consultation),
      rating: rating,
      comment: comment,
      created-at-block: current-block
    })
    
    ;; Mark consultation as reviewed
    (map-set consultation-reviewed consultation-id true)
    
    ;; Update review counter
    (var-set total-reviews review-id)
    
    ;; Update specialist reputation
    (unwrap! (update-specialist-reputation (get specialist consultation) rating) err-not-found)
    
    (ok review-id)
  )
)

;; Raise dispute for consultation
(define-public (raise-dispute
    (consultation-id uint)
    (reason (string-ascii 500))
  )
  (let
    (
      (consultation (unwrap! (map-get? consultations consultation-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get patient consultation)) err-unauthorized)
    (asserts! (is-eq (get status consultation) status-completed) err-invalid-status)
    (asserts! (not (get is-disputed consultation)) err-already-exists)
    
    ;; Create dispute record
    (map-set disputes consultation-id {
      consultation-id: consultation-id,
      raised-by: tx-sender,
      reason: reason,
      is-resolved: false,
      resolution: "",
      resolved-at-block: u0,
      refund-issued: false
    })
    
    ;; Update consultation status
    (map-set consultations consultation-id
      (merge consultation {
        status: status-disputed,
        is-disputed: true
      })
    )
    
    (ok true)
  )
)

;; Admin: Resolve dispute
(define-public (resolve-dispute
    (consultation-id uint)
    (resolution (string-ascii 500))
    (issue-refund bool)
  )
  (let
    (
      (consultation (unwrap! (map-get? consultations consultation-id) err-not-found))
      (dispute (unwrap! (map-get? disputes consultation-id) err-not-found))
      (payment-amount (get payment-amount consultation))
      (current-block stacks-block-height)
    )
    (asserts! (is-eq tx-sender (var-get admin-address)) err-owner-only)
    (asserts! (not (get is-resolved dispute)) err-invalid-status)
    
    ;; Issue refund if approved
    (if issue-refund
      (unwrap! (as-contract (stx-transfer? payment-amount tx-sender (get patient consultation))) err-transfer-failed)
      true
    )
    
    ;; Update dispute record
    (map-set disputes consultation-id
      (merge dispute {
        is-resolved: true,
        resolution: resolution,
        resolved-at-block: current-block,
        refund-issued: issue-refund
      })
    )
    
    ;; Update consultation status
    (map-set consultations consultation-id
      (merge consultation {
        status: (if issue-refund status-refunded status-completed)
      })
    )
    
    (ok true)
  )
)

;; Get dispute details
(define-read-only (get-dispute (consultation-id uint))
  (ok (map-get? disputes consultation-id))
)

;; title: med-dao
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

