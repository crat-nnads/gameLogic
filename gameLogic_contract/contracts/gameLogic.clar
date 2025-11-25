;; title: gameLogic
;; version: 1.0.0
;; summary: Records the unique cryptographic signature of innovative game mechanics on-chain
;; description: This contract establishes prior art for game mechanics by recording their
;;              cryptographic signatures on-chain, protecting against unauthorized synthetic derivatives.

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-already-registered (err u101))
(define-constant err-not-found (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-signature (err u104))

;; data vars
(define-data-var next-mechanic-id uint u0)
(define-data-var registration-fee uint u1000000) ;; 1 STX in microSTX

;; data maps
;; Maps mechanic ID to its metadata
(define-map game-mechanics
    uint
    {
        signature: (buff 32),
        creator: principal,
        name: (string-ascii 50),
        description: (string-utf8 256),
        registered-at: uint,
        metadata-uri: (optional (string-ascii 256))
    }
)

;; Maps signature hash to mechanic ID to prevent duplicates
(define-map signature-to-id (buff 32) uint)

;; Maps creator to list of their mechanic IDs
(define-map creator-mechanics principal (list 100 uint))

;; public functions

;; Register a new game mechanic with its cryptographic signature
(define-public (register-game-mechanic
    (signature (buff 32))
    (name (string-ascii 50))
    (description (string-utf8 256))
    (metadata-uri (optional (string-ascii 256))))
    (let
        (
            (mechanic-id (var-get next-mechanic-id))
            (current-block stacks-block-height)
        )
        ;; Verify signature is not empty (all zeros)
        (asserts! (not (is-eq signature 0x0000000000000000000000000000000000000000000000000000000000000000)) err-invalid-signature)

        ;; Check if signature already exists
        (asserts! (is-none (map-get? signature-to-id signature)) err-already-registered)

        ;; Store the game mechanic
        (map-set game-mechanics mechanic-id {
            signature: signature,
            creator: tx-sender,
            name: name,
            description: description,
            registered-at: current-block,
            metadata-uri: metadata-uri
        })

        ;; Map signature to ID
        (map-set signature-to-id signature mechanic-id)

        ;; Update creator's mechanic list
        (update-creator-mechanics tx-sender mechanic-id)

        ;; Increment the mechanic ID counter
        (var-set next-mechanic-id (+ mechanic-id u1))

        (ok mechanic-id)
    )
)

;; Update the metadata URI for a registered mechanic
(define-public (update-metadata-uri (mechanic-id uint) (new-uri (string-ascii 256)))
    (let
        (
            (mechanic (unwrap! (map-get? game-mechanics mechanic-id) err-not-found))
        )
        ;; Only the creator can update metadata
        (asserts! (is-eq tx-sender (get creator mechanic)) err-unauthorized)

        (map-set game-mechanics mechanic-id
            (merge mechanic { metadata-uri: (some new-uri) })
        )
        (ok true)
    )
)

;; Transfer ownership of a game mechanic (optional feature for IP transfer)
(define-public (transfer-mechanic (mechanic-id uint) (new-owner principal))
    (let
        (
            (mechanic (unwrap! (map-get? game-mechanics mechanic-id) err-not-found))
        )
        ;; Only the current creator can transfer
        (asserts! (is-eq tx-sender (get creator mechanic)) err-unauthorized)

        ;; Update mechanic with new creator
        (map-set game-mechanics mechanic-id
            (merge mechanic { creator: new-owner })
        )

        ;; Update creator mechanics lists
        (update-creator-mechanics new-owner mechanic-id)

        (ok true)
    )
)

;; Update registration fee (owner only)
(define-public (set-registration-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set registration-fee new-fee)
        (ok true)
    )
)

;; read only functions

;; Get mechanic details by ID
(define-read-only (get-mechanic (mechanic-id uint))
    (ok (map-get? game-mechanics mechanic-id))
)

;; Get mechanic ID by signature hash
(define-read-only (get-mechanic-by-signature (signature (buff 32)))
    (match (map-get? signature-to-id signature)
        mechanic-id (get-mechanic mechanic-id)
        (ok none)
    )
)

;; Check if a signature is already registered
(define-read-only (is-signature-registered (signature (buff 32)))
    (is-some (map-get? signature-to-id signature))
)

;; Get all mechanic IDs for a creator
(define-read-only (get-creator-mechanics (creator principal))
    (default-to (list) (map-get? creator-mechanics creator))
)

;; Get the total number of registered mechanics
(define-read-only (get-total-mechanics)
    (ok (var-get next-mechanic-id))
)

;; Get current registration fee
(define-read-only (get-registration-fee)
    (ok (var-get registration-fee))
)

;; Verify if a principal is the creator of a mechanic
(define-read-only (is-mechanic-creator (mechanic-id uint) (address principal))
    (match (map-get? game-mechanics mechanic-id)
        mechanic (ok (is-eq address (get creator mechanic)))
        (ok false)
    )
)

;; private functions

;; Helper function to update creator's mechanic list
(define-private (update-creator-mechanics (creator principal) (mechanic-id uint))
    (let
        (
            (current-list (default-to (list) (map-get? creator-mechanics creator)))
        )
        (map-set creator-mechanics creator (unwrap-panic (as-max-len? (append current-list mechanic-id) u100)))
    )
)
