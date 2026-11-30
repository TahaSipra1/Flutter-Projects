"""
GRIO Python Agent Runtime Configuration.
Loads environment configuration and provides the AsyncOpenAI client factory.
"""

import os
import sys
from pathlib import Path
from typing import Optional
from dotenv import load_dotenv
from openai import AsyncOpenAI

# Defensive environment path resolution: locate project root .env
_PROJECT_ROOT = Path(__file__).resolve().parent.parent
_ENV_PATH = _PROJECT_ROOT / ".env"

if _ENV_PATH.exists():
    load_dotenv(dotenv_path=_ENV_PATH)
else:
    load_dotenv()

# OpenAI / LLM API Configuration
OPENAI_BASE_URL: str = os.getenv("OPENAI_BASE_URL", "https://api.openai.com/v1").strip()
OPENAI_API_KEY: str = os.getenv("OPENAI_API_KEY", "sk-dummy-dev-key").strip()
MODEL_NAME: str = os.getenv("MODEL_NAME", "gpt-4o").strip()

# Concurrency throttling configuration (default: 6 concurrent platform agents)
DEFAULT_CONCURRENCY: int = int(os.getenv("DEFAULT_CONCURRENCY", "6"))

# Global AsyncOpenAI client instance
_client: Optional[AsyncOpenAI] = None


def get_client() -> AsyncOpenAI:
    """
    Returns a configured AsyncOpenAI client instance.
    Reuses the existing client instance if already initialized.
    """
    global _client
    if _client is None:
        try:
            _client = AsyncOpenAI(
                api_key=OPENAI_API_KEY,
                base_url=OPENAI_BASE_URL,
            )
        except Exception as exc:
            sys.stderr.write(
                f"[Config Error] Failed to initialize AsyncOpenAI client: {exc}\n"
            )
            raise
    return _client


async def close_client() -> None:
    """
    Closes the AsyncOpenAI client connection pool gracefully.
    """
    global _client
    if _client is not None:
        try:
            await _client.close()
        except Exception as exc:
            sys.stderr.write(
                f"[Config Warning] Error closing AsyncOpenAI client: {exc}\n"
            )
        finally:
            _client = None
