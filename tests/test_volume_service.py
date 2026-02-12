from unittest.mock import MagicMock
from data.services.volume_service import VolumeService
from domain.exceptions.volume_exception import VolumeComparisonError

def test_calculate_delta():
    service = VolumeService()
    
    # Test normal delta calculation
    assert service.calculate_delta(1.0, 1.5) == 0.5
    
    # Test threshold exceedance
    try:
        service.threshold = 0.4
        service.calculate_delta(1.0, 1.5)
        assert False, "Expected VolumeComparisonError"
    except VolumeComparisonError:
        pass
    
    # Test negative delta
    assert service.calculate_delta(1.5, 1.0) == -0.5

def test_compare_volumes():
    service = VolumeService()
    
    # Test valid comparison
    before_data = {'volume': 1.0}
    after_data = {'volume': 1.2}
    result = service.compare_volumes(before_data, after_data)
    assert result.before == 1.0
    assert result.after == 1.2
    
    # Test invalid data
    try:
        before_data = {'volume': -1.0}
        after_data = {'volume': 1.0}
        service.compare_volumes(before_data, after_data)
        assert False, "Expected ValueError"
    except ValueError:
        pass

    # Test exception handling
    mock_before = MagicMock(volume=1.0)
    mock_after = MagicMock(volume=2.0)
    try:
        service.threshold = 0.5
        service.compare_volumes(mock_before, mock_after)
    except VolumeComparisonError:
        pass