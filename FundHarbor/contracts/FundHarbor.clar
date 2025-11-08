;; FundHarbor - A Safe Haven for Digital Assets Smart Contract
;; This contract manages user harbors for secure asset management

;; Constants
(define-constant harbor-captain tx-sender)
(define-constant err-captain-only (err u100))
(define-constant err-insufficient-cargo (err u101))
(define-constant err-invalid-payload (err u102))
(define-constant err-harbor-unavailable (err u103))
(define-constant err-voyage-failed (err u104))
(define-constant err-harbor-occupied (err u105))
(define-constant err-restricted (err u106))

;; Data Variables
(define-data-var registered-harbors uint u0)
(define-data-var aggregate-docked uint u0)
(define-data-var harbor-operations-halted bool false)

;; Data Maps
(define-map harbors 
    principal 
    {
        cargo: uint,
        total-docked: uint,
        total-sailed: uint,
        commissioned-at: uint,
        last-voyage: uint
    }
)

(define-map harbor-registry
    principal
    {
        designation: (string-ascii 50),
        charter: (string-ascii 200)
    }
)

;; Read-only functions
(define-read-only (inspect-harbor (navigator principal))
    (map-get? harbors navigator)
)

(define-read-only (check-harbor-cargo (navigator principal))
    (match (map-get? harbors navigator)
        harbor (ok (get cargo harbor))
        (err err-harbor-unavailable)
    )
)

(define-read-only (view-harbor-registry (navigator principal))
    (map-get? harbor-registry navigator)
)

(define-read-only (count-registered-harbors)
    (ok (var-get registered-harbors))
)

(define-read-only (total-aggregate-docked)
    (ok (var-get aggregate-docked))
)

(define-read-only (check-operations-status)
    (ok (var-get harbor-operations-halted))
)

(define-read-only (identify-harbor-captain)
    (ok harbor-captain)
)

;; Private functions
(define-private (harbor-commissioned (navigator principal))
    (is-some (map-get? harbors navigator))
)

;; Public functions
(define-public (commission-harbor (designation (string-ascii 50)) (charter (string-ascii 200)))
    (let
        (
            (commissioner tx-sender)
            (current-wave stacks-block-height)
        )
        (asserts! (not (var-get harbor-operations-halted)) err-restricted)
        (asserts! (not (harbor-commissioned commissioner)) err-harbor-occupied)
        
        (map-set harbors commissioner {
            cargo: u0,
            total-docked: u0,
            total-sailed: u0,
            commissioned-at: current-wave,
            last-voyage: current-wave
        })
        
        (map-set harbor-registry commissioner {
            designation: designation,
            charter: charter
        })
        
        (var-set registered-harbors (+ (var-get registered-harbors) u1))
        (ok true)
    )
)

(define-public (dock-cargo (payload uint))
    (let
        (
            (dockworker tx-sender)
            (current-wave stacks-block-height)
            (harbor-manifest (unwrap! (map-get? harbors dockworker) err-harbor-unavailable))
        )
        (asserts! (not (var-get harbor-operations-halted)) err-restricted)
        (asserts! (> payload u0) err-invalid-payload)
        
        ;; Transfer STX from dockworker to contract
        (try! (stx-transfer? payload dockworker (as-contract tx-sender)))
        
        ;; Update harbor manifest
        (map-set harbors dockworker {
            cargo: (+ (get cargo harbor-manifest) payload),
            total-docked: (+ (get total-docked harbor-manifest) payload),
            total-sailed: (get total-sailed harbor-manifest),
            commissioned-at: (get commissioned-at harbor-manifest),
            last-voyage: current-wave
        })
        
        (var-set aggregate-docked (+ (var-get aggregate-docked) payload))
        (ok payload)
    )
)

(define-public (sail-cargo (payload uint))
    (let
        (
            (sailor tx-sender)
            (current-wave stacks-block-height)
            (harbor-manifest (unwrap! (map-get? harbors sailor) err-harbor-unavailable))
            (available-cargo (get cargo harbor-manifest))
        )
        (asserts! (not (var-get harbor-operations-halted)) err-restricted)
        (asserts! (> payload u0) err-invalid-payload)
        (asserts! (>= available-cargo payload) err-insufficient-cargo)
        
        ;; Transfer STX from contract to sailor
        (try! (as-contract (stx-transfer? payload tx-sender sailor)))
        
        ;; Update harbor manifest
        (map-set harbors sailor {
            cargo: (- available-cargo payload),
            total-docked: (get total-docked harbor-manifest),
            total-sailed: (+ (get total-sailed harbor-manifest) payload),
            commissioned-at: (get commissioned-at harbor-manifest),
            last-voyage: current-wave
        })
        
        (ok payload)
    )
)

(define-public (revise-harbor-registry (designation (string-ascii 50)) (charter (string-ascii 200)))
    (let
        (
            (reviser tx-sender)
        )
        (asserts! (harbor-commissioned reviser) err-harbor-unavailable)
        
        (map-set harbor-registry reviser {
            designation: designation,
            charter: charter
        })
        
        (ok true)
    )
)

;; Admin functions
(define-public (toggle-harbor-operations)
    (begin
        (asserts! (is-eq tx-sender harbor-captain) err-captain-only)
        (var-set harbor-operations-halted (not (var-get harbor-operations-halted)))
        (ok (var-get harbor-operations-halted))
    )
)

(define-public (captain-directive (payload uint) (port principal))
    (begin
        (asserts! (is-eq tx-sender harbor-captain) err-captain-only)
        (asserts! (> payload u0) err-invalid-payload)
        (try! (as-contract (stx-transfer? payload tx-sender port)))
        (ok payload)
    )
)