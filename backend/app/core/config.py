from __future__ import annotations

from functools import lru_cache

from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Application settings loaded from environment variables / .env file."""

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    app_env: str = Field(default="development")
    app_host: str = Field(default="0.0.0.0")
    app_port: int = Field(default=8000)
    log_level: str = Field(default="INFO")
    cors_origins: str = Field(default="*")

    firebase_project_id: str = Field(default="bustrack-live-2026")
    firebase_database_url: str = Field(
        default="https://bustrack-live-2026-default-rtdb.asia-southeast1.firebasedatabase.app"
    )
    firebase_storage_bucket: str = Field(
        default="bustrack-live-2026.firebasestorage.app"
    )
    firebase_credentials_path: str = Field(default="./service-account.json")
    firebase_credentials_json: str = Field(default="")

    osrm_base_url: str = Field(default="https://router.project-osrm.org")
    default_avg_speed_kmh: float = Field(default=28.0)
    geofence_radius_meters: float = Field(default=50.0)
    offline_bus_timeout_seconds: int = Field(default=60)
    history_ttl_days: int = Field(default=30)

    enable_background_workers: bool = Field(default=True)
    enable_demo_simulator: bool = Field(default=False)
    demo_simulator_interval_seconds: float = Field(default=4.0, ge=1.0, le=60.0)
    demo_simulator_idle_seconds: int = Field(default=900, ge=30, le=86400)
    rate_limit_default: str = Field(default="120/minute")
    default_tenant_id: str = Field(default="default")

    @property
    def cors_origin_list(self) -> list[str]:
        """Parse comma-separated CORS origins into a list."""
        origins = [item.strip() for item in self.cors_origins.split(",") if item.strip()]
        return origins or ["*"]


@lru_cache
def get_settings() -> Settings:
    """Return cached Settings instance."""
    return Settings()
