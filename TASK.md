# TASK.md - 배수구 내부 퇴적물 부피 측정 앱 개발 기획서


---

## 📋 Executive Summary

### Goal
Android 카메라로 촬영된 배수구 내부 영상을 서버(RTX 5090 + 5080)로 실시간 전송하여 **부피 추정 알고리즘**을 통해 배수구 내부의 쓰레기 부피를 측정하는 앱 개발.

### Key Deliverables
1. **Client (Android)**: 최적화된 카메라 프레임 캡처 및 효율적인 서버 전송 파이프라인.
2. **Server (Python/FastAPI)**: RTX 5090에서 구동되는 고성능 부피 추정 API.
3. **Integration**: DeepSeek-R1 70B (`ask_ralph`)를 활용한 코드 리뷰 및 알고리즘 최적화.

---

## 🔍 Codebase Investigation Summary

### Existing Architecture
#### Android Client (Camera2 API)
- **Implementation**: `/android/app/src/main/kotlin/com/antigravity/scanner_app/NativeCameraView.kt`
- **Camera Spec**: 
  - 1920x1080 JPEG capture via `ImageReader`
  - Exposure/Focus lock capabilities
  - Background thread processing
- **Bridge**: MethodChannel to Flutter (`camera_controller.dart`)
- **Current Bottleneck**: **File-based save → Upload** (비실시간, 로컬 스토리지 의존)

#### Flutter Layer
- **Upload Service**: `lib/core/services/upload_service.dart`
  - Uses `Dio` (v5.9.1) HTTP client
  - FormData/Multipart upload
  - Progress tracking
  - **Current Target**: `https://httpbin.org/post` (Dummy endpoint)

#### Identified Gaps
1. ❌ **No streaming capability**: 현재는 JPEG 파일 저장 후 업로드만 가능.
2. ❌ **No server infrastructure**: 실제 처리 서버 미존재.
3. ❌ **No volume estimation logic**: 부피 추정 알고리즘 부재.

---

## 🏗 Architecture Design

### System Flow
```mermaid
graph LR
    A[Android Camera2] -->|JPEG 1920x1080| B[Serialization Layer]
    B -->|HTTP POST| C[Server API Gateway]
    C -->|Frame Data| D[RTX 5090: Volume Estimator]
    D -->|Depth Map + Volume| E[Blockage Probability Model]
    E -->|JSON Response| A
    
    F[DeepSeek-R1 70B] -.->|Code Review| D
    F -.->|Algorithm Optimization| E
```

### Technology Stack
#### Client (Android)
- **Camera**: Camera2 API (existing)
- **Compression**: JPEG Quality 85% (Ralph's Recommendation: balance between bandwidth and accuracy)
- **Networking**: Dio v5.9.1 + MultipartFile streaming
- **Serialization**: JSON metadata + Base64 JPEG (optional: binary stream)

#### Server (Python)
- **Framework**: FastAPI (async, high-performance)
- **GPU**: RTX 5090 (32GB) for primary inference, RTX 5080 (16GB) for load balancing
- **Volume Estimation**: 
  - **Phase 1**: MiDaS depth estimation (open-source, real-time capable)
  - **Phase 2**: Custom depth-to-volume conversion algorithm
- **Response Time Target**: 500ms per frame (Ralph's validated latency goal)

#### Integration
- **AI Review**: `ask_ralph` tool for:
  - Server code architecture review
  - GPU optimization strategies
  - Algorithm precision validation

---

## 🎯 Work Division

### Gemini 3 Flash (Writer)
**Role**: Implementation Lead
- Android client streaming optimization
- FastAPI server boilerplate and endpoint design
- Integration testing scripts

### DeepSeek-R1 70B (Reviewer via `ask_ralph`)
**Role**: Critical Reviewer
- GPU utilization analysis (5090/5080 load distribution)
- Depth estimation model selection and tuning
- Blockage probability model mathematical validation
- Scalability bottleneck identification

---

## 📅 Milestones (100 Iterations)

### Phase 1: Client Pipeline (Iterations 0-25)
**Goal**: Android에서 서버로 실시간 프레임 전송 완성

#### Iteration 0-10: Data Serialization
- [/] **0-3**: Modify `NativeCameraView.kt` to capture JPEG to memory (ByteArray) instead of file.
- [/] **4-7**: Create `StreamUploadService.dart` with Dio streaming API.
- [/] **8-10**: Implement metadata wrapper (timestamp, camera params, GPS if available).

#### Iteration 11-20: Network Optimization
- [/] **11-13**: Add connection pooling and retry logic.
- [/] **14-17**: Implement frame queue with overflow handling (drop oldest frames if server lags).
- [/] **18-20**: Add bandwidth throttling for mobile networks.

#### Iteration 21-25: Client Testing
- [/] **21-22**: Mock server for latency testing.
- [/] **23-24**: Measure throughput (frames/sec) under different network conditions.
- [/] **25**: **Ralph Review**: Client architecture and bottleneck analysis.

---

### Phase 2: Server Infrastructure (Iterations 26-50)
**Goal**: FastAPI 서버 + GPU 기반 부피 추정 로직 완성

#### Iteration 26-35: Server Setup
- [/] **26-28**: FastAPI project structure (`/app`, `/models`, `/utils`).
- [ ] **29-31**: Implement `/estimate` POST endpoint (receive JPEG + metadata).
- [ ] **32-35**: CORS, rate limiting (express-rate-limit 패턴), error handling.

#### Iteration 36-45: Volume Estimation Algorithm
- [ ] **36-38**: Integrate MiDaS depth estimation model (RTX 5090).
- [ ] **39-41**: Depth map post-processing (noise reduction, edge enhancement).
- [ ] **42-44**: Depth-to-volume conversion (camera calibration + geometric calculations).
- [ ] **45**: **Ralph Review**: Algorithm precision and GPU optimization.

#### Iteration 46-50: Response Pipeline
- [ ] **46-47**: Blockage probability heuristic (volume threshold-based MVP).
- [ ] **48-49**: JSON response formatting with debug metadata (depth map preview?).
- [ ] **50**: **Ralph Review**: End-to-end latency and scalability assessment.

---

### Phase 3: Integration & Optimization (Iterations 51-75)
**Goal**: Client-Server 통합 및 성능 최적화

#### Iteration 51-60: Integration Testing
- [ ] **51-53**: Connect Android client to live server.
- [ ] **54-57**: End-to-end latency profiling (camera capture → response).
- [ ] **58-60**: Fix integration bugs (encoding mismatches, timeout issues).

#### Iteration 61-70: GPU Load Balancing
- [ ] **61-63**: Implement model replication on RTX 5080.
- [ ] **64-66**: Add FastAPI load balancer (round-robin between 5090/5080).
- [ ] **67-70**: Stress test with concurrent requests (10, 50, 100 clients).

#### Iteration 71-75: Optimization Sprint
- [ ] **71-72**: Profile GPU memory usage and optimize batch processing.
- [ ] **73-74**: Implement frame downsampling for low-bandwidth scenarios (960x540 JPEG).
- [ ] **75**: **Ralph Review**: Production readiness and scaling strategy.

---

### Phase 4: Advanced Features & Scalability (Iterations 76-100)
**Goal**: 대규모 확장 및 고급 기능 구현

#### Iteration 76-85: Database Integration
- [ ] **76-78**: Setup PostgreSQL for session logging (timestamp, volume, blockage %).
- [ ] **79-81**: Implement historical data API for trend analysis.
- [ ] **82-85**: Add user authentication (JWT) for multi-tenant support.

#### Iteration 86-95: Machine Learning Enhancement
- [ ] **86-88**: Collect training data (labeled blockage examples).
- [ ] **89-92**: Train custom CNN for blockage classification (supplement heuristic).
- [ ] **93-95**: A/B test heuristic vs. ML model.

#### Iteration 96-100: Deployment Preparation
- [ ] **96-97**: Docker containerization (client mock, server, DB).
- [ ] **98-99**: Cloud deployment (AWS/GCP) with auto-scaling.
- [ ] **100**: **Final Ralph Review**: Architecture audit and business scaling roadmap.

---

## 🚧 Critical Constraints

### Storage Management
- **Available Space**: 383GB (as per user spec)
- **Backup Strategy**: 
  - Git commit every 5 iterations.
  - Snapshot entire workspace to `/home/kimhyunwoo/wallpaper/backups/ralph_loop_YYYYMMDD_HHMMSS/` every 25 iterations.
  
### Path Compliance
- **Workspace Root**: `/home/kimhyunwoo/wallpaper/anti_grav_ws/`
- **Server Code**: `/home/kimhyunwoo/wallpaper/anti_grav_ws/drainage_server/` (new)
- **Client Code**: `/home/kimhyunwoo/wallpaper/anti_grav_ws/3d_scanner_app/` (existing)

### Ralph Integration Points
- **Review Trigger**: End of each phase (iterations 25, 50, 75, 100)
- **Review Focus**: 
  - Architecture decisions
  - GPU utilization efficiency
  - Algorithm mathematical correctness
  - Bottleneck identification

---

## 📊 Success Metrics

### Phase 1 (Client)
- ✅ Achieve 10+ fps frame upload rate on 4G network.
- ✅ < 100ms serialization overhead.

### Phase 2 (Server)
- ✅ < 500ms inference latency per frame.
- ✅ > 90% GPU utilization on RTX 5090.

### Phase 3 (Integration)
- ✅ Support 50 concurrent clients without degradation.
- ✅ < 1% frame drop rate.

### Phase 4 (Production)
- ✅ Horizontal scaling to 500+ users.
- ✅ > 85% blockage detection accuracy.

---

## 🔧 Development Protocols

### Code Quality
- **Linting**: Android (ktlint), Python (black + pylint)
- **Testing**: Unit tests for all critical paths (>80% coverage goal)
- **Documentation**: Inline comments for complex algorithms, API spec (OpenAPI)

### Git Workflow
- **Branch**: `feature/ralph-loop-iteration-{N}` for each milestone
- **Commits**: Descriptive messages with iteration number
- **Merge**: Main branch after Ralph review approval

### Ralph Review Process
1. Gemini implements features for iteration block.
2. At review trigger, call `ask_ralph` with:
   - Code snippets (max 200 lines per call)
   - Specific questions (performance, correctness, scalability)
3. Incorporate feedback before proceeding to next phase.

---

## 🌟 Future Expansion Considerations

### Business Scalability
- **Multi-region deployment**: Edge servers in target cities (Seoul, Daegu, Busan)
- **API monetization**: Tiered pricing (free: 100 requests/day, pro: unlimited)
- **Hardware diversity**: Support for iOS, Web (WebRTC streaming)

### Technical Evolution
- **Model upgrade**: Replace MiDaS with custom-trained NeRF for higher precision
- **Real-time alerts**: WebSocket push notifications for critical blockage levels
- **AR overlay**: Visualize depth map on Android screen in real-time

---

## ✅ Acceptance Criteria

Before declaring this project complete:
1. ✅ Android client can stream 10 fps to server.
2. ✅ Server returns blockage probability within 500ms.
3. ✅ Ralph has validated architecture for 500+ user scalability.
4. ✅ All code is committed to git with proper documentation.
5. ✅ Docker deployment guide is written and tested.

---

**Approved by**: Lead Android & AI System Architect  
**Review Cycle**: Every 25 iterations via `ask_ralph`  
**Target Completion**: 100 iterations (estimated 8-12 hours for autonomous loop)

---

## 📝 Appendix: Ralph's Technical Recommendations

### From Initial Consultation
1. **Data Format**: JPEG (quality 85%) over RAW YUV for bandwidth efficiency.
2. **Latency Target**: 500ms per frame for real-time feel without GPU strain.
3. **Processing Pattern**: Streaming (not batching) for low-latency requirements.
4. **Depth Model**: MiDaS or Monodepth2 for production-ready performance.
5. **Scaling Bottleneck**: Server parallelization and network bandwidth (not algorithm accuracy).

### Critical Design Decisions
- **Single Camera**: Depth estimation from monocular input (practical for MVP).
- **Camera Calibration**: Essential for accurate volume conversion (to be implemented in Phase 2).
- **Cloud Strategy**: Auto-scaling groups for handling traffic spikes.

---

**End of TASK.md**
