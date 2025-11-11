(define-constant NAME "Renewable Energy Co-op")
(define-constant VERSION "0.1.0-dev")
(define-constant COMMIT "b6048f6")

(define-read-only (name)
    NAME
)

(define-read-only (version)
    VERSION
)

(define-read-only (commit)
    COMMIT
)

(define-read-only (info)
    {
        name: NAME,
        version: VERSION,
        commit: COMMIT,
    }
)
