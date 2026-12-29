#-------------------------------------------------------#
#           _             _ _                           #
#   _______| |__     __ _| (_) __ _ ___ ___  ___  ___   #
#  |_  / __| '_ \   / _` | | |/ _` / __/ __|/ _ \/ __|  #
#   / /\__ \ | | | | (_| | | | (_| \__ \__ \  __/\__ \  #
#  /___|___/_| |_|  \__,_|_|_|\__,_|___/___/\___||___/  #
#                                                       #
#-------------------------------------------------------#

alias sysEdit='nvim ~/.zshrc && source ~/.zshrc'
alias sysRead='cat ~/.zshrc'
alias sysExplore="sudo ncdu /"
alias orphan='sudo pacman -Rns $(pacman -Qtdq)'
alias vim='nvim'
alias gEmacs='emacsclient -c -a "nvim"'
alias tEmacs='emacsclient -t -a "nvim"'
alias df="df -h"
alias poweroff="loginctl poweroff"
alias reboot="loginctl reboot"
alias lsblk="lsblk -lf"
alias ls="ls -Ax --color=auto"
alias ll="ls -lAh --color=auto"
alias rm="rm -rf"
alias mkdir="mkdir -pv"
alias trm="trash -v"
alias cd="z"
alias ..="cd .."
alias 2b="cd ../.."
alias 3b="cd ../../.."
alias 4b="cd ../../../../"
alias 5b="cd ../../../../../"
alias cc="clang"
alias cc++="clang++"
alias pkgSearch="pacman -Qi"
alias search="pacman -Ss"
alias vcpkg="~/vcpkg/vcpkg "
alias open="xdg-open"
alias data="fastfetch"
alias dicker="docker"

phone() {
    ssh -p 8022 u0_a466@"$1"
}

# Toggle the compose project in the current directory: down if running, up otherwise.
# unalias composeUp 2>/dev/null
compose() {
    if [[ -n "$(docker compose ps -q --status running 2>/dev/null)" ]]; then
        echo "Compose is up — bringing it down..."
        docker compose down "$@"
    else
        echo "Compose is down — bringing it up..."
        docker compose up --build -d "$@"
    fi
}

# Run a command on the NVIDIA dGPU via PRIME render offload, e.g.
# `nvidia-offload steam` or a per-game Steam launch option:
# __NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia __VK_LAYER_NV_optimus=NVIDIA_only %command%
alias nvidia-offload="env __NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia __VK_LAYER_NV_optimus=NVIDIA_only "

# Switch the system timezone (offline, no geolocation).
#   setTz new-york | denver       switch directly
#   setTz other [filter]          list zones (US by default, or matching filter) + the command to use
setTz() {
    local zonedir=/usr/share/zoneinfo tz
    case "$1" in
    new-york) tz=America/New_York ;;
    denver) tz=America/Denver ;;
    other)
        local zones
        zones=$(awk '!/^#/{print $3}' "$zonedir/zone1970.tab" | sort)
        if [[ -n "$2" ]]; then
            zones=$(print -r -- "$zones" | grep -i -- "$2")
            [[ -z "$zones" ]] && {
                echo "No timezones match '$2'."
                return 1
            }
        else
            echo "US timezones (use 'setTz other <word>' to search all, e.g. 'setTz other europe'):"
            zones=$(awk '!/^#/ && $1 ~ /(^|,)US(,|$)/ {print $3}' "$zonedir/zone1970.tab" | sort)
        fi
        print -r -- "$zones" | column
        echo
        echo "To switch, run:"
        echo "  sudo ln -sf $zonedir/<Zone> /etc/localtime"
        echo "e.g.  sudo ln -sf $zonedir/America/Chicago /etc/localtime"
        return 0
        ;;
    *)
        echo "usage: setTz new-york | denver | other [filter]"
        echo "  new-york        switch to America/New_York (Eastern)"
        echo "  denver          switch to America/Denver (Mountain)"
        echo "  other [filter]  list other timezones and show the command to switch"
        echo "current: $(readlink /etc/localtime | sed "s|$zonedir/||")"
        return 1
        ;;
    esac
    sudo ln -sf "$zonedir/$tz" /etc/localtime && echo "Timezone set to $tz — $(date)"
}
