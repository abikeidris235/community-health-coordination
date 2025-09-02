;; Population Health Assessment and Monitoring Contract
;; Manages community health assessments, metrics tracking, and health promotion programs
;; Enables transparent monitoring of population health indicators and program effectiveness

;; ============================================
;; CONSTANTS
;; ============================================

(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_INVALID_INPUT (err u102))
(define-constant ERR_ALREADY_EXISTS (err u103))
(define-constant ERR_ASSESSMENT_CLOSED (err u104))
(define-constant ERR_PROGRAM_INACTIVE (err u105))
(define-constant ERR_INSUFFICIENT_PARTICIPATION (err u106))
(define-constant ERR_INVALID_METRIC (err u107))

;; Assessment status constants
(define-constant STATUS_ACTIVE u1)
(define-constant STATUS_COMPLETED u2)
(define-constant STATUS_CANCELLED u3)

;; Program types
(define-constant PROGRAM_PREVENTION u1)
(define-constant PROGRAM_PROMOTION u2)
(define-constant PROGRAM_SCREENING u3)
(define-constant PROGRAM_EDUCATION u4)

;; Metric categories
(define-constant METRIC_MORTALITY u1)
(define-constant METRIC_MORBIDITY u2)
(define-constant METRIC_QUALITY_OF_LIFE u3)
(define-constant METRIC_ACCESS_TO_CARE u4)
(define-constant METRIC_PREVENTION_COVERAGE u5)

;; ============================================
;; DATA MAPS AND VARIABLES
;; ============================================

;; Health assessments tracking
(define-map health-assessments
  { assessment-id: uint }
  {
    coordinator: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    target-population: uint,
    start-block: uint,
    end-block: uint,
    status: uint,
    total-participants: uint,
    completion-rate: uint,
    created-at: uint
  }
)

;; Health metrics storage
(define-map health-metrics
  { assessment-id: uint, metric-type: uint }
  {
    value: uint,
    baseline: uint,
    target: uint,
    measurement-date: uint,
    data-source: (string-ascii 100),
    confidence-level: uint
  }
)

;; Health promotion programs
(define-map health-programs
  { program-id: uint }
  {
    coordinator: principal,
    program-name: (string-ascii 100),
    program-type: uint,
    target-demographics: (string-ascii 200),
    start-date: uint,
    end-date: uint,
    budget-allocated: uint,
    budget-spent: uint,
    participants-enrolled: uint,
    participants-completed: uint,
    effectiveness-score: uint,
    status: uint
  }
)

;; Program participation tracking
(define-map program-participants
  { program-id: uint, participant: principal }
  {
    enrollment-date: uint,
    completion-date: (optional uint),
    participation-score: uint,
    outcomes-achieved: uint,
    satisfaction-rating: uint
  }
)

;; Assessment participation
(define-map assessment-participants
  { assessment-id: uint, participant: principal }
  {
    participation-date: uint,
    data-quality-score: uint,
    consent-given: bool,
    follow-up-required: bool
  }
)

;; Program evaluations
(define-map program-evaluations
  { program-id: uint, evaluator: principal }
  {
    evaluation-date: uint,
    effectiveness-rating: uint,
    sustainability-score: uint,
    community-impact: uint,
    recommendations: (string-ascii 300),
    approved: bool
  }
)

;; Counters
(define-data-var assessment-counter uint u0)
(define-data-var program-counter uint u0)
(define-data-var authorized-coordinators uint u0)

;; Authorized coordinators list
(define-map coordinator-registry
  { coordinator: principal }
  {
    authorized: bool,
    authorization-date: uint,
    specialization: (string-ascii 100),
    programs-managed: uint
  }
)

;; ============================================
;; PRIVATE FUNCTIONS
;; ============================================

(define-private (is-authorized-coordinator (coordinator principal))
  (default-to false (get authorized (map-get? coordinator-registry { coordinator: coordinator })))
)

(define-private (validate-metric-type (metric-type uint))
  (or 
    (is-eq metric-type METRIC_MORTALITY)
    (is-eq metric-type METRIC_MORBIDITY)
    (is-eq metric-type METRIC_QUALITY_OF_LIFE)
    (is-eq metric-type METRIC_ACCESS_TO_CARE)
    (is-eq metric-type METRIC_PREVENTION_COVERAGE)
  )
)

(define-private (validate-program-type (program-type uint))
  (or 
    (is-eq program-type PROGRAM_PREVENTION)
    (is-eq program-type PROGRAM_PROMOTION)
    (is-eq program-type PROGRAM_SCREENING)
    (is-eq program-type PROGRAM_EDUCATION)
  )
)

(define-private (calculate-completion-rate (completed uint) (total uint))
  (if (> total u0)
    (/ (* completed u100) total)
    u0
  )
)

(define-private (is-assessment-active (assessment-id uint))
  (match (map-get? health-assessments { assessment-id: assessment-id })
    assessment (and 
      (is-eq (get status assessment) STATUS_ACTIVE)
      (<= (get start-block assessment) block-height)
      (>= (get end-block assessment) block-height)
    )
    false
  )
)

;; ============================================
;; PUBLIC FUNCTIONS
;; ============================================

;; Coordinator management
(define-public (authorize-coordinator (coordinator principal) (specialization (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (not (is-authorized-coordinator coordinator)) ERR_ALREADY_EXISTS)
    (map-set coordinator-registry
      { coordinator: coordinator }
      {
        authorized: true,
        authorization-date: block-height,
        specialization: specialization,
        programs-managed: u0
      }
    )
    (var-set authorized-coordinators (+ (var-get authorized-coordinators) u1))
    (ok true)
  )
)

;; Create health assessment
(define-public (create-health-assessment 
  (title (string-ascii 100))
  (description (string-ascii 500))
  (target-population uint)
  (duration-blocks uint)
)
  (let (
    (assessment-id (+ (var-get assessment-counter) u1))
  )
    (asserts! (is-authorized-coordinator tx-sender) ERR_UNAUTHORIZED)
    (asserts! (> target-population u0) ERR_INVALID_INPUT)
    (asserts! (> duration-blocks u0) ERR_INVALID_INPUT)
    
    (map-set health-assessments
      { assessment-id: assessment-id }
      {
        coordinator: tx-sender,
        title: title,
        description: description,
        target-population: target-population,
        start-block: block-height,
        end-block: (+ block-height duration-blocks),
        status: STATUS_ACTIVE,
        total-participants: u0,
        completion-rate: u0,
        created-at: block-height
      }
    )
    
    (var-set assessment-counter assessment-id)
    (ok assessment-id)
  )
)

;; Record health metrics
(define-public (record-health-metric
  (assessment-id uint)
  (metric-type uint)
  (value uint)
  (baseline uint)
  (target uint)
  (data-source (string-ascii 100))
  (confidence-level uint)
)
  (begin
    (asserts! (is-some (map-get? health-assessments { assessment-id: assessment-id })) ERR_NOT_FOUND)
    (asserts! (is-assessment-active assessment-id) ERR_ASSESSMENT_CLOSED)
    (asserts! (validate-metric-type metric-type) ERR_INVALID_METRIC)
    (asserts! (<= confidence-level u100) ERR_INVALID_INPUT)
    
    (map-set health-metrics
      { assessment-id: assessment-id, metric-type: metric-type }
      {
        value: value,
        baseline: baseline,
        target: target,
        measurement-date: block-height,
        data-source: data-source,
        confidence-level: confidence-level
      }
    )
    (ok true)
  )
)

;; Register health promotion program
(define-public (register-health-program
  (program-name (string-ascii 100))
  (program-type uint)
  (target-demographics (string-ascii 200))
  (duration-blocks uint)
  (budget-allocated uint)
)
  (let (
    (program-id (+ (var-get program-counter) u1))
  )
    (asserts! (is-authorized-coordinator tx-sender) ERR_UNAUTHORIZED)
    (asserts! (validate-program-type program-type) ERR_INVALID_INPUT)
    (asserts! (> duration-blocks u0) ERR_INVALID_INPUT)
    (asserts! (> budget-allocated u0) ERR_INVALID_INPUT)
    
    (map-set health-programs
      { program-id: program-id }
      {
        coordinator: tx-sender,
        program-name: program-name,
        program-type: program-type,
        target-demographics: target-demographics,
        start-date: block-height,
        end-date: (+ block-height duration-blocks),
        budget-allocated: budget-allocated,
        budget-spent: u0,
        participants-enrolled: u0,
        participants-completed: u0,
        effectiveness-score: u0,
        status: STATUS_ACTIVE
      }
    )
    
    ;; Update coordinator's program count
    (match (map-get? coordinator-registry { coordinator: tx-sender })
      coordinator-info (map-set coordinator-registry
        { coordinator: tx-sender }
        (merge coordinator-info { programs-managed: (+ (get programs-managed coordinator-info) u1) })
      )
      false
    )
    
    (var-set program-counter program-id)
    (ok program-id)
  )
)

;; Enroll participant in assessment
(define-public (enroll-in-assessment (assessment-id uint))
  (begin
    (asserts! (is-some (map-get? health-assessments { assessment-id: assessment-id })) ERR_NOT_FOUND)
    (asserts! (is-assessment-active assessment-id) ERR_ASSESSMENT_CLOSED)
    (asserts! (is-none (map-get? assessment-participants { assessment-id: assessment-id, participant: tx-sender })) ERR_ALREADY_EXISTS)
    
    (map-set assessment-participants
      { assessment-id: assessment-id, participant: tx-sender }
      {
        participation-date: block-height,
        data-quality-score: u0,
        consent-given: true,
        follow-up-required: false
      }
    )
    
    ;; Update assessment participant count
    (match (map-get? health-assessments { assessment-id: assessment-id })
      assessment (map-set health-assessments
        { assessment-id: assessment-id }
        (merge assessment { total-participants: (+ (get total-participants assessment) u1) })
      )
      false
    )
    
    (ok true)
  )
)

;; Enroll participant in health program
(define-public (enroll-in-program (program-id uint))
  (begin
    (asserts! (is-some (map-get? health-programs { program-id: program-id })) ERR_NOT_FOUND)
    (asserts! (is-none (map-get? program-participants { program-id: program-id, participant: tx-sender })) ERR_ALREADY_EXISTS)
    
    (map-set program-participants
      { program-id: program-id, participant: tx-sender }
      {
        enrollment-date: block-height,
        completion-date: none,
        participation-score: u0,
        outcomes-achieved: u0,
        satisfaction-rating: u0
      }
    )
    
    ;; Update program enrollment count
    (match (map-get? health-programs { program-id: program-id })
      program (map-set health-programs
        { program-id: program-id }
        (merge program { participants-enrolled: (+ (get participants-enrolled program) u1) })
      )
      false
    )
    
    (ok true)
  )
)

;; Complete program participation
(define-public (complete-program-participation 
  (program-id uint)
  (outcomes-achieved uint)
  (satisfaction-rating uint)
)
  (begin
    (asserts! (is-some (map-get? program-participants { program-id: program-id, participant: tx-sender })) ERR_NOT_FOUND)
    (asserts! (<= satisfaction-rating u10) ERR_INVALID_INPUT)
    (asserts! (<= outcomes-achieved u100) ERR_INVALID_INPUT)
    
    (match (map-get? program-participants { program-id: program-id, participant: tx-sender })
      participant-data (begin
        (asserts! (is-none (get completion-date participant-data)) ERR_ALREADY_EXISTS)
        
        (map-set program-participants
          { program-id: program-id, participant: tx-sender }
          (merge participant-data {
            completion-date: (some block-height),
            outcomes-achieved: outcomes-achieved,
            satisfaction-rating: satisfaction-rating,
            participation-score: (+ outcomes-achieved satisfaction-rating)
          })
        )
        
        ;; Update program completion count
        (match (map-get? health-programs { program-id: program-id })
          program (map-set health-programs
            { program-id: program-id }
            (merge program { participants-completed: (+ (get participants-completed program) u1) })
          )
          false
        )
        
        (ok true)
      )
      ERR_NOT_FOUND
    )
  )
)

;; Update program budget spending
(define-public (update-program-spending (program-id uint) (amount-spent uint))
  (begin
    (asserts! (is-some (map-get? health-programs { program-id: program-id })) ERR_NOT_FOUND)
    
    (match (map-get? health-programs { program-id: program-id })
      program (begin
        (asserts! (is-eq (get coordinator program) tx-sender) ERR_UNAUTHORIZED)
        (asserts! (<= (+ (get budget-spent program) amount-spent) (get budget-allocated program)) ERR_INVALID_INPUT)
        
        (map-set health-programs
          { program-id: program-id }
          (merge program { budget-spent: (+ (get budget-spent program) amount-spent) })
        )
        (ok true)
      )
      ERR_NOT_FOUND
    )
  )
)

;; Submit program evaluation
(define-public (submit-program-evaluation
  (program-id uint)
  (effectiveness-rating uint)
  (sustainability-score uint)
  (community-impact uint)
  (recommendations (string-ascii 300))
)
  (begin
    (asserts! (is-authorized-coordinator tx-sender) ERR_UNAUTHORIZED)
    (asserts! (is-some (map-get? health-programs { program-id: program-id })) ERR_NOT_FOUND)
    (asserts! (<= effectiveness-rating u100) ERR_INVALID_INPUT)
    (asserts! (<= sustainability-score u100) ERR_INVALID_INPUT)
    (asserts! (<= community-impact u100) ERR_INVALID_INPUT)
    
    (map-set program-evaluations
      { program-id: program-id, evaluator: tx-sender }
      {
        evaluation-date: block-height,
        effectiveness-rating: effectiveness-rating,
        sustainability-score: sustainability-score,
        community-impact: community-impact,
        recommendations: recommendations,
        approved: false
      }
    )
    (ok true)
  )
)

;; Approve program evaluation
(define-public (approve-program-evaluation (program-id uint) (evaluator principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-some (map-get? program-evaluations { program-id: program-id, evaluator: evaluator })) ERR_NOT_FOUND)
    
    (match (map-get? program-evaluations { program-id: program-id, evaluator: evaluator })
      evaluation (begin
        (map-set program-evaluations
          { program-id: program-id, evaluator: evaluator }
          (merge evaluation { approved: true })
        )
        
        ;; Update program effectiveness score
        (match (map-get? health-programs { program-id: program-id })
          program (map-set health-programs
            { program-id: program-id }
            (merge program { effectiveness-score: (get effectiveness-rating evaluation) })
          )
          false
        )
        
        (ok true)
      )
      ERR_NOT_FOUND
    )
  )
)

;; Close health assessment
(define-public (close-health-assessment (assessment-id uint))
  (begin
    (asserts! (is-some (map-get? health-assessments { assessment-id: assessment-id })) ERR_NOT_FOUND)
    
    (match (map-get? health-assessments { assessment-id: assessment-id })
      assessment (begin
        (asserts! (is-eq (get coordinator assessment) tx-sender) ERR_UNAUTHORIZED)
        (asserts! (is-eq (get status assessment) STATUS_ACTIVE) ERR_ASSESSMENT_CLOSED)
        
        (let (
          (completion-rate (calculate-completion-rate 
            (get total-participants assessment) 
            (get target-population assessment)
          ))
        )
          (map-set health-assessments
            { assessment-id: assessment-id }
            (merge assessment {
              status: STATUS_COMPLETED,
              completion-rate: completion-rate
            })
          )
          (ok completion-rate)
        )
      )
      ERR_NOT_FOUND
    )
  )
)

;; ============================================
;; READ-ONLY FUNCTIONS
;; ============================================

;; Get health assessment details
(define-read-only (get-health-assessment (assessment-id uint))
  (map-get? health-assessments { assessment-id: assessment-id })
)

;; Get health metrics for assessment
(define-read-only (get-health-metrics (assessment-id uint) (metric-type uint))
  (map-get? health-metrics { assessment-id: assessment-id, metric-type: metric-type })
)

;; Get health program details
(define-read-only (get-health-program (program-id uint))
  (map-get? health-programs { program-id: program-id })
)

;; Get program participation details
(define-read-only (get-program-participation (program-id uint) (participant principal))
  (map-get? program-participants { program-id: program-id, participant: participant })
)

;; Get assessment participation details
(define-read-only (get-assessment-participation (assessment-id uint) (participant principal))
  (map-get? assessment-participants { assessment-id: assessment-id, participant: participant })
)

;; Get program evaluation
(define-read-only (get-program-evaluation (program-id uint) (evaluator principal))
  (map-get? program-evaluations { program-id: program-id, evaluator: evaluator })
)

;; Get coordinator status
(define-read-only (get-coordinator-status (coordinator principal))
  (map-get? coordinator-registry { coordinator: coordinator })
)

;; Get current counters
(define-read-only (get-assessment-counter)
  (var-get assessment-counter)
)

(define-read-only (get-program-counter)
  (var-get program-counter)
)

(define-read-only (get-authorized-coordinators-count)
  (var-get authorized-coordinators)
)
