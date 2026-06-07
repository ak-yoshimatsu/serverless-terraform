"""
Lambda handler for users endpoint.
GET /users/{id}
"""
import json
import logging
import os

logger = logging.getLogger()
logger.setLevel(logging.INFO)

ENV = os.environ.get("ENV", "dev")
SERVICE_NAME = os.environ.get("SERVICE_NAME", "serverless-app")

# ダミーデータ（実際は DynamoDB などから取得）
USERS: dict[str, dict] = {
    "1": {"id": "1", "name": "Alice",   "role": "admin"},
    "2": {"id": "2", "name": "Bob",     "role": "member"},
    "3": {"id": "3", "name": "Charlie", "role": "member"},
}


def lambda_handler(event: dict, context) -> dict:
    """
    API Gateway HTTP API (v2) payload format 2.0 handler.

    Args:
        event: API Gateway v2 event object
        context: Lambda context object

    Returns:
        API Gateway response dict
    """
    logger.info("Event: %s", json.dumps(event))

    try:
        path_params = event.get("pathParameters") or {}
        user_id = path_params.get("id")

        if not user_id:
            return _response(400, {"error": "Missing path parameter: id"})

        user = USERS.get(user_id)
        if user is None:
            return _response(404, {"error": f"User '{user_id}' not found"})

        return _response(200, {"user": user, "env": ENV})

    except Exception as e:
        logger.exception("Unhandled error: %s", e)
        return _response(500, {"error": "Internal server error"})


def _response(status_code: int, body: dict) -> dict:
    return {
        "statusCode": status_code,
        "headers": {
            "Content-Type": "application/json",
            "X-Service": SERVICE_NAME,
        },
        "body": json.dumps(body, ensure_ascii=False),
    }
