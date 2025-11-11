(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u401))
(define-constant ERR_ALREADY_MINTED (err u402))
(define-constant ERR_SOULBOUND (err u403))

(define-data-var last-token-id uint u0)

(define-map token-owner { token-id: uint } { owner: principal })
(define-map owner-token { owner: principal } { token-id: uint })

(define-public (mint (to principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-none (map-get? owner-token { owner: to })) ERR_ALREADY_MINTED)
    (let ((new-id (+ (var-get last-token-id) u1)))
      (var-set last-token-id new-id)
      (map-set token-owner { token-id: new-id } { owner: to })
      (map-set owner-token { owner: to } { token-id: new-id })
      (ok new-id)
    )
  )
)

(define-public (transfer (token-id uint) (to principal))
  (begin
    (asserts! false ERR_SOULBOUND)
    (ok false)
  )
)

(define-read-only (get-last-token-id)
  (var-get last-token-id)
)

(define-read-only (get-owner (token-id uint))
  (match (map-get? token-owner { token-id: token-id }) data (some (get owner data)) none)
)

(define-read-only (get-token-id-by-owner (owner principal))
  (match (map-get? owner-token { owner: owner }) data (some (get token-id data)) none)
)
