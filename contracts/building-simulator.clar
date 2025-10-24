(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-input (err u103))

(define-map buildings
  { building-id: uint }
  {
    building-name: (string-ascii 100),
    consultant: principal,
    analysis-date: uint,
    square-footage: uint,
    building-type: (string-ascii 50)
  }
)

(define-map system-comparisons
  { building-id: uint, comparison-id: uint }
  {
    system-a: (string-ascii 80),
    system-b: (string-ascii 80),
    energy-savings: uint,
    cost-difference: uint,
    recommended-system: (string-ascii 80)
  }
)

(define-map code-compliance
  { building-id: uint, code-id: uint }
  {
    code-standard: (string-ascii 50),
    compliance-status: (string-ascii 20),
    review-date: uint,
    notes: (string-ascii 150)
  }
)

(define-map optimizations
  { building-id: uint, optimization-id: uint }
  {
    optimization-type: (string-ascii 50),
    estimated-savings: uint,
    implementation-cost: uint,
    payback-period: uint
  }
)

(define-data-var building-counter uint u0)
(define-data-var comparison-counter uint u0)
(define-data-var code-counter uint u0)
(define-data-var optimization-counter uint u0)

(define-public (create-building-analysis (building-name (string-ascii 100)) (square-footage uint) (building-type (string-ascii 50)))
  (let
    (
      (new-building-id (+ (var-get building-counter) u1))
    )
    (asserts! (> (len building-name) u0) err-invalid-input)
    (asserts! (> square-footage u0) err-invalid-input)
    (map-set buildings
      { building-id: new-building-id }
      {
        building-name: building-name,
        consultant: tx-sender,
        analysis-date: burn-block-height,
        square-footage: square-footage,
        building-type: building-type
      }
    )
    (var-set building-counter new-building-id)
    (ok new-building-id)
  )
)

(define-public (compare-systems (building-id uint) (system-a (string-ascii 80)) (system-b (string-ascii 80)) (energy-savings uint) (cost-difference uint) (recommended-system (string-ascii 80)))
  (let
    (
      (building (unwrap! (map-get? buildings { building-id: building-id }) err-not-found))
      (new-comparison-id (+ (var-get comparison-counter) u1))
    )
    (asserts! (is-eq (get consultant building) tx-sender) err-unauthorized)
    (asserts! (> (len system-a) u0) err-invalid-input)
    (asserts! (> (len system-b) u0) err-invalid-input)
    (map-set system-comparisons
      { building-id: building-id, comparison-id: new-comparison-id }
      {
        system-a: system-a,
        system-b: system-b,
        energy-savings: energy-savings,
        cost-difference: cost-difference,
        recommended-system: recommended-system
      }
    )
    (var-set comparison-counter new-comparison-id)
    (ok new-comparison-id)
  )
)

(define-public (verify-code-compliance (building-id uint) (code-standard (string-ascii 50)) (compliance-status (string-ascii 20)) (notes (string-ascii 150)))
  (let
    (
      (building (unwrap! (map-get? buildings { building-id: building-id }) err-not-found))
      (new-code-id (+ (var-get code-counter) u1))
    )
    (asserts! (is-eq (get consultant building) tx-sender) err-unauthorized)
    (asserts! (> (len code-standard) u0) err-invalid-input)
    (map-set code-compliance
      { building-id: building-id, code-id: new-code-id }
      {
        code-standard: code-standard,
        compliance-status: compliance-status,
        review-date: burn-block-height,
        notes: notes
      }
    )
    (var-set code-counter new-code-id)
    (ok new-code-id)
  )
)

(define-public (propose-optimization (building-id uint) (optimization-type (string-ascii 50)) (estimated-savings uint) (implementation-cost uint) (payback-period uint))
  (let
    (
      (building (unwrap! (map-get? buildings { building-id: building-id }) err-not-found))
      (new-optimization-id (+ (var-get optimization-counter) u1))
    )
    (asserts! (is-eq (get consultant building) tx-sender) err-unauthorized)
    (asserts! (> (len optimization-type) u0) err-invalid-input)
    (map-set optimizations
      { building-id: building-id, optimization-id: new-optimization-id }
      {
        optimization-type: optimization-type,
        estimated-savings: estimated-savings,
        implementation-cost: implementation-cost,
        payback-period: payback-period
      }
    )
    (var-set optimization-counter new-optimization-id)
    (ok new-optimization-id)
  )
)

(define-read-only (get-building (building-id uint))
  (ok (map-get? buildings { building-id: building-id }))
)

(define-read-only (get-system-comparison (building-id uint) (comparison-id uint))
  (ok (map-get? system-comparisons { building-id: building-id, comparison-id: comparison-id }))
)

(define-read-only (get-code-compliance (building-id uint) (code-id uint))
  (ok (map-get? code-compliance { building-id: building-id, code-id: code-id }))
)

(define-read-only (get-optimization (building-id uint) (optimization-id uint))
  (ok (map-get? optimizations { building-id: building-id, optimization-id: optimization-id }))
)

(define-read-only (get-building-count)
  (ok (var-get building-counter))
)

