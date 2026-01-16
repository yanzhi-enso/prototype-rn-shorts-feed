#!/bin/bash
#
# Transcode videos to DASH and HLS using Google Cloud Transcoder API
#
# Usage:
#   ./scripts/transcode.sh <video_index>   # Transcode single video (e.g., 0 for video_00)
#   ./scripts/transcode.sh all             # Transcode all 50 videos
#
# Prerequisites:
#   - gcloud CLI installed and authenticated
#   - Transcoder API enabled: gcloud services enable transcoder.googleapis.com
#   - Proper IAM permissions for Transcoder API

set -e

BUCKET="jimmys-playground"
LOCATION="us-west2"
PROJECT=$(gcloud config get-value project 2>/dev/null)

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Create job config JSON for a single video
create_job_config() {
    local video_name=$1
    local config_file="/tmp/transcode_${video_name}.json"

    cat > "$config_file" << EOF
{
  "inputUri": "gs://${BUCKET}/videos/${video_name}.mp4",
  "outputUri": "gs://${BUCKET}/",
  "config": {
    "elementaryStreams": [
      {
        "key": "video-stream0",
        "videoStream": {
          "h264": {
            "heightPixels": 1620,
            "widthPixels": 1080,
            "bitrateBps": 4000000,
            "frameRate": 30
          }
        }
      },
      {
        "key": "audio-stream0",
        "audioStream": {
          "codec": "aac",
          "bitrateBps": 128000,
          "sampleRateHertz": 48000
        }
      }
    ],
    "muxStreams": [
      {
        "key": "dash-video",
        "container": "fmp4",
        "elementaryStreams": ["video-stream0"]
      },
      {
        "key": "dash-audio",
        "container": "fmp4",
        "elementaryStreams": ["audio-stream0"]
      },
      {
        "key": "hls-video",
        "container": "ts",
        "elementaryStreams": ["video-stream0"]
      },
      {
        "key": "hls-audio",
        "container": "ts",
        "elementaryStreams": ["audio-stream0"]
      }
    ],
    "manifests": [
      {
        "fileName": "manifest.mpd",
        "type": "DASH",
        "muxStreams": ["dash-video", "dash-audio"],
        "segmentSettings": {
          "segmentDuration": "4s"
        }
      },
      {
        "fileName": "manifest.m3u8",
        "type": "HLS",
        "muxStreams": ["hls-video", "hls-audio"],
        "segmentSettings": {
          "segmentDuration": "4s"
        }
      }
    ],
    "output": {
      "uri": "gs://${BUCKET}/dash/${video_name}/"
    }
  }
}
EOF
    echo "$config_file"
}

# Create separate DASH job config
create_dash_job_config() {
    local video_name=$1
    local config_file="/tmp/transcode_dash_${video_name}.json"

    cat > "$config_file" << EOF
{
  "inputUri": "gs://${BUCKET}/videos/${video_name}.mp4",
  "outputUri": "gs://${BUCKET}/dash/${video_name}/",
  "config": {
    "elementaryStreams": [
      {
        "key": "video-stream0",
        "videoStream": {
          "h264": {
            "heightPixels": 1620,
            "widthPixels": 1080,
            "bitrateBps": 4000000,
            "frameRate": 30,
            "gopDuration": "2s"
          }
        }
      },
      {
        "key": "audio-stream0",
        "audioStream": {
          "codec": "aac",
          "bitrateBps": 128000,
          "sampleRateHertz": 48000
        }
      }
    ],
    "muxStreams": [
      {
        "key": "video",
        "container": "fmp4",
        "elementaryStreams": ["video-stream0"],
        "segmentSettings": {
          "segmentDuration": "2s"
        }
      },
      {
        "key": "audio",
        "container": "fmp4",
        "elementaryStreams": ["audio-stream0"],
        "segmentSettings": {
          "segmentDuration": "2s"
        }
      }
    ],
    "manifests": [
      {
        "fileName": "manifest.mpd",
        "type": "DASH",
        "muxStreams": ["video", "audio"]
      }
    ]
  }
}
EOF
    echo "$config_file"
}

# Create separate HLS job config
create_hls_job_config() {
    local video_name=$1
    local config_file="/tmp/transcode_hls_${video_name}.json"

    cat > "$config_file" << EOF
{
  "inputUri": "gs://${BUCKET}/videos/${video_name}.mp4",
  "outputUri": "gs://${BUCKET}/hls/${video_name}/",
  "config": {
    "elementaryStreams": [
      {
        "key": "video-stream0",
        "videoStream": {
          "h264": {
            "heightPixels": 1620,
            "widthPixels": 1080,
            "bitrateBps": 4000000,
            "frameRate": 30,
            "gopDuration": "2s"
          }
        }
      },
      {
        "key": "audio-stream0",
        "audioStream": {
          "codec": "aac",
          "bitrateBps": 128000,
          "sampleRateHertz": 48000
        }
      }
    ],
    "muxStreams": [
      {
        "key": "video",
        "container": "ts",
        "elementaryStreams": ["video-stream0"],
        "segmentSettings": {
          "segmentDuration": "2s"
        }
      },
      {
        "key": "audio",
        "container": "ts",
        "elementaryStreams": ["audio-stream0"],
        "segmentSettings": {
          "segmentDuration": "2s"
        }
      }
    ],
    "manifests": [
      {
        "fileName": "manifest.m3u8",
        "type": "HLS",
        "muxStreams": ["video", "audio"]
      }
    ]
  }
}
EOF
    echo "$config_file"
}

# Submit a transcoding job
submit_job() {
    local config_file=$1
    local job_type=$2
    local video_name=$3

    log_info "Submitting ${job_type} job for ${video_name}..."

    gcloud transcoder jobs create \
        --location="$LOCATION" \
        --file="$config_file" \
        --format="value(name)"
}

# Transcode a single video (creates both DASH and HLS jobs)
transcode_video() {
    local index=$1
    local video_name=$(printf "video_%02d" $index)

    log_info "Processing ${video_name}..."

    # Create and submit DASH job
    local dash_config=$(create_dash_job_config "$video_name")
    local dash_job=$(submit_job "$dash_config" "DASH" "$video_name")
    log_info "DASH job created: $dash_job"

    # Create and submit HLS job
    local hls_config=$(create_hls_job_config "$video_name")
    local hls_job=$(submit_job "$hls_config" "HLS" "$video_name")
    log_info "HLS job created: $hls_job"

    # Cleanup temp files
    rm -f "$dash_config" "$hls_config"

    echo ""
}

# Check job status
check_status() {
    log_info "Checking recent transcoding jobs..."
    gcloud transcoder jobs list \
        --location="$LOCATION" \
        --limit=10 \
        --format="table(name.basename(),state,createTime)"
}

# Main
main() {
    if [ -z "$1" ]; then
        echo "Usage: $0 <video_index|all|status>"
        echo ""
        echo "Examples:"
        echo "  $0 0        # Transcode video_00 only (for testing)"
        echo "  $0 5        # Transcode video_05 only"
        echo "  $0 all      # Transcode all 50 videos"
        echo "  $0 status   # Check job status"
        exit 1
    fi

    log_info "Project: $PROJECT"
    log_info "Location: $LOCATION"
    log_info "Bucket: gs://$BUCKET"
    echo ""

    if [ "$1" == "status" ]; then
        check_status
        exit 0
    fi

    if [ "$1" == "all" ]; then
        log_info "Transcoding all 50 videos..."
        echo ""
        for i in $(seq 0 49); do
            transcode_video $i
        done
        log_info "All jobs submitted! Use '$0 status' to check progress."
    else
        # Single video
        if ! [[ "$1" =~ ^[0-9]+$ ]] || [ "$1" -lt 0 ] || [ "$1" -gt 49 ]; then
            log_error "Invalid video index. Must be 0-49."
            exit 1
        fi
        transcode_video $1
        log_info "Job submitted! Use '$0 status' to check progress."
    fi
}

main "$@"
