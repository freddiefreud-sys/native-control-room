# Native control room

The shared board for Native's creative and account teams. It tracks jobs from brief to delivery. It keeps each client's brand kit. It turns what the team learns on each job into a brand pack the ChatGPT and Claude agents can read.

It runs on two free services, both set up in the browser. Nothing to install.

- **GitHub Pages** hosts the page.
- **Supabase** holds the data, the brand files and the team logins.

Allow about 20 minutes the first time.

## What's in this folder

| File | What it does |
|---|---|
| `index.html` | The whole app. |
| `config.js` | Your two Supabase values. You fill this in. |
| `setup.sql` | Creates the database, the security rules and the brand-files folder. You run it once in Supabase. |
| `README.md` | This guide. |

---

## Part A. Set up Supabase

**1. Create the project.**
Go to https://supabase.com and sign up. Click **New project**. Name it `native-control-room`. Set a database password and save it somewhere safe. Pick the region closest to India. Click **Create new project** and wait for it to finish.

**2. Create the database.**
In the left menu, open **SQL Editor**. Click **New query**. Open `setup.sql`, copy everything, paste it in, and click **Run**. You should see "Success. No rows returned".

**3. Check the brand-files folder.**
Open **Storage** in the left menu. You should see a bucket called `brand-files`. If it isn't there, click **New bucket**, name it `brand-files`, leave **Public bucket** off, and save.

**4. Stop strangers signing up.**
Open **Authentication**, then **Sign In / Providers**. Turn off **Allow new users to sign up**. Save. Leave the Email provider switched on.

**5. Create a login for each team member.**
Open **Authentication**, then **Users**. Click **Add user**, then **Create new user**. Enter their email and a temporary password. Tick **Auto Confirm User**. Click **Create user**. Repeat for each person. Send each person their temporary password by a private channel. They can change it from the board with **Change password**.

**6. Copy your two values.**
- **Project URL:** Project Settings, then **Data API**. Or click **Connect** at the top of the project. It looks like `https://abcdefgh.supabase.co`.
- **Publishable key:** Project Settings, then **API Keys**. It starts with `sb_publishable_`.

Never use a key that starts with `sb_secret_`. That one must stay private.

---

## Part B. Put it on GitHub

**7. Create the repository.**
On https://github.com click **New repository**. Name it `native-control-room`. Choose **Public**. Click **Create repository**.

Public is required for GitHub Pages on a free account. Only the code is public. The data, brand files and logins stay in Supabase, behind sign-in.

**8. Upload the files.**
Click **uploading an existing file**. Drag in `index.html`, `config.js`, `setup.sql` and `README.md`. Click **Commit changes**.

**9. Add your Supabase values.**
Click `config.js`, then the pencil icon to edit. Paste the Project URL and the publishable key between the quotes:

```js
window.NATIVE_CONFIG = {
  supabaseUrl: "https://abcdefgh.supabase.co",
  supabaseKey: "sb_publishable_..."
};
```

Click **Commit changes**.

**10. Switch on GitHub Pages.**
Open **Settings**, then **Pages**. Under **Build and deployment**, set **Source** to **Deploy from a branch**. Set the branch to `main` and the folder to `/ (root)`. Click **Save**.

Wait a minute or two. Refresh the page. GitHub shows the address at the top. It looks like `https://your-username.github.io/native-control-room/`.

**11. Sign in.**
Open the address. Sign in with one of the logins from step 5. Click **Add pilot client** and start.

---

## How the team uses it

1. **Brief** the Native agent in the client's ChatGPT or Claude project.
2. **Paste** the agent's final brief into the board with **Paste agent brief**. The job fills itself in. Check it and save.
3. **Move** the job across the board as work happens.
4. **Log** what the client approved and changed when the job is delivered. A new claim is only added if someone ticks that the client approved the exact wording.
5. **Re-export** the brand pack from the client's page. Upload the file to the client's ChatGPT project and Claude project. That's how the agents learn from each job.

Heavy jobs and sensitive categories (alcohol, health, finance, politics, religion) are flagged **Person leads**.

---

## Good to know

- **Free plan pause.** Supabase pauses a free project after a week with no use. If the board says the database can't be reached, open Supabase and restore the project. Daily use keeps it awake.
- **Free plan limits.** 500 MB of data, 1 GB of brand files, 50 MB per file. A text-based board uses very little. Brand files use the most.
- **Changing the app.** Edit a file on GitHub and commit. Pages republishes on its own in a minute or two.
- **Adding or removing people.** Do it in Supabase under Authentication, then Users. Deleting a user there removes their access at once.
- **Forgotten passwords.** In Supabase, delete the user and create them again with a new temporary password. Their jobs and learnings stay on the board.
- **Search engines.** The page asks search engines not to list it.
