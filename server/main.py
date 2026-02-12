from fastapi import FastAPI
from fastapi.responses import JSONResponse
from fastapi import status
from sqlalchemy import create_engine
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy import Column, String, Float, DateTime
from sqlalchemy.orm import sessionmaker
from datetime import datetime

app = FastAPI()

engine = create_engine('postgresql://user:password@localhost:5432/database_name')
Base = declarative_base()

class SessionLog(Base):
    __tablename__ = 'session_logs'
    
    id = Column(String, primary_key=True)
    timestamp = Column(DateTime)
    volume = Column(Float)
    blockage_percentage = Column(Float)

Base.metadata.create_all(engine)
Session = sessionmaker(bind=engine)
session = Session()

@app.post("/api/log-session")
async def log_session(
    timestamp: str,
    volume: float,
    blockage_percentage: float
):
    try:
        parsed_timestamp = datetime.fromisoformat(timestamp)
        
        session_log = SessionLog(
            id=str(parsed_timestamp.timestamp()),
            timestamp=parsed_timestamp,
            volume=volume,
            blockage_percentage=blockage_percentage
        )
        session.add(session_log)
        session.commit()
        
        return JSONResponse(
            content={"message": "Session logged successfully"},
            status_code=status.HTTP_200_OK
        )
    except Exception as e:
        session.rollback()
        return JSONResponse(
            content={"error": str(e)},
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR
        )
    finally:
        session.close()