;; title: QubitProtocol
;; version: 1.0.0
;; summary: Computational frontier protocol for quantum processing milestones
;; description: On-chain exposure to quantum processing milestones, superpositional
;;              computing advances, and entanglement-based technology breakthroughs

;; traits
;;

;; token definitions
(define-fungible-token qubit-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-milestone (err u103))
(define-constant err-insufficient-balance (err u104))
(define-constant err-milestone-not-active (err u105))
(define-constant err-already-claimed (err u106))
(define-constant err-invalid-amount (err u107))

;; Milestone status types
(define-constant status-pending u0)
(define-constant status-active u1)
(define-constant status-achieved u2)
(define-constant status-expired u3)

;; data vars
(define-data-var milestone-counter uint u0)
(define-data-var total-staked uint u0)
(define-data-var protocol-paused bool false)
(define-data-var min-stake-amount uint u1000000) ;; 1 QUBIT minimum stake

;; data maps

;; Quantum milestones registry
(define-map milestones
  { milestone-id: uint }
  {
    name: (string-ascii 64),
    description: (string-ascii 256),
    category: (string-ascii 32),       ;; quantum-processing, superposition, entanglement
    target-date: uint,
    reward-pool: uint,
    status: uint,
    creator: principal,
    created-at: uint,
    achieved-at: uint
  }
)

;; User stakes per milestone
(define-map user-stakes
  { user: principal, milestone-id: uint }
  {
    amount: uint,
    staked-at: uint,
    claimed: bool
  }
)

;; Total stakes per milestone
(define-map milestone-stakes
  { milestone-id: uint }
  { total-staked: uint, participant-count: uint }
)

;; User protocol statistics
(define-map user-stats
  { user: principal }
  {
    total-staked: uint,
    total-rewards: uint,
    milestones-participated: uint
  }
)

;; public functions

;; Initialize token supply (one-time setup by owner)
(define-public (initialize-supply (initial-supply uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ft-mint? qubit-token initial-supply contract-owner)
  )
)

;; Create a new quantum milestone
(define-public (create-milestone
    (name (string-ascii 64))
    (description (string-ascii 256))
    (category (string-ascii 32))
    (target-date uint)
    (initial-reward uint))
  (let
    (
      (new-id (+ (var-get milestone-counter) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> target-date stacks-block-height) err-invalid-milestone)

    ;; Transfer reward tokens to contract
    (try! (ft-transfer? qubit-token initial-reward tx-sender (as-contract tx-sender)))

    ;; Create milestone
    (map-set milestones
      { milestone-id: new-id }
      {
        name: name,
        description: description,
        category: category,
        target-date: target-date,
        reward-pool: initial-reward,
        status: status-active,
        creator: tx-sender,
        created-at: stacks-block-height,
        achieved-at: u0
      }
    )

    ;; Initialize milestone stakes
    (map-set milestone-stakes
      { milestone-id: new-id }
      { total-staked: u0, participant-count: u0 }
    )

    (var-set milestone-counter new-id)
    (ok new-id)
  )
)

;; Stake tokens on a quantum milestone
(define-public (stake-on-milestone (milestone-id uint) (amount uint))
  (let
    (
      (milestone (unwrap! (map-get? milestones { milestone-id: milestone-id }) err-not-found))
      (current-stake (default-to
        { amount: u0, staked-at: u0, claimed: false }
        (map-get? user-stakes { user: tx-sender, milestone-id: milestone-id })))
      (milestone-stake-data (default-to
        { total-staked: u0, participant-count: u0 }
        (map-get? milestone-stakes { milestone-id: milestone-id })))
      (user-stat (default-to
        { total-staked: u0, total-rewards: u0, milestones-participated: u0 }
        (map-get? user-stats { user: tx-sender })))
      (is-new-participant (is-eq (get amount current-stake) u0))
    )

    (asserts! (is-eq (get status milestone) status-active) err-milestone-not-active)
    (asserts! (>= amount (var-get min-stake-amount)) err-invalid-amount)
    (asserts! (not (var-get protocol-paused)) err-owner-only)

    ;; Transfer tokens to contract
    (try! (ft-transfer? qubit-token amount tx-sender (as-contract tx-sender)))

    ;; Update user stake
    (map-set user-stakes
      { user: tx-sender, milestone-id: milestone-id }
      {
        amount: (+ (get amount current-stake) amount),
        staked-at: stacks-block-height,
        claimed: false
      }
    )

    ;; Update milestone stakes
    (map-set milestone-stakes
      { milestone-id: milestone-id }
      {
        total-staked: (+ (get total-staked milestone-stake-data) amount),
        participant-count: (if is-new-participant
          (+ (get participant-count milestone-stake-data) u1)
          (get participant-count milestone-stake-data))
      }
    )

    ;; Update user stats
    (map-set user-stats
      { user: tx-sender }
      {
        total-staked: (+ (get total-staked user-stat) amount),
        total-rewards: (get total-rewards user-stat),
        milestones-participated: (if is-new-participant
          (+ (get milestones-participated user-stat) u1)
          (get milestones-participated user-stat))
      }
    )

    ;; Update global total
    (var-set total-staked (+ (var-get total-staked) amount))

    (ok true)
  )
)

;; Mark milestone as achieved (owner only)
(define-public (achieve-milestone (milestone-id uint))
  (let
    (
      (milestone (unwrap! (map-get? milestones { milestone-id: milestone-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-eq (get status milestone) status-active) err-milestone-not-active)

    (map-set milestones
      { milestone-id: milestone-id }
      (merge milestone {
        status: status-achieved,
        achieved-at: stacks-block-height
      })
    )

    (ok true)
  )
)

;; Claim rewards for achieved milestone
(define-public (claim-rewards (milestone-id uint))
  (let
    (
      (milestone (unwrap! (map-get? milestones { milestone-id: milestone-id }) err-not-found))
      (user-stake (unwrap! (map-get? user-stakes { user: tx-sender, milestone-id: milestone-id }) err-not-found))
      (milestone-stake-data (unwrap! (map-get? milestone-stakes { milestone-id: milestone-id }) err-not-found))
      (user-stat (default-to
        { total-staked: u0, total-rewards: u0, milestones-participated: u0 }
        (map-get? user-stats { user: tx-sender })))
      (reward-amount (calculate-reward
        (get amount user-stake)
        (get total-staked milestone-stake-data)
        (get reward-pool milestone)))
    )

    (asserts! (is-eq (get status milestone) status-achieved) err-milestone-not-active)
    (asserts! (not (get claimed user-stake)) err-already-claimed)
    (asserts! (> (get amount user-stake) u0) err-insufficient-balance)

    ;; Transfer rewards + original stake back to user
    (try! (as-contract (ft-transfer? qubit-token (+ (get amount user-stake) reward-amount) tx-sender tx-sender)))

    ;; Mark as claimed
    (map-set user-stakes
      { user: tx-sender, milestone-id: milestone-id }
      (merge user-stake { claimed: true })
    )

    ;; Update user stats
    (map-set user-stats
      { user: tx-sender }
      {
        total-staked: (- (get total-staked user-stat) (get amount user-stake)),
        total-rewards: (+ (get total-rewards user-stat) reward-amount),
        milestones-participated: (get milestones-participated user-stat)
      }
    )

    ;; Update global total
    (var-set total-staked (- (var-get total-staked) (get amount user-stake)))

    (ok reward-amount)
  )
)

;; Add to milestone reward pool
(define-public (fund-milestone (milestone-id uint) (amount uint))
  (let
    (
      (milestone (unwrap! (map-get? milestones { milestone-id: milestone-id }) err-not-found))
    )
    (asserts! (is-eq (get status milestone) status-active) err-milestone-not-active)
    (asserts! (> amount u0) err-invalid-amount)

    ;; Transfer tokens to contract
    (try! (ft-transfer? qubit-token amount tx-sender (as-contract tx-sender)))

    ;; Update reward pool
    (map-set milestones
      { milestone-id: milestone-id }
      (merge milestone { reward-pool: (+ (get reward-pool milestone) amount) })
    )

    (ok true)
  )
)

;; Transfer tokens between users
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (is-eq tx-sender sender) err-owner-only)
    (try! (ft-transfer? qubit-token amount sender recipient))
    (match memo to-print (print to-print) 0x)
    (ok true)
  )
)

;; Owner: Pause/unpause protocol
(define-public (set-protocol-paused (paused bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set protocol-paused paused)
    (ok true)
  )
)

;; Owner: Update minimum stake amount
(define-public (set-min-stake (amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set min-stake-amount amount)
    (ok true)
  )
)

;; read only functions

;; Get milestone details
(define-read-only (get-milestone (milestone-id uint))
  (map-get? milestones { milestone-id: milestone-id })
)

;; Get user stake for milestone
(define-read-only (get-user-stake (user principal) (milestone-id uint))
  (map-get? user-stakes { user: user, milestone-id: milestone-id })
)

;; Get milestone stake totals
(define-read-only (get-milestone-stakes (milestone-id uint))
  (map-get? milestone-stakes { milestone-id: milestone-id })
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (map-get? user-stats { user: user })
)

;; Get total milestones created
(define-read-only (get-milestone-count)
  (var-get milestone-counter)
)

;; Get total tokens staked in protocol
(define-read-only (get-total-staked)
  (var-get total-staked)
)

;; Get protocol paused status
(define-read-only (is-protocol-paused)
  (var-get protocol-paused)
)

;; Get minimum stake amount
(define-read-only (get-min-stake-amount)
  (var-get min-stake-amount)
)

;; Get token balance
(define-read-only (get-balance (account principal))
  (ok (ft-get-balance qubit-token account))
)

;; Get token name
(define-read-only (get-name)
  (ok "Qubit Token")
)

;; Get token symbol
(define-read-only (get-symbol)
  (ok "QUBIT")
)

;; Get token decimals
(define-read-only (get-decimals)
  (ok u6)
)

;; Get total supply
(define-read-only (get-total-supply)
  (ok (ft-get-supply qubit-token))
)

;; Calculate estimated reward for a stake
(define-read-only (estimate-reward (milestone-id uint) (stake-amount uint))
  (let
    (
      (milestone (unwrap! (map-get? milestones { milestone-id: milestone-id }) err-not-found))
      (milestone-stake-data (default-to
        { total-staked: u0, participant-count: u0 }
        (map-get? milestone-stakes { milestone-id: milestone-id })))
    )
    (ok (calculate-reward stake-amount (+ (get total-staked milestone-stake-data) stake-amount) (get reward-pool milestone)))
  )
)

;; private functions

;; Calculate proportional reward based on stake
(define-private (calculate-reward (user-stake uint) (total-stake uint) (reward-pool uint))
  (if (is-eq total-stake u0)
    u0
    (/ (* user-stake reward-pool) total-stake)
  )
)
