#!/bin/sh

# sakamoto.moe screenshotter for LG TV's
# Note that this was only tested on webOS 26

savedir="/tmp"
filename="$(date '+%Y-%m-%d_%H-%M-%S')"
fileformat="png"
fullsavepath="${savedir}/${filename}.${fileformat}"
resolution_width=3840
resolution_height=2160

SAKAMOTO_TOKEN=
shorturl=false

shorturlflipper() {
    if [ ${shorturl} = "false" ]; then
        shorturl=true
    elif [ ${shorturl} = "true" ]; then
        shorturl=false
    fi
}

lgtvnotification() {
    luna-send -n 1 -f luna://com.webos.notification/createToast "{\"message\":\"${*}\"}"
}

luna-send -n 1 -f luna://com.webos.service.capture/executeOneShot \
    "{\"path\":\"${fullsavepath}\",\"method\":\"GRAPHIC\",\"format\":\"${fileformat}\",\"width\":${resolution_width},\"height\":${resolution_height}}"

# Exit if file is empty (no screenshot taken)
if [ ! -f "${fullsavepath}" ]; then
    exit
fi

# Upload file
curl --request POST \
        --form "file=@${fullsavepath}" \
        --header "shortUrl: ${shorturl}" \
        --header "token: ${SAKAMOTO_TOKEN}" \
        https://sakamoto.moe/upload \
|| lgtvnotification "Upload failed!"

# Send out desktop notifcation
lgtvnotification "${filename}.${fileformat} uploaded!"
