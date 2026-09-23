return {
	{
		"williamboman/mason.nvim",
		config = function()
			require("mason").setup({
			ensure_installed = {
				-- LSP servers
				"gopls",
				"pyright",
				"rust_analyzer",
				"clangd",
				"kotlin-lsp",
					-- Formatters
					"ruff",
					"stylua",
					"clang-format",
					"taplo",
					-- Linters
					"golangci-lint",
					"eslint",
				},
			})
		end,
	},
	{
		"mrcjkb/rustaceanvim",
		version = "^5",
		ft = "rust",
		init = function()
			vim.g.rustaceanvim = {
				server = {
					default_settings = {
						["rust-analyzer"] = {
							check = {
								command = "clippy",
							},
							cargo = {
								extraEnv = {
									DAOS_DIR = "/home/mlefebvre/workspace/daos/.nix-daos",
								},
								features = "all",
								buildScripts = { enable = true },
							},
						},
					},
				},
			}
		end,
	},
	{
		"ray-x/go.nvim",
		dependencies = {
			"ray-x/guihua.lua",
			"neovim/nvim-lspconfig",
		},
		ft = { "go", "gomod" },
		build = ':lua require("go.install").update_all_sync()',
		opts = {},
		config = function()
			require("go").setup({
				lsp_keymaps = false,
				lsp_cfg = {
					settings = {
						gopls = {
							semanticTokens = true,
						},
					},
				},
				lsp_diag_hdlr = true,
				linter = "golangci-lint", -- use golangci-lint instead of revive (default)
				linter_flags = { "--fast" }, -- optional flags
				lsp_inlay_hints = {
					enable = true,
				},
			})
			-- auto goimports on save
			vim.api.nvim_create_autocmd("BufWritePre", {
				pattern = "*.go",
				callback = function()
					require("go.format").goimports()
				end,
			})
		end,
	},
	{
		"pmizio/typescript-tools.nvim",
		dependencies = { "nvim-lua/plenary.nvim", "neovim/nvim-lspconfig" },
		opts = {
			settings = {
				complete_function_calls = true,
				tsserver_semantic_tokens = true,
				expose_as_code_action = "all",
				tsserver_file_preferences = {
					includeInlayParameterNameHints = "all",
					includeInlayReturnTypeHints = true,
					includeInlayVariableTypeHints = true,
				},
			},
		},
	},
	{
		"AlexandrosAlexiou/kotlin.nvim",
		ft = { "kotlin" },
		dependencies = {
			"williamboman/mason.nvim",
			"mason-org/mason-lspconfig.nvim",
			"stevearc/oil.nvim",
			"folke/trouble.nvim",
			-- nvim-dap is NOT a kotlin.nvim dependency. Install and configure it
			-- separately (signs, keymaps, optionally nvim-dap-ui). kotlin.nvim only
			-- registers a `kotlin` adapter and the `:KotlinDebug` command on top.
			-- See the "Debugging Support" section below for details.
		},
		config = function()
			require("kotlin").setup({
				-- Optional: Specify root markers for multi-module projects
				-- Default: { "build.gradle", "build.gradle.kts", "pom.xml", "mvnw" }
				root_markers = {
					"gradlew",
					".git",
					"mvnw",
					"settings.gradle",
				},

				-- Optional: JDK for symbol resolution (analyzing your Kotlin code)
				-- This is the JDK that your project code will be analyzed against
				-- (the server itself runs on bin/intellij-server's bundled JBR)
				-- Required for: Analyzing JDK APIs, standard library symbols, platform types
				--
				-- Usually should match your project's target JDK version
				-- Examples:
				--   macOS:   "/Library/Java/JavaVirtualMachines/jdk-17.jdk/Contents/Home"
				--   Linux:   "/usr/lib/jvm/java-17-openjdk"
				--   Windows: "C:\\Program Files\\Java\\jdk-17"
				--   SDKMAN:  os.getenv("HOME") .. "/.sdkman/candidates/java/17.0.8-tem"
				jdk_for_symbol_resolution = nil, -- Auto-detect from project

				-- Optional: Specify additional JVM arguments for the kotlin-lsp server
				jvm_args = {
					"-Xmx4g", -- Increase max heap (useful for large projects)
				},

				-- Optional: Configure inlay hints (requires kotlin-lsp v261+)
				-- All settings default to true, set to false to disable specific hints
				inlay_hints = {
					enabled = true, -- Enable inlay hints (auto-enable on LSP attach)
					parameters = true, -- Show parameter names
					parameters_compiled = true, -- Show compiled parameter names
					parameters_excluded = false, -- Show excluded parameter names
					parameters_context = false, -- Show context parameter hints
					types_property = true, -- Show property types
					types_variable = true, -- Show local variable types
					function_return = true, -- Show function return types
					function_parameter = true, -- Show function parameter types
					lambda_return = true, -- Show lambda return types
					lambda_receivers_parameters = true, -- Show lambda receivers/parameters
					value_ranges = true, -- Show value ranges
					kotlin_time = true, -- Show kotlin.time warnings
					call_chains = false, -- Show call-chain intermediate types (default false)
				},

				-- Optional: LSP-driven folding (requires kotlin-lsp v262.4739.0+)
				-- Enabled by default; set folding.enabled = false to opt out.
				folding = { enabled = true },

				-- Optional: build-importer preference (requires kotlin-lsp v262.4739.0+)
				-- Mirrors the VSCode `intellij.buildTool` setting:
				--   nil = let the server pick (default)
				--   "gradle" or "maven" = force a specific importer
				--   ""    = none (single-file / no build system)
				build_tool = "gradle",

				-- Optional: file templates for new Kotlin files (requires kotlin-lsp v262.4739.0+)
				-- When you create a new .kt file the plugin asks the server to interpolate the
				-- chosen template. Pass a table of name → Velocity template to override the
				-- defaults (Class, File, Interface, Data Class, Enum, Annotation, Object).
				-- Set { enabled = false } on the table to disable the prompt entirely.
				-- file_templates = {
				--     enabled = true,
				--     -- Class = "package ${PACKAGE_NAME}\n\nclass ${NAME} {\n\t|\n}",
				-- },
			})
		end,
	},
}
