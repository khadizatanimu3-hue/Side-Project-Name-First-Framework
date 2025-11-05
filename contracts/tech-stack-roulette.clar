;; Tech Stack Roulette Contract
;; Randomly selects six incompatible libraries to keep things exciting

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-invalid-input (err u203))
(define-constant err-insufficient-libraries (err u204))
(define-constant max-selection-size u6)

;; Data Variables
(define-data-var total-libraries uint u0)
(define-data-var total-selections uint u0)
(define-data-var total-conflicts-detected uint u0)

;; Data Maps
(define-map libraries
    { library-id: uint }
    {
        name: (string-ascii 100),
        category: (string-ascii 50),
        version: (string-ascii 30),
        maintainer: principal,
        popularity-score: uint,
        incompatibility-count: uint,
        added-at: uint
    }
)

(define-map library-categories
    { category: (string-ascii 50) }
    { library-ids: (list 100 uint) }
)

(define-map incompatible-pairs
    { library-id-1: uint, library-id-2: uint }
    {
        conflict-type: (string-ascii 50),
        severity: uint,
        reported-by: principal,
        reported-at: uint
    }
)

(define-map tech-stack-selections
    { selection-id: uint }
    {
        user: principal,
        library-ids: (list 6 uint),
        created-at: uint,
        conflict-score: uint,
        enthusiasm-rating: uint
    }
)

(define-map user-selections
    { user: principal }
    { selection-ids: (list 50 uint) }
)

(define-map user-stats
    { user: principal }
    {
        total-selections: uint,
        total-conflicts: uint,
        average-enthusiasm: uint,
        favorite-category: (optional (string-ascii 50))
    }
)

;; Private Functions
(define-private (is-contract-owner)
    (is-eq tx-sender contract-owner)
)

(define-private (generate-pseudo-random (seed uint) (max uint))
    (if (> max u0)
        (mod (+ seed stacks-block-height) max)
        u0
    )
)

(define-private (calculate-conflict-score (lib-ids (list 6 uint)))
    (fold + (map get-library-incompatibility-count lib-ids) u0)
)

(define-private (get-library-incompatibility-count (lib-id uint))
    (default-to u0
        (get incompatibility-count (map-get? libraries { library-id: lib-id }))
    )
)

;; Read-only Functions
(define-read-only (get-library (library-id uint))
    (map-get? libraries { library-id: library-id })
)

(define-read-only (get-category-libraries (category (string-ascii 50)))
    (default-to
        { library-ids: (list) }
        (map-get? library-categories { category: category })
    )
)

(define-read-only (get-incompatibility (lib-id-1 uint) (lib-id-2 uint))
    (map-get? incompatible-pairs { library-id-1: lib-id-1, library-id-2: lib-id-2 })
)

(define-read-only (get-selection (selection-id uint))
    (map-get? tech-stack-selections { selection-id: selection-id })
)

(define-read-only (get-user-selections (user principal))
    (default-to
        { selection-ids: (list) }
        (map-get? user-selections { user: user })
    )
)

(define-read-only (get-user-stats (user principal))
    (default-to
        { total-selections: u0, total-conflicts: u0, average-enthusiasm: u50, favorite-category: none }
        (map-get? user-stats { user: user })
    )
)

(define-read-only (get-total-libraries)
    (var-get total-libraries)
)

(define-read-only (get-total-selections)
    (var-get total-selections)
)

(define-read-only (get-total-conflicts)
    (var-get total-conflicts-detected)
)

;; Public Functions
(define-public (add-library
    (name (string-ascii 100))
    (category (string-ascii 50))
    (version (string-ascii 30))
    (popularity-score uint)
)
    (let
        (
            (library-id (+ (var-get total-libraries) u1))
            (current-category-libs (get library-ids (get-category-libraries category)))
        )
        (asserts! (> (len name) u0) err-invalid-input)
        (asserts! (> (len category) u0) err-invalid-input)
        
        (map-set libraries
            { library-id: library-id }
            {
                name: name,
                category: category,
                version: version,
                maintainer: tx-sender,
                popularity-score: popularity-score,
                incompatibility-count: u0,
                added-at: stacks-block-height
            }
        )
        
        (map-set library-categories
            { category: category }
            { library-ids: (unwrap-panic (as-max-len? (append current-category-libs library-id) u100)) }
        )
        
        (var-set total-libraries library-id)
        (ok library-id)
    )
)

(define-public (report-incompatibility
    (lib-id-1 uint)
    (lib-id-2 uint)
    (conflict-type (string-ascii 50))
    (severity uint)
)
    (let
        (
            (lib-1 (unwrap! (get-library lib-id-1) err-not-found))
            (lib-2 (unwrap! (get-library lib-id-2) err-not-found))
        )
        (asserts! (not (is-eq lib-id-1 lib-id-2)) err-invalid-input)
        (asserts! (<= severity u10) err-invalid-input)
        
        (map-set incompatible-pairs
            { library-id-1: lib-id-1, library-id-2: lib-id-2 }
            {
                conflict-type: conflict-type,
                severity: severity,
                reported-by: tx-sender,
                reported-at: stacks-block-height
            }
        )
        
        (map-set libraries
            { library-id: lib-id-1 }
            (merge lib-1 { incompatibility-count: (+ (get incompatibility-count lib-1) u1) })
        )
        
        (map-set libraries
            { library-id: lib-id-2 }
            (merge lib-2 { incompatibility-count: (+ (get incompatibility-count lib-2) u1) })
        )
        
        (var-set total-conflicts-detected (+ (var-get total-conflicts-detected) u1))
        (ok true)
    )
)

(define-public (create-random-selection (enthusiasm-rating uint))
    (let
        (
            (selection-id (+ (var-get total-selections) u1))
            (total-libs (var-get total-libraries))
            (current-user-selections (get selection-ids (get-user-selections tx-sender)))
            (lib-1 (+ (generate-pseudo-random selection-id total-libs) u1))
            (lib-2 (+ (generate-pseudo-random (+ selection-id u1) total-libs) u1))
            (lib-3 (+ (generate-pseudo-random (+ selection-id u2) total-libs) u1))
            (lib-4 (+ (generate-pseudo-random (+ selection-id u3) total-libs) u1))
            (lib-5 (+ (generate-pseudo-random (+ selection-id u4) total-libs) u1))
            (lib-6 (+ (generate-pseudo-random (+ selection-id u5) total-libs) u1))
            (selected-libs (list lib-1 lib-2 lib-3 lib-4 lib-5 lib-6))
            (conflict-score (calculate-conflict-score selected-libs))
        )
        (asserts! (>= total-libs max-selection-size) err-insufficient-libraries)
        (asserts! (<= enthusiasm-rating u100) err-invalid-input)
        
        (map-set tech-stack-selections
            { selection-id: selection-id }
            {
                user: tx-sender,
                library-ids: selected-libs,
                created-at: stacks-block-height,
                conflict-score: conflict-score,
                enthusiasm-rating: enthusiasm-rating
            }
        )
        
        (map-set user-selections
            { user: tx-sender }
            { selection-ids: (unwrap-panic (as-max-len? (append current-user-selections selection-id) u50)) }
        )
        
        (var-set total-selections selection-id)
        (ok selection-id)
    )
)

(define-public (update-library-popularity (library-id uint) (new-score uint))
    (let
        (
            (library (unwrap! (get-library library-id) err-not-found))
        )
        (asserts! (is-eq (get maintainer library) tx-sender) err-owner-only)
        (asserts! (<= new-score u100) err-invalid-input)
        
        (map-set libraries
            { library-id: library-id }
            (merge library { popularity-score: new-score })
        )
        (ok true)
    )
)

(define-public (update-user-stats
    (selections uint)
    (conflicts uint)
    (enthusiasm uint)
    (favorite-category (optional (string-ascii 50)))
)
    (begin
        (asserts! (<= enthusiasm u100) err-invalid-input)
        
        (map-set user-stats
            { user: tx-sender }
            {
                total-selections: selections,
                total-conflicts: conflicts,
                average-enthusiasm: enthusiasm,
                favorite-category: favorite-category
            }
        )
        (ok true)
    )
)

