#SNApp Send event Script 


SERVER="https://smart-notification-system-for-appliances.onrender.com"
DIR="$(dirname "$(readlink -f "$0")")"
MAC=$(cat "$DIR/device_serial")

if [ ! -f "$DIR/device_key" ]; then
    echo "No token found - run register_device.sh first"
    exit 1
fi

TOKEN=$(cat "$DIR/device_key")

echo "Sending event to backend..."

RESPONSE=$(curl -s -X POST $SERVER/event \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer $TOKEN" \
        -d "{\"deviceID\": \"$MAC\", \"soundName\": \"microwave\", \"timestamp\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\", \"event\": \"sound_detected\"}")

echo "Server response: $RESPONSE"
