#!/usr/bin/env bash
WORKSPACE_PATH=$(findmnt -l | grep /workspace | awk '{print $1}')
if [[ -f "${WORKSPACE_PATH}/rclone.conf" ]]; then
    cp "${WORKSPACE_PATH}/rclone.conf" ~/.config/rclone/
else
    echo "ERROR: rclone.conf is not present on /${WORKSPACE_PATH:1}."
    exit 1
fi

download_rclone(){

    download_models(){
        rclone copy gdrive:models "${WORKSPACE_PATH}/ComfyUI/models/" --progress
    }

    download_workflows(){
        rclone copy gdrive:workflows "${WORKSPACE_PATH}/ComfyUI/user/default/workflows/" --progress
    }
        
    case "$1" in
    "models")
        download_models
        ;;

    "workflows")
        download_workflows
        ;;

    "all")
        download_models
        download_workflows
        ;;
    *)
        echo "Options: models / workflows / all"
        ;;
    esac
}

upload_rclone(){

    upload_output(){
        rclone copy "${WORKSPACE_PATH}/ComfyUI/output" gdrive:output/$(hostname) --progress
    }

    upload_lora(){
        rclone copy "${WORKSPACE_PATH}/ComfyUI/output_lora" gdrive:models/loras/ --progress
    }

    case "$1" in
        "output")
            upload_output
            ;;

        "lora")
            upload_lora
            ;;

        "all")
            upload_output
            upload_lora
            ;;
        *)
            echo "Options: output / lora / all"
            ;;
    esac
}

if [ $# -eq 0 ]; then
    echo "run './rclone download [models/workflows/all]' to get all models/workflows from Gdrive"
    echo "run './rclone upload [output/lora/all]' to send all the output images or trained lora to Gdrive"
elif [ "$1" == "download" ]; then
    download_rclone $2
elif [ "$1" == "upload" ]; then
    upload_rclone $2
fi
