-- ~/.config/nvim/lsp/roslyn.lua
-- Merged on top of roslyn.nvim's own lsp/roslyn.lua: only add settings here.
---@type vim.lsp.Config
return {
        settings = {
                ['csharp|background_analysis'] = {
                        dotnet_analyzer_diagnostics_scope = 'openFiles',
                        dotnet_compiler_diagnostics_scope = 'openFiles',
                },
                ['csharp|inlay_hints'] = {
                        csharp_enable_inlay_hints_for_implicit_variable_types = false,
                        csharp_enable_inlay_hints_for_implicit_object_creation = true,
                        dotnet_enable_inlay_hints_for_parameters = false,
                },
                ['csharp|symbol_search'] = {
                        dotnet_search_reference_assemblies = true,
                },
                ['csharp|completion'] = {
                        dotnet_show_name_completion_suggestions = true,
                        dotnet_show_completion_items_from_unimported_namespaces = true,
                        dotnet_provide_regex_completions = true,
                },
                ['csharp|code_lens'] = {
                        dotnet_enable_references_code_lens = false,
                },
        },
        on_attach = function(client, _)
                client.server_capabilities.semanticTokensProvider = nil
        end,
}

