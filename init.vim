" Disable the arrow keys (use hjkl instead)
nmap <left> <nop>
nmap <down> <nop>
nmap <up> <nop>
nmap <right> <nop>

" Can copy-paste more easily from and to vim
set clipboard+=unnamedplus

" Display line numbers
set number

" Set default color to catppuccin
color catppuccin

" Import lsp setting and lsp config
lua require("lsp")
lua require("org-setup")   
