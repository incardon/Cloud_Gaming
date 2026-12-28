#!/bin/bash

# Utility script for managing the Steam gaming container

set -e

COMMAND=${1:-help}

function print_help() {
    echo "Steam Gaming Container Manager"
    echo ""
    echo "Usage: $0 <command> [options]"
    echo ""
    echo "Commands:"
    echo "  build              Build the Docker image"
    echo "  start              Start the container (background)"
    echo "  stop               Stop the container"
    echo "  restart            Restart the container"
    echo "  logs               View container logs"
    echo "  shell              Open bash shell in container"
    echo "  status             Check container status"
    echo "  clean              Remove container and volume"
    echo "  gpu-info           Check GPU info inside container"
    echo "  help               Show this help message"
    echo ""
}

case "$COMMAND" in
    build)
        echo "Building Docker image..."
        docker-compose build --no-cache
        echo "✓ Build complete"
        ;;

    start)
        echo "Starting container..."
        docker-compose up -d
        echo "✓ Container started"
        echo ""
        docker-compose ps
        ;;

    stop)
        echo "Stopping container..."
        docker-compose stop
        echo "✓ Container stopped"
        ;;

    restart)
        echo "Restarting container..."
        docker-compose restart
        echo "✓ Container restarted"
        ;;

    logs)
        docker-compose logs -f ${2:-}
        ;;

    shell)
        echo "Opening shell in container..."
        docker-compose exec steam-gaming bash -l -u steam
        ;;

    status)
        echo "Container status:"
        docker-compose ps
        echo ""
        echo "Volume usage:"
        docker volume ls | grep steam-data || echo "No steam-data volume found"
        ;;

    gpu-info)
        echo "GPU Information inside container:"
        docker-compose exec steam-gaming nvidia-smi
        ;;

    clean)
        echo "⚠ WARNING: This will remove the container and game data!"
        read -p "Are you sure? (yes/no) " -n 3 -r
        echo
        if [[ $REPLY =~ ^[Yy][Ee][Ss]$ ]]; then
            docker-compose down -v
            echo "✓ Cleaned up"
        else
            echo "Cancelled"
        fi
        ;;

    help)
        print_help
        ;;

    *)
        echo "Unknown command: $COMMAND"
        echo ""
        print_help
        exit 1
        ;;
esac
