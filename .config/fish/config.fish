# if status is-interactive
#     # Commands to run in interactive sessions can go here
#     set -Ux QT_QPA_PLATFORMTHEME qt6ct
# end
alias ls="eza --icons"
alias grep="rg"
alias cd='z'
alias organize="python /home/tept/Projects/Downloads_Organizer/main.py"

# export QT_QPA_PLATFORMTHEME=kde
fastfetch
set -U fish_greeting ""
zoxide init fish | source

# pnpm
set -gx PNPM_HOME "/home/tept/.local/share/pnpm"
if not string match -q -- $PNPM_HOME $PATH
  set -gx PATH "$PNPM_HOME" $PATH
end
# pnpm end
