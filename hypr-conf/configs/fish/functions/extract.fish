function extract --description 'Extract archives'
    if test -z "$argv[1]"
        echo "Usage: extract <archive>"
        return 1
    end

    switch $argv[1]
        case '*.tar.gz' '*.tgz'
            tar -xzf $argv[1]
        case '*.tar.bz2' '*.tbz2'
            tar -xjf $argv[1]
        case '*.tar.xz' '*.txz'
            tar -xJf $argv[1]
        case '*.zip'
            unzip $argv[1]
        case '*.rar'
            unrar x $argv[1]
        case '*.7z'
            7z x $argv[1]
        case '*'
            echo "Unknown archive format: $argv[1]"
            return 1
    end
end
