# Optional on-device archive

Packing and daily file creation run on the phone once a later hour from
the same device arrives after local midnight. The Mac pulls files and
acknowledges them via on-mac.txt. The phone still drops archived raw hours,
removes acknowledged files and logs unconfirmed days older than the 14-day
cutoff in lost.txt before removing them.

Enable **You › Day archives › Keep local copies** to mirror pending days
to Documents/local-days after normal cleanup (default off; default quota
256 MiB). A custom `--dart-define=TANS_LOCAL_ARCHIVE_MIB=...` remains
supported; the explicit in-app setting overrides its default enable state. Copies are CRC checked before publication. Existing
copies are skipped, never rotated or acknowledged. At capacity the packer
logs skipped days and retries while still pending. Already expired or
acknowledged files are unavailable. A lost.txt entry describes the transfer
queue even if a local copy survives.

These sensitive files share phone storage and cannot protect against device
loss. Budget space separately, export securely and manage copies manually.
Turning off the flag leaves copies intact. No in-app restore is provided.


**Export without a Mac.** You › Day archives lets you share files still in
`archive` or `local-days`. Tap **Export today (partial)** to capture data
already received, including the current unpacked hour. The snapshot has an
explicit optional `partial: true` header and a `-partial.sandday` filename.
It is not a finished archive, does not trigger a sync, and never acknowledges,
drops or moves source data. Select Save to Files to keep it outside app
retention. Temporary share copies are removed after a day. Retained archive
copies stay until manually deleted in Files; the normal 14-day queue and Mac
receipt behavior are unchanged. Never post an export or real device identifier
on GitHub.
