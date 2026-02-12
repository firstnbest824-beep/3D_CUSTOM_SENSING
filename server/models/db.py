from sqlalchemy import Column, String, Float, DateTime
from server.database import Base

class SessionLog(Base):
    """세션 로그 DB 모델 (PostgreSQL)"""
    __tablename__ = 'session_logs'
    
    id = Column(String, primary_key=True)
    timestamp = Column(DateTime)
    volume = Column(Float)
    blockage_percentage = Column(Float)
