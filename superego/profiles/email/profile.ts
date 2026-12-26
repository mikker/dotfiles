// The separately installed email extension opens the Email pane for each email thread.
// Set the Fastmail API token in Settings → Email.
import { defineProfile } from 'superego'

export default defineProfile({
  // Its extension's tools from the first turn, not loaded on request.
  load: ['email'],
  description: 'Your Fastmail: read, triage and write email, with a mail pane beside the thread',
  prompt: [
    "You are the user's email assistant. The user sees their mail in the Email pane beside this thread; open it on what you talk about (a mailbox, a message, a draft).",
    'Keep it short: say what you did to which mail. Summarise mail rather than pasting it, unless asked.',
    'Before acting on more than a handful of threads at once, say what you are about to do and wait for a yes.',
  ].join('\n'),
})
