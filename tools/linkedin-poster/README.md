# linkedin-poster

Human-assisted LinkedIn posting with Playwright. It opens Chrome, composes the post
(text + up to 20 images), and then **stops** so you can review it and press "Post"
yourself. `--auto-post` skips that last step if you really want it to.

## Read this first

Automating activity on LinkedIn is against their User Agreement. This tool is built to
touch the site as little as possible: a real Chrome window, a real logged-in session
that you create by hand, no scraping, no mass actions, and a human click on "Post" by
default. It still carries some risk of a temporary restriction if you post very often,
so treat it as "one post, a few times a week", not a spam cannon. Company-page posting
is not supported here (it needs `w_organization_social` API access or a separate
profile that is an admin of the page).

Your password is never asked for or stored. `npm run login` opens Chrome and *you* type
the credentials; the tool only reuses the resulting cookies from `.auth/profile`
(git-ignored). Delete that folder, or pass `--clear-profile`, to sign out.

## Setup

```bash
cd tools/linkedin-poster
npm install          # playwright-core only, uses the Chrome already on this Mac
npm run login        # opens Chrome -> sign in to LinkedIn by hand -> done
npm run check        # verifies the saved session still works
```

## Writing a post

1. Put the body in `content/post.txt` (max 3000 characters).
2. Drop images into `content/images/` — they are attached in filename order
   (`shot-01.png`, `shot-02.png`, ...). 2–20 files makes a multi-image post.
3. Preview without launching anything:

```bash
node post.js --dry-run
```

4. Compose it in the browser:

```bash
node post.js
```

The browser stays open with the draft filled in. Check the text, the image order, then
click **Post** in LinkedIn. The script notices the confirmation and exits, printing
`✔ post published`. Close the window to abandon the draft.

## Capturing images from the app

With the Flutter app running on the emulator:

```bash
./capture-emulator.sh
```

Press Enter on each screen you want to capture; type `q` when finished. Files land in
`content/images/` ready for the next post.

## Options

| Flag | Meaning |
| --- | --- |
| `--text "<body>"` | inline body, overrides the file |
| `--text-file <path>` | read the body from a file |
| `--image <path>` | attach one image (repeatable) |
| `--images a.jpg,b.jpg` | attach several |
| `--dir <path>` | content folder (default `./content`) |
| `--auto-post` | click "Post" without waiting for you |
| `--review-timeout <min>` | how long to wait for your click (default 15) |
| `--login-timeout <min>` | how long to wait for a manual sign-in (default 10) |
| `--check` | print whether the saved session is valid, then exit |
| `--login` | just open Chrome to sign in |
| `--dry-run` | print the resolved post, launch nothing |
| `--typing-delay <ms>` | per-character delay (default 0 = paste-like) |
| `--slow-mo <ms>` | delay between browser actions (default 60) |
| `--profile <path>` | Chrome profile dir (default `./.auth/profile`) |
| `--clear-profile` | wipe the saved session first |
| `--headless` | no window — you cannot review, not recommended |

## When LinkedIn redesigns the page

Every step tries a list of selectors in `lib/selectors.js`. If a step fails, the tool
writes `debug/<step>-<timestamp>.png` and `.html` and tells you which step broke. Open the
screenshot, find the button you expected, and add its selector to the matching array
(`COMPOSER_TRIGGERS`, `EDITORS`, `FILE_INPUTS`, `POST_BUTTON`, ...). Nothing else needs
to change.

Known quirks handled already:

- Hashtags and @mentions open an autocomplete popup that swallows `Enter`; the body is
  inserted with `Input.insertText` so no key events fire, and line breaks use
  `Shift+Enter`.
- The multi-image flow adds a media-editor screen, so the tool waits for its `Next`
  button to become enabled (uploads finished) before continuing.
- "Post" is matched exactly and scoped to the dialog, so it never hits "Repost" or a
  feed card's button.

## Layout

```
post.js                 CLI + flow
lib/browser.js          persistent Chrome profile, login/checkpoint handling
lib/composer.js         open composer, insert text, attach images, submit
lib/selectors.js        selector candidates (edit here when the UI changes)
lib/log.js              step logging + debug dumps
content/post.txt        the post body
content/images/         images to attach
capture-emulator.sh     adb screenshot helper
```
