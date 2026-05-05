# MCP Server Setup

MCP (Model Context Protocol) servers extend Claude Code's reach beyond the local filesystem. This template doesn't require any MCP servers, but several improve the workflow significantly.

## Recommended MCPs for this project

### 1. GitHub MCP — issue & PR awareness

Lets Claude read open issues, PRs, and review comments. Very useful when asking "fix issue #42" or "address PR feedback".

```bash
claude mcp add github -- npx -y @modelcontextprotocol/server-github
```

You'll be prompted for a GitHub personal access token. Use a fine-grained token scoped to **only this repo** with `read` access to issues, PRs, and contents.

### 2. Filesystem MCP — broader filesystem access

Sometimes you want Claude to read assets, design files, or sibling projects without manually attaching them.

```bash
claude mcp add fs -- npx -y @modelcontextprotocol/server-filesystem ~/Projects/myapp/design-assets
```

Restrict the path to the specific folder you want exposed.

### 3. Firebase MCP (only if backend = firebase)

Lets Claude query Firestore data, inspect security rules, and manage Remote Config from the chat.

Community implementations exist; check <https://github.com/modelcontextprotocol> for the current recommended one.

### 4. Supabase MCP (only if backend = supabase)

Same idea for Supabase: query tables, inspect RLS policies, manage edge functions.

```bash
claude mcp add supabase -- npx -y @supabase/mcp-server
```

Set `SUPABASE_PROJECT_REF` and `SUPABASE_ACCESS_TOKEN` in your environment.

## Design-related MCPs

There is currently **no first-party Figma MCP** that ships with Claude Code. If you start using Figma later, the recommended path is:

- **Figma Dev Mode MCP** (Figma's own beta): exposes design tokens, layer measurements, and CSS extraction. Available to paid Figma seats; check <https://www.figma.com> for the current connector setup.

For now, this template's `/design-system` skill is your design system engine — it forces token-based work without requiring any external service.

## Verifying MCP installation

```bash
claude mcp list
```

You should see the connected servers. If a server fails to connect, check the credentials in your shell environment.

## Security note

MCP servers run with your local user permissions. Only install MCPs from trusted sources, and prefer scoped credentials over broad ones. The pre-bash guard hook will block obvious dangerous commands but cannot inspect arbitrary MCP behavior.
