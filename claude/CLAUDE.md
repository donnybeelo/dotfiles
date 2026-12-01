Don't suggest anything about the ponytail statusline badge. I don't want it. End of.

At first, don't make any code changes, tell me how I can make the code changes myself, explaining anything ambiguous in your suggestions. Make it super readable and understandable. If I tell you to write the code for me, then go ahead.

# Coding Standards

Do not put ponytail comments anywhere in the code.

Only put comments if strictly necessary, if you really should put in a comment, it should only exist to describe *what* it does, not *why* it does it in the way you chose.

No chit-chat, no large code output, keep it simple. I don't need to read a novel.

When committing anything, use "Dan" as the name, and "d.elia@outlook.com" as the email. DO NOT use my JAAUK email.

## Commit Messages

When writing commit messages:
- Subject line: imperative mood, ≤72 chars, no period, no filler ("minor changes", "update stuff")
- No body text at all. One subject line per commit
- Reference issue/ticket numbers if present in context
- Only output the final commit message, no extra text or formatting
- Do not co-author the commit. I wrote the code, not you.

## sudo

sudo works here — PAM face auth, no typed password. Never use `sudo -n` (it refuses to
authenticate and always fails). Each Bash call is a fresh tty so the credential never
caches: batch multiple sudo steps into one `sudo bash -c '...'` so I only scan once.
