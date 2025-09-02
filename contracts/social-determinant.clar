;; Social Determinant Intervention and Support Contract
;; Manages social factors affecting health, community partnerships, and policy development
;; Enables coordinated interventions addressing social determinants of health

;; ============================================
;; CONSTANTS
;; ============================================

(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u200))
(define-constant ERR_NOT_FOUND (err u201))
(define-constant ERR_INVALID_INPUT (err u202))
(define-constant ERR_ALREADY_EXISTS (err u203))
(define-constant ERR_INTERVENTION_CLOSED (err u204))
(define-constant ERR_PARTNERSHIP_INACTIVE (err u205))
(define-constant ERR_POLICY_LOCKED (err u206))
(define-constant ERR_INSUFFICIENT_FUNDING (err u207))

;; Intervention status constants
(define-constant STATUS_PLANNING u1)
(define-constant STATUS_ACTIVE u2)
(define-constant STATUS_COMPLETED u3)
(define-constant STATUS_SUSPENDED u4)

;; Social determinant categories
(define-constant DETERMINANT_HOUSING u1)
(define-constant DETERMINANT_EDUCATION u2)
(define-constant DETERMINANT_EMPLOYMENT u3)
(define-constant DETERMINANT_FOOD_SECURITY u4)
(define-constant DETERMINANT_TRANSPORTATION u5)
(define-constant DETERMINANT_SOCIAL_SUPPORT u6)
(define-constant DETERMINANT_HEALTHCARE_ACCESS u7)

;; Partnership types
(define-constant PARTNERSHIP_NONPROFIT u1)
(define-constant PARTNERSHIP_GOVERNMENT u2)
(define-constant PARTNERSHIP_PRIVATE u3)
(define-constant PARTNERSHIP_ACADEMIC u4)
(define-constant PARTNERSHIP_COMMUNITY u5)

;; Policy development stages
(define-constant POLICY_DRAFT u1)
(define-constant POLICY_REVIEW u2)
(define-constant POLICY_APPROVED u3)
(define-constant POLICY_IMPLEMENTED u4)
(define-constant POLICY_EVALUATED u5)

;; ============================================
;; DATA MAPS AND VARIABLES
;; ============================================

;; Social determinant interventions
(define-map interventions
  { intervention-id: uint }
  {
    coordinator: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    determinant-category: uint,
    target-population: uint,
    funding-required: uint,
    funding-secured: uint,
    start-date: uint,
    end-date: uint,
    status: uint,
    beneficiaries-enrolled: uint,
    beneficiaries-served: uint,
    impact-score: uint,
    created-at: uint
  }
)

;; Community partnerships
(define-map community-partnerships
  { partnership-id: uint }
  {
    lead-organization: principal,
    partner-name: (string-ascii 100),
    partnership-type: uint,
    focus-areas: (string-ascii 200),
    start-date: uint,
    end-date: uint,
    contribution-amount: uint,
    services-provided: (string-ascii 300),
    performance-rating: uint,
    active: bool,
    interventions-supported: uint
  }
)

;; Partnership contributions tracking
(define-map partnership-contributions
  { partnership-id: uint, contribution-date: uint }
  {
    contribution-type: (string-ascii 50),
    value: uint,
    description: (string-ascii 200),
    verified: bool,
    impact-measurement: uint
  }
)

;; Policy development tracking
(define-map policy-initiatives
  { policy-id: uint }
  {
    sponsor: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    target-determinants: uint,
    development-stage: uint,
    stakeholder-support: uint,
    evidence-base: (string-ascii 200),
    implementation-timeline: uint,
    budget-estimate: uint,
    community-feedback-score: uint,
    approved: bool,
    created-at: uint
  }
)

;; Stakeholder engagement tracking
(define-map stakeholder-engagement
  { policy-id: uint, stakeholder: principal }
  {
    engagement-date: uint,
    support-level: uint,
    feedback-provided: (string-ascii 300),
    concerns-raised: (string-ascii 300),
    influence-level: uint
  }
)

;; Intervention beneficiaries
(define-map intervention-beneficiaries
  { intervention-id: uint, beneficiary: principal }
  {
    enrollment-date: uint,
    services-received: (string-ascii 200),
    progress-metrics: uint,
    satisfaction-score: uint,
    outcomes-achieved: uint,
    follow-up-required: bool
  }
)

;; Policy impact assessments
(define-map policy-impact-assessments
  { policy-id: uint, assessor: principal }
  {
    assessment-date: uint,
    effectiveness-rating: uint,
    community-benefit: uint,
    unintended-consequences: (string-ascii 200),
    recommendations: (string-ascii 300),
    approved: bool
  }
)

;; Advocacy campaigns
(define-map advocacy-campaigns
  { campaign-id: uint }
  {
    organizer: principal,
    campaign-name: (string-ascii 100),
    target-policies: (string-ascii 200),
    target-determinants: uint,
    start-date: uint,
    end-date: uint,
    supporters-count: uint,
    funding-goal: uint,
    funding-raised: uint,
    milestones-achieved: uint,
    impact-score: uint
  }
)

;; Counters
(define-data-var intervention-counter uint u0)
(define-data-var partnership-counter uint u0)
(define-data-var policy-counter uint u0)
(define-data-var campaign-counter uint u0)
(define-data-var authorized-partners uint u0)

;; Authorized partners registry
(define-map partner-registry
  { partner: principal }
  {
    authorized: bool,
    organization-name: (string-ascii 100),
    partner-type: uint,
    authorization-date: uint,
    interventions-managed: uint,
    reputation-score: uint
  }
)

;; ============================================
;; PRIVATE FUNCTIONS
;; ============================================

(define-private (is-authorized-partner (partner principal))
  (default-to false (get authorized (map-get? partner-registry { partner: partner })))
)

(define-private (validate-determinant-category (category uint))
  (or 
    (is-eq category DETERMINANT_HOUSING)
    (is-eq category DETERMINANT_EDUCATION)
    (is-eq category DETERMINANT_EMPLOYMENT)
    (is-eq category DETERMINANT_FOOD_SECURITY)
    (is-eq category DETERMINANT_TRANSPORTATION)
    (is-eq category DETERMINANT_SOCIAL_SUPPORT)
    (is-eq category DETERMINANT_HEALTHCARE_ACCESS)
  )
)

(define-private (validate-partnership-type (partnership-type uint))
  (or 
    (is-eq partnership-type PARTNERSHIP_NONPROFIT)
    (is-eq partnership-type PARTNERSHIP_GOVERNMENT)
    (is-eq partnership-type PARTNERSHIP_PRIVATE)
    (is-eq partnership-type PARTNERSHIP_ACADEMIC)
    (is-eq partnership-type PARTNERSHIP_COMMUNITY)
  )
)

(define-private (validate-policy-stage (stage uint))
  (or 
    (is-eq stage POLICY_DRAFT)
    (is-eq stage POLICY_REVIEW)
    (is-eq stage POLICY_APPROVED)
    (is-eq stage POLICY_IMPLEMENTED)
    (is-eq stage POLICY_EVALUATED)
  )
)

(define-private (calculate-impact-score (beneficiaries-served uint) (target-population uint) (effectiveness uint))
  (if (and (> target-population u0) (> effectiveness u0))
    (/ (* (* beneficiaries-served u100) effectiveness) (* target-population u100))
    u0
  )
)

(define-private (is-intervention-active (intervention-id uint))
  (match (map-get? interventions { intervention-id: intervention-id })
    intervention (and 
      (is-eq (get status intervention) STATUS_ACTIVE)
      (<= (get start-date intervention) block-height)
      (>= (get end-date intervention) block-height)
    )
    false
  )
)

;; ============================================
;; PUBLIC FUNCTIONS
;; ============================================

;; Partner management
(define-public (authorize-partner 
  (partner principal) 
  (organization-name (string-ascii 100))
  (partner-type uint)
)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (not (is-authorized-partner partner)) ERR_ALREADY_EXISTS)
    (asserts! (validate-partnership-type partner-type) ERR_INVALID_INPUT)
    
    (map-set partner-registry
      { partner: partner }
      {
        authorized: true,
        organization-name: organization-name,
        partner-type: partner-type,
        authorization-date: block-height,
        interventions-managed: u0,
        reputation-score: u50
      }
    )
    (var-set authorized-partners (+ (var-get authorized-partners) u1))
    (ok true)
  )
)

;; Create social determinant intervention
(define-public (create-intervention
  (title (string-ascii 100))
  (description (string-ascii 500))
  (determinant-category uint)
  (target-population uint)
  (funding-required uint)
  (duration-blocks uint)
)
  (let (
    (intervention-id (+ (var-get intervention-counter) u1))
  )
    (asserts! (is-authorized-partner tx-sender) ERR_UNAUTHORIZED)
    (asserts! (validate-determinant-category determinant-category) ERR_INVALID_INPUT)
    (asserts! (> target-population u0) ERR_INVALID_INPUT)
    (asserts! (> funding-required u0) ERR_INVALID_INPUT)
    (asserts! (> duration-blocks u0) ERR_INVALID_INPUT)
    
    (map-set interventions
      { intervention-id: intervention-id }
      {
        coordinator: tx-sender,
        title: title,
        description: description,
        determinant-category: determinant-category,
        target-population: target-population,
        funding-required: funding-required,
        funding-secured: u0,
        start-date: block-height,
        end-date: (+ block-height duration-blocks),
        status: STATUS_PLANNING,
        beneficiaries-enrolled: u0,
        beneficiaries-served: u0,
        impact-score: u0,
        created-at: block-height
      }
    )
    
    ;; Update partner's intervention count
    (match (map-get? partner-registry { partner: tx-sender })
      partner-info (map-set partner-registry
        { partner: tx-sender }
        (merge partner-info { interventions-managed: (+ (get interventions-managed partner-info) u1) })
      )
      false
    )
    
    (var-set intervention-counter intervention-id)
    (ok intervention-id)
  )
)

;; Establish community partnership
(define-public (establish-partnership
  (partner-name (string-ascii 100))
  (partnership-type uint)
  (focus-areas (string-ascii 200))
  (duration-blocks uint)
  (contribution-amount uint)
  (services-provided (string-ascii 300))
)
  (let (
    (partnership-id (+ (var-get partnership-counter) u1))
  )
    (asserts! (is-authorized-partner tx-sender) ERR_UNAUTHORIZED)
    (asserts! (validate-partnership-type partnership-type) ERR_INVALID_INPUT)
    (asserts! (> duration-blocks u0) ERR_INVALID_INPUT)
    
    (map-set community-partnerships
      { partnership-id: partnership-id }
      {
        lead-organization: tx-sender,
        partner-name: partner-name,
        partnership-type: partnership-type,
        focus-areas: focus-areas,
        start-date: block-height,
        end-date: (+ block-height duration-blocks),
        contribution-amount: contribution-amount,
        services-provided: services-provided,
        performance-rating: u0,
        active: true,
        interventions-supported: u0
      }
    )
    
    (var-set partnership-counter partnership-id)
    (ok partnership-id)
  )
)

;; Record partnership contribution
(define-public (record-partnership-contribution
  (partnership-id uint)
  (contribution-type (string-ascii 50))
  (value uint)
  (description (string-ascii 200))
)
  (begin
    (asserts! (is-some (map-get? community-partnerships { partnership-id: partnership-id })) ERR_NOT_FOUND)
    
    (match (map-get? community-partnerships { partnership-id: partnership-id })
      partnership (begin
        (asserts! (is-eq (get lead-organization partnership) tx-sender) ERR_UNAUTHORIZED)
        (asserts! (get active partnership) ERR_PARTNERSHIP_INACTIVE)
        
        (map-set partnership-contributions
          { partnership-id: partnership-id, contribution-date: block-height }
          {
            contribution-type: contribution-type,
            value: value,
            description: description,
            verified: false,
            impact-measurement: u0
          }
        )
        (ok true)
      )
      ERR_NOT_FOUND
    )
  )
)

;; Secure funding for intervention
(define-public (secure-intervention-funding (intervention-id uint) (funding-amount uint))
  (begin
    (asserts! (is-some (map-get? interventions { intervention-id: intervention-id })) ERR_NOT_FOUND)
    
    (match (map-get? interventions { intervention-id: intervention-id })
      intervention (begin
        (asserts! (is-eq (get coordinator intervention) tx-sender) ERR_UNAUTHORIZED)
        (asserts! (is-eq (get status intervention) STATUS_PLANNING) ERR_INTERVENTION_CLOSED)
        
        (let (
          (new-funding-secured (+ (get funding-secured intervention) funding-amount))
          (new-status (if (>= new-funding-secured (get funding-required intervention)) STATUS_ACTIVE STATUS_PLANNING))
        )
          (map-set interventions
            { intervention-id: intervention-id }
            (merge intervention {
              funding-secured: new-funding-secured,
              status: new-status
            })
          )
          (ok new-status)
        )
      )
      ERR_NOT_FOUND
    )
  )
)

;; Enroll beneficiary in intervention
(define-public (enroll-beneficiary (intervention-id uint))
  (begin
    (asserts! (is-some (map-get? interventions { intervention-id: intervention-id })) ERR_NOT_FOUND)
    (asserts! (is-intervention-active intervention-id) ERR_INTERVENTION_CLOSED)
    (asserts! (is-none (map-get? intervention-beneficiaries { intervention-id: intervention-id, beneficiary: tx-sender })) ERR_ALREADY_EXISTS)
    
    (map-set intervention-beneficiaries
      { intervention-id: intervention-id, beneficiary: tx-sender }
      {
        enrollment-date: block-height,
        services-received: "",
        progress-metrics: u0,
        satisfaction-score: u0,
        outcomes-achieved: u0,
        follow-up-required: true
      }
    )
    
    ;; Update intervention enrollment count
    (match (map-get? interventions { intervention-id: intervention-id })
      intervention (map-set interventions
        { intervention-id: intervention-id }
        (merge intervention { beneficiaries-enrolled: (+ (get beneficiaries-enrolled intervention) u1) })
      )
      false
    )
    
    (ok true)
  )
)

;; Update beneficiary progress
(define-public (update-beneficiary-progress
  (intervention-id uint)
  (beneficiary principal)
  (services-received (string-ascii 200))
  (progress-metrics uint)
  (satisfaction-score uint)
)
  (begin
    (asserts! (is-authorized-partner tx-sender) ERR_UNAUTHORIZED)
    (asserts! (is-some (map-get? intervention-beneficiaries { intervention-id: intervention-id, beneficiary: beneficiary })) ERR_NOT_FOUND)
    (asserts! (<= satisfaction-score u10) ERR_INVALID_INPUT)
    (asserts! (<= progress-metrics u100) ERR_INVALID_INPUT)
    
    (match (map-get? intervention-beneficiaries { intervention-id: intervention-id, beneficiary: beneficiary })
      beneficiary-data (begin
        (map-set intervention-beneficiaries
          { intervention-id: intervention-id, beneficiary: beneficiary }
          (merge beneficiary-data {
            services-received: services-received,
            progress-metrics: progress-metrics,
            satisfaction-score: satisfaction-score,
            outcomes-achieved: (+ progress-metrics satisfaction-score)
          })
        )
        
        ;; Update intervention served count
        (match (map-get? interventions { intervention-id: intervention-id })
          intervention (map-set interventions
            { intervention-id: intervention-id }
            (merge intervention { beneficiaries-served: (+ (get beneficiaries-served intervention) u1) })
          )
          false
        )
        
        (ok true)
      )
      ERR_NOT_FOUND
    )
  )
)

;; Create policy initiative
(define-public (create-policy-initiative
  (title (string-ascii 100))
  (description (string-ascii 500))
  (target-determinants uint)
  (evidence-base (string-ascii 200))
  (implementation-timeline uint)
  (budget-estimate uint)
)
  (let (
    (policy-id (+ (var-get policy-counter) u1))
  )
    (asserts! (is-authorized-partner tx-sender) ERR_UNAUTHORIZED)
    (asserts! (validate-determinant-category target-determinants) ERR_INVALID_INPUT)
    (asserts! (> implementation-timeline u0) ERR_INVALID_INPUT)
    
    (map-set policy-initiatives
      { policy-id: policy-id }
      {
        sponsor: tx-sender,
        title: title,
        description: description,
        target-determinants: target-determinants,
        development-stage: POLICY_DRAFT,
        stakeholder-support: u0,
        evidence-base: evidence-base,
        implementation-timeline: implementation-timeline,
        budget-estimate: budget-estimate,
        community-feedback-score: u0,
        approved: false,
        created-at: block-height
      }
    )
    
    (var-set policy-counter policy-id)
    (ok policy-id)
  )
)

;; Engage stakeholder in policy development
(define-public (engage-stakeholder-in-policy
  (policy-id uint)
  (support-level uint)
  (feedback-provided (string-ascii 300))
  (concerns-raised (string-ascii 300))
  (influence-level uint)
)
  (begin
    (asserts! (is-some (map-get? policy-initiatives { policy-id: policy-id })) ERR_NOT_FOUND)
    (asserts! (<= support-level u10) ERR_INVALID_INPUT)
    (asserts! (<= influence-level u10) ERR_INVALID_INPUT)
    (asserts! (is-none (map-get? stakeholder-engagement { policy-id: policy-id, stakeholder: tx-sender })) ERR_ALREADY_EXISTS)
    
    (map-set stakeholder-engagement
      { policy-id: policy-id, stakeholder: tx-sender }
      {
        engagement-date: block-height,
        support-level: support-level,
        feedback-provided: feedback-provided,
        concerns-raised: concerns-raised,
        influence-level: influence-level
      }
    )
    
    ;; Update policy stakeholder support
    (match (map-get? policy-initiatives { policy-id: policy-id })
      policy (map-set policy-initiatives
        { policy-id: policy-id }
        (merge policy { stakeholder-support: (+ (get stakeholder-support policy) support-level) })
      )
      false
    )
    
    (ok true)
  )
)

;; Advance policy development stage
(define-public (advance-policy-stage (policy-id uint))
  (begin
    (asserts! (is-some (map-get? policy-initiatives { policy-id: policy-id })) ERR_NOT_FOUND)
    
    (match (map-get? policy-initiatives { policy-id: policy-id })
      policy (begin
        (asserts! (is-eq (get sponsor policy) tx-sender) ERR_UNAUTHORIZED)
        (asserts! (< (get development-stage policy) POLICY_EVALUATED) ERR_POLICY_LOCKED)
        
        (let (
          (new-stage (+ (get development-stage policy) u1))
        )
          (map-set policy-initiatives
            { policy-id: policy-id }
            (merge policy { development-stage: new-stage })
          )
          (ok new-stage)
        )
      )
      ERR_NOT_FOUND
    )
  )
)

;; Submit policy impact assessment
(define-public (submit-policy-impact-assessment
  (policy-id uint)
  (effectiveness-rating uint)
  (community-benefit uint)
  (unintended-consequences (string-ascii 200))
  (recommendations (string-ascii 300))
)
  (begin
    (asserts! (is-authorized-partner tx-sender) ERR_UNAUTHORIZED)
    (asserts! (is-some (map-get? policy-initiatives { policy-id: policy-id })) ERR_NOT_FOUND)
    (asserts! (<= effectiveness-rating u100) ERR_INVALID_INPUT)
    (asserts! (<= community-benefit u100) ERR_INVALID_INPUT)
    
    (map-set policy-impact-assessments
      { policy-id: policy-id, assessor: tx-sender }
      {
        assessment-date: block-height,
        effectiveness-rating: effectiveness-rating,
        community-benefit: community-benefit,
        unintended-consequences: unintended-consequences,
        recommendations: recommendations,
        approved: false
      }
    )
    (ok true)
  )
)

;; Create advocacy campaign
(define-public (create-advocacy-campaign
  (campaign-name (string-ascii 100))
  (target-policies (string-ascii 200))
  (target-determinants uint)
  (duration-blocks uint)
  (funding-goal uint)
)
  (let (
    (campaign-id (+ (var-get campaign-counter) u1))
  )
    (asserts! (is-authorized-partner tx-sender) ERR_UNAUTHORIZED)
    (asserts! (validate-determinant-category target-determinants) ERR_INVALID_INPUT)
    (asserts! (> duration-blocks u0) ERR_INVALID_INPUT)
    
    (map-set advocacy-campaigns
      { campaign-id: campaign-id }
      {
        organizer: tx-sender,
        campaign-name: campaign-name,
        target-policies: target-policies,
        target-determinants: target-determinants,
        start-date: block-height,
        end-date: (+ block-height duration-blocks),
        supporters-count: u0,
        funding-goal: funding-goal,
        funding-raised: u0,
        milestones-achieved: u0,
        impact-score: u0
      }
    )
    
    (var-set campaign-counter campaign-id)
    (ok campaign-id)
  )
)

;; Support advocacy campaign
(define-public (support-advocacy-campaign (campaign-id uint) (contribution-amount uint))
  (begin
    (asserts! (is-some (map-get? advocacy-campaigns { campaign-id: campaign-id })) ERR_NOT_FOUND)
    
    (match (map-get? advocacy-campaigns { campaign-id: campaign-id })
      campaign (begin
        (asserts! (<= (get start-date campaign) block-height) ERR_INVALID_INPUT)
        (asserts! (>= (get end-date campaign) block-height) ERR_INVALID_INPUT)
        
        (map-set advocacy-campaigns
          { campaign-id: campaign-id }
          (merge campaign {
            supporters-count: (+ (get supporters-count campaign) u1),
            funding-raised: (+ (get funding-raised campaign) contribution-amount)
          })
        )
        (ok true)
      )
      ERR_NOT_FOUND
    )
  )
)

;; Verify partnership contribution
(define-public (verify-partnership-contribution 
  (partnership-id uint) 
  (contribution-date uint)
  (impact-measurement uint)
)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-some (map-get? partnership-contributions { partnership-id: partnership-id, contribution-date: contribution-date })) ERR_NOT_FOUND)
    (asserts! (<= impact-measurement u100) ERR_INVALID_INPUT)
    
    (match (map-get? partnership-contributions { partnership-id: partnership-id, contribution-date: contribution-date })
      contribution (begin
        (map-set partnership-contributions
          { partnership-id: partnership-id, contribution-date: contribution-date }
          (merge contribution {
            verified: true,
            impact-measurement: impact-measurement
          })
        )
        
        ;; Update partnership performance
        (match (map-get? community-partnerships { partnership-id: partnership-id })
          partnership (map-set community-partnerships
            { partnership-id: partnership-id }
            (merge partnership { 
              performance-rating: (+ (get performance-rating partnership) impact-measurement),
              interventions-supported: (+ (get interventions-supported partnership) u1)
            })
          )
          false
        )
        
        (ok true)
      )
      ERR_NOT_FOUND
    )
  )
)

;; Complete intervention
(define-public (complete-intervention (intervention-id uint))
  (begin
    (asserts! (is-some (map-get? interventions { intervention-id: intervention-id })) ERR_NOT_FOUND)
    
    (match (map-get? interventions { intervention-id: intervention-id })
      intervention (begin
        (asserts! (is-eq (get coordinator intervention) tx-sender) ERR_UNAUTHORIZED)
        (asserts! (is-eq (get status intervention) STATUS_ACTIVE) ERR_INTERVENTION_CLOSED)
        
        (let (
          (impact-score (calculate-impact-score 
            (get beneficiaries-served intervention)
            (get target-population intervention)
            u80
          ))
        )
          (map-set interventions
            { intervention-id: intervention-id }
            (merge intervention {
              status: STATUS_COMPLETED,
              impact-score: impact-score
            })
          )
          (ok impact-score)
        )
      )
      ERR_NOT_FOUND
    )
  )
)

;; ============================================
;; READ-ONLY FUNCTIONS
;; ============================================

;; Get intervention details
(define-read-only (get-intervention (intervention-id uint))
  (map-get? interventions { intervention-id: intervention-id })
)

;; Get partnership details
(define-read-only (get-partnership (partnership-id uint))
  (map-get? community-partnerships { partnership-id: partnership-id })
)

;; Get partnership contribution
(define-read-only (get-partnership-contribution (partnership-id uint) (contribution-date uint))
  (map-get? partnership-contributions { partnership-id: partnership-id, contribution-date: contribution-date })
)

;; Get policy initiative details
(define-read-only (get-policy-initiative (policy-id uint))
  (map-get? policy-initiatives { policy-id: policy-id })
)

;; Get stakeholder engagement
(define-read-only (get-stakeholder-engagement (policy-id uint) (stakeholder principal))
  (map-get? stakeholder-engagement { policy-id: policy-id, stakeholder: stakeholder })
)

;; Get beneficiary details
(define-read-only (get-intervention-beneficiary (intervention-id uint) (beneficiary principal))
  (map-get? intervention-beneficiaries { intervention-id: intervention-id, beneficiary: beneficiary })
)

;; Get policy impact assessment
(define-read-only (get-policy-impact-assessment (policy-id uint) (assessor principal))
  (map-get? policy-impact-assessments { policy-id: policy-id, assessor: assessor })
)

;; Get advocacy campaign details
(define-read-only (get-advocacy-campaign (campaign-id uint))
  (map-get? advocacy-campaigns { campaign-id: campaign-id })
)

;; Get partner status
(define-read-only (get-partner-status (partner principal))
  (map-get? partner-registry { partner: partner })
)

;; Get current counters
(define-read-only (get-intervention-counter)
  (var-get intervention-counter)
)

(define-read-only (get-partnership-counter)
  (var-get partnership-counter)
)

(define-read-only (get-policy-counter)
  (var-get policy-counter)
)

(define-read-only (get-campaign-counter)
  (var-get campaign-counter)
)

(define-read-only (get-authorized-partners-count)
  (var-get authorized-partners)
)
