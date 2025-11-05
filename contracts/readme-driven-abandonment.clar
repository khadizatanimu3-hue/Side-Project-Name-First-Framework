;; README-Driven Abandonment Contract
;; Auto-generates stunning READMEs for projects that never reach main()

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-unauthorized (err u104))

;; Data Variables
(define-data-var total-projects uint u0)
(define-data-var total-templates uint u0)
(define-data-var total-readmes-generated uint u0)

;; Data Maps
(define-map projects
    { project-id: uint }
    {
        owner: principal,
        name: (string-ascii 100),
        description: (string-utf8 500),
        template-id: uint,
        created-at: uint,
        abandoned-at: (optional uint),
        star-count: uint,
        badge-count: uint
    }
)

(define-map readme-templates
    { template-id: uint }
    {
        creator: principal,
        name: (string-ascii 50),
        content: (string-utf8 2000),
        badge-types: (list 10 (string-ascii 30)),
        feature-sections: (list 15 (string-ascii 50)),
        usage-count: uint
    }
)

(define-map user-projects
    { user: principal }
    { project-ids: (list 50 uint) }
)

(define-map project-badges
    { project-id: uint, badge-index: uint }
    {
        badge-type: (string-ascii 30),
        badge-url: (string-ascii 200),
        added-at: uint
    }
)

(define-map abandonment-stats
    { user: principal }
    {
        total-abandoned: uint,
        total-active: uint,
        average-lifetime: uint,
        enthusiasm-score: uint
    }
)

;; Private Functions
(define-private (is-contract-owner)
    (is-eq tx-sender contract-owner)
)

(define-private (calculate-enthusiasm-score (active uint) (abandoned uint))
    (if (is-eq abandoned u0)
        u100
        (/ (* active u100) (+ active abandoned))
    )
)

;; Read-only Functions
(define-read-only (get-project (project-id uint))
    (map-get? projects { project-id: project-id })
)

(define-read-only (get-template (template-id uint))
    (map-get? readme-templates { template-id: template-id })
)

(define-read-only (get-user-projects (user principal))
    (default-to 
        { project-ids: (list) }
        (map-get? user-projects { user: user })
    )
)

(define-read-only (get-project-badge (project-id uint) (badge-index uint))
    (map-get? project-badges { project-id: project-id, badge-index: badge-index })
)

(define-read-only (get-abandonment-stats (user principal))
    (default-to
        { total-abandoned: u0, total-active: u0, average-lifetime: u0, enthusiasm-score: u100 }
        (map-get? abandonment-stats { user: user })
    )
)

(define-read-only (get-total-projects)
    (var-get total-projects)
)

(define-read-only (get-total-templates)
    (var-get total-templates)
)

(define-read-only (get-total-readmes-generated)
    (var-get total-readmes-generated)
)

;; Public Functions
(define-public (create-readme-template 
    (name (string-ascii 50))
    (content (string-utf8 2000))
    (badge-types (list 10 (string-ascii 30)))
    (feature-sections (list 15 (string-ascii 50)))
)
    (let
        (
            (template-id (+ (var-get total-templates) u1))
        )
        (asserts! (> (len name) u0) err-invalid-input)
        (asserts! (> (len content) u0) err-invalid-input)
        
        (map-set readme-templates
            { template-id: template-id }
            {
                creator: tx-sender,
                name: name,
                content: content,
                badge-types: badge-types,
                feature-sections: feature-sections,
                usage-count: u0
            }
        )
        
        (var-set total-templates template-id)
        (ok template-id)
    )
)

(define-public (register-project
    (name (string-ascii 100))
    (description (string-utf8 500))
    (template-id uint)
)
    (let
        (
            (project-id (+ (var-get total-projects) u1))
            (current-user-projects (get project-ids (get-user-projects tx-sender)))
        )
        (asserts! (> (len name) u0) err-invalid-input)
        (asserts! (is-some (get-template template-id)) err-not-found)
        
        (map-set projects
            { project-id: project-id }
            {
                owner: tx-sender,
                name: name,
                description: description,
                template-id: template-id,
                created-at: stacks-block-height,
                abandoned-at: none,
                star-count: u0,
                badge-count: u0
            }
        )
        
        (map-set user-projects
            { user: tx-sender }
            { project-ids: (unwrap-panic (as-max-len? (append current-user-projects project-id) u50)) }
        )
        
        (var-set total-projects project-id)
        (var-set total-readmes-generated (+ (var-get total-readmes-generated) u1))
        
        (ok project-id)
    )
)

(define-public (add-badge-to-project
    (project-id uint)
    (badge-type (string-ascii 30))
    (badge-url (string-ascii 200))
)
    (let
        (
            (project (unwrap! (get-project project-id) err-not-found))
            (current-badge-count (get badge-count project))
        )
        (asserts! (is-eq (get owner project) tx-sender) err-unauthorized)
        
        (map-set project-badges
            { project-id: project-id, badge-index: current-badge-count }
            {
                badge-type: badge-type,
                badge-url: badge-url,
                added-at: stacks-block-height
            }
        )
        
        (map-set projects
            { project-id: project-id }
            (merge project { badge-count: (+ current-badge-count u1) })
        )
        
        (ok true)
    )
)

(define-public (abandon-project (project-id uint))
    (let
        (
            (project (unwrap! (get-project project-id) err-not-found))
            (user-stats (get-abandonment-stats tx-sender))
            (new-abandoned (+ (get total-abandoned user-stats) u1))
            (new-active (if (> (get total-active user-stats) u0) (- (get total-active user-stats) u1) u0))
        )
        (asserts! (is-eq (get owner project) tx-sender) err-unauthorized)
        (asserts! (is-none (get abandoned-at project)) err-already-exists)
        
        (map-set projects
            { project-id: project-id }
            (merge project { abandoned-at: (some stacks-block-height) })
        )
        
        (map-set abandonment-stats
            { user: tx-sender }
            {
                total-abandoned: new-abandoned,
                total-active: new-active,
                average-lifetime: (/ (- stacks-block-height (get created-at project)) u1),
                enthusiasm-score: (calculate-enthusiasm-score new-active new-abandoned)
            }
        )
        
        (ok true)
    )
)

(define-public (increment-star-count (project-id uint))
    (let
        (
            (project (unwrap! (get-project project-id) err-not-found))
        )
        (map-set projects
            { project-id: project-id }
            (merge project { star-count: (+ (get star-count project) u1) })
        )
        (ok true)
    )
)

(define-public (update-template-usage (template-id uint))
    (let
        (
            (template (unwrap! (get-template template-id) err-not-found))
        )
        (asserts! (is-contract-owner) err-owner-only)
        
        (map-set readme-templates
            { template-id: template-id }
            (merge template { usage-count: (+ (get usage-count template) u1) })
        )
        (ok true)
    )
)

