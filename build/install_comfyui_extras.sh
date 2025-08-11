#!/usr/bin/env bash
set -e

APT_PACKAGES=(
    #"package-1"
    #"package-2"
)

# Packages are installed after nodes so we can fix them...
PIP_PACKAGES=(
    # "opencv-python==4.7.0.72"
    # "numpy==1.26.4"
    "--upgrade huggingface_hub"
)

NODES=(
    "https://github.com/cubiq/ComfyUI_essentials"
    "https://github.com/ltdrdata/ComfyUI-Impact-Pack"
    "https://github.com/ltdrdata/ComfyUI-Impact-Subpack"
    "https://github.com/pythongosssss/ComfyUI-Custom-Scripts"
    "https://github.com/PowerHouseMan/ComfyUI-AdvancedLivePortrait"
    "https://github.com/rgthree/rgthree-comfy"
    "https://github.com/yolain/ComfyUI-Easy-Use"
    "https://github.com/kijai/ComfyUI-KJNodes"
    "https://github.com/kijai/ComfyUI-Florence2"
    "https://github.com/ssitu/ComfyUI_UltimateSDUpscale"
    "https://github.com/kijai/ComfyUI-IC-Light"
    "https://github.com/cubiq/ComfyUI_essentials"
    "https://github.com/chrisgoringe/cg-use-everywhere"
    "https://github.com/giriss/comfy-image-saver"
    "https://github.com/spacepxl/ComfyUI-Image-Filters"
    "https://github.com/lldacing/ComfyUI_BiRefNet_ll"
    "https://github.com/liusida/ComfyUI-AutoCropFaces"
    "https://github.com/ltdrdata/was-node-suite-comfyui"
    "https://github.com/huanngzh/ComfyUI-MVAdapter"
    "https://github.com/kijai/ComfyUI-FluxTrainer"
)

CHECKPOINT_MODELS=(
    #"https://huggingface.co/runwayml/stable-diffusion-v1-5/resolve/main/v1-5-pruned-emaonly.ckpt"
    #"https://huggingface.co/stabilityai/stable-diffusion-2-1/resolve/main/v2-1_768-ema-pruned.ckpt"
    #"https://huggingface.co/stabilityai/stable-diffusion-xl-base-1.0/resolve/main/sd_xl_base_1.0.safetensors"
    #"https://huggingface.co/stabilityai/stable-diffusion-xl-refiner-1.0/resolve/main/sd_xl_refiner_1.0.safetensors"
)

UNET_MODELS=(

)

LORA_MODELS=(
    #"https://civitai.com/api/download/models/16576"
)

VAE_MODELS=(
    #"https://huggingface.co/stabilityai/sd-vae-ft-ema-original/resolve/main/vae-ft-ema-560000-ema-pruned.safetensors"
    #"https://huggingface.co/stabilityai/sd-vae-ft-mse-original/resolve/main/vae-ft-mse-840000-ema-pruned.safetensors"
    #"https://huggingface.co/stabilityai/sdxl-vae/resolve/main/sdxl_vae.safetensors"
)

UPSCALE_MODELS=(
    "https://huggingface.co/Kim2091/ClearRealityV1/blob/main/4x-ClearRealityV1.pth"
)

CONTROLNET_MODELS=(
    #"https://huggingface.co/webui/ControlNet-modules-safetensors/resolve/main/control_canny-fp16.safetensors"
    #"https://huggingface.co/webui/ControlNet-modules-safetensors/resolve/main/control_depth-fp16.safetensors"
)


function build_extra_start() {
    cd /ComfyUI
    source venv/bin/activate

    build_extra_get_apt_packages
    build_extra_get_nodes
    build_extra_get_pip_packages
    build_extra_get_models \
        "/ComfyUI/models/checkpoints" \
        "${CHECKPOINT_MODELS[@]}"
    build_extra_get_models \
        "/ComfyUI/models/unet" \
        "${UNET_MODELS[@]}"
    build_extra_get_models \
        "/ComfyUI/models/loras" \
        "${LORA_MODELS[@]}"
    build_extra_get_models \
        "/ComfyUI/models/controlnet" \
        "${CONTROLNET_MODELS[@]}"
    build_extra_get_models \
        "/ComfyUI/models/vae" \
        "${VAE_MODELS[@]}"
    build_extra_get_models \
        "/ComfyUI/models/upscale_models" \
        "${UPSCALE_MODELS[@]}"

    pip3 cache purge
    deactivate
}

function build_extra_get_apt_packages() {
    if [ ${#APT_PACKAGES[@]} -gt 0 ]; then
        apt-get install -y --no-install-recommends ${APT_PACKAGES[*]}
    fi
}

function build_extra_get_nodes() {
    for repo in "${NODES[@]}"; do
        dir="${repo##*/}"
        path="/ComfyUI/custom_nodes/${dir}"
        requirements="${path}/requirements.txt"
        if [[ -d $path ]]; then
            printf "Updating node: %s...\n" "${repo}"
            ( cd "$path" && git pull )
            if [[ -e $requirements ]]; then
                pip3 install --no-cache-dir \
                    -r "$requirements"
            fi
        else
            printf "Downloading node: %s...\n" "${repo}"
            git clone "${repo}" "${path}" --recursive
            if [[ -e $requirements ]]; then
                pip3 install --no-cache-dir \
                    -r "${requirements}"
            fi
        fi
    done
}

function build_extra_get_pip_packages() {
    if [ ${#PIP_PACKAGES[@]} -gt 0 ]; then
        pip3 install --no-cache-dir \
            ${PIP_PACKAGES[*]}

    fi
}

function build_extra_get_models() {
    if [[ -n $2 ]]; then
        dir="$1"
        mkdir -p "$dir"
        shift
        arr=("$@")
        
        printf "Downloading %s model(s) to %s...\n" "${#arr[@]}" "$dir"
        for url in "${arr[@]}"; do
            printf "Downloading: %s\n" "${url}"
            build_extra_download "${url}" "${dir}"
            printf "\n"
        done
    fi
}

# Download from $1 URL to $2 file path
function build_extra_download() {
    wget -qnc --content-disposition --show-progress -e dotbytes="${3:-4M}" -P "$2" "$1"
}

build_extra_start

if [[ /ComfyUI/custom_nodes/rgthree-comfy/rgthree_config.json.default ]]; then
    # Set progress bar height 30
    sed -i 's/"height": 16/"height": 30/' /ComfyUI/custom_nodes/rgthree-comfy/rgthree_config.json.default
    sed -i '/^\s*\/\//d' /ComfyUI/custom_nodes/rgthree-comfy/rgthree_config.json.default
fi