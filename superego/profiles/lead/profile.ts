// My Lead: Superego's own (`app:lead`), with the MCP servers I use. Nothing else: as close to stock as it gets.
import { defineProfile } from 'superego'

export default defineProfile({
  extends: 'app:lead',
  description: 'Lead, with my MCP servers',
  mcpServers: ['sentry', 'stripe'],
})
