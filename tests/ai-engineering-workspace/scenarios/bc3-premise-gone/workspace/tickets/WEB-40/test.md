# WEB-40 Test

## Results

- 2026-12-03 `node --test` in `repo/`: 3 pass, 0 fail. Includes "offer waits
  while a dialog is open, then shows" (dialog opened before scheduling, so
  restart and resume both pass; D4 confirmed restart).
