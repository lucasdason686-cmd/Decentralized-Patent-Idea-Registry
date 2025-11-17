(define-data-var registry-admin principal tx-sender)

(define-data-var idea-count uint u0)

(define-data-var default-status uint u0)

(define-data-var published-status uint u1)

(define-data-var revoked-status uint u2)

(define-map ideas
  { id: uint }
  { owner: principal,
    title: (string-ascii 64),
    summary-hash: (buff 32),
    metadata-url: (string-utf8 256),
    created-height: uint,
    created-time: uint,
    status: uint })

(define-map prior-art
  { id: uint, reference: uint }
  { exists: bool })

(define-map watchers
  { id: uint, watcher: principal }
  { active: bool })

(define-constant err-unauthorized (err u100))
(define-constant err-idea-not-found (err u101))
(define-constant err-invalid-status (err u102))

(define-read-only (get-admin)
  (ok (var-get registry-admin)))

(define-public (set-admin (new-admin principal))
  (if (is-eq tx-sender (var-get registry-admin))
      (begin
        (var-set registry-admin new-admin)
        (ok true))
      err-unauthorized))

(define-read-only (get-status-codes)
  (ok { default: (var-get default-status),
        published: (var-get published-status),
        revoked: (var-get revoked-status) }))

(define-read-only (get-idea-count)
  (ok (var-get idea-count)))

(define-read-only (get-current-height)
  (ok stacks-block-height))

(define-read-only (get-current-time)
  (ok (default-to u0 (get-stacks-block-info? time stacks-block-height))))

(define-private (fetch-idea (idea-id uint))
  (match (map-get? ideas { id: idea-id }) idea
    (ok idea)
    err-idea-not-found))

(define-read-only (get-idea (idea-id uint))
  (fetch-idea idea-id))

(define-read-only (get-idea-status (idea-id uint))
  (match (map-get? ideas { id: idea-id }) idea
    (ok (get status idea))
    err-idea-not-found))

(define-read-only (get-idea-owner (idea-id uint))
  (match (map-get? ideas { id: idea-id }) idea
    (ok (get owner idea))
    err-idea-not-found))

(define-read-only (is-idea-owner (idea-id uint) (who principal))
  (match (map-get? ideas { id: idea-id }) idea
    (ok (is-eq who (get owner idea)))
    err-idea-not-found))

(define-read-only (has-prior-art (idea-id uint) (reference-id uint))
  (match (map-get? prior-art { id: idea-id, reference: reference-id }) entry
    (ok (get exists entry))
    (ok false)))

(define-read-only (is-watcher (idea-id uint) (who principal))
  (match (map-get? watchers { id: idea-id, watcher: who }) entry
    (ok (get active entry))
    (ok false)))

(define-public (register-idea (title (string-ascii 64)) (summary-hash (buff 32)) (metadata-url (string-utf8 256)))
  (let
    ((next-id (+ (var-get idea-count) u1))
     (h stacks-block-height)
     (t (default-to u0 (get-stacks-block-info? time stacks-block-height))))
    (begin
      (map-insert ideas
        { id: next-id }
        { owner: tx-sender,
          title: title,
          summary-hash: summary-hash,
          metadata-url: metadata-url,
          created-height: h,
          created-time: t,
          status: (var-get default-status) })
      (var-set idea-count next-id)
      (ok next-id))))

(define-public (update-metadata (idea-id uint) (metadata-url (string-utf8 256)))
  (match (map-get? ideas { id: idea-id }) idea
    (if (is-eq tx-sender (get owner idea))
        (begin
          (map-set ideas
            { id: idea-id }
            { owner: (get owner idea),
              title: (get title idea),
              summary-hash: (get summary-hash idea),
              metadata-url: metadata-url,
              created-height: (get created-height idea),
              created-time: (get created-time idea),
              status: (get status idea) })
          (ok true))
        err-unauthorized)
    err-idea-not-found))

(define-public (transfer-idea (idea-id uint) (new-owner principal))
  (match (map-get? ideas { id: idea-id }) idea
    (if (is-eq tx-sender (get owner idea))
        (begin
          (map-set ideas
            { id: idea-id }
            { owner: new-owner,
              title: (get title idea),
              summary-hash: (get summary-hash idea),
              metadata-url: (get metadata-url idea),
              created-height: (get created-height idea),
              created-time: (get created-time idea),
              status: (get status idea) })
          (ok true))
        err-unauthorized)
    err-idea-not-found))

(define-public (set-idea-status (idea-id uint) (new-status uint))
  (if (or (is-eq new-status (var-get default-status))
          (or (is-eq new-status (var-get published-status))
              (is-eq new-status (var-get revoked-status))))
      (match (map-get? ideas { id: idea-id }) idea
        (if (is-eq tx-sender (var-get registry-admin))
            (begin
              (map-set ideas
                { id: idea-id }
                { owner: (get owner idea),
                  title: (get title idea),
                  summary-hash: (get summary-hash idea),
                  metadata-url: (get metadata-url idea),
                  created-height: (get created-height idea),
                  created-time: (get created-time idea),
                  status: new-status })
              (ok true))
            err-unauthorized)
        err-idea-not-found)
      err-invalid-status))

(define-public (add-prior-art (idea-id uint) (reference-id uint))
  (match (map-get? ideas { id: idea-id }) idea
    (match (map-get? ideas { id: reference-id }) ref-idea
      (begin
        (map-set prior-art
          { id: idea-id, reference: reference-id }
          { exists: true })
        (ok true))
      err-idea-not-found)
    err-idea-not-found))

(define-public (watch-idea (idea-id uint))
  (match (map-get? ideas { id: idea-id }) idea
    (begin
      (match (map-get? watchers { id: idea-id, watcher: tx-sender }) entry
        (begin
          (map-set watchers
            { id: idea-id, watcher: tx-sender }
            { active: true })
          (ok true))
        (begin
          (map-insert watchers
            { id: idea-id, watcher: tx-sender }
            { active: true })
          (ok true))) )
    err-idea-not-found))

(define-public (unwatch-idea (idea-id uint))
  (match (map-get? watchers { id: idea-id, watcher: tx-sender }) entry
    (begin
      (map-set watchers
        { id: idea-id, watcher: tx-sender }
        { active: false })
      (ok true))
    (ok false)))

(define-read-only (get-idea-summary (idea-id uint))
  (match (map-get? ideas { id: idea-id }) idea
    (ok { owner: (get owner idea),
          status: (get status idea),
          title: (get title idea) })
    err-idea-not-found))

(define-read-only (is-admin (who principal))
  (ok (is-eq who (var-get registry-admin))))

(define-read-only (get-config)
  (ok { admin: (var-get registry-admin),
        idea-count: (var-get idea-count) }))
