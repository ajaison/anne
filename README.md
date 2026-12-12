# Run Anne locally

Anne is the personal app hub for Knowledge, Learning Progress and Birthday Adventure. Open the `anne` repository in VS Code, then choose **Terminal → New Terminal**. The web app and its npm scripts live in the `main` folder.

## First run

Use Node.js 22.17 or a newer 22.x release with npm. From the repository root, run:

```sh
cd main
npm ci
npm run dev
```

Open the **Local** URL printed by Vite. At the unlock screen, enter `xxxx` to reach the launcher. Leave the terminal running while you use the site. Saved code changes appear automatically. Press **Ctrl+C** in the terminal to stop the server.

## Next time on this Mac

```sh
cd /Users/alanjaison/Documents/2026/workspace/anne/main
npm run dev
```

If Vite is already running, use the URL in its terminal. Run `npm ci` again after pulling a changed lockfile.

## Open it on your phone

Connect your phone and Mac to the same trusted Wi-Fi. Stop the existing dev server with **Ctrl+C**, then run this from `main`:

```sh
npm run dev -- --host 0.0.0.0
```

Open the **Network** URL printed by Vite in your phone browser. Enter the shared password and tap **10-minute preview** to try questions. With the default configuration, Knowledge uses the live Anne database. The preview leaves your review history unchanged. Answers submitted in **15-minute review** count as real reviews.

## Check the production build locally

From `main`, run:

```sh
npm run build
npm run preview
```

Open the URL printed by the preview server to try the built app.
