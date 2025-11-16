(define-constant contract-owner tx-sender)

(define-constant err-unauthorized (err u100))
(define-constant err-program-not-found (err u101))
(define-constant err-invalid-metrics (err u102))

(define-data-var total-programs-evaluated uint u0)
(define-data-var total-cost-savings uint u0)
(define-data-var total-energy-reduction uint u0)

(define-map programs
  { program-id: uint }
  { sponsor: principal, program-name: (string-ascii 50), baseline-cost: uint, status: (string-ascii 15) }
)

(define-map impact-measurements
  { measurement-id: uint }
  { program-id: uint, energy-reduction-percent: uint, cost-reduction-amount: uint, measurement-date: uint }
)

(define-map cost-effectiveness-analysis
  { analysis-id: uint }
  { program-id: uint, implementation-cost: uint, annual-savings: uint, roi-percent: uint }
)

(define-map process-evaluations
  { evaluation-id: uint }
  { program-id: uint, process-efficiency: uint, completion-rate: uint, notes: (string-ascii 80) }
)

(define-map improvement-recommendations
  { recommendation-id: uint }
  { program-id: uint, recommendation-text: (string-ascii 100), priority: (string-ascii 10) }
)

(define-public (enroll-program (program-id uint) (program-name (string-ascii 50)) (baseline-cost uint))
  (begin
    (asserts! (> baseline-cost u0) (err u103))
    (asserts! (is-none (map-get? programs { program-id: program-id })) (err u104))
    (map-set programs
      { program-id: program-id }
      { sponsor: tx-sender, program-name: program-name, baseline-cost: baseline-cost, status: "enrolled" }
    )
    (var-set total-programs-evaluated (+ (var-get total-programs-evaluated) u1))
    (ok true)
  )
)

(define-public (record-impact-measurement (measurement-id uint) (program-id uint) (energy-reduction-percent uint) (cost-reduction-amount uint))
  (begin
    (asserts! (is-some (map-get? programs { program-id: program-id })) err-program-not-found)
    (asserts! (and (<= energy-reduction-percent u100) (> cost-reduction-amount u0)) err-invalid-metrics)
    (map-set impact-measurements
      { measurement-id: measurement-id }
      { program-id: program-id, energy-reduction-percent: energy-reduction-percent, cost-reduction-amount: cost-reduction-amount, measurement-date: u0 }
    )
    (var-set total-energy-reduction (+ (var-get total-energy-reduction) energy-reduction-percent))
    (var-set total-cost-savings (+ (var-get total-cost-savings) cost-reduction-amount))
    (ok true)
  )
)

(define-public (analyze-cost-effectiveness (analysis-id uint) (program-id uint) (implementation-cost uint) (annual-savings uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
    (asserts! (is-some (map-get? programs { program-id: program-id })) err-program-not-found)
    (asserts! (and (> implementation-cost u0) (> annual-savings u0)) err-invalid-metrics)
    (let ((roi (/ (* annual-savings u100) implementation-cost)))
      (begin
        (map-set cost-effectiveness-analysis
          { analysis-id: analysis-id }
          { program-id: program-id, implementation-cost: implementation-cost, annual-savings: annual-savings, roi-percent: roi }
        )
        (ok true)
      )
    )
  )
)

(define-public (perform-process-evaluation (evaluation-id uint) (program-id uint) (process-efficiency uint) (completion-rate uint) (notes (string-ascii 80)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
    (asserts! (is-some (map-get? programs { program-id: program-id })) err-program-not-found)
    (asserts! (and (<= process-efficiency u100) (<= completion-rate u100)) err-invalid-metrics)
    (map-set process-evaluations
      { evaluation-id: evaluation-id }
      { program-id: program-id, process-efficiency: process-efficiency, completion-rate: completion-rate, notes: notes }
    )
    (ok true)
  )
)

(define-public (submit-improvement-recommendation (recommendation-id uint) (program-id uint) (recommendation-text (string-ascii 100)) (priority (string-ascii 10)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
    (asserts! (is-some (map-get? programs { program-id: program-id })) err-program-not-found)
    (map-set improvement-recommendations
      { recommendation-id: recommendation-id }
      { program-id: program-id, recommendation-text: recommendation-text, priority: priority }
    )
    (ok true)
  )
)

(define-public (update-program-status (program-id uint) (new-status (string-ascii 15)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
    (let ((program (unwrap! (map-get? programs { program-id: program-id }) err-program-not-found)))
      (begin
        (map-set programs
          { program-id: program-id }
          (merge program { status: new-status })
        )
        (ok true)
      )
    )
  )
)

(define-read-only (get-program (program-id uint))
  (map-get? programs { program-id: program-id })
)

(define-read-only (get-impact-measurement (measurement-id uint))
  (map-get? impact-measurements { measurement-id: measurement-id })
)

(define-read-only (get-cost-analysis (analysis-id uint))
  (map-get? cost-effectiveness-analysis { analysis-id: analysis-id })
)

(define-read-only (get-process-evaluation (evaluation-id uint))
  (map-get? process-evaluations { evaluation-id: evaluation-id })
)

(define-read-only (get-recommendation (recommendation-id uint))
  (map-get? improvement-recommendations { recommendation-id: recommendation-id })
)

(define-read-only (get-total-programs)
  (var-get total-programs-evaluated)
)

(define-read-only (get-total-savings)
  (var-get total-cost-savings)
)

(define-read-only (get-total-energy-reduction)
  (var-get total-energy-reduction)
)
