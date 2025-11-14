#!/usr/bin/env bash

if ! podman image exists localhost/nvpod:latest; then

    podman build -t nvpod-base -f ${PWD}/.nvpod/build_containerfile .
    [ $? -ne 0 ] && echo "Tools build failed!" && exit 1

    echo "Tools image built successfully!"
else
    echo "Tools image already exists, skipping rebuild."
fi


echo "Building development container..."
podman build -t nvpod-container -f ${PWD}/.nvpod/final_containerfile .

[ $? -ne 0 ] && echo "Development container build failed!" && exit 1


# podman start 

podman run --detach --rm \
    --name nvpod-container --userns=keep-id:uid=999,gid=999 \
    -v ${PWD}:/workspace:rw nvpod-container \
    '/usr/local/bin/nvim' --headless --listen '/workspace/.nvpod/nvim.sock' || exit 1

echo -e "\nBuild finished. Now starting nvim and neovide\n"

neovide --server=${PWD}/.nvpod/nvim.sock

#
# When execution is over 

podman stop nvpod-container 


