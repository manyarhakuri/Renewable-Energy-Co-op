(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u401))
(define-constant ERR_NOT_MEMBER (err u402))
(define-constant ERR_ALREADY_MEMBER (err u403))
(define-constant ERR_INSUFFICIENT_BALANCE (err u404))
(define-constant ERR_INVALID_AMOUNT (err u405))
(define-constant ERR_PROPOSAL_NOT_FOUND (err u406))
(define-constant ERR_ALREADY_VOTED (err u407))
(define-constant ERR_VOTING_CLOSED (err u408))
(define-constant ERR_INSUFFICIENT_ENERGY (err u409))
(define-constant ERR_INVALID_PRICE (err u410))
(define-constant ERR_ORDER_NOT_FOUND (err u411))
(define-constant ERR_ORDER_ALREADY_FILLED (err u412))
(define-constant ERR_ORDER_CANCELLED (err u413))

(define-data-var next-member-id uint u1)
(define-data-var next-proposal-id uint u1)
(define-data-var next-order-id uint u1)
(define-data-var total-energy-produced uint u0)
(define-data-var total-energy-consumed uint u0)
(define-data-var cooperative-fee-rate uint u25)
(define-data-var cooperative-fees-collected uint u0)

(define-map members
    { member-id: uint }
    {
        address: principal,
        energy-produced: uint,
        energy-consumed: uint,
        tokens-earned: uint,
        join-block: uint,
        is-active: bool,
    }
)

(define-map member-lookup
    { address: principal }
    { member-id: uint }
)

(define-map energy-orders
    { order-id: uint }
    {
        seller: principal,
        buyer: (optional principal),
        energy-amount: uint,
        price-per-unit: uint,
        total-price: uint,
        created-block: uint,
        is-filled: bool,
        is-cancelled: bool,
    }
)

(define-map proposals
    { proposal-id: uint }
    {
        title: (string-ascii 100),
        description: (string-ascii 500),
        proposer: principal,
        votes-for: uint,
        votes-against: uint,
        created-block: uint,
        voting-end-block: uint,
        is-executed: bool,
    }
)

(define-map proposal-votes
    {
        proposal-id: uint,
        voter: principal,
    }
    { vote: bool }
)

(define-map energy-tokens
    principal
    uint
)

(define-public (join-cooperative)
    (let (
            (caller tx-sender)
            (new-member-id (var-get next-member-id))
        )
        (asserts! (is-none (map-get? member-lookup { address: caller }))
            ERR_ALREADY_MEMBER
        )
        (map-set members { member-id: new-member-id } {
            address: caller,
            energy-produced: u0,
            energy-consumed: u0,
            tokens-earned: u0,
            join-block: stacks-block-height,
            is-active: true,
        })
        (map-set member-lookup { address: caller } { member-id: new-member-id })
        (var-set next-member-id (+ new-member-id u1))
        (ok new-member-id)
    )
)

(define-public (record-energy-production (energy-amount uint))
    (let (
            (caller tx-sender)
            (member-data (get-member-data caller))
        )
        (asserts! (is-some member-data) ERR_NOT_MEMBER)
        (asserts! (> energy-amount u0) ERR_INVALID_AMOUNT)
        (let (
                (member-info (unwrap-panic member-data))
                (member-id (get member-id member-info))
                (new-production (+ (get energy-produced member-info) energy-amount))
                (tokens-to-mint (* energy-amount u10))
            )
            (map-set members { member-id: member-id } {
                address: (get address member-info),
                energy-produced: new-production,
                energy-consumed: (get energy-consumed member-info),
                tokens-earned: (+ (get tokens-earned member-info) tokens-to-mint),
                join-block: (get join-block member-info),
                is-active: (get is-active member-info),
            })
            (map-set energy-tokens caller
                (+ (default-to u0 (map-get? energy-tokens caller)) tokens-to-mint)
            )
            (var-set total-energy-produced
                (+ (var-get total-energy-produced) energy-amount)
            )
            (ok tokens-to-mint)
        )
    )
)

(define-public (create-energy-order
        (energy-amount uint)
        (price-per-unit uint)
    )
    (let (
            (caller tx-sender)
            (member-data (get-member-data caller))
            (order-id (var-get next-order-id))
            (total-price (* energy-amount price-per-unit))
        )
        (asserts! (is-some member-data) ERR_NOT_MEMBER)
        (asserts! (> energy-amount u0) ERR_INVALID_AMOUNT)
        (asserts! (> price-per-unit u0) ERR_INVALID_PRICE)
        (asserts!
            (>= (get energy-produced (unwrap-panic member-data)) energy-amount)
            ERR_INSUFFICIENT_ENERGY
        )
        (map-set energy-orders { order-id: order-id } {
            seller: caller,
            buyer: none,
            energy-amount: energy-amount,
            price-per-unit: price-per-unit,
            total-price: total-price,
            created-block: stacks-block-height,
            is-filled: false,
            is-cancelled: false,
        })
        (var-set next-order-id (+ order-id u1))
        (ok order-id)
    )
)

(define-public (buy-energy (order-id uint))
    (let (
            (caller tx-sender)
            (order (map-get? energy-orders { order-id: order-id }))
            (member-data (get-member-data caller))
        )
        (asserts! (is-some member-data) ERR_NOT_MEMBER)
        (asserts! (is-some order) ERR_ORDER_NOT_FOUND)
        (let (
                (order-info (unwrap-panic order))
                (seller (get seller order-info))
                (energy-amount (get energy-amount order-info))
                (total-price (get total-price order-info))
                (fee-amount (/ (* total-price (var-get cooperative-fee-rate)) u1000))
                (seller-payment (- total-price fee-amount))
            )
            (asserts! (not (get is-filled order-info)) ERR_ORDER_ALREADY_FILLED)
            (asserts! (not (get is-cancelled order-info)) ERR_ORDER_CANCELLED)
            (asserts! (not (is-eq caller seller)) ERR_UNAUTHORIZED)
            (asserts!
                (>= (default-to u0 (map-get? energy-tokens caller)) total-price)
                ERR_INSUFFICIENT_BALANCE
            )
            (try! (stx-transfer? seller-payment caller seller))
            (map-set energy-tokens caller
                (- (default-to u0 (map-get? energy-tokens caller)) total-price)
            )
            (map-set energy-tokens seller
                (+ (default-to u0 (map-get? energy-tokens seller)) seller-payment)
            )
            (var-set cooperative-fees-collected
                (+ (var-get cooperative-fees-collected) fee-amount)
            )
            (map-set energy-orders { order-id: order-id }
                (merge order-info {
                    buyer: (some caller),
                    is-filled: true,
                })
            )
            (try! (update-member-consumption caller energy-amount))
            (var-set total-energy-consumed
                (+ (var-get total-energy-consumed) energy-amount)
            )
            (ok true)
        )
    )
)

(define-public (cancel-energy-order (order-id uint))
    (let (
            (caller tx-sender)
            (order (map-get? energy-orders { order-id: order-id }))
        )
        (asserts! (is-some order) ERR_ORDER_NOT_FOUND)
        (let ((order-info (unwrap-panic order)))
            (asserts! (is-eq caller (get seller order-info)) ERR_UNAUTHORIZED)
            (asserts! (not (get is-filled order-info)) ERR_ORDER_ALREADY_FILLED)
            (asserts! (not (get is-cancelled order-info)) ERR_ORDER_CANCELLED)
            (map-set energy-orders { order-id: order-id }
                (merge order-info { is-cancelled: true })
            )
            (ok true)
        )
    )
)

(define-public (create-proposal
        (title (string-ascii 100))
        (description (string-ascii 500))
        (voting-duration uint)
    )
    (let (
            (caller tx-sender)
            (proposal-id (var-get next-proposal-id))
            (member-data (get-member-data caller))
        )
        (asserts! (is-some member-data) ERR_NOT_MEMBER)
        (asserts! (> voting-duration u0) ERR_INVALID_AMOUNT)
        (map-set proposals { proposal-id: proposal-id } {
            title: title,
            description: description,
            proposer: caller,
            votes-for: u0,
            votes-against: u0,
            created-block: stacks-block-height,
            voting-end-block: (+ stacks-block-height voting-duration),
            is-executed: false,
        })
        (var-set next-proposal-id (+ proposal-id u1))
        (ok proposal-id)
    )
)

(define-public (vote-on-proposal
        (proposal-id uint)
        (vote-for bool)
    )
    (let (
            (caller tx-sender)
            (proposal (map-get? proposals { proposal-id: proposal-id }))
            (member-data (get-member-data caller))
        )
        (asserts! (is-some member-data) ERR_NOT_MEMBER)
        (asserts! (is-some proposal) ERR_PROPOSAL_NOT_FOUND)
        (asserts!
            (is-none (map-get? proposal-votes {
                proposal-id: proposal-id,
                voter: caller,
            }))
            ERR_ALREADY_VOTED
        )
        (let ((proposal-info (unwrap-panic proposal)))
            (asserts!
                (< stacks-block-height (get voting-end-block proposal-info))
                ERR_VOTING_CLOSED
            )
            (map-set proposal-votes {
                proposal-id: proposal-id,
                voter: caller,
            } { vote: vote-for }
            )
            (if vote-for
                (map-set proposals { proposal-id: proposal-id }
                    (merge proposal-info { votes-for: (+ (get votes-for proposal-info) u1) })
                )
                (map-set proposals { proposal-id: proposal-id }
                    (merge proposal-info { votes-against: (+ (get votes-against proposal-info) u1) })
                )
            )
            (ok true)
        )
    )
)

(define-private (get-member-data (address principal))
    (match (map-get? member-lookup { address: address })
        member-lookup-data (let ((member-id (get member-id member-lookup-data)))
            (match (map-get? members { member-id: member-id })
                member-info (some (merge member-info { member-id: member-id }))
                none
            )
        )
        none
    )
)

(define-private (update-member-consumption
        (address principal)
        (energy-amount uint)
    )
    (match (get-member-data address)
        member-data (let (
                (member-id (get member-id member-data))
                (new-consumption (+ (get energy-consumed member-data) energy-amount))
            )
            (map-set members { member-id: member-id } {
                address: (get address member-data),
                energy-produced: (get energy-produced member-data),
                energy-consumed: new-consumption,
                tokens-earned: (get tokens-earned member-data),
                join-block: (get join-block member-data),
                is-active: (get is-active member-data),
            })
            (ok true)
        )
        ERR_NOT_MEMBER
    )
)

(define-public (transfer-energy-tokens
        (to principal)
        (amount uint)
    )
    (let (
            (sender tx-sender)
            (sender-member (get-member-data sender))
            (recipient-member (get-member-data to))
            (sender-balance (default-to u0 (map-get? energy-tokens sender)))
            (recipient-balance (default-to u0 (map-get? energy-tokens to)))
        )
        (asserts! (is-some sender-member) ERR_NOT_MEMBER)
        (asserts! (is-some recipient-member) ERR_NOT_MEMBER)
        (asserts! (> amount u0) ERR_INVALID_AMOUNT)
        (asserts! (>= sender-balance amount) ERR_INSUFFICIENT_BALANCE)
        (map-set energy-tokens sender (- sender-balance amount))
        (map-set energy-tokens to (+ recipient-balance amount))
        (ok true)
    )
)

(define-read-only (get-member-info (address principal))
    (get-member-data address)
)

(define-read-only (get-member-tokens (address principal))
    (default-to u0 (map-get? energy-tokens address))
)

(define-read-only (get-energy-order (order-id uint))
    (map-get? energy-orders { order-id: order-id })
)

(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals { proposal-id: proposal-id })
)

(define-read-only (get-cooperative-stats)
    {
        total-energy-produced: (var-get total-energy-produced),
        total-energy-consumed: (var-get total-energy-consumed),
        total-members: (- (var-get next-member-id) u1),
        cooperative-fee-rate: (var-get cooperative-fee-rate),
        cooperative-fees-collected: (var-get cooperative-fees-collected),
    }
)
