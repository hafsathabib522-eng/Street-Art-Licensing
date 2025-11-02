;; Licensing Platform Contract
;; Issue commercial licenses, collect fees, pay artists

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-unauthorized (err u202))
(define-constant err-insufficient-payment (err u203))
(define-constant err-license-expired (err u204))
(define-constant err-invalid-duration (err u205))
(define-constant err-artwork-inactive (err u206))
(define-constant err-already-licensed (err u207))
(define-constant err-invalid-amount (err u208))

;; Minimum and maximum license duration in days (converted to blocks)
(define-constant min-license-duration u30) ;; 30 days
(define-constant max-license-duration u365) ;; 365 days
(define-constant blocks-per-day u144) ;; Approximate blocks per day

;; Platform fee percentage (5%)
(define-constant platform-fee-percentage u5)

;; Data Variables
(define-data-var license-counter uint u0)
(define-data-var total-fees-collected uint u0)
(define-data-var total-artist-payments uint u0)

;; Data Maps

;; License pricing per artwork (set by artist)
(define-map artwork-pricing
  uint ;; artwork-id
  {
    base-price: uint,
    exclusive-multiplier: uint, ;; Percentage (e.g., 200 = 2x price)
    available-for-licensing: bool
  }
)

;; License records
(define-map licenses
  uint ;; license-id
  {
    artwork-id: uint,
    licensee: principal,
    artist: principal,
    license-fee: uint,
    start-block: uint,
    duration-blocks: uint,
    end-block: uint,
    exclusive: bool,
    usage-terms: (string-ascii 200),
    active: bool
  }
)

;; Licensee license tracking
(define-map licensee-licenses
  { licensee: principal, license-index: uint }
  uint ;; license-id
)

(define-map licensee-license-count
  principal
  uint
)

;; Artist earnings tracking
(define-map artist-earnings
  principal
  {
    total-earned: uint,
    total-licenses: uint,
    withdrawn: uint
  }
)

;; Artwork license tracking
(define-map artwork-licenses
  uint ;; artwork-id
  (list 20 uint) ;; List of license IDs
)

;; Platform fees balance
(define-data-var platform-balance uint u0)

;; Read-only functions

(define-read-only (get-artwork-pricing (artwork-id uint))
  (ok (map-get? artwork-pricing artwork-id))
)

(define-read-only (get-license (license-id uint))
  (ok (map-get? licenses license-id))
)

(define-read-only (get-licensee-license (licensee principal) (license-index uint))
  (ok (map-get? licensee-licenses { licensee: licensee, license-index: license-index }))
)

(define-read-only (get-licensee-license-count (licensee principal))
  (ok (default-to u0 (map-get? licensee-license-count licensee)))
)

(define-read-only (get-artist-earnings (artist principal))
  (ok (map-get? artist-earnings artist))
)

(define-read-only (get-total-licenses)
  (ok (var-get license-counter))
)

(define-read-only (get-total-fees-collected)
  (ok (var-get total-fees-collected))
)

(define-read-only (get-platform-balance)
  (ok (var-get platform-balance))
)

(define-read-only (is-license-active (license-id uint))
  (let
    (
      (license (map-get? licenses license-id))
    )
    (match license
      license-data
        (ok (and 
          (get active license-data)
          (< stacks-block-height (get end-block license-data))
        ))
      (ok false)
    )
  )
)

(define-read-only (calculate-license-cost (artwork-id uint) (duration-days uint) (exclusive bool))
  (let
    (
      (pricing (unwrap! (map-get? artwork-pricing artwork-id) err-not-found))
      (base-price (get base-price pricing))
      (duration-multiplier (/ duration-days u30)) ;; Price scales with duration
      (base-cost (* base-price duration-multiplier))
    )
    (if exclusive
      (ok (/ (* base-cost (get exclusive-multiplier pricing)) u100))
      (ok base-cost)
    )
  )
)

;; Public functions

(define-public (set-artwork-pricing 
  (artwork-id uint)
  (base-price uint)
  (exclusive-multiplier uint)
  (available bool)
)
  (let
    (
      (artist tx-sender)
    )
    ;; In production, would verify artist owns artwork via cross-contract call
    ;; For now, simplified to allow any artist to set pricing
    (asserts! (> base-price u0) err-invalid-amount)
    (asserts! (>= exclusive-multiplier u100) err-invalid-amount) ;; At least 1x
    
    (map-set artwork-pricing artwork-id {
      base-price: base-price,
      exclusive-multiplier: exclusive-multiplier,
      available-for-licensing: available
    })
    
    (ok true)
  )
)

(define-public (purchase-license
  (artwork-id uint)
  (duration-days uint)
  (exclusive bool)
  (usage-terms (string-ascii 200))
  (artist principal)
)
  (let
    (
      (licensee tx-sender)
      (pricing (unwrap! (map-get? artwork-pricing artwork-id) err-not-found))
      (license-cost (unwrap! (calculate-license-cost artwork-id duration-days exclusive) err-invalid-amount))
      (platform-fee (/ (* license-cost platform-fee-percentage) u100))
      (artist-payment (- license-cost platform-fee))
      (new-license-id (+ (var-get license-counter) u1))
      (licensee-count (default-to u0 (map-get? licensee-license-count licensee)))
      (new-licensee-count (+ licensee-count u1))
      (duration-blocks (* duration-days blocks-per-day))
      (end-block (+ stacks-block-height duration-blocks))
      (current-licenses (default-to (list) (map-get? artwork-licenses artwork-id)))
      (current-earnings (default-to { total-earned: u0, total-licenses: u0, withdrawn: u0 } (map-get? artist-earnings artist)))
    )
    ;; Validations
    (asserts! (get available-for-licensing pricing) err-artwork-inactive)
    (asserts! (and (>= duration-days min-license-duration) (<= duration-days max-license-duration)) err-invalid-duration)
    
    ;; Transfer payment from licensee to contract
    (try! (stx-transfer? license-cost licensee (as-contract tx-sender)))
    
    ;; Transfer artist payment
    (try! (as-contract (stx-transfer? artist-payment tx-sender artist)))
    
    ;; Update platform balance
    (var-set platform-balance (+ (var-get platform-balance) platform-fee))
    
    ;; Create license record
    (map-set licenses new-license-id {
      artwork-id: artwork-id,
      licensee: licensee,
      artist: artist,
      license-fee: license-cost,
      start-block: stacks-block-height,
      duration-blocks: duration-blocks,
      end-block: end-block,
      exclusive: exclusive,
      usage-terms: usage-terms,
      active: true
    })
    
    ;; Update licensee tracking
    (map-set licensee-licenses
      { licensee: licensee, license-index: new-licensee-count }
      new-license-id
    )
    
    (map-set licensee-license-count licensee new-licensee-count)
    
    ;; Update artwork licenses
    (map-set artwork-licenses
      artwork-id
      (unwrap-panic (as-max-len? (append current-licenses new-license-id) u20))
    )
    
    ;; Update artist earnings
    (map-set artist-earnings artist {
      total-earned: (+ (get total-earned current-earnings) artist-payment),
      total-licenses: (+ (get total-licenses current-earnings) u1),
      withdrawn: (get withdrawn current-earnings)
    })
    
    ;; Update global stats
    (var-set license-counter new-license-id)
    (var-set total-fees-collected (+ (var-get total-fees-collected) license-cost))
    (var-set total-artist-payments (+ (var-get total-artist-payments) artist-payment))
    
    (ok new-license-id)
  )
)

(define-public (revoke-license (license-id uint))
  (let
    (
      (license (unwrap! (map-get? licenses license-id) err-not-found))
      (caller tx-sender)
    )
    ;; Only artist or contract owner can revoke
    (asserts! (or (is-eq caller (get artist license)) (is-eq caller contract-owner)) err-unauthorized)
    
    ;; Update license status
    (map-set licenses license-id
      (merge license { active: false })
    )
    
    (ok true)
  )
)

(define-public (extend-license (license-id uint) (additional-days uint))
  (let
    (
      (license (unwrap! (map-get? licenses license-id) err-not-found))
      (licensee tx-sender)
      (artwork-id (get artwork-id license))
      (artist (get artist license))
      (pricing (unwrap! (map-get? artwork-pricing artwork-id) err-not-found))
      (extension-cost (unwrap! (calculate-license-cost artwork-id additional-days (get exclusive license)) err-invalid-amount))
      (platform-fee (/ (* extension-cost platform-fee-percentage) u100))
      (artist-payment (- extension-cost platform-fee))
      (additional-blocks (* additional-days blocks-per-day))
      (new-end-block (+ (get end-block license) additional-blocks))
      (current-earnings (default-to { total-earned: u0, total-licenses: u0, withdrawn: u0 } (map-get? artist-earnings artist)))
    )
    ;; Verify caller is licensee
    (asserts! (is-eq licensee (get licensee license)) err-unauthorized)
    (asserts! (get active license) err-license-expired)
    (asserts! (>= additional-days min-license-duration) err-invalid-duration)
    
    ;; Transfer payment
    (try! (stx-transfer? extension-cost licensee (as-contract tx-sender)))
    (try! (as-contract (stx-transfer? artist-payment tx-sender artist)))
    
    ;; Update platform balance
    (var-set platform-balance (+ (var-get platform-balance) platform-fee))
    
    ;; Update license
    (map-set licenses license-id
      (merge license {
        duration-blocks: (+ (get duration-blocks license) additional-blocks),
        end-block: new-end-block
      })
    )
    
    ;; Update artist earnings
    (map-set artist-earnings artist {
      total-earned: (+ (get total-earned current-earnings) artist-payment),
      total-licenses: (get total-licenses current-earnings),
      withdrawn: (get withdrawn current-earnings)
    })
    
    ;; Update global stats
    (var-set total-fees-collected (+ (var-get total-fees-collected) extension-cost))
    (var-set total-artist-payments (+ (var-get total-artist-payments) artist-payment))
    
    (ok true)
  )
)

;; Platform admin functions

(define-public (withdraw-platform-fees (amount uint))
  (let
    (
      (current-balance (var-get platform-balance))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= amount current-balance) err-insufficient-payment)
    
    ;; Transfer fees to owner
    (try! (as-contract (stx-transfer? amount tx-sender contract-owner)))
    
    ;; Update balance
    (var-set platform-balance (- current-balance amount))
    
    (ok true)
  )
)

(define-public (update-license-availability (artwork-id uint) (available bool))
  (let
    (
      (pricing (unwrap! (map-get? artwork-pricing artwork-id) err-not-found))
    )
    ;; In production, verify caller is artist via cross-contract call
    (map-set artwork-pricing artwork-id
      (merge pricing { available-for-licensing: available })
    )
    
    (ok true)
  )
)

;; Get artwork licenses
(define-read-only (get-artwork-licenses (artwork-id uint))
  (ok (default-to (list) (map-get? artwork-licenses artwork-id)))
)

;; Calculate artist revenue share
(define-read-only (get-artist-revenue-share (artist principal))
  (let
    (
      (earnings (unwrap! (map-get? artist-earnings artist) err-not-found))
      (total-earned (get total-earned earnings))
      (total-fees (var-get total-fees-collected))
    )
    (if (> total-fees u0)
      (ok (/ (* total-earned u100) total-fees))
      (ok u0)
    )
  )
)

;; title: licensing-platform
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

