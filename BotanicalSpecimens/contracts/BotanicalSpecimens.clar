;; Botanical Specimens - ERC-721 equivalent NFT contract for Stacks blockchain
;; A horticultural collection system with cultivation, propagation, and botanical exchange

;; Define the NFT
(define-non-fungible-token rare-specimen uint)

;; Constants
(define-constant master-botanist tx-sender)
(define-constant err-botanist-only (err u100))
(define-constant err-not-specimen-cultivator (err u101))
(define-constant err-specimen-not-cultivated (err u102))
(define-constant err-conservatory-sealed (err u103))
(define-constant err-greenhouse-capacity-exceeded (err u104))
(define-constant err-propagation-limit-exceeded (err u105))
(define-constant err-garden-dormant (err u106))
(define-constant err-invalid-harvest-fee (err u107))
(define-constant err-specimen-cultivated (err u108))
(define-constant err-insufficient-seeds (err u109))
(define-constant err-grafting-forbidden (err u110))

;; Data variables
(define-data-var last-specimen-id uint u0)
(define-data-var botanical-base-uri (string-ascii 256) "https://api.raregarden.bio/specimens/")
(define-data-var conservatory-sealed bool false)
(define-data-var greenhouse-capacity uint u10000)
(define-data-var garden-active bool true)
(define-data-var harvest-fee uint u500) ;; 5% = 500 basis points
(define-data-var seed-bank principal tx-sender)
(define-data-var seed-cost uint u0) ;; Price in microSTX

;; Data maps
(define-map specimen-records uint {
    taxonomy: (string-ascii 64),
    habitat: (string-ascii 256),
    biome: (string-ascii 256),
    characteristics: (string-ascii 512)
})

(define-map grafting-permissions {cultivator: principal, gardener: principal} bool)
(define-map specimen-caretakers uint principal)
(define-map cultivator-specimen-collection principal uint)
(define-map certified-horticulturists principal bool)
(define-map specimen-market-value uint uint)
(define-map specimen-rootlock uint bool)

;; Private functions
(define-private (is-specimen-cultivator (specimen-id uint) (user principal))
    (is-eq user (unwrap! (nft-get-owner? rare-specimen specimen-id) false)))

(define-private (is-authorized-gardener (cultivator principal) (gardener principal))
    (default-to false (map-get? grafting-permissions {cultivator: cultivator, gardener: gardener})))

(define-private (is-specimen-caretaker (specimen-id uint) (user principal))
    (match (map-get? specimen-caretakers specimen-id)
        caretaker (is-eq caretaker user)
        false))

(define-private (is-certified-horticulturist (user principal))
    (default-to false (map-get? certified-horticulturists user)))

(define-private (update-cultivator-specimen-collection (cultivator principal) (delta int))
    (let ((current-collection (default-to u0 (map-get? cultivator-specimen-collection cultivator))))
        (if (> delta 0)
            (map-set cultivator-specimen-collection cultivator (+ current-collection (to-uint delta)))
            (map-set cultivator-specimen-collection cultivator (if (>= current-collection (to-uint (- delta))) 
                                                (- current-collection (to-uint (- delta))) 
                                                u0)))))

(define-private (calculate-harvest-fee (market-value uint))
    (/ (* market-value (var-get harvest-fee)) u10000))

(define-private (add-certified-horticulturist-helper (user principal))
    (map-set certified-horticulturists user true))

;; Read-only functions
(define-read-only (get-last-specimen-id)
    (ok (var-get last-specimen-id)))

(define-read-only (get-specimen-uri (specimen-id uint))
    (ok (concat (var-get botanical-base-uri) "specimen")))

(define-read-only (get-specimen-cultivator (specimen-id uint))
    (ok (nft-get-owner? rare-specimen specimen-id)))

(define-read-only (get-specimen-records (specimen-id uint))
    (map-get? specimen-records specimen-id))

(define-read-only (get-greenhouse-capacity)
    (ok (var-get greenhouse-capacity)))

(define-read-only (get-botanical-base-uri)
    (ok (var-get botanical-base-uri)))

(define-read-only (get-garden-status)
    (ok (var-get garden-active)))

(define-read-only (get-harvest-info)
    (ok {fee: (var-get harvest-fee), bank: (var-get seed-bank)}))

(define-read-only (get-seed-cost)
    (ok (var-get seed-cost)))

(define-read-only (specimen-balance-of (cultivator principal))
    (ok (default-to u0 (map-get? cultivator-specimen-collection cultivator))))

(define-read-only (get-specimen-caretaker (specimen-id uint))
    (map-get? specimen-caretakers specimen-id))

(define-read-only (is-authorized-for-all-specimens (cultivator principal) (gardener principal))
    (is-authorized-gardener cultivator gardener))

(define-read-only (total-specimens-cultivated)
    (ok (var-get last-specimen-id)))

(define-read-only (get-specimen-market-value (specimen-id uint))
    (map-get? specimen-market-value specimen-id))

(define-read-only (is-specimen-rootlock-active (specimen-id uint))
    (default-to false (map-get? specimen-rootlock specimen-id)))

;; Public functions

;; Cultivate a new specimen NFT (botanist only)
(define-public (cultivate-specimen (recipient principal) (taxonomy (string-ascii 64)) (habitat (string-ascii 256)) (biome (string-ascii 256)) (characteristics (string-ascii 512)))
    (let 
        (
            (specimen-id (+ (var-get last-specimen-id) u1))
            (cultivation-cost (var-get seed-cost))
        )
        (asserts! (is-eq tx-sender master-botanist) err-botanist-only)
        (asserts! (var-get garden-active) err-garden-dormant)
        (asserts! (<= specimen-id (var-get greenhouse-capacity)) err-greenhouse-capacity-exceeded)
        (if (> cultivation-cost u0)
            (try! (stx-transfer? cultivation-cost tx-sender (var-get seed-bank)))
            true)
        (try! (nft-mint? rare-specimen specimen-id recipient))
        (map-set specimen-records specimen-id {
            taxonomy: taxonomy,
            habitat: habitat, 
            biome: biome,
            characteristics: characteristics
        })
        (update-cultivator-specimen-collection recipient 1)
        (var-set last-specimen-id specimen-id)
        (ok specimen-id)))

;; Public specimen cultivation (for certified horticulturists or open garden)
(define-public (public-cultivate-specimen (taxonomy (string-ascii 64)) (habitat (string-ascii 256)) (biome (string-ascii 256)) (characteristics (string-ascii 512)))
    (let 
        (
            (specimen-id (+ (var-get last-specimen-id) u1))
            (cultivation-cost (var-get seed-cost))
        )
        (asserts! (var-get garden-active) err-garden-dormant)
        (asserts! (or (is-certified-horticulturist tx-sender) (is-eq (var-get seed-cost) u0)) err-botanist-only)
        (asserts! (<= specimen-id (var-get greenhouse-capacity)) err-greenhouse-capacity-exceeded)
        (if (> cultivation-cost u0)
            (try! (stx-transfer? cultivation-cost tx-sender (var-get seed-bank)))
            true)
        (try! (nft-mint? rare-specimen specimen-id tx-sender))
        (map-set specimen-records specimen-id {
            taxonomy: taxonomy,
            habitat: habitat, 
            biome: biome,
            characteristics: characteristics
        })
        (update-cultivator-specimen-collection tx-sender 1)
        (var-set last-specimen-id specimen-id)
        (ok specimen-id)))

;; Graft specimen NFT (enhanced with rootlock check)
(define-public (graft-specimen (specimen-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (var-get garden-active) err-garden-dormant)
        (asserts! (not (is-specimen-rootlock-active specimen-id)) err-grafting-forbidden)
        (asserts! (or (is-specimen-cultivator specimen-id tx-sender) 
                     (is-authorized-gardener sender tx-sender)
                     (is-specimen-caretaker specimen-id tx-sender))
                 err-not-specimen-cultivator)
        (update-cultivator-specimen-collection sender -1)
        (update-cultivator-specimen-collection recipient 1)
        (map-delete specimen-caretakers specimen-id)
        (nft-transfer? rare-specimen specimen-id sender recipient)))

;; Safe graft with cultivation notes
(define-public (safe-graft-specimen (specimen-id uint) (sender principal) (recipient principal) (cultivation-notes (buff 34)))
    (begin
        (try! (graft-specimen specimen-id sender recipient))
        (print cultivation-notes)
        (ok true)))

;; Authorize specific specimen
(define-public (authorize-specimen-gardener (specimen-id uint) (delegate principal))
    (let ((cultivator (unwrap! (nft-get-owner? rare-specimen specimen-id) err-specimen-not-cultivated)))
        (asserts! (is-eq tx-sender cultivator) err-not-specimen-cultivator)
        (ok (map-set specimen-caretakers specimen-id delegate))))

;; Set permission for gardener
(define-public (set-gardener-permission (gardener principal) (permitted bool))
    (ok (map-set grafting-permissions {cultivator: tx-sender, gardener: gardener} permitted)))

;; Compost specimen
(define-public (compost-specimen (specimen-id uint))
    (let ((cultivator (unwrap! (nft-get-owner? rare-specimen specimen-id) err-specimen-not-cultivated)))
        (asserts! (is-eq tx-sender cultivator) err-not-specimen-cultivator)
        (asserts! (not (is-specimen-rootlock-active specimen-id)) err-grafting-forbidden)
        (update-cultivator-specimen-collection cultivator -1)
        (map-delete specimen-records specimen-id)
        (map-delete specimen-caretakers specimen-id)
        (map-delete specimen-market-value specimen-id)
        (map-delete specimen-rootlock specimen-id)
        (nft-burn? rare-specimen specimen-id cultivator)))

;; Botanical marketplace functions
(define-public (list-specimen-for-exchange (specimen-id uint) (price uint))
    (let ((cultivator (unwrap! (nft-get-owner? rare-specimen specimen-id) err-specimen-not-cultivated)))
        (asserts! (is-eq tx-sender cultivator) err-not-specimen-cultivator)
        (asserts! (> price u0) err-invalid-harvest-fee)
        (ok (map-set specimen-market-value specimen-id price))))

(define-public (delist-specimen-from-exchange (specimen-id uint))
    (let ((cultivator (unwrap! (nft-get-owner? rare-specimen specimen-id) err-specimen-not-cultivated)))
        (asserts! (is-eq tx-sender cultivator) err-not-specimen-cultivator)
        (ok (map-delete specimen-market-value specimen-id))))

(define-public (acquire-specimen (specimen-id uint))
    (let 
        (
            (cultivator (unwrap! (nft-get-owner? rare-specimen specimen-id) err-specimen-not-cultivated))
            (exchange-price (unwrap! (map-get? specimen-market-value specimen-id) err-specimen-not-cultivated))
            (harvest-amount (calculate-harvest-fee exchange-price))
            (cultivator-payment (- exchange-price harvest-amount))
        )
        (asserts! (not (is-eq tx-sender cultivator)) err-not-specimen-cultivator)
        (try! (stx-transfer? harvest-amount tx-sender (var-get seed-bank)))
        (try! (stx-transfer? cultivator-payment tx-sender cultivator))
        (try! (graft-specimen specimen-id cultivator tx-sender))
        (map-delete specimen-market-value specimen-id)
        (ok true)))

;; Admin administration functions

;; Activate/deactivate garden
(define-public (close-garden)
    (begin
        (asserts! (is-eq tx-sender master-botanist) err-botanist-only)
        (ok (var-set garden-active false))))

(define-public (open-garden)
    (begin
        (asserts! (is-eq tx-sender master-botanist) err-botanist-only)
        (ok (var-set garden-active true))))

;; Set seed cost
(define-public (set-seed-cost (new-cost uint))
    (begin
        (asserts! (is-eq tx-sender master-botanist) err-botanist-only)
        (ok (var-set seed-cost new-cost))))

;; Certified horticulturist management
(define-public (add-certified-horticulturist (user principal))
    (begin
        (asserts! (is-eq tx-sender master-botanist) err-botanist-only)
        (ok (map-set certified-horticulturists user true))))

(define-public (remove-certified-horticulturist (user principal))
    (begin
        (asserts! (is-eq tx-sender master-botanist) err-botanist-only)
        (ok (map-delete certified-horticulturists user))))

(define-public (batch-add-certified-horticulturists (users (list 50 principal)))
    (begin
        (asserts! (is-eq tx-sender master-botanist) err-botanist-only)
        (ok (map add-certified-horticulturist-helper users))))

;; Activate/deactivate rootlock
(define-public (activate-rootlock (specimen-id uint))
    (let ((cultivator (unwrap! (nft-get-owner? rare-specimen specimen-id) err-specimen-not-cultivated)))
        (asserts! (is-eq tx-sender cultivator) err-not-specimen-cultivator)
        (ok (map-set specimen-rootlock specimen-id true))))

(define-public (deactivate-rootlock (specimen-id uint))
    (let ((cultivator (unwrap! (nft-get-owner? rare-specimen specimen-id) err-specimen-not-cultivated)))
        (asserts! (is-eq tx-sender cultivator) err-not-specimen-cultivator)
        (ok (map-delete specimen-rootlock specimen-id))))

;; Harvest fee management
(define-public (set-harvest-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender master-botanist) err-botanist-only)
        (asserts! (<= new-fee u2000) err-invalid-harvest-fee) ;; Max 20%
        (ok (var-set harvest-fee new-fee))))

(define-public (set-seed-bank (new-bank principal))
    (begin
        (asserts! (is-eq tx-sender master-botanist) err-botanist-only)
        (ok (var-set seed-bank new-bank))))

;; Emergency seed withdrawal
(define-public (emergency-seed-withdrawal)
    (begin
        (asserts! (is-eq tx-sender master-botanist) err-botanist-only)
        (let ((bank-balance (stx-get-balance (as-contract tx-sender))))
            (if (> bank-balance u0)
                (match (stx-transfer? bank-balance (as-contract tx-sender) master-botanist)
                    success (ok bank-balance)
                    error (err error))
                (ok u0)))))

;; Set botanical base URI (only botanist, only if conservatory not sealed)
(define-public (set-botanical-base-uri (new-botanical-uri (string-ascii 256)))
    (begin
        (asserts! (is-eq tx-sender master-botanist) err-botanist-only)
        (asserts! (not (var-get conservatory-sealed)) err-conservatory-sealed)
        (ok (var-set botanical-base-uri new-botanical-uri))))

;; Seal conservatory metadata (irreversible)
(define-public (seal-conservatory)
    (begin
        (asserts! (is-eq tx-sender master-botanist) err-botanist-only)
        (ok (var-set conservatory-sealed true))))

;; Update greenhouse capacity (only botanist)
(define-public (set-greenhouse-capacity (new-capacity uint))
    (begin
        (asserts! (is-eq tx-sender master-botanist) err-botanist-only)
        (ok (var-set greenhouse-capacity new-capacity))))

;; Simplified propagation - cultivate multiple specimens to the same cultivator
(define-public (propagate-specimens (recipient principal) (count uint) (base-taxonomy (string-ascii 50)) (habitat (string-ascii 256)) (biome (string-ascii 256)))
    (begin
        (asserts! (is-eq tx-sender master-botanist) err-botanist-only)
        (asserts! (<= count u10) err-propagation-limit-exceeded)
        (asserts! (<= (+ (var-get last-specimen-id) count) (var-get greenhouse-capacity)) err-greenhouse-capacity-exceeded)
        (fold propagation-cultivate-fold (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10) {
            recipient: recipient,
            base-taxonomy: base-taxonomy,
            habitat: habitat,
            biome: biome,
            count: count,
            current: u0,
            success: true
        })
        (ok count)))

(define-private (propagation-cultivate-fold (n uint) (data {recipient: principal, base-taxonomy: (string-ascii 50), habitat: (string-ascii 256), biome: (string-ascii 256), count: uint, current: uint, success: bool}))
    (if (and (get success data) (<= (+ (get current data) u1) (get count data)))
        (let ((specimen-taxonomy (default-to "Specimen" (as-max-len? (concat (get base-taxonomy data) " ") u64))))
            (match (cultivate-specimen (get recipient data) specimen-taxonomy (get habitat data) (get biome data) "")
                success (merge data {current: (+ (get current data) u1)})
                error (merge data {success: false})))
        data))

;; Initialize contract
(begin
    (print "Botanical Specimens NFT contract cultivated successfully in the garden")
    (print {master-botanist: master-botanist, greenhouse-capacity: (var-get greenhouse-capacity)}))