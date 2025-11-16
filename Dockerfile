# 1. 베이스 이미지 선택 (Ubuntu 20.04 사용)
FROM ubuntu:20.04

# 2. 작업 디렉토리 설정
WORKDIR /app

# 3. 실행 스크립트를 먼저 복사
COPY run_yolo.sh .

# 4. (변경) apt-get 업데이트
RUN apt-get update

# 5. (변경) 기본 도구 설치 (dos2unix 등)
RUN DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    software-properties-common \
    dos2unix

# 6. (신규) Universe 저장소 추가 (OpenCV를 위함)
RUN add-apt-repository universe
RUN apt-get update

# 7. (신규) Darknet 빌드에 필요한 핵심 도구 설치
RUN DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    git \
    make \
    gcc \
    g++ \
    build-essential \
    wget \
    ca-certificates

# 8. (신규) OpenCV 라이브러리 별도 설치 (가장 의심스러웠던 부분)
RUN DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    libopencv-dev

# 9. (신규) 설치 캐시 삭제
RUN rm -rf /var/lib/apt/lists/*

# 10. 스크립트 포맷 변환 및 실행 권한 부여
RUN dos2unix run_yolo.sh
RUN chmod +x run_yolo.sh

# 11. Darknet 소스 코드 클론
RUN git clone https://github.com/pjreddie/darknet.git

# 12. Darknet 폴더로 이동 후 컴파일
WORKDIR /app/darknet
RUN make

# 13. YOLOv3 가중치 파일(weights) 다운로드
RUN wget https://pjreddie.com/media/files/yolov3.weights

# 14. 이 이미지를 실행할 때 기본으로 실행될 명령어
ENTRYPOINT ["/app/run_yolo.sh"]