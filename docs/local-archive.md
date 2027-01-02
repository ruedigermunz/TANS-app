# Optional on-device archive

Packing and daily file creation run on the phone once a later hour from
the same device arrives after local midnight. The Mac pulls files and
acknowledges them via on-mac.txt. The phone still drops archived raw hours,
removes acknowledged files and logs unconfirmed days older than the 14-day
cutoff in lost.txt before removing them.

With e.g. `--dart-define=TANS_LOCAL_ARCHIVE_MIB=256` the packer copies
remaining pending days to Documents/local-days after normal cleanup. Default
zero disables copying. Copies are CRC checked before publication. Existing
copies are skipped, never rotated or acknowledged. At capacity the packer
logs skipped days and retries while still pending. Already expired or
acknowledged files are unavailable. A lost.txt entry describes the transfer
queue even if a local copy survives.

These sensitive files share phone storage and cannot protect against device
loss. Budget space separately, export securely and manage copies manually.
Turning off the flag leaves copies intact. No in-app restore is provided.
