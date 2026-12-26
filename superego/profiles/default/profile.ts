// The everyday agent adds MCP servers to the installed extensions.
import { defineProfile } from 'superego'

export default defineProfile({
  description: 'default',
  mcpServers: ['sentry', 'paraframe', 'stripe'],
})
