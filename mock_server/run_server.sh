#!/bin/bash
cd /home/kimhyunwoo/wallpaper/anti_grav_ws/3d_scanner_app/mock_server
python -m uvicorn main:app --host 0.0.0.0 --port 8000