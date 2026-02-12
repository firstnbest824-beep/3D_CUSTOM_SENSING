from domain.entities.volume_entity import VolumeEntity
from domain.exceptions.volume_exception import VolumeComparisonError

class VolumeService:
    def __init__(self):
        self.threshold = 0.5  # Default threshold of 0.5 units

    def calculate_delta(self, before: float, after: float) -> float:
        delta = after - before
        if abs(delta) > self.threshold:
            raise VolumeComparisonError("Volume change exceeds threshold")
        return delta

    def compare_volumes(self, before_data: dict, after_data: dict) -> VolumeEntity:
        try:
            before_volume = before_data.get('volume', 0.0)
            after_volume = after_data.get('volume', 0.0)
            
            delta = self.calculate_delta(before_volume, after_volume)
            
            return VolumeEntity(before_volume, after_volume)
            
        except Exception as e:
            raise VolumeComparisonError("Failed to compare volumes") from e