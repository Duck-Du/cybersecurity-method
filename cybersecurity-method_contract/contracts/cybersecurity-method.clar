
;; title: cybersecurity-method
;; version: 1.0.0
;; summary: IP registry for cybersecurity techniques and threat detection algorithms
;; description: This contract allows security researchers and organizations to register,
;; manage, and transfer ownership of intellectual property related to cybersecurity
;; techniques and threat detection algorithms.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-transfer-failed (err u105))

;; data vars
;;
(define-data-var next-ip-id uint u1)

;; data maps
;;
;; Main registry map storing IP details
(define-map ip-registry
    { ip-id: uint }
    {
        owner: principal,
        name: (string-ascii 100),
        description: (string-utf8 500),
        technique-type: (string-ascii 50),
        timestamp: uint,
        is-public: bool,
        metadata-uri: (optional (string-ascii 256))
    }
)

;; Map to track IPs by owner for easy lookup
(define-map owner-ips
    { owner: principal, ip-id: uint }
    { registered: bool }
)

;; Map to track total IPs per owner
(define-map owner-ip-count
    { owner: principal }
    { count: uint }
)

;; public functions
;;

;; Register a new cybersecurity method or threat detection algorithm
(define-public (register-ip
    (name (string-ascii 100))
    (description (string-utf8 500))
    (technique-type (string-ascii 50))
    (is-public bool)
    (metadata-uri (optional (string-ascii 256))))

    (let
        (
            (ip-id (var-get next-ip-id))
            (caller tx-sender)
        )

        ;; Validate inputs
        (asserts! (> (len name) u0) err-invalid-input)
        (asserts! (> (len description) u0) err-invalid-input)
        (asserts! (> (len technique-type) u0) err-invalid-input)

        ;; Register the IP
        (map-set ip-registry
            { ip-id: ip-id }
            {
                owner: caller,
                name: name,
                description: description,
                technique-type: technique-type,
                timestamp: block-height,
                is-public: is-public,
                metadata-uri: metadata-uri
            }
        )

        ;; Update owner tracking
        (map-set owner-ips
            { owner: caller, ip-id: ip-id }
            { registered: true }
        )

        ;; Update owner count
        (map-set owner-ip-count
            { owner: caller }
            { count: (+ (get-owner-count caller) u1) }
        )

        ;; Increment next IP ID
        (var-set next-ip-id (+ ip-id u1))

        (ok ip-id)
    )
)

;; Transfer IP ownership to another principal
(define-public (transfer-ip (ip-id uint) (new-owner principal))
    (let
        (
            (ip-data (unwrap! (map-get? ip-registry { ip-id: ip-id }) err-not-found))
            (current-owner (get owner ip-data))
        )

        ;; Only current owner can transfer
        (asserts! (is-eq tx-sender current-owner) err-unauthorized)

        ;; Update IP owner
        (map-set ip-registry
            { ip-id: ip-id }
            (merge ip-data { owner: new-owner })
        )

        ;; Remove from old owner's tracking
        (map-delete owner-ips { owner: current-owner, ip-id: ip-id })
        (map-set owner-ip-count
            { owner: current-owner }
            { count: (- (get-owner-count current-owner) u1) }
        )

        ;; Add to new owner's tracking
        (map-set owner-ips
            { owner: new-owner, ip-id: ip-id }
            { registered: true }
        )
        (map-set owner-ip-count
            { owner: new-owner }
            { count: (+ (get-owner-count new-owner) u1) }
        )

        (ok true)
    )
)

;; Update IP visibility (public/private)
(define-public (update-visibility (ip-id uint) (is-public bool))
    (let
        (
            (ip-data (unwrap! (map-get? ip-registry { ip-id: ip-id }) err-not-found))
        )

        ;; Only owner can update
        (asserts! (is-eq tx-sender (get owner ip-data)) err-unauthorized)

        (map-set ip-registry
            { ip-id: ip-id }
            (merge ip-data { is-public: is-public })
        )

        (ok true)
    )
)

;; Update IP metadata URI
(define-public (update-metadata-uri (ip-id uint) (metadata-uri (optional (string-ascii 256))))
    (let
        (
            (ip-data (unwrap! (map-get? ip-registry { ip-id: ip-id }) err-not-found))
        )

        ;; Only owner can update
        (asserts! (is-eq tx-sender (get owner ip-data)) err-unauthorized)

        (map-set ip-registry
            { ip-id: ip-id }
            (merge ip-data { metadata-uri: metadata-uri })
        )

        (ok true)
    )
)

;; read only functions
;;

;; Get IP details by ID
(define-read-only (get-ip-details (ip-id uint))
    (ok (map-get? ip-registry { ip-id: ip-id }))
)

;; Check if a principal owns a specific IP
(define-read-only (is-ip-owner (ip-id uint) (owner principal))
    (match (map-get? ip-registry { ip-id: ip-id })
        ip-data (ok (is-eq (get owner ip-data) owner))
        (ok false)
    )
)

;; Get total number of IPs owned by a principal
(define-read-only (get-owner-ip-count (owner principal))
    (ok (get-owner-count owner))
)

;; Get the next IP ID that will be assigned
(define-read-only (get-next-ip-id)
    (ok (var-get next-ip-id))
)

;; Check if an IP is registered
(define-read-only (is-ip-registered (ip-id uint))
    (ok (is-some (map-get? ip-registry { ip-id: ip-id })))
)

;; Get IP owner
(define-read-only (get-ip-owner (ip-id uint))
    (match (map-get? ip-registry { ip-id: ip-id })
        ip-data (ok (some (get owner ip-data)))
        (ok none)
    )
)

;; private functions
;;

;; Helper function to get owner count (returns 0 if not found)
(define-private (get-owner-count (owner principal))
    (default-to u0
        (get count (map-get? owner-ip-count { owner: owner }))
    )
)
