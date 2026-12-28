# コンテナのシェル設定 (エイリアス・環境変数・競プロ用ヘルパー)。.bashrc から読み込む。

# ls (`-G` は macOS 用。GNU ls 向けに読み替え)
alias ls='ls -F --color=auto'
alias ll='ls -l'
alias la='ls -a'
alias lla='ls -l -a'
alias l='ls -1'
alias s='ls'
alias sl='ls'

# cd
alias ..='cd ../'
alias ...='cd ../../'
alias ....='cd ../../../'

# ファイル操作 (上書き・削除前に確認)
alias cp='cp -i'
alias mv='mv -i'
alias rm='rm -i'

# その他
alias ks='pwd'
alias grep='grep --color=auto'

# エディタ
export EDITOR=nvim
export VISUAL=nvim

# ojd <url>   サンプルケースを test/ にダウンロードする。
alias ojd='oj d'
