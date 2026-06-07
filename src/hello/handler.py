"""
Lambda handler for hello endpoint.
"""
import json
import logging
import os

logger = logging.getLogger()
logger.setLevel(logging.INFO)

ENV = os.environ.get("ENV", "dev")
SERVICE_NAME = os.environ.get("SERVICE_NAME", "serverless-app")


def lambda_handler(event: dict, context) -> dict:
    """
    API Gateway proxy integration handler.

    Args:
        event: API Gateway event object
        context: Lambda context object

    Returns:
        API Gateway response dict
    """
    logger.info("Event: %s", json.dumps(event))

    try:
        http_method = event.get("httpMethod", "UNKNOWN")
        path = event.get("path", "/")
        query_params = event.get("queryStringParameters") or {}

        name = query_params.get("name", "World")

        body = {
            "message": f"Hello, {name}!",
            "service": SERVICE_NAME,
            "env": ENV,
            "method": http_method,
            "path": path,
        }

        return _response(200, body)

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
