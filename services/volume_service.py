from entities.volume_entity import VolumeEntity
from repositories.volume_repository import IVolumeRepository

def calculate_delta(before_volume: float, after_volume: float) -> float:
    """Calculates the absolute difference between before and after volumes."""
    if before_volume < 0 or after_volume < 0:
        raise ValueError("Volumes cannot be negative.")
    return abs(after_volume - before_volume)

def is_delta_exceeded(delta: float, threshold: float = 0.5) -> bool:
    """Checks if the volume change exceeds the specified threshold."""
    return delta > threshold

class VolumeService:
    def __init__(self, volume_repository: IVolumeRepository):
        self.volume_repository = volume_repository

    def compare_volumes(self) -> VolumeEntity:
        """Compares before and after volumes using repository data."""
        volume_data = self.volume_repository.get_volume_data()
        delta = calculate_delta(volume_data.before_volume, volume_data.after_volume)
        is_exceeded = is_delta_exceeded(delta)
        return VolumeEntity(
            before_volume=volume_data.before_volume,
            after_volume=volume_data.after_volume,
            delta=delta,
            is_exceeded=is_exceeded
        )