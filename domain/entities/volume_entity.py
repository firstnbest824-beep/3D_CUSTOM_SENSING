class VolumeEntity:
    def __init__(self, before: float, after: float):
        if before < 0 or after < 0:
            raise ValueError("Volumes cannot be negative")
        self.before = before
        self.after = after
        self.delta = after - before