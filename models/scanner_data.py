from pydantic import BaseModel
import json

class ScannerData(BaseModel):
    id: str
    name: str
    data: dict

    class Config:
        json_schema = "scanner_data_schema"

    def to_dict(self):
        return json.loads(self.json())

    @classmethod
    def from_json(cls, json_str):
        return cls.parse_raw(json_str)