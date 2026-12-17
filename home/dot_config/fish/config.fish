# Preamble        ---------------------------------------------- {{{

# disable fish greeting message
set fish_greeting

set -gx SHELL /usr/bin/fish
set -gx EDITOR nvim
set -gx GOPATH $HOME/go
set -gx GOBIN $HOME/go/bin
set -gx BROWSER $HOME/.bin/browse
set -gx GPGKEY DBC876419930B2EB8447BFEFFA70B2729F47724C
set -gx FZF_DEFAULT_OPTS "--height 50%"
set -gx ZK_NOTEBOOK_DIR $HOME/Cloud/Sync/notebook
set -gx PUPPETEER_EXECUTABLE_PATH /usr/bin/google-chrome-stable
set -gx MCP_UI_VIEWER none
set -gx MISE_DEFAULT_CONFIG_FILENAME mise.local.toml
if status is-interactive
    set -gx GPG_TTY (tty)
    command -q gpg-connect-agent; and gpg-connect-agent updatestartuptty /bye >/dev/null 2>&1
end

# pi
set -gx POWERLINE_NERD_FONTS 1

# Inside tmux, hide Kitty identity to prevent graphics protocol leaks
if test -n "$TMUX"
    set -e KITTY_WINDOW_ID
end

# Locale settings
set -gx LANG en_US.UTF-8
set -gx LC_ALL en_US.UTF-8

# load sensistive environment variables
source $HOME/.env_files/core

# general env vars
set -gx NPM_PACKAGES $HOME/.npm-packages
set -gx MANPATH $NPM_PACKAGES/share/man $MANPATH
set -gx BUN_INSTALL $HOME/.bun

# PATH setup (batched for efficiency)
fish_add_path \
    $GOPATH/bin \
    ~/.local/bin \
    ~/.bin \
    ~/.cargo/bin \
    ~/.krew/bin \
    $NPM_PACKAGES/bin \
    $BUN_INSTALL/bin \
    ~/.local/share/pnpm/bin \
    ~/.local/share/mise/shims

if test "$KUBIE_ACTIVE" = 1
    set -gx KUBE_PROMPT_ENABLED 1
end

#}}}
# Bindings        ---------------------------------------------- {{{

function fish_user_key_bindings
    fzf_key_bindings
    fish_vi_key_bindings

    bind -M insert \cf accept-autosuggestion
    bind \cf accept-autosuggestion

    bind -M insert \ca aws-profile
    bind \ca aws-profile

    bind -M insert \cx "kubie ctx; commandline -f repaint"
    bind \cx "kubie ctx"

    bind -M insert \cn "kubie ns; commandline -f repaint"
    bind \cn "kubie ns"

    bind \cr _atuin_search
    bind -M insert \cr _atuin_search

    bind \cg _atuin_ai_resume
    bind -M insert \cg _atuin_ai_resume

    bind -M insert \cj history-search-forward
    bind \cj history-search-forward

    bind -M insert \ck history-search-backward
    bind \ck history-search-backward
end

# }}}
# Plugins         ---------------------------------------------- {{{

set -gx ATUIN_NOBIND true

# Load and cache a plugin's init script.
# Usage: __plugin_load <name> <bin> <init-args...>
#   name      — cache file stem (e.g. "direnv")
#   bin       — binary to check mtime against (e.g. "direnv")
#   init-args — command + args to generate the init script (e.g. "hook fish")
function __plugin_load
    set -l name $argv[1]
    set -l bin $argv[2]
    set -l args $argv[3..]
    set -l cache ~/.cache/fish/$name.fish
    if not test -f $cache; or test (command -v $bin) -nt $cache
        $bin $args >$cache
    end
    source $cache
end

if status is-interactive
    mkdir -p ~/.cache/fish
    __plugin_load direnv direnv hook fish
    __plugin_load mise mise activate fish
    __plugin_load starship starship init fish
    __plugin_load zoxide zoxide init fish
    __plugin_load fzf fzf --fish
    __plugin_load atuin atuin init fish
    fish_user_key_bindings
end

# }}}
# Aliases         ---------------------------------------------- {{{

# misc             {{{

alias jm jumpmux
alias cat bat
alias lash 'eza -l'
alias l eza
alias K 'kill -9'
alias grep rg
alias rg 'rg --smart-case'
alias vcd 'nvim -c "lua require\'telescope\'.extensions.zoxide.list{}"'
alias neogit 'nvim -c Neogit'
alias ptpython "python -m ptpython"
alias cdr "cd (tmux display-message -p '#{session_path}')"
abbr -a v nvim
abbr -a vim nvim
abbr -a -- - 'cd -'
abbr -a cz chezmoi
abbr -a cdiff 'chezmoi diff'
# abbr, not alias: conf.d/atuin-resume.fish matches the typed `atuin resume`
abbr -a resume 'atuin resume'

# }}}
# pacman           {{{

alias p 'sudo pacman'
alias pacup 'sudo pacman -Syuu'
alias punlock "sudo rm -rf /var/lib/pacman/db.lck"
alias mirrors-update 'sudo pacman-mirrors -g'
alias pi-upgrade 'pi-bolt update --all; and pi-bolt compile'

# }}}
# save_history     {{{

# sync history across fish sessions
function save_history --on-event fish_preexec
    history --save
end

alias hm 'history --merge' # read and merge history from disk

# }}}
# tmux             {{{

abbr -a t tmux
alias tmux 'tmux -f ~/.tmux/tmux.conf'
alias ts 'tmux source ~/.tmux/tmux.conf'
alias ta 'tmux attach -t'
alias tk 'tmux kill-session -t'

# }}}
# curl-trace       {{{

alias curl-trace='curl -w "@$HOME/.curl-format" -o /dev/null -s'

# }}}
# kubectl          {{{

alias k kubectl
alias kk 'kubectl krew'
alias kg 'k get'
alias ke 'k edit'
alias kd 'k describe'
alias kaf 'k apply -f'
alias kexec 'k exec -it'
alias kdebug kubectl-debug

# }}}
# notes            {{{

alias notes 'nvim +"cd ~/Cloud/Sync/notebook" +":ZkTags"'
alias daily 'zk daily'
alias tomorrow 'zk tomorrow'
alias weekly 'zk weekly'
alias backlog 'nvim ~/Cloud/Sync/notebook/backlog.md'

# }}}
# edit             {{{

alias sof 'source ~/.config/fish/config.fish'
alias fish-cache-clear 'rm -f ~/.cache/fish/*.fish'
alias sb 'source ~/.bashrc'
alias et 'nvim ~/.tmux/tmux.conf'
alias ef 'nvim ~/.config/fish/config.fish'
alias eb 'nvim ~/.bashrc'
alias ev 'nvim +"cd ~/.config/nvim/lua/raphapr" ~/.config/nvim/lua/raphapr/init.lua'
alias i3c 'nvim ~/.i3/config'
alias xmerge 'xrdb -merge ~/.Xresources'

# }}}
# git              {{{

abbr -a g git

# }}}

# }}}
# Functions       ---------------------------------------------- {{{

# copy              {{{

# copy file content, or stdin when piped (ls | copy)
function copy
    if test (count $argv) -gt 0
        cat $argv | xclip -sel clip
    else
        xclip -sel clip
    end
end

# }}}
# wallc             {{{

# gist upload com xclip funcionando
function wallc
    set -l wallpaper ~/.wallpaper.png
    if test (count $argv) -eq 0
        feh --bg-fill $wallpaper
    else
        set -l img $argv[1]
        if not test -f $img
            echo "File not found: $img"
            return 1
        end
        if not test $img = $wallpaper
            cp $img $wallpaper
        end
        feh --bg-fill $wallpaper
    end
end

# }}}
# wininfo           {{{
# get info about open windows

# copyright 2007 - 2010 Christopher Bratusek
function wininfo
    xprop | command grep -w "WM_NAME\|WM_CLASS\|WM_WINDOW_ROLE\|_NET_WM_STATE"
end

# }}}
# Systemd Shortcuts {{{

# Helper function for systemd commands
# Usage: __systemctl <system|user> <action> [service_name]
function __systemctl
    set -l scope $argv[1]
    set -l action $argv[2]
    set -l target $argv[3]

    set -l cmd
    set -l sudo_cmd

    if test "$scope" = user
        set cmd systemctl --user
    else
        set cmd systemctl
        # Actions that need sudo for system services
        if contains $action start stop restart enable disable reload
            set sudo_cmd sudo
        end
    end

    switch $action
        case start stop restart enable disable reload
            if test -n "$sudo_cmd"
                $sudo_cmd $cmd $action $target.service
            else
                $cmd $action $target.service
            end
        case status
            $cmd status $target.service
        case list
            $cmd
        case failed
            $cmd --failed
        case list-files
            $cmd list-unit-files
        case log
            if test "$scope" = user
                journalctl --user
            else
                sudo journalctl
            end
        case wants
            $cmd show -p Wants $target.target
        case analyze
            systemd-analyze $target
    end
end

# System service shortcuts (0.*)
function 0.start
    __systemctl system start $argv
end
function 0.restart
    __systemctl system restart $argv
end
function 0.stop
    __systemctl system stop $argv
end
function 0.enable
    __systemctl system enable $argv
end
function 0.disable
    __systemctl system disable $argv
end
function 0.status
    __systemctl system status $argv
end
function 0.reload
    __systemctl system reload $argv
end
function 0.list
    __systemctl system list
end
function 0.failed
    __systemctl system failed
end
function 0.list-files
    __systemctl system list-files
end
function 0.log
    __systemctl system log
end
function 0.wants
    __systemctl system wants $argv
end
function 0.analyze
    __systemctl system analyze $argv
end

# User service shortcuts (1.*)
function 1.start
    __systemctl user start $argv
end
function 1.restart
    __systemctl user restart $argv
end
function 1.stop
    __systemctl user stop $argv
end
function 1.enable
    __systemctl user enable $argv
end
function 1.disable
    __systemctl user disable $argv
end
function 1.status
    __systemctl user status $argv
end
function 1.reload
    __systemctl user reload $argv
end
function 1.list
    __systemctl user list
end
function 1.failed
    __systemctl user failed
end
function 1.list-files
    __systemctl user list-files
end
function 1.log
    __systemctl user log
end
function 1.wants
    __systemctl user wants $argv
end

# }}}
# su                {{{

function su
    /bin/su --shell=/usr/bin/fish $argv
end

# }}}
# sshagent          {{{

function __ssh_agent_is_started -d "check if ssh agent is already started"
    if begin
            test -f $SSH_ENV; and test -z "$SSH_AGENT_PID"
        end
        source $SSH_ENV >/dev/null
    end

    if test -z "$SSH_AGENT_PID"
        return 1
    end

    pgrep -x ssh-agent >/dev/null
    return $status
end

function __ssh_agent_start -d "start a new ssh agent"
    ssh-agent -c | sed 's/^echo/#echo/' >$SSH_ENV
    chmod 600 $SSH_ENV
    source $SSH_ENV >/dev/null
    true # suppress errors from setenv, i.e. set -gx
end

function sshagent --description "Start ssh-agent if not started yet, or uses already started ssh-agent."
    if test -z "$SSH_ENV"
        set -xg SSH_ENV $HOME/.ssh/environment
    end

    if not __ssh_agent_is_started
        __ssh_agent_start
    end
end

# }}}
# aws-profile       {{{

function aws-profile
    set -gx AWS_PROFILE (grep "^\[.*]" ~/.aws/config | tr -d "[]" | sed 's/profile.//g' | fzf --height 20% +m)
    commandline -f repaint
end

# }}}
# loadenv           {{{
# copied from https://github.com/berk-karaal/loadenv.fish

function loadenv
    argparse h/help print printb U/unload -- $argv
    or return 1

    if set -q _flag_help
        echo "Usage: loadenv [OPTIONS] [FILE]"
        echo ""
        echo "Export keys and values from a dotenv file."
        echo ""
        echo "Options:"
        echo "  --help, -h      Show this help message"
        echo "  --print         Print env keys (export preview)"
        echo "  --printb        Print keys with surrounding brackets"
        echo "  --unload, -U    Unexport all keys defined in the dotenv file"
        echo ""
        echo "Arguments:"
        echo "  FILE            Path to dotenv file (default: .env)"
        return 0
    end

    if test (count $argv) -gt 1
        echo "Too many arguments. Only one argument is allowed. Use --help for more information."
        return 1
    end

    set -l dotenv_file ".env"
    if test (count $argv) -eq 1
        set dotenv_file $argv[1]
    end

    if not test -f $dotenv_file
        echo "Error: File '$dotenv_file' not found in the current directory."
        return 1
    end

    set -l mode load
    if set -q _flag_print
        set mode print
    else if set -q _flag_printb
        set mode printb
    else if set -q _flag_unload
        set mode unload
    end

    set lineNumber 0

    for line in (cat $dotenv_file)
        set lineNumber (math $lineNumber + 1)

        # Skip empty lines and comment lines
        if string match -qr '^\s*$|^\s*#' $line
            continue
        end

        if not string match -qr '^[A-Za-z_][A-Za-z0-9_]*=' $line
            echo "Error: invalid declaration (line $lineNumber): $line"
            return 1
        end

        # Parse key and value
        set -l key (string split -m 1 '=' $line)[1]
        set -l after_equals_sign (string split -m 1 '=' $line)[2]

        set -l value
        set -l double_quoted_value_regex '^"(.*)"\s*(?:#.*)*$'
        set -l single_quoted_value_regex '^\'(.*)\'\s*(?:#.*)*$'
        set -l plain_value_regex '^([^\'"\s]*)\s*(?:#.*)*$'
        if string match -qgr $double_quoted_value_regex $after_equals_sign
            set value (string match -gr $double_quoted_value_regex $after_equals_sign)
        else if string match -qgr $single_quoted_value_regex $after_equals_sign
            set value (string match -gr $single_quoted_value_regex $after_equals_sign)
        else if string match -qgr $plain_value_regex $after_equals_sign
            set value (string match -gr $plain_value_regex $after_equals_sign)
        else
            echo "Error: invalid value (line $lineNumber): $line"
            return 1
        end

        switch $mode
            case print
                echo "$key=$value"
            case printb
                echo "[$key=$value]"
            case load
                set -gx $key $value
            case unload
                set -e $key
        end
    end

end

# }}}
# kubernetes prompt {{{

function kp
    if ! set -q KUBE_PROMPT_ENABLED
        export KUBE_PROMPT_ENABLED
    else
        set -e KUBE_PROMPT_ENABLED
    end
end

# }}}
# yazi              {{{

function y
    set tmp (mktemp -t "yazi-cwd.XXXXXX")
    yazi $argv --cwd-file="$tmp"
    if set cwd (command cat -- "$tmp"); and [ -n "$cwd" ]; and [ "$cwd" != "$PWD" ]
        builtin cd -- "$cwd"
    end
    rm -f -- "$tmp"
end

# }}}
# opsignin          {{{

function opsignin
    eval "$(op signin)"
end

# }}}
# vaulted           {{{

alias vshare 'xclip -selection clipboard -o | vaulted --views 1 --expires 1h'

# }}}
# review            {{{

# Review working tree changes in Neovim, or the branch when clean.
function review
    git rev-parse --is-inside-work-tree &>/dev/null; or begin
        echo "review: not inside a git repository" >&2
        return 1
    end

    if test -n "$(git status --porcelain)"
        nvim -c Review
    else
        nvim -c 'Review branch'
    end
end

# }}}
# circleci          {{{

function ci --description 'Open CircleCI pipelines for the current repo/branch'
    # Worktree directories are named after the branch, so derive the repo from origin.
    set -l url (git remote get-url origin 2>/dev/null)
    or begin
        echo "not a git repository with an origin remote" >&2
        return 1
    end
    set -l repo (string replace -r '\.git$' '' -- (path basename -- $url))
    xdg-open "https://app.circleci.com/pipelines/github/loadsmart/$repo?branch="(string escape --style=url (git rev-parse --abbrev-ref HEAD))
end

# }}}

# }}}
