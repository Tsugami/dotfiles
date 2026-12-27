set --global fake_curl_urls
set --global fake_curl_body ''
set --global fake_curl_payload /dev/null

function curl
    set --global --append fake_curl_urls $argv[-1]
    set -l output_flag (contains --index -- -o $argv)
    if test -n "$output_flag"
        cp $fake_curl_payload $argv[(math $output_flag + 1)]
        return
    end

    test -n "$fake_curl_body"; or return 22
    printf '%s\n' $fake_curl_body
end
