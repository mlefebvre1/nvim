-- Workarounds for upstream Neovim bugs.
--
-- neovim/neovim#36318 / #39772: the LSP inlay-hint decoration provider caches
-- hint positions per buffer. When an edit shortens a line (or several LSP
-- clients answer out of order, e.g. rust-analyzer replying late), the cached
-- column ends up past the end of the line and the provider crashes on redraw:
--
--   Decoration provider "win" (ns=nvim.lsp.inlayhint): Invalid 'col': out of range
--
-- Fixed upstream by the inlay-hint rewrite (neovim#40569), present in nightly
-- but not in 0.12.x stable. This shim clamps out-of-range inlay-hint columns
-- instead of letting nvim_buf_set_extmark() throw. Remove once on nvim >= 0.13.
local version = vim.version()
if version.major > 0 or version.minor >= 13 then
	return
end

local inlayhint_ns = vim.api.nvim_create_namespace("nvim.lsp.inlayhint")
local set_extmark = vim.api.nvim_buf_set_extmark

vim.api.nvim_buf_set_extmark = function(bufnr, ns, row, col, opts)
	if ns == inlayhint_ns and type(col) == "number" and opts and opts.virt_text then
		local line = (vim.api.nvim_buf_get_lines(bufnr, row, row + 1, true) or {})[1] or ""
		if col > #line then
			col = #line
		end
	end
	return set_extmark(bufnr, ns, row, col, opts)
end
