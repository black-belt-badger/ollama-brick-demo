# One reply, three endings

Run `./play` or `./play --mono` in a terminal at least 40 × 12.
The prompt is fixed. Every route is a recording. Nothing is sent or saved.

| Screen | Keys |
| --- | --- |
| Cloud draft | `Enter` review · `Tab` route · `q` quit |
| Local draft | `Enter` play · `Tab` route · `q` quit |
| Review | `Enter` play once · `Esc` back · `q` quit |
| Choose an ending | `Enter` finish · `Esc` stop · `x` drop · `q` quit |
| Any result | `Enter` reset · `q` quit |

The replay pauses on `Hel` until you decide.
Finish appends `lo!` once. Stop models an acknowledged reader stop.
Drop simulates EOF after HTTP 200 without a final record.
Reset keeps the route and the count of distinct endings tried in this session.
Ctrl+C exits even below the minimum terminal size.
