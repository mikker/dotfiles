// Business & ops: Help Scout, 10er, Funnymost, and Sentry.
import { defineProfile } from 'superego'

export default defineProfile({
  extends: 'user:default',
  description: 'Business & ops: Help Scout, 10er, Funnymost, and Sentry',
  prompt:
    'The tenner and funnymost tools act on production data (users, charges, refunds, billing runs). Read freely. Before anything that changes data (refunds, charges, deletes, updates), say exactly what it will do and ask the user first.',
  mcpServers: ['helpscout', 'tenner', 'funnymost', 'sentry'],
})
