# Release process

Releases are done on the server by a dedicated `deploy` user, not as root.

## Before the release

1. The change is merged to `main` through a pull request.
2. Mobile apps are checked against the API change: older app versions on users' phones must keep working, so endpoints are changed in a backward-compatible way first.
3. The commit that is currently running is noted, so there is a known good point to go back to.

## Release

```bash
ssh deploy@<server>
cd <app-dir>
git rev-parse --short HEAD      # note the current (known good) commit
git pull
docker compose up -d --build
docker compose ps
docker compose logs -f --since 5m backend
```

Images are built on the server from the checked-out code, so the running version is always the commit that is checked out.

## Rollback

There are no versioned image tags, so the rollback is done through git:

```bash
git checkout <last-good-commit>
docker compose up -d --build
```

Once the fix is on `main`, the server goes back to `main` with `git checkout main && git pull`.

## After the release

- Watch the backend and admin logs for errors.
- Check the admin panel and the app flows touched by the change.
