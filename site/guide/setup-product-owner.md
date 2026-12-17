---
next:
  text: Your role as a Product Owner
  link: /roles/product-owner
---

# Set up your computer, step by step

This page is for a Product Owner, or for anybody who does not write code.
It starts with a computer that has nothing on it, and ends with your first
brief. You do it one time.

You do not need to know what the commands mean. Each one is in a grey box.
Move the mouse over the box, and click the button at its right to copy the
whole line. Then paste it, and press <kbd>Enter</kbd>.

**You install four things:**

| Thing | What it does for you |
| --- | --- |
| Git | Keeps the history of your product: each decision, with your name |
| GitHub CLI | Signs you in to GitHub. You need it only when your team uses GitHub |
| emrys | Runs the process: briefs, decisions and the feature map |
| Claude or Codex | The agent that you talk to. It does the typing. Choose one |

**You do not install the tools of a developer.** There is no compiler, no
test tool and no database. You read sentences and make decisions. emrys
knows that, and skips each check that needs such a tool.

## Before you start

Ask a developer of your team three things:

1. **Access to the product on GitHub.** You need a GitHub account. If you
   have none, [create one](https://github.com/signup), and give your user
   name to the developer.
2. **The address of the product.** It looks like
   `https://github.com/your-company/your-product`.
3. **"Are the skills of emrys in our repository, for the agent that I use?"**
   Say if you use Claude or Codex. The skills teach the agent each step of
   the process. Keep the answer, yes or no, for step 4.

You also need an account for your agent. Claude needs a paid plan. Codex is
in the ChatGPT app, and uses your ChatGPT account. Your company can have one
for you.

On a computer of your company, an installer can ask for an administrator.
If you are not one, ask your IT team to do step 2 with you.

## Step 1: Open the command window

This is a window where you paste lines of text. You use it only for this
setup, and later for an update of emrys.

<Tabs :labels="['Mac', 'Windows']">
<template #tab-0>

1. Press <kbd>Command</kbd> and the space bar together.
2. Type `Terminal`, and press <kbd>Enter</kbd>.

To paste, press <kbd>Command</kbd> + <kbd>V</kbd>.

</template>
<template #tab-1>

1. Press the <kbd>Windows</kbd> key.
2. Type `PowerShell`, and press <kbd>Enter</kbd>.

To paste, press <kbd>Ctrl</kbd> + <kbd>V</kbd>.

</template>
</Tabs>

## Step 2: Install Git and emrys

Paste one line at a time. Wait until a line is finished before you paste
the next one: the window then shows a new empty line with the cursor.

<Tabs :labels="['Mac', 'Windows']">
<template #tab-0>

**Git.** This line installs Homebrew, a free installer for the Mac, which
also brings Git:

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

- It asks for the password of your Mac. Type it, and press
  <kbd>Enter</kbd>. **You see nothing while you type. That is normal.**
- It then asks you to press <kbd>Enter</kbd> to continue.
- It can take several minutes. At the end it shows "Next steps". You can
  ignore them.

**emrys:**

```sh
curl -fsSL https://github.com/asmorger/emrys/releases/latest/download/install.sh | sh
```

</template>
<template #tab-1>

**Git:**

```powershell
winget install --id Git.Git -e --source winget
```

If it asks you to agree to terms, type `Y`, and press <kbd>Enter</kbd>.
If Windows asks "Do you want to allow this app to make changes?", choose
**Yes**.

**GitHub CLI.** Skip this line when your team does not use GitHub:

```powershell
winget install --id GitHub.cli --source winget
```

**emrys:**

```powershell
irm https://github.com/asmorger/emrys/releases/latest/download/install.ps1 | iex
```

</template>
</Tabs>

**Now close the window, and open a new one**, as in step 1. The new window
knows the programs that you installed.

## Step 3: Sign in to GitHub

Does your team not use GitHub? Go to step 4, and ask a developer to put
the product on your computer.

On a **Mac** only, install the GitHub CLI first:

```sh
brew install gh
```

Then, on a Mac and on Windows, sign in:

```sh
gh auth login --web --git-protocol https --hostname github.com
```

1. It asks "Authenticate Git with your GitHub credentials?". Press
   <kbd>Enter</kbd> for yes.
2. It shows a code of eight characters, such as `AB12-CD34`. Copy it.
3. Press <kbd>Enter</kbd>. Your browser opens.
4. Sign in to GitHub, paste the code, and choose **Authorize**.

Go back to the window when the browser says that you are done.

## Step 4: Say who you are

Each decision that you make carries your name. Paste this line, but **do not
press <kbd>Enter</kbd> yet**. Use the arrow keys to go to the name, and
change it to yours. Keep the quotes. Then press <kbd>Enter</kbd>:

```sh
git config --global user.name "Ana Ruiz"
```

Do the same with your email address:

```sh
git config --global user.email "ana@example.com"
```

Then tell emrys that you are a Product Owner. This is the line that skips
the tools of a developer:

```sh
emrys role product-owner
```

**The skills.** Look at the answer of the developer to the third question:

- **Yes, they are in the repository.** Go to step 5. You get them with the
  product.
- **No.** Paste the line for your agent:

<Tabs :labels="['Claude', 'Codex']">
<template #tab-0>

```sh
emrys skills sync --place profile --structure claude
```

</template>
<template #tab-1>

```sh
emrys skills sync --place profile --structure agents
```

</template>
</Tabs>

::: warning Do not install the skills two times
With one copy in the repository and one on your computer, your agent can
warn you, show each skill two times, or use the older copy.
:::

## Step 5: Get your product

Paste this line, and change the address to the one that the developer gave
you. Then press <kbd>Enter</kbd>:

```sh
gh repo clone https://github.com/your-company/your-product
```

This makes a folder with the name of your product, in your home folder.
That is the folder with your name, next to Documents and Downloads.

You are done with this window. Close it.

## Step 6: Install your agent

If the app was open before this setup, quit it and open it again. It then
finds the programs that you installed.

<Tabs :labels="['Claude', 'Codex']">
<template #tab-0>

1. Download the app for
   [Mac](https://claude.ai/claude-code/desktop-download?platform=mac) or
   [Windows](https://claude.ai/claude-code/desktop-download?platform=win),
   and open the file to install it.
2. Open Claude, and sign in.
3. Choose **Code** at the top of the side bar.
4. Below the box where you type, choose **Local**. Then choose the folder
   control next to it, **Open folder…**, and the folder of your product
   from step 5.

</template>
<template #tab-1>

1. Download the [ChatGPT app](https://chatgpt.com/download/) for Mac or
   Windows, and open the file to install it. Codex is a part of it.
2. Open ChatGPT, and sign in.
3. Choose **Codex** in the side bar.
4. Add a project, and choose the folder of your product from step 5.

</template>
</Tabs>

## Step 7: Start your first brief

Say what you want, in your own words. For example:

> Start an emrys brief: customers should see the late fee on their invoice.

Your agent asks you questions, writes the text, and stops when it needs a
decision. You answer in plain words, such as "yes, proposed".

Your agent can ask for permission to run a command. A command that starts with
`emrys` is how it records your decisions. When you are not sure about one,
ask "What does this do?" before you allow it.

**Read next:** [your role as a Product Owner](/roles/product-owner), what
you decide and when.

## If something does not work

Tell your agent, in the same place where you start a brief:

> Run "emrys ready", and help me with each thing that is missing.

It checks only what a Product Owner needs, and says what to do.

| You see | Do this |
| --- | --- |
| "command not found", or "is not recognized" | Close the window, open a new one, and paste the line again |
| "Repository not found" in step 5 | Ask the developer if your GitHub account has access to the product |
| "winget is not recognized" | Install **App Installer** from the Microsoft Store. Then open a new window |
| A warning that a skill of emrys is there two times | Ask a developer which copy to keep. When it is the one in the repository, say to your agent: "Remove the skills of emrys from my home folder, and keep the ones in this project" |
| The password is refused on a Mac | Your account is not an administrator of the Mac. Ask your IT team |

## Later

- **A new version of emrys.** Paste the line of emrys of step 2 again. If you
  installed the skills in step 4, paste that line again too. If they are in
  the repository, a developer updates them.
- **The other agent too.** Do step 4 and step 6 again, with the other tab.
- **An agent that is not here**, such as Pi: see
  [Install in your harness](./harnesses).
