;; title: NanoSynth
;; version: 1.0.0
;; summary: Synthetic asset protocol for nanotech exposure tokens
;; description: Mints synthetic nanotech exposure tokens backed by oracle-fed materials
;;              innovation indices and advanced manufacturing data feeds

;; traits
;;

;; token definitions
;; SIP-010 fungible token for synthetic nanotech exposure tokens
(define-fungible-token nano-synth-token)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-oracle-not-found (err u104))
(define-constant err-stale-data (err u105))
(define-constant err-invalid-collateral-ratio (err u106))
(define-constant err-position-not-found (err u107))
(define-constant err-undercollateralized (err u108))

;; Minimum collateral ratio (150% = 150)
(define-constant min-collateral-ratio u150)

;; Maximum data age in blocks (144 blocks = ~24 hours)
(define-constant max-data-age u144)

;; data vars
;;
(define-data-var oracle-address principal contract-owner)
(define-data-var total-collateral uint u0)
(define-data-var protocol-paused bool false)

;; Materials innovation index (base 1000000 for precision)
(define-data-var materials-innovation-index uint u1000000)
(define-data-var materials-index-updated-at uint u0)

;; Advanced manufacturing index (base 1000000 for precision)
(define-data-var manufacturing-index uint u1000000)
(define-data-var manufacturing-index-updated-at uint u0)

;; data maps
;;

;; Track user collateral positions
(define-map user-positions
    principal
    {
        collateral-amount: uint,
        minted-tokens: uint,
        last-updated: uint
    }
)

;; Track authorized oracles
(define-map authorized-oracles principal bool)

;; public functions
;;

;; Initialize contract and set deployer as first oracle
(define-public (initialize)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-oracles contract-owner true)
        (ok true)
    )
)

;; Deposit STX as collateral and mint synthetic tokens
(define-public (mint-synth-tokens (collateral-amount uint))
    (let
        (
            (current-position (default-to
                {collateral-amount: u0, minted-tokens: u0, last-updated: u0}
                (map-get? user-positions tx-sender)
            ))
            (combined-index (get-combined-index))
            (mintable-amount (calculate-mintable-amount collateral-amount combined-index))
        )
        (asserts! (not (var-get protocol-paused)) err-not-authorized)
        (asserts! (> collateral-amount u0) err-invalid-amount)
        (asserts! (> mintable-amount u0) err-invalid-amount)
        (asserts! (is-data-fresh-at-height stacks-block-height) err-stale-data)

        ;; Transfer STX collateral to contract
        (try! (stx-transfer? collateral-amount tx-sender (as-contract tx-sender)))

        ;; Update user position
        (map-set user-positions tx-sender {
            collateral-amount: (+ (get collateral-amount current-position) collateral-amount),
            minted-tokens: (+ (get minted-tokens current-position) mintable-amount),
            last-updated: stacks-block-height
        })

        ;; Update total collateral
        (var-set total-collateral (+ (var-get total-collateral) collateral-amount))

        ;; Mint tokens to user
        (try! (ft-mint? nano-synth-token mintable-amount tx-sender))

        (ok mintable-amount)
    )
)

;; Burn synthetic tokens and withdraw collateral
(define-public (burn-synth-tokens (token-amount uint))
    (let
        (
            (caller tx-sender)
            (user-position (unwrap! (map-get? user-positions tx-sender) err-position-not-found))
            (combined-index (get-combined-index))
            (collateral-to-return (calculate-collateral-value token-amount combined-index))
        )
        (asserts! (> token-amount u0) err-invalid-amount)
        (asserts! (>= (get minted-tokens user-position) token-amount) err-insufficient-balance)
        (asserts! (is-data-fresh-at-height stacks-block-height) err-stale-data)

        ;; Burn tokens from user
        (try! (ft-burn? nano-synth-token token-amount tx-sender))

        ;; Update user position
        (map-set user-positions tx-sender {
            collateral-amount: (- (get collateral-amount user-position) collateral-to-return),
            minted-tokens: (- (get minted-tokens user-position) token-amount),
            last-updated: stacks-block-height
        })

        ;; Update total collateral
        (var-set total-collateral (- (var-get total-collateral) collateral-to-return))

        ;; Return STX collateral to user
        (try! (as-contract (stx-transfer? collateral-to-return tx-sender caller)))

        (ok collateral-to-return)
    )
)

;; Add additional collateral to existing position
(define-public (add-collateral (amount uint))
    (let
        (
            (current-position (unwrap! (map-get? user-positions tx-sender) err-position-not-found))
        )
        (asserts! (> amount u0) err-invalid-amount)

        ;; Transfer STX collateral to contract
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))

        ;; Update user position
        (map-set user-positions tx-sender {
            collateral-amount: (+ (get collateral-amount current-position) amount),
            minted-tokens: (get minted-tokens current-position),
            last-updated: stacks-block-height
        })

        ;; Update total collateral
        (var-set total-collateral (+ (var-get total-collateral) amount))

        (ok true)
    )
)

;; Oracle function: Update materials innovation index
(define-public (update-materials-index (new-index uint))
    (begin
        (asserts! (is-authorized-oracle tx-sender) err-not-authorized)
        (asserts! (> new-index u0) err-invalid-amount)

        (var-set materials-innovation-index new-index)
        (var-set materials-index-updated-at stacks-block-height)

        (ok true)
    )
)

;; Oracle function: Update advanced manufacturing index
(define-public (update-manufacturing-index (new-index uint))
    (begin
        (asserts! (is-authorized-oracle tx-sender) err-not-authorized)
        (asserts! (> new-index u0) err-invalid-amount)

        (var-set manufacturing-index new-index)
        (var-set manufacturing-index-updated-at stacks-block-height)

        (ok true)
    )
)

;; Admin function: Add authorized oracle
(define-public (add-oracle (oracle principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-oracles oracle true)
        (ok true)
    )
)

;; Admin function: Remove authorized oracle
(define-public (remove-oracle (oracle principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-delete authorized-oracles oracle)
        (ok true)
    )
)

;; Admin function: Pause protocol
(define-public (pause-protocol)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set protocol-paused true)
        (ok true)
    )
)

;; Admin function: Unpause protocol
(define-public (unpause-protocol)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set protocol-paused false)
        (ok true)
    )
)

;; Transfer synth tokens between users
(define-public (transfer (amount uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-authorized)
        (try! (ft-transfer? nano-synth-token amount sender recipient))
        (ok true)
    )
)

;; read only functions
;;

;; Get token name
(define-read-only (get-name)
    (ok "NanoSynth Token")
)

;; Get token symbol
(define-read-only (get-symbol)
    (ok "NSYN")
)

;; Get token decimals
(define-read-only (get-decimals)
    (ok u6)
)

;; Get token balance
(define-read-only (get-balance (account principal))
    (ok (ft-get-balance nano-synth-token account))
)

;; Get total supply
(define-read-only (get-total-supply)
    (ok (ft-get-supply nano-synth-token))
)

;; Get user position details
(define-read-only (get-user-position (user principal))
    (ok (map-get? user-positions user))
)

;; Get current combined index (average of materials and manufacturing indices)
(define-read-only (get-combined-index)
    (/ (+ (var-get materials-innovation-index) (var-get manufacturing-index)) u2)
)

;; Get materials innovation index
(define-read-only (get-materials-index)
    (ok {
        value: (var-get materials-innovation-index),
        updated-at: (var-get materials-index-updated-at)
    })
)

;; Get manufacturing index
(define-read-only (get-manufacturing-index)
    (ok {
        value: (var-get manufacturing-index),
        updated-at: (var-get manufacturing-index-updated-at)
    })
)

;; Check if oracle is authorized
(define-read-only (is-authorized-oracle (oracle principal))
    (default-to false (map-get? authorized-oracles oracle))
)

;; Get protocol status
(define-read-only (get-protocol-status)
    (ok {
        paused: (var-get protocol-paused),
        total-collateral: (var-get total-collateral),
        total-supply: (ft-get-supply nano-synth-token)
    })
)

;; Calculate collateral ratio for a user
(define-read-only (get-collateral-ratio (user principal))
    (match (map-get? user-positions user)
        position
            (let
                (
                    (collateral (get collateral-amount position))
                    (minted (get minted-tokens position))
                    (combined-index (get-combined-index))
                )
                (if (is-eq minted u0)
                    (ok u0)
                    (ok (/ (* collateral u100) (/ (* minted combined-index) u1000000)))
                )
            )
        (ok u0)
    )
)

;; Check if a position is healthy
(define-read-only (is-position-healthy (user principal))
    (match (map-get? user-positions user)
        position
            (let
                (
                    (ratio (unwrap-panic (get-collateral-ratio user)))
                )
                (ok (>= ratio min-collateral-ratio))
            )
        (ok true)
    )
)

;; private functions
;;

;; Check if oracle data is fresh
(define-private (is-data-fresh-at-height (current-height uint))
    (and
        (<= (- current-height (var-get materials-index-updated-at)) max-data-age)
        (<= (- current-height (var-get manufacturing-index-updated-at)) max-data-age)
    )
)

;; Calculate how many tokens can be minted for given collateral
(define-private (calculate-mintable-amount (collateral uint) (index uint))
    ;; Formula: (collateral * index * 100) / (min-collateral-ratio * 1000000)
    ;; This ensures proper collateralization
    (/ (* (* collateral index) u100) (* min-collateral-ratio u1000000))
)

;; Calculate collateral value for given token amount
(define-private (calculate-collateral-value (tokens uint) (index uint))
    ;; Formula: (tokens * min-collateral-ratio * index) / (100 * 1000000)
    (/ (* (* tokens min-collateral-ratio) index) (* u100 u1000000))
)
