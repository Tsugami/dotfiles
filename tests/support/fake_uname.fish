set --global fake_uname_kernel Darwin
set --global fake_uname_machine arm64

function uname
    switch $argv[1]
        case -s
            echo $fake_uname_kernel
        case -m
            echo $fake_uname_machine
    end
end
