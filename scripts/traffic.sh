#!/usr/bin/env bash
# Send N different test orders to the SNS topic (for metrics, traces and the dashboard):
#   ./scripts/traffic.sh <stack-name> [N]      default N = 10
set -euo pipefail
STACK="${1:?usage: ./scripts/traffic.sh <stack-name> [N]}"
N="${2:-10}"
export AWS_DEFAULT_REGION="${AWS_REGION:-${AWS_DEFAULT_REGION:-eu-central-1}}"
TOPIC="$(aws cloudformation describe-stacks --stack-name "$STACK" \
  --query "Stacks[0].Outputs[?OutputKey=='TopicArn'].OutputValue" --output text)"
for i in $(seq 1 "$N"); do
  aws sns publish --topic-arn "$TOPIC" --query MessageId --output text \
    --message "{\"eventType\":\"OrderPlaced\",\"orderId\":\"t-$(date +%s)-$i\",\"customer\":\"ruslan\",\"total\":10.0}" >/dev/null
  echo "sent order $i of $N"
  sleep 2
done
