# D05: Integration basics

**Learn (~45 min):** Trailhead *API Basics* → <https://trailhead.salesforce.com/content/learn/modules/api_basics>

## Key ideas
| Piece | What it is | NovaHome example |
|---|---|---|
| **REST API** | Talk to a system over HTTP: GET reads, POST creates, PUT/PATCH updates, DELETE removes; data comes back as JSON | `GET /users/1` returns one user |
| **External Credential** | *How* to authenticate: protocol (OAuth, Basic, JWT, AWS SigV4, Custom) + principals (whose identity is used) | `JSONPlaceholder_EC`: Custom protocol, no secrets, one named principal `DefaultGroup` |
| **Named Credential** | *Where* to call: the base URL + which External Credential to use. Code calls `callout:Name/path`, so no URLs or passwords in code | `JSONPlaceholder` → `https://jsonplaceholder.typicode.com` |
| **Principal access** | Users can only make the callout if a permission set gives them the External Credential principal | *NovaHome Admin* → `JSONPlaceholder_EC-DefaultGroup` |
| **External Client App** | The newer replacement for Connected Apps: lets an *outside* system call *into* Salesforce with OAuth | Used later (D23 Ingestion API, D49 Agent API) |
| **OAuth flows** | Client Credentials (system to system), Authorization Code / Web Server (a user logs in), JWT Bearer (server with a certificate) | D23 and D49 use these from Postman |

## What was built
| File | Purpose |
|---|---|
| `force-app/main/default/externalCredentials/JSONPlaceholder_EC…` | External Credential (Custom protocol, no headers; the API is public) |
| `force-app/main/default/namedCredentials/JSONPlaceholder…` | Named Credential → `https://jsonplaceholder.typicode.com` |
| `force-app/main/default/permissionsets/NovaHome_Admin…` | Now also grants the principal `JSONPlaceholder_EC-DefaultGroup` |
| `scripts/apex/d05-callout.apex` | Anonymous Apex: `GET callout:JSONPlaceholder/users/1` and print name, email, city |

## Result
![Named Credential JSONPlaceholder in Setup](named-credential.png)

See [callout-output.txt](callout-output.txt): **HTTP 200**, user *Leanne Graham*, *Sincere@april.biz*, *Gwenborough*.

## Lessons
- Salesforce's External Credentials don't accept a "No Authentication" protocol in metadata; for a public API use **Custom** with no headers.
- Without the permission set's principal access, the callout fails with an error that you don't have access to the External Credential, even as an admin.

## Try it yourself (5 min, for understanding)
1. Setup → **Named Credentials** → open *JSONPlaceholder* and the *JSONPlaceholder EC* External Credential; look at the URL and the principal.
2. In VS Code open `scripts/apex/d05-callout.apex`, change `/users/1` to `/users/3`, then right-click → **SFDX: Execute Anonymous Apex with Editor Contents** (or run the `sf apex run` command at the top of the file).

## Done when
- [x] External + Named Credential created
- [x] Callout returns data (HTTP 200)
- [x] Committed + pushed · mark D05 **Done** in the Google Sheet
