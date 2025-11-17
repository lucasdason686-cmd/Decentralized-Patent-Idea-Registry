# Decentralized Patent Idea Registry 💡

On-chain registry for patentable ideas and prior-art references.

## Contract overview 🔍

The core contract is `decentralized-patent-idea-registry.clar` and provides:

- Registration of ideas with owner, title, and content hash
- Transfer of idea ownership
- Status transitions (default, published, revoked) controlled by the registry admin
- Prior-art linkage between ideas
- Optional watchers per idea

## Data model 🧱

### Globals

- `registry-admin: principal`
- `idea-count: uint`
- `default-status: uint`
- `published-status: uint`
- `revoked-status: uint`

### Maps

- `ideas`:
  - key: `{ id: uint }`
  - value: `{ owner, title, summary-hash, metadata-url, created-height, created-time, status }`
- `prior-art`:
  - key: `{ id: uint, reference: uint }`
  - value: `{ exists: bool }`
- `watchers`:
  - key: `{ id: uint, watcher: principal }`
  - value: `{ active: bool }`

## Key functions 🚀

### Admin

- `set-admin (new-admin)`
- `get-admin()`
- `get-status-codes()`

### Ideas

- `register-idea (title summary-hash metadata-url)` → `idea-id`
- `update-metadata (idea-id metadata-url)`
- `transfer-idea (idea-id new-owner)`
- `set-idea-status (idea-id new-status)`
- `get-idea (idea-id)`
- `get-idea-status (idea-id)`
- `get-idea-owner (idea-id)`
- `get-idea-summary (idea-id)`

### Prior art and watchers

- `add-prior-art (idea-id reference-id)`
- `has-prior-art (idea-id reference-id)`
- `watch-idea (idea-id)`
- `unwatch-idea (idea-id)`
- `is-watcher (idea-id who)`

### Utility

- `get-idea-count()`
- `get-current-height()`
- `get-current-time()`
- `is-admin (who)`
- `get-config()`

## Running checks ✅

From the project root:

```bash path=null start=null
clarinet check
```

## Using Clarinet console 🧪

Start the console:

```bash path=null start=null
clarinet console
```

Example session:

```clarity path=null start=null
(define-constant hash (unwrap-panic (sha256 "My first idea")))

(contract-call? .decentralized-patent-idea-registry register-idea "Novel Mechanism" hash u"ipfs://metadata-url")

(define-constant idea-id u1)

(contract-call? .decentralized-patent-idea-registry get-idea-summary idea-id)
```

## Deployment 🌐

1. Build and test locally with Clarinet.
2. Deploy the contract to your target Stacks network.
3. Connect your IP platform or registry UI to this contract to manage patentable ideas and their prior art.
