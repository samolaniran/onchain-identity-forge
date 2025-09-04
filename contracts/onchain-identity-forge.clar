;; onchain-identity-forge

;; ====================================
;; System Authority & Error Management
;; ====================================

;; Master controller wallet for system operations
(define-constant QUANTUM-OVERSEER tx-sender)

;; Error response mappings for system failures
(define-constant ERR-ACCESS-FORBIDDEN (err u500))
(define-constant ERR-ENTITY-MISSING (err u501))
(define-constant ERR-DUPLICATE-ENTRY (err u502))
(define-constant ERR-MALFORMED-DATA (err u503))
(define-constant ERR-RESTRICTED-OPERATION (err u504))

;; ====================================
;; Core Data Infrastructure
;; ====================================

;; Global counter maintaining total registered entities
(define-data-var total-registered-entities uint u0)

;; Primary repository for cryptographic persona storage
(define-map quantum-persona-registry
  { entity-id: uint }
  {
    display-handle: (string-ascii 50),
    owner-principal: principal,
    genesis-block: uint,
    description-text: (string-ascii 160),
    category-tags: (list 5 (string-ascii 30))
  }
)

;; Behavioral analytics storage for entity interactions
(define-map entity-interaction-logs
  { entity-id: uint }
  {
    last-interaction-block: uint,
    total-interactions: uint,
    recent-action-type: (string-ascii 50)
  }
)

;; Access control matrix for privacy management
(define-map persona-access-grants
  { entity-id: uint, requesting-principal: principal }
  { access-authorized: bool }
)

;; ====================================
;; Validation & Security Functions
;; ====================================

;; Verifies existence of entity within registry
(define-private (entity-exists-in-registry? (entity-id uint))
  (is-some (map-get? quantum-persona-registry { entity-id: entity-id }))
)

;; Validates individual category tag format and constraints
(define-private (is-category-tag-valid? (tag (string-ascii 30)))
  (and
    (> (len tag) u0)
    (< (len tag) u31)
  )
)

;; Comprehensive validation for complete category tag collection
(define-private (validate-complete-tag-set (tag-collection (list 5 (string-ascii 30))))
  (and
    (> (len tag-collection) u0)
    (<= (len tag-collection) u5)
    (is-eq (len (filter is-category-tag-valid? tag-collection)) (len tag-collection))
  )
)

;; Security check confirming caller owns specified entity
(define-private (confirm-entity-ownership (entity-id uint) (caller-principal principal))
  (match (map-get? quantum-persona-registry { entity-id: entity-id })
    entity-record (is-eq (get owner-principal entity-record) caller-principal)
    false
  )
)

;; Enhanced validation combining multiple security checks
(define-private (execute-comprehensive-validation (entity-id uint))
  (and
    (entity-exists-in-registry? entity-id)
    (< entity-id (+ (var-get total-registered-entities) u1))
  )
)

;; ====================================
;; Primary Registration Functions
;; ====================================

;; Initialize new quantum persona with complete metadata
(define-public (register-quantum-persona
    (display-handle (string-ascii 50)) 
    (description-text (string-ascii 160)) 
    (category-tags (list 5 (string-ascii 30))))
  (let
    (
      (next-entity-id (+ (var-get total-registered-entities) u1))
    )
    ;; Input parameter validation sequence
    (asserts! (and (> (len display-handle) u0) (< (len display-handle) u51)) ERR-MALFORMED-DATA)
    (asserts! (and (> (len description-text) u0) (< (len description-text) u161)) ERR-MALFORMED-DATA)
    (asserts! (validate-complete-tag-set category-tags) ERR-MALFORMED-DATA)

    ;; Create new entity record in quantum registry
    (map-insert quantum-persona-registry
      { entity-id: next-entity-id }
      {
        display-handle: display-handle,
        owner-principal: tx-sender,
        genesis-block: block-height,
        description-text: description-text,
        category-tags: category-tags
      }
    )

    ;; Initialize access permissions for entity owner
    (map-insert persona-access-grants
      { entity-id: next-entity-id, requesting-principal: tx-sender }
      { access-authorized: true }
    )

    ;; Increment global entity counter
    (var-set total-registered-entities next-entity-id)
    (ok next-entity-id)
  )
)

;; Alternative registration pathway for quantum personas
(define-public (initialize-digital-identity 
    (display-handle (string-ascii 50)) 
    (description-text (string-ascii 160)) 
    (category-tags (list 5 (string-ascii 30))))
  (let
    (
      (assigned-id (+ (var-get total-registered-entities) u1))
    )
    ;; Validate all input parameters before processing
    (asserts! (and (> (len display-handle) u0) (< (len display-handle) u51)) ERR-MALFORMED-DATA)
    (asserts! (and (> (len description-text) u0) (< (len description-text) u161)) ERR-MALFORMED-DATA)
    (asserts! (validate-complete-tag-set category-tags) ERR-MALFORMED-DATA)

    ;; Insert new persona into quantum registry
    (map-insert quantum-persona-registry
      { entity-id: assigned-id }
      {
        display-handle: display-handle,
        owner-principal: tx-sender,
        genesis-block: block-height,
        description-text: description-text,
        category-tags: category-tags
      }
    )

    ;; Grant initial access permissions
    (map-insert persona-access-grants
      { entity-id: assigned-id, requesting-principal: tx-sender }
      { access-authorized: true }
    )

    ;; Update system-wide entity counter
    (var-set total-registered-entities assigned-id)
    (ok assigned-id)
  )
)

;; ====================================
;; Entity Modification Operations
;; ====================================

;; Update display handle for existing quantum persona
(define-public (modify-display-identifier (entity-id uint) (updated-handle (string-ascii 50)))
  (let
    (
      (entity-record (unwrap! (map-get? quantum-persona-registry { entity-id: entity-id }) ERR-ENTITY-MISSING))
    )
    ;; Authorization and existence verification
    (asserts! (entity-exists-in-registry? entity-id) ERR-ENTITY-MISSING)
    (asserts! (is-eq (get owner-principal entity-record) tx-sender) ERR-RESTRICTED-OPERATION)

    ;; Execute display handle modification
    (map-set quantum-persona-registry
      { entity-id: entity-id }
      (merge entity-record { display-handle: updated-handle })
    )
    (ok true)
  )
)

;; Comprehensive persona data update operation
(define-public (execute-complete-persona-update (entity-id uint) (new-handle (string-ascii 50)) 
                                      (new-description (string-ascii 160)) (new-tags (list 5 (string-ascii 30))))
  (let
    (
      (entity-record (unwrap! (map-get? quantum-persona-registry { entity-id: entity-id }) ERR-ENTITY-MISSING))
    )
    ;; Multi-layered validation for update operation
    (asserts! (entity-exists-in-registry? entity-id) ERR-ENTITY-MISSING)
    (asserts! (is-eq (get owner-principal entity-record) tx-sender) ERR-RESTRICTED-OPERATION)
    (asserts! (> (len new-handle) u0) ERR-MALFORMED-DATA)
    (asserts! (< (len new-handle) u51) ERR-MALFORMED-DATA)
    (asserts! (validate-complete-tag-set new-tags) ERR-MALFORMED-DATA)

    ;; Execute comprehensive update across all fields
    (map-set quantum-persona-registry
      { entity-id: entity-id }
      (merge entity-record { 
        display-handle: new-handle, 
        description-text: new-description, 
        category-tags: new-tags 
      })
    )
    (ok true)
  )
)

;; Targeted category tag modification function
(define-public (update-persona-categories (entity-id uint) (revised-tags (list 5 (string-ascii 30))))
  (let
    (
      (entity-record (unwrap! (map-get? quantum-persona-registry { entity-id: entity-id }) ERR-ENTITY-MISSING))
    )
    ;; Security validation and data integrity checks
    (asserts! (entity-exists-in-registry? entity-id) ERR-ENTITY-MISSING)
    (asserts! (is-eq (get owner-principal entity-record) tx-sender) ERR-RESTRICTED-OPERATION)
    (asserts! (validate-complete-tag-set revised-tags) ERR-MALFORMED-DATA)

    ;; Apply category tag updates to persona record
    (map-set quantum-persona-registry
      { entity-id: entity-id }
      (merge entity-record { category-tags: revised-tags })
    )
    (ok true)
  )
)

;; ====================================
;; Advanced System Operations
;; ====================================

;; Streamlined category update with minimal validation overhead
(define-public (swift-category-modification (entity-id uint) (updated-categories (list 5 (string-ascii 30))))
  (begin
    (asserts! (entity-exists-in-registry? entity-id) ERR-ENTITY-MISSING)
    (asserts! (validate-complete-tag-set updated-categories) ERR-MALFORMED-DATA)
    (map-set quantum-persona-registry
      { entity-id: entity-id }
      (merge (unwrap! (map-get? quantum-persona-registry { entity-id: entity-id }) ERR-ENTITY-MISSING) 
             { category-tags: updated-categories })
    )
    (ok "Category tags have been successfully modified")
  )
)

;; Principal-based access verification for quantum personas
(define-public (verify-persona-ownership (entity-id uint) (candidate-principal principal))
  (let
    (
      (entity-record (unwrap! (map-get? quantum-persona-registry { entity-id: entity-id }) ERR-ENTITY-MISSING))
    )
    (ok (is-eq candidate-principal (get owner-principal entity-record)))
  )
)

;; Access control validation for restricted persona operations
(define-public (validate-persona-access (entity-id uint) (accessor-principal principal))
  (let
    (
      (entity-record (unwrap! (map-get? quantum-persona-registry { entity-id: entity-id }) ERR-ENTITY-MISSING))
    )
    ;; Verify accessor has legitimate access rights
    (asserts! (is-eq (get owner-principal entity-record) accessor-principal) ERR-RESTRICTED-OPERATION)
    (ok true)
  )
)

;; ====================================
;; Interaction Tracking System
;; ====================================

;; Record basic interaction event for analytics
(define-public (log-persona-interaction (entity-id uint))
  (let
    (
      (current-interaction-data (default-to 
        { last-interaction-block: u0, total-interactions: u0, recent-action-type: "None" }
        (map-get? entity-interaction-logs { entity-id: entity-id })))
    )
    (asserts! (entity-exists-in-registry? entity-id) ERR-ENTITY-MISSING)
    (map-set entity-interaction-logs
      { entity-id: entity-id }
      {
        last-interaction-block: block-height,
        total-interactions: (+ (get total-interactions current-interaction-data) u1),
        recent-action-type: "interaction"
      }
    )
    (ok true)
  )
)

;; Advanced interaction logging with categorization
(define-public (record-categorized-interaction (entity-id uint) (interaction-category (string-ascii 30)))
  (let
    (
      (existing-interaction-data (default-to 
        { last-interaction-block: u0, total-interactions: u0, recent-action-type: "None" }
        (map-get? entity-interaction-logs { entity-id: entity-id })))
    )
    (asserts! (entity-exists-in-registry? entity-id) ERR-ENTITY-MISSING)
    (asserts! (> (len interaction-category) u0) ERR-MALFORMED-DATA)

    ;; Update interaction logs with enhanced categorization
    (map-set entity-interaction-logs
      { entity-id: entity-id }
      {
        last-interaction-block: block-height,
        total-interactions: (+ (get total-interactions existing-interaction-data) u1),
        recent-action-type: interaction-category
      }
    )
    (ok true)
  )
)

;; Session-based interaction tracking for user engagement
(define-public (track-persona-session (entity-id uint))
  (let
    (
      (session-metrics (default-to 
        { last-interaction-block: u0, total-interactions: u0, recent-action-type: "None" }
        (map-get? entity-interaction-logs { entity-id: entity-id })))
    )
    (asserts! (entity-exists-in-registry? entity-id) ERR-ENTITY-MISSING)
    (map-set entity-interaction-logs
      { entity-id: entity-id }
      {
        last-interaction-block: block-height,
        total-interactions: (+ (get total-interactions session-metrics) u1),
        recent-action-type: "session"
      }
    )
    (ok true)
  )
)

