;; title: Oceanix Biodiversity Registry
;; version: 1.0.0
;; summary: Marine life protection and biodiversity tracking system
;; description: A comprehensive smart contract for registering marine species,
;;              tracking protection status, and managing conservation data

;; ========================
;; CONSTANTS
;; ========================

(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_SPECIES_NOT_FOUND (err u101))
(define-constant ERR_SPECIES_ALREADY_EXISTS (err u102))
(define-constant ERR_INVALID_SPECIES_ID (err u103))
(define-constant ERR_INVALID_COORDINATES (err u104))
(define-constant ERR_INVALID_DEPTH (err u105))
(define-constant ERR_RESEARCHER_NOT_FOUND (err u106))
(define-constant ERR_RESEARCHER_ALREADY_EXISTS (err u107))
(define-constant ERR_INVALID_STATUS (err u108))
(define-constant ERR_INVALID_COUNT (err u109))

;; Protection status constants
(define-constant STATUS_LEAST_CONCERN "Least Concern")
(define-constant STATUS_NEAR_THREATENED "Near Threatened")
(define-constant STATUS_VULNERABLE "Vulnerable")
(define-constant STATUS_ENDANGERED "Endangered")
(define-constant STATUS_CRITICALLY_ENDANGERED "Critically Endangered")
(define-constant STATUS_EXTINCT_IN_WILD "Extinct in Wild")
(define-constant STATUS_EXTINCT "Extinct")

;; ========================
;; DATA VARIABLES
;; ========================

(define-data-var species-counter uint u0)
(define-data-var sighting-counter uint u0)
(define-data-var total-researchers uint u0)

;; ========================
;; DATA MAPS
;; ========================

;; Species registry with comprehensive information
(define-map species-registry
  { species-id: uint }
  {
    common-name: (string-ascii 100),
    scientific-name: (string-ascii 100),
    family: (string-ascii 50),
    habitat-type: (string-ascii 50),
    max-depth: uint,
    min-depth: uint,
    registered-by: principal,
    registration-date: uint,
    is-active: bool
  }
)

;; Protection status tracking
(define-map protection-status
  { species-id: uint }
  {
    status: (string-ascii 30),
    updated-by: principal,
    update-date: uint,
    notes: (string-ascii 200)
  }
)

;; Sighting reports with location data
(define-map sighting-reports
  { sighting-id: uint }
  {
    species-id: uint,
    latitude: int,
    longitude: int,
    depth: uint,
    reported-by: principal,
    report-date: uint,
    population-count: uint,
    notes: (string-ascii 300)
  }
)

;; Species sighting counters
(define-map species-sighting-count
  { species-id: uint }
  { count: uint }
)

;; Authorized researchers and organizations
(define-map authorized-researchers
  { researcher: principal }
  {
    name: (string-ascii 100),
    organization: (string-ascii 100),
    added-by: principal,
    date-added: uint,
    is-active: bool
  }
)

;; Species name to ID mapping for quick lookups
(define-map species-name-index
  { scientific-name: (string-ascii 100) }
  { species-id: uint }
)

;; ========================
;; PRIVATE FUNCTIONS
;; ========================

;; Validate protection status
(define-private (is-valid-status (status (string-ascii 30)))
  (or
    (is-eq status STATUS_LEAST_CONCERN)
    (is-eq status STATUS_NEAR_THREATENED)
    (is-eq status STATUS_VULNERABLE)
    (is-eq status STATUS_ENDANGERED)
    (is-eq status STATUS_CRITICALLY_ENDANGERED)
    (is-eq status STATUS_EXTINCT_IN_WILD)
    (is-eq status STATUS_EXTINCT)
  )
)

;; Validate coordinates (simplified range check)
(define-private (is-valid-coordinates (lat int) (lon int))
  (and
    (>= lat -90000000)
    (<= lat 90000000)
    (>= lon -180000000)
    (<= lon 180000000)
  )
)

;; Validate depth values
(define-private (is-valid-depth (min-depth uint) (max-depth uint))
  (and
    (<= min-depth max-depth)
    (<= max-depth u11000) ;; Maximum ocean depth ~11km
  )
)

;; ========================
;; READ-ONLY FUNCTIONS
;; ========================

;; Get species information by ID
(define-read-only (get-species-info (species-id uint))
  (map-get? species-registry { species-id: species-id })
)

;; Get species protection status
(define-read-only (get-protection-status (species-id uint))
  (map-get? protection-status { species-id: species-id })
)

;; Get sighting report by ID
(define-read-only (get-sighting-report (sighting-id uint))
  (map-get? sighting-reports { sighting-id: sighting-id })
)

;; Get species sighting count
(define-read-only (get-sighting-count (species-id uint))
  (default-to u0 (get count (map-get? species-sighting-count { species-id: species-id })))
)

;; Get total number of registered species
(define-read-only (get-total-species)
  (var-get species-counter)
)

;; Get total number of sightings
(define-read-only (get-total-sightings)
  (var-get sighting-counter)
)

;; Check if user is authorized researcher
(define-read-only (is-researcher (user principal))
  (match (map-get? authorized-researchers { researcher: user })
    researcher-info (get is-active researcher-info)
    false
  )
)

;; Get researcher information
(define-read-only (get-researcher-info (researcher principal))
  (map-get? authorized-researchers { researcher: researcher })
)

;; Get total number of researchers
(define-read-only (get-total-researchers)
  (var-get total-researchers)
)

;; Get species ID by scientific name
(define-read-only (get-species-by-name (scientific-name (string-ascii 100)))
  (map-get? species-name-index { scientific-name: scientific-name })
)

;; ========================
;; PUBLIC FUNCTIONS
;; ========================

;; Register a new marine species
(define-public (register-species 
  (common-name (string-ascii 100))
  (scientific-name (string-ascii 100))
  (family (string-ascii 50))
  (habitat-type (string-ascii 50))
  (max-depth uint)
  (min-depth uint)
)
  (let
    (
      (new-species-id (+ (var-get species-counter) u1))
      (caller tx-sender)
    )
    ;; Validate caller is authorized or contract owner
    (asserts! (or (is-eq caller CONTRACT_OWNER) (is-researcher caller)) ERR_UNAUTHORIZED)
    
    ;; Validate depth values
    (asserts! (is-valid-depth min-depth max-depth) ERR_INVALID_DEPTH)
    
    ;; Check species doesn't already exist
    (asserts! (is-none (map-get? species-name-index { scientific-name: scientific-name })) ERR_SPECIES_ALREADY_EXISTS)
    
    ;; Register the species
    (map-set species-registry
      { species-id: new-species-id }
      {
        common-name: common-name,
        scientific-name: scientific-name,
        family: family,
        habitat-type: habitat-type,
        max-depth: max-depth,
        min-depth: min-depth,
        registered-by: caller,
        registration-date: stacks-block-height,
        is-active: true
      }
    )
    
    ;; Add to name index
    (map-set species-name-index
      { scientific-name: scientific-name }
      { species-id: new-species-id }
    )
    
    ;; Initialize sighting counter
    (map-set species-sighting-count
      { species-id: new-species-id }
      { count: u0 }
    )
    
    ;; Set initial protection status as "Least Concern"
    (map-set protection-status
      { species-id: new-species-id }
      {
        status: STATUS_LEAST_CONCERN,
        updated-by: caller,
        update-date: stacks-block-height,
        notes: "Initial registration"
      }
    )
    
    ;; Update counter
    (var-set species-counter new-species-id)
    
    (ok new-species-id)
  )
)

;; Update species protection status
(define-public (update-protection-status 
  (species-id uint) 
  (new-status (string-ascii 30))
  (notes (string-ascii 200))
)
  (let
    (
      (caller tx-sender)
    )
    ;; Validate caller is authorized
    (asserts! (or (is-eq caller CONTRACT_OWNER) (is-researcher caller)) ERR_UNAUTHORIZED)
    
    ;; Validate species exists
    (asserts! (is-some (map-get? species-registry { species-id: species-id })) ERR_SPECIES_NOT_FOUND)
    
    ;; Validate status
    (asserts! (is-valid-status new-status) ERR_INVALID_STATUS)
    
    ;; Update protection status
    (map-set protection-status
      { species-id: species-id }
      {
        status: new-status,
        updated-by: caller,
        update-date: stacks-block-height,
        notes: notes
      }
    )
    
    (ok true)
  )
)

;; Report a marine life sighting
(define-public (report-sighting 
  (species-id uint)
  (latitude int)
  (longitude int)
  (depth uint)
  (population-count uint)
  (notes (string-ascii 300))
)
  (let
    (
      (new-sighting-id (+ (var-get sighting-counter) u1))
      (caller tx-sender)
      (current-count (get-sighting-count species-id))
    )
    ;; Validate caller is authorized
    (asserts! (or (is-eq caller CONTRACT_OWNER) (is-researcher caller)) ERR_UNAUTHORIZED)
    
    ;; Validate species exists
    (asserts! (is-some (map-get? species-registry { species-id: species-id })) ERR_SPECIES_NOT_FOUND)
    
    ;; Validate coordinates
    (asserts! (is-valid-coordinates latitude longitude) ERR_INVALID_COORDINATES)
    
    ;; Validate population count
    (asserts! (> population-count u0) ERR_INVALID_COUNT)
    
    ;; Record the sighting
    (map-set sighting-reports
      { sighting-id: new-sighting-id }
      {
        species-id: species-id,
        latitude: latitude,
        longitude: longitude,
        depth: depth,
        reported-by: caller,
        report-date: stacks-block-height,
        population-count: population-count,
        notes: notes
      }
    )
    
    ;; Update sighting counter for species
    (map-set species-sighting-count
      { species-id: species-id }
      { count: (+ current-count u1) }
    )
    
    ;; Update global sighting counter
    (var-set sighting-counter new-sighting-id)
    
    (ok new-sighting-id)
  )
)

;; Add authorized researcher
(define-public (add-researcher 
  (researcher principal)
  (name (string-ascii 100))
  (organization (string-ascii 100))
)
  (let
    (
      (caller tx-sender)
    )
    ;; Only contract owner can add researchers
    (asserts! (is-eq caller CONTRACT_OWNER) ERR_UNAUTHORIZED)
    
    ;; Check researcher doesn't already exist
    (asserts! (is-none (map-get? authorized-researchers { researcher: researcher })) ERR_RESEARCHER_ALREADY_EXISTS)
    
    ;; Add researcher
    (map-set authorized-researchers
      { researcher: researcher }
      {
        name: name,
        organization: organization,
        added-by: caller,
        date-added: stacks-block-height,
        is-active: true
      }
    )
    
    ;; Update researcher counter
    (var-set total-researchers (+ (var-get total-researchers) u1))
    
    (ok true)
  )
)

;; Remove researcher authorization
(define-public (remove-researcher (researcher principal))
  (let
    (
      (caller tx-sender)
      (researcher-info (unwrap! (map-get? authorized-researchers { researcher: researcher }) ERR_RESEARCHER_NOT_FOUND))
    )
    ;; Only contract owner can remove researchers
    (asserts! (is-eq caller CONTRACT_OWNER) ERR_UNAUTHORIZED)
    
    ;; Deactivate researcher
    (map-set authorized-researchers
      { researcher: researcher }
      (merge researcher-info { is-active: false })
    )
    
    (ok true)
  )
)

;; Deactivate a species (mark as inactive)
(define-public (deactivate-species (species-id uint))
  (let
    (
      (caller tx-sender)
      (species-info (unwrap! (map-get? species-registry { species-id: species-id }) ERR_SPECIES_NOT_FOUND))
    )
    ;; Only contract owner can deactivate species
    (asserts! (is-eq caller CONTRACT_OWNER) ERR_UNAUTHORIZED)
    
    ;; Update species status
    (map-set species-registry
      { species-id: species-id }
      (merge species-info { is-active: false })
    )
    
    (ok true)
  )
)
