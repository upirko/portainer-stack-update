#!/bin/bash

PORT_URL="$1"
API_KEY="$2"
STACK_ID="$3"
ENDPOINT="$4"

set -e

echo "Getting stack env..."
STACK_DATA=$(curl -s -k -X GET \
  -H "X-API-Key: $API_KEY" \
  "$PORT_URL/api/stacks/$STACK_ID")

echo "Getting stack file..."
STACK_FILE=$(curl -s -k -X GET \
  -H "X-API-Key: $API_KEY" \
  "$PORT_URL/api/stacks/$STACK_ID/file")

STACK_CONTENT=$(echo "$STACK_FILE" | jq -r '.StackFileContent')

if [[ "$STACK_CONTENT" == *"\\n"* ]]; then
  STACK_CONTENT=$(echo "$STACK_CONTENT" | sed 's/\\n/\n/g' | sed 's/\\"/"/g')
fi

echo "Updating stack & repulling image..."
RESPONSE=$(curl -s -k -X PUT \
  -H "X-API-Key: $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "StackFileContent": '"$(jq -n --arg content "$STACK_CONTENT" '$content')"',
    "Env": '"$(echo $STACK_DATA | jq -c '.Env')"',
    "Prune": false,
    "PullImage": true,
    "id": '$STACK_ID'
  }' \
  "$PORT_URL/api/stacks/$STACK_ID?endpointId=$ENDPOINT")

STATUS=$(echo "$RESPONSE" | jq -r '.Status')

echo "status=$STATUS" >> $GITHUB_OUTPUT