;; ConsensusHub - Decentralized Community Governance Platform
;; A Bitcoin-secured platform for transparent community decision-making and democratic coordination

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_ACCESS_DENIED (err u300))
(define-constant ERR_PROPOSAL_NOT_FOUND (err u301))
(define-constant ERR_ALREADY_VOTED (err u302))
(define-constant ERR_VOTING_CLOSED (err u303))
(define-constant ERR_INSUFFICIENT_REPUTATION (err u304))
(define-constant ERR_INVALID_VOTING_PERIOD (err u305))

;; Data Variables
(define-data-var proposal-index uint u0)
(define-data-var min-reputation-threshold uint u100)
(define-data-var voting-period-blocks uint u1008) ;; ~1 week in blocks

;; Data Maps
(define-map governance-proposals
  uint
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    proposer: principal,
    start-block: uint,
    end-block: uint,
    yes-votes: uint,
    no-votes: uint,
    executed: bool,
    proposal-type: (string-ascii 20) ;; "governance", "community", "treasury"
  }
)

(define-map participant-votes
  {proposal-id: uint, participant: principal}
  {vote-choice: bool, voting-power: uint}
)

(define-map participant-reputation
  principal
  uint
)

(define-map participant-info
  principal
  {
    username: (string-ascii 50),
    bio: (string-ascii 200),
    join-block: uint,
    post-count: uint
  }
)

(define-map community-content
  uint
  {
    author: principal,
    content: (string-ascii 500),
    timestamp: uint,
    likes: uint,
    related-proposal: (optional uint)
  }
)

(define-data-var content-index uint u0)

;; Reputation Management
(define-public (bootstrap-reputation (amount uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_ACCESS_DENIED)
    (map-set participant-reputation tx-sender amount)
    (ok true)
  )
)

(define-private (award-reputation (participant principal) (amount uint))
  (let ((current-reputation (default-to u0 (map-get? participant-reputation participant))))
    (map-set participant-reputation participant (+ current-reputation amount))
    true
  )
)

(define-read-only (get-participant-reputation (participant principal))
  (default-to u0 (map-get? participant-reputation participant))
)

;; Participant Registration
(define-public (create-profile (username (string-ascii 50)) (bio (string-ascii 200)))
  (let ((current-block stacks-block-height))
    (begin
      (map-set participant-info tx-sender {
        username: username,
        bio: bio,
        join-block: current-block,
        post-count: u0
      })
      (map-set participant-reputation tx-sender u10) ;; Initial reputation
      (ok true)
    )
  )
)

(define-read-only (get-participant-info (participant principal))
  (map-get? participant-info participant)
)

;; Proposal System
(define-public (create-proposal 
  (title (string-ascii 100)) 
  (description (string-ascii 500))
  (proposal-type (string-ascii 20)))
  (let (
    (proposal-id (+ (var-get proposal-index) u1))
    (proposer-reputation (get-participant-reputation tx-sender))
    (start-block stacks-block-height)
    (end-block (+ stacks-block-height (var-get voting-period-blocks)))
  )
    (asserts! (>= proposer-reputation (var-get min-reputation-threshold)) ERR_INSUFFICIENT_REPUTATION)
    (map-set governance-proposals proposal-id {
      title: title,
      description: description,
      proposer: tx-sender,
      start-block: start-block,
      end-block: end-block,
      yes-votes: u0,
      no-votes: u0,
      executed: false,
      proposal-type: proposal-type
    })
    (var-set proposal-index proposal-id)
    (ok proposal-id)
  )
)

(define-public (submit-vote (proposal-id uint) (vote-choice bool))
  (let (
    (proposal (unwrap! (map-get? governance-proposals proposal-id) ERR_PROPOSAL_NOT_FOUND))
    (voter-reputation (get-participant-reputation tx-sender))
    (current-block stacks-block-height)
  )
    (asserts! (<= current-block (get end-block proposal)) ERR_VOTING_CLOSED)
    (asserts! (is-none (map-get? participant-votes {proposal-id: proposal-id, participant: tx-sender})) ERR_ALREADY_VOTED)
    
    ;; Record the vote
    (map-set participant-votes {proposal-id: proposal-id, participant: tx-sender} {vote-choice: vote-choice, voting-power: voter-reputation})
    
    ;; Update proposal vote counts
    (map-set governance-proposals proposal-id 
      (if vote-choice
        (merge proposal {yes-votes: (+ (get yes-votes proposal) voter-reputation)})
        (merge proposal {no-votes: (+ (get no-votes proposal) voter-reputation)})
      )
    )
    
    ;; Reward participation
    (award-reputation tx-sender u1)
    (ok true)
  )
)

;; Community Content Features
(define-public (publish-post (content (string-ascii 500)) (related-proposal (optional uint)))
  (let (
    (post-id (+ (var-get content-index) u1))
    (user-profile (unwrap! (get-participant-info tx-sender) (err u306)))
  )
    (map-set community-content post-id {
      author: tx-sender,
      content: content,
      timestamp: stacks-block-height,
      likes: u0,
      related-proposal: related-proposal
    })
    
    ;; Update user's post count
    (map-set participant-info tx-sender (merge user-profile {post-count: (+ (get post-count user-profile) u1)}))
    
    (var-set content-index post-id)
    (award-reputation tx-sender u2) ;; Reward for contributing content
    (ok post-id)
  )
)

(define-public (like-post (post-id uint))
  (let ((post (unwrap! (map-get? community-content post-id) (err u307))))
    (map-set community-content post-id (merge post {likes: (+ (get likes post) u1)}))
    (award-reputation (get author post) u1) ;; Reward post author
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-proposal (proposal-id uint))
  (map-get? governance-proposals proposal-id)
)

(define-read-only (get-vote (proposal-id uint) (participant principal))
  (map-get? participant-votes {proposal-id: proposal-id, participant: participant})
)

(define-read-only (get-post (post-id uint))
  (map-get? community-content post-id)
)

(define-read-only (get-total-proposals)
  (var-get proposal-index)
)

(define-read-only (get-total-posts)
  (var-get content-index)
)

;; Administrative functions
(define-public (set-reputation-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_ACCESS_DENIED)
    (ok (var-set min-reputation-threshold new-threshold))
  )
)

(define-public (set-voting-period (new-period uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_ACCESS_DENIED)
    (asserts! (> new-period u0) ERR_INVALID_VOTING_PERIOD)
    (ok (var-set voting-period-blocks new-period))
  )
)