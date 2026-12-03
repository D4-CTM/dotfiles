---@brief
--- https://github.com/zigtools/zls
---
--- Zig LSP implementation + Zig Language Server

return {
    cmd = { 'zls' },
    filetypes = { 'zig', 'zir' },
    root_markers = { 'zls.json', 'build.zig', '.git' },
    workspace_required = false,
    zls = {
        semantic_tokens = "none",
        completion_label_details = false,
        skip_std_references = true,
        enable_snippets = true,
        -- leave enable_build_on_save unset/false
    },
    on_attach = function(client, _)
        client.server_capabilities.semanticTokensProvider = nil
    end,
}
