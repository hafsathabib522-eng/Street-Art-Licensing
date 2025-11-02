;; Art Registry Contract
;; Register murals, graffiti, prove authorship, location

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-registered (err u103))
(define-constant err-invalid-coordinates (err u104))
(define-constant err-not-verified (err u105))
(define-constant err-already-verified (err u106))
(define-constant err-not-verifier (err u107))

;; Data Variables
(define-data-var artwork-counter uint u0)
(define-data-var artist-counter uint u0)

;; Data Maps

;; Artist profiles
(define-map artists
  principal
  {
    registered: bool,
    total-artworks: uint,
    verified-artworks: uint,
    registration-block: uint,
    bio: (optional (string-ascii 200))
  }
)

;; Artworks registry
(define-map artworks
  uint ;; artwork-id
  {
    artist: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    location-address: (string-ascii 200),
    latitude: int,
    longitude: int,
    creation-block: uint,
    verified: bool,
    verifier: (optional principal),
    verification-block: (optional uint),
    image-url: (optional (string-ascii 200)),
    style: (optional (string-ascii 50)),
    active: bool
  }
)

;; Artist artworks tracking
(define-map artist-artworks
  { artist: principal, artwork-index: uint }
  uint ;; artwork-id
)

(define-map artist-artwork-count
  principal
  uint
)

;; Location-based tracking (simplified - by coordinate hash)
(define-map location-artworks
  { lat: int, lon: int }
  (list 10 uint) ;; List of artwork IDs at this location
)

;; Authorized verifiers
(define-map authorized-verifiers
  principal
  bool
)

;; Initialize contract owner as first verifier
(map-set authorized-verifiers contract-owner true)

;; Read-only functions

(define-read-only (get-artist-info (artist principal))
  (ok (map-get? artists artist))
)

(define-read-only (get-artwork (artwork-id uint))
  (ok (map-get? artworks artwork-id))
)

(define-read-only (get-artist-artwork (artist principal) (artwork-index uint))
  (ok (map-get? artist-artworks { artist: artist, artwork-index: artwork-index }))
)

(define-read-only (get-artist-artwork-count (artist principal))
  (ok (default-to u0 (map-get? artist-artwork-count artist)))
)

(define-read-only (get-total-artworks)
  (ok (var-get artwork-counter))
)

(define-read-only (get-total-artists)
  (ok (var-get artist-counter))
)

(define-read-only (is-artist-registered (artist principal))
  (ok (default-to false (get registered (map-get? artists artist))))
)

(define-read-only (is-verifier (address principal))
  (ok (default-to false (map-get? authorized-verifiers address)))
)

(define-read-only (is-artwork-verified (artwork-id uint))
  (let
    (
      (artwork (map-get? artworks artwork-id))
    )
    (ok (default-to false (get verified artwork)))
  )
)

(define-read-only (get-location-artworks (lat int) (lon int))
  (ok (default-to (list) (map-get? location-artworks { lat: lat, lon: lon })))
)

;; Public functions

(define-public (register-artist (bio (optional (string-ascii 200))))
  (let
    (
      (artist tx-sender)
      (existing (map-get? artists artist))
    )
    (asserts! (is-none existing) err-already-registered)
    
    (map-set artists artist {
      registered: true,
      total-artworks: u0,
      verified-artworks: u0,
      registration-block: stacks-block-height,
      bio: bio
    })
    
    (var-set artist-counter (+ (var-get artist-counter) u1))
    (ok true)
  )
)

(define-public (register-artwork 
  (title (string-ascii 100))
  (description (string-ascii 500))
  (location-address (string-ascii 200))
  (latitude int)
  (longitude int)
  (image-url (optional (string-ascii 200)))
  (style (optional (string-ascii 50)))
)
  (let
    (
      (artist tx-sender)
      (artist-data (unwrap! (map-get? artists artist) err-unauthorized))
      (new-artwork-id (+ (var-get artwork-counter) u1))
      (artist-count (default-to u0 (map-get? artist-artwork-count artist)))
      (new-artist-count (+ artist-count u1))
      (current-location-list (default-to (list) (map-get? location-artworks { lat: latitude, lon: longitude })))
    )
    ;; Validate artist is registered
    (asserts! (get registered artist-data) err-unauthorized)
    
    ;; Validate coordinates (simplified check)
    (asserts! (and (>= latitude -90000000) (<= latitude 90000000)) err-invalid-coordinates)
    (asserts! (and (>= longitude -180000000) (<= longitude 180000000)) err-invalid-coordinates)
    
    ;; Create artwork entry
    (map-set artworks new-artwork-id {
      artist: artist,
      title: title,
      description: description,
      location-address: location-address,
      latitude: latitude,
      longitude: longitude,
      creation-block: stacks-block-height,
      verified: false,
      verifier: none,
      verification-block: none,
      image-url: image-url,
      style: style,
      active: true
    })
    
    ;; Update artist artwork tracking
    (map-set artist-artworks
      { artist: artist, artwork-index: new-artist-count }
      new-artwork-id
    )
    
    (map-set artist-artwork-count artist new-artist-count)
    
    ;; Update artist profile
    (map-set artists artist
      (merge artist-data {
        total-artworks: (+ (get total-artworks artist-data) u1)
      })
    )
    
    ;; Add to location tracking (append to list)
    (map-set location-artworks
      { lat: latitude, lon: longitude }
      (unwrap-panic (as-max-len? (append current-location-list new-artwork-id) u10))
    )
    
    ;; Update global counter
    (var-set artwork-counter new-artwork-id)
    
    (ok new-artwork-id)
  )
)

(define-public (verify-artwork (artwork-id uint))
  (let
    (
      (verifier tx-sender)
      (artwork (unwrap! (map-get? artworks artwork-id) err-not-found))
      (artist (get artist artwork))
      (artist-data (unwrap! (map-get? artists artist) err-not-found))
    )
    ;; Check verifier authorization
    (asserts! (default-to false (map-get? authorized-verifiers verifier)) err-not-verifier)
    
    ;; Check not already verified
    (asserts! (not (get verified artwork)) err-already-verified)
    
    ;; Update artwork with verification
    (map-set artworks artwork-id
      (merge artwork {
        verified: true,
        verifier: (some verifier),
        verification-block: (some stacks-block-height)
      })
    )
    
    ;; Update artist verified count
    (map-set artists artist
      (merge artist-data {
        verified-artworks: (+ (get verified-artworks artist-data) u1)
      })
    )
    
    (ok true)
  )
)

(define-public (update-artwork-status (artwork-id uint) (active bool))
  (let
    (
      (artist tx-sender)
      (artwork (unwrap! (map-get? artworks artwork-id) err-not-found))
    )
    ;; Only artist or owner can update
    (asserts! (or (is-eq artist (get artist artwork)) (is-eq artist contract-owner)) err-unauthorized)
    
    ;; Update status
    (map-set artworks artwork-id
      (merge artwork { active: active })
    )
    
    (ok true)
  )
)

(define-public (update-artist-bio (bio (string-ascii 200)))
  (let
    (
      (artist tx-sender)
      (artist-data (unwrap! (map-get? artists artist) err-unauthorized))
    )
    (map-set artists artist
      (merge artist-data { bio: (some bio) })
    )
    
    (ok true)
  )
)

(define-public (add-verifier (new-verifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-verifiers new-verifier true)
    (ok true)
  )
)

(define-public (remove-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (is-eq verifier contract-owner)) err-owner-only)
    (map-set authorized-verifiers verifier false)
    (ok true)
  )
)

;; Helper function to check artwork ownership
(define-read-only (is-artwork-owner (artwork-id uint) (address principal))
  (let
    (
      (artwork (map-get? artworks artwork-id))
    )
    (match artwork
      artwork-data (ok (is-eq address (get artist artwork-data)))
      (ok false)
    )
  )
)

;; Calculate artist verification rate
(define-read-only (get-artist-verification-rate (artist principal))
  (let
    (
      (artist-data (unwrap! (map-get? artists artist) err-not-found))
      (total (get total-artworks artist-data))
      (verified (get verified-artworks artist-data))
    )
    (if (> total u0)
      (ok (/ (* verified u100) total))
      (ok u0)
    )
  )
)

;; title: art-registry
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

