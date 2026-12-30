[[ -o interactive ]] || return 0

typeset -g _venv_trust_file="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/trusted-venvs"

venv-trusted() {
  local root
  [[ -f $_venv_trust_file ]] || return 0
  while IFS= read -r root; do
    print -r -- "${(q+)root}"
  done < "$_venv_trust_file"
}

_venv_is_trusted() {
  local root
  [[ -f $_venv_trust_file ]] || return 1
  while IFS= read -r root; do
    [[ $root == "$1" ]] && return 0
  done < "$_venv_trust_file"
  return 1
}

_venv_trust() (
  umask 077
  command -p mkdir -p -- "${_venv_trust_file:h}" &&
    print -r -- "$1" >> "$_venv_trust_file"
)

_venv_leave() {
  [[ -n $_venv_active ]] || return 0
  local bin="$_venv_active/bin"
  # A manual activation saves the previous PATH for its deactivate function.
  if [[ -n $_OLD_VIRTUAL_PATH ]]; then
    _OLD_VIRTUAL_PATH=${_OLD_VIRTUAL_PATH#"$bin:"}
  fi
  if [[ $VIRTUAL_ENV != "$_venv_active" || -z $_OLD_VIRTUAL_PATH ]]; then
    path=("${(@)path:#"$bin"}")
  fi
  if [[ $VIRTUAL_ENV == "$_venv_active" && -z $_OLD_VIRTUAL_PATH ]]; then
    unset VIRTUAL_ENV
    if (( ${+_venv_pythonhome} )); then
      export PYTHONHOME="$_venv_pythonhome"
    fi
  elif (( ${+_venv_pythonhome} )); then
    typeset -g _OLD_VIRTUAL_PYTHONHOME=$_venv_pythonhome
  fi
  unset _venv_active _venv_pythonhome
}

venv-untrust() {
  local target=${1:-$_venv_project} root tmp
  if [[ -z $target ]] || ! _venv_is_trusted "${target:A}"; then
    print -u2 "No trusted project found."
    return 1
  fi
  target=${target:A}
  tmp=$(command -p mktemp "$_venv_trust_file.XXXXXXXX") || return 1
  while IFS= read -r root; do
    [[ $root == "$target" ]] || print -r -- "$root" || return 1
  done < "$_venv_trust_file" >| "$tmp"
  command -p mv -- "$tmp" "$_venv_trust_file" || return 1
  # Keep the current visit marked as handled until we leave.
  if [[ $_venv_project == "$target" ]]; then
    _venv_leave
  fi
}

_venv_sync() {
  emulate -L zsh
  (( ZSH_SUBSHELL )) && return 0
  # Manual activation takes precedence, even for the same environment.
  if [[ -n $VIRTUAL_ENV && ( $VIRTUAL_ENV != "$_venv_active" || -n $_OLD_VIRTUAL_PATH ) ]]; then
    _venv_leave
    unset _venv_project
    return 0
  fi

  local root=${PWD:A} answer
  while [[ $root != / ]]; do
    [[ -f $root/.venv/pyvenv.cfg && -f $root/.venv/bin/python && -x $root/.venv/bin/python ]] && break
    root=${root:h}
  done
  [[ $root == / ]] && root=

  # Remember one decision per visit, including a refusal.
  [[ $root == "$_venv_project" ]] && return 0
  _venv_leave
  typeset -g _venv_project=$root
  # Colons split PATH entries and newlines split trust records.
  [[ -n $root && $root != *:* && $root != *$'\n'* ]] || return 0

  if ! _venv_is_trusted "$root"; then
    [[ -o shinstdin && -t 0 && -t 2 ]] || { unset _venv_project; return 0; }
    print -ru2 -- "Python environment: ${(q+)root}/.venv"
    read -r 'answer?Trust and activate? [y] always, [o] once, [N] skip: ' || return 0
    case $answer in
      y|Y) _venv_trust "$root" || return 0 ;;
      o|O) ;;
      *) return 0 ;;
    esac
  fi

  # Never source project code. Only expose the selected environment to child processes.
  typeset -g _venv_active="$root/.venv"
  if (( ${+PYTHONHOME} )); then
    typeset -g _venv_pythonhome=$PYTHONHOME
    unset PYTHONHOME
  fi
  export VIRTUAL_ENV="$_venv_active"
  path=("$VIRTUAL_ENV/bin" "${path[@]}")
}

autoload -Uz add-zsh-hook
add-zsh-hook chpwd _venv_sync
add-zsh-hook precmd _venv_sync
_venv_sync
