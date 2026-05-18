# CUSTESC-60137 Branch Control Repro

Repro repository for [CUSTESC-60137](https://jira.cfdata.org/browse/CUSTESC-60137), where Cloudflare Pages Branch Control only loads the first 100 repository branches.

This is a small Astro static site intended to be connected to Cloudflare Pages through GitHub.

## Commands

```sh
npm install
npm run build
```

## Branch fan-out

The included `deploy_loop.sh` is based on the Jira attachment and creates/pushes many branches. By default it deploys `dist` to Cloudflare Pages with Wrangler after each branch push.

For branch-only generation without Pages deploys:

```sh
SKIP_DEPLOY=1 ./deploy_loop.sh 160
```

For Pages deploy generation:

```sh
npm run build
./deploy_loop.sh 160
```

The script also creates a final `dev5` branch after the numbered fan-out so the branch is expected to sort beyond the first 100 results in the Branch Control dropdown.
