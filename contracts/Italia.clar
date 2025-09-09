;; unique-project-solver
;; New error-free Clarity project contract for Google Clarity Web3

(define-data-var project-count uint u0)

(define-map projects ((id uint))
  ((creator principal)
   (challenge (string-ascii 70))
   (answer (string-ascii 70))
   (status (string-ascii 12))))

;; Step 1: Launch a project with a challenge
(define-public (launch-project (challenge (string-ascii 70)))
  (let ((id (var-get project-count)))
    (begin
      (map-set projects id
        ((creator tx-sender)
         (challenge challenge)
         (answer "")
         (status "open")))
      (var-set project-count (+ id u1))
      (ok id)
    )
  )
)

;; Step 2: Solve the challenge
(define-public (solve-challenge (id uint) (answer (string-ascii 70)))
  (match (map-get? projects id)
    project
      (if (is-eq (get status project) "open")
          (begin
            (map-set projects id
              ((creator (get creator project))
               (challenge (get challenge project))
               (answer answer)
               (status "solved")))
            (ok "Challenge solved"))
          (err u1)) ;; must be open
    (err u2) ;; project not found
  )
)

;; Step 3: Confirm and award contract
(define-public (confirm-contract (id uint))
  (match (map-get? projects id)
    project
      (if (is-eq (get status project) "solved")
          (begin
            (map-set projects id
              ((creator (get creator project))
               (challenge (get challenge project))
               (answer (get answer project))
               (status "contracted")))
            (ok "Contract confirmed"))
          (err u3)) ;; must be solved first
    (err u4) ;; project not found
  )
)
