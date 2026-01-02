# 📚 학생 관리 및 출결 관리 어플리케이션

## 프로젝트 개요

### 프로젝트명
**StudentM** - 학생 관리 및 출결 관리 시스템

### 프로젝트 목적
학원, 학교, 교육기관에서 학생들의 정보와 출결을 효율적으로 관리하고, 
관리자(선생님)와 학생 간의 원활한 소통을 지원하는 모바일 어플리케이션 개발

### 개발 기간
- 기획 및 설계: 1주
- 개발: 4주
- 테스트 및 배포: 1주
- **총 예상 기간: 6주**

---

## 기술 스택

### Frontend
| 기술 | 버전 | 용도 |
|------|------|------|
| Flutter | 3.x | 크로스플랫폼 모바일 앱 개발 |
| Dart | 3.x | 프로그래밍 언어 |
| Provider/Riverpod | Latest | 상태 관리 |

### Backend
| 기술 | 용도 |
|------|------|
| Supabase | BaaS (Backend as a Service) |
| PostgreSQL | 데이터베이스 (Supabase 내장) |
| Supabase Auth | 사용자 인증 |
| Supabase Storage | 파일 저장소 |
| Supabase Realtime | 실시간 채팅 |

---

## 사용자 유형

### 1. 관리자 (선생님)
- 전체 시스템 관리 권한
- 학생 정보 CRUD (생성/조회/수정/삭제)
- 출결 확인 및 관리
- 게시물 작성 및 파일 업로드
- 1:1 채팅 관리

### 2. 학생
- 제한된 시스템 접근 권한
- 게시판 조회 및 파일 다운로드
- 본인 출석체크
- 1:1 채팅 요청

---

## 시스템 아키텍처

```mermaid
graph TB
    subgraph "Frontend - Flutter App"
        A[로그인 화면] --> B{권한 확인}
        B -->|관리자| C[관리자 UI]
        B -->|학생| D[학생 UI]
        C --> E[학생 관리]
        C --> F[출결 관리]
        C --> G[게시판 관리]
        C --> H[채팅 관리]
        D --> I[게시판 조회]
        D --> J[출석체크]
        D --> K[채팅 요청]
    end
    
    subgraph "Backend - Supabase"
        L[Supabase Auth]
        M[PostgreSQL DB]
        N[Storage]
        O[Realtime]
    end
    
    C & D <--> L
    C & D <--> M
    C & D <--> N
    C & D <--> O
```

---

## 핵심 기능 요약

| 기능 | 관리자 | 학생 |
|------|:------:|:----:|
| 로그인/로그아웃 | ✅ | ✅ |
| 학생 정보 관리 | ✅ | ❌ |
| 출결 관리 | ✅ | ❌ |
| 출석체크 | ❌ | ✅ |
| 게시물 작성 | ✅ | ❌ |
| 게시물 조회 | ✅ | ✅ |
| 파일 업로드 | ✅ | ❌ |
| 파일 다운로드 | ✅ | ✅ |
| 채팅 관리 | ✅ | ❌ |
| 채팅 요청 | ❌ | ✅ |
| 채팅 참여 | ✅ | ✅ |

---

## Supabase 프리티어 제약사항

| 항목 | 제한 |
|------|------|
| 데이터베이스 용량 | 500MB |
| 스토리지 용량 | 1GB |
| 대역폭 | 2GB/월 |
| 동시 접속자 | 50명 |
| API 요청 | 500,000/월 |

> [!IMPORTANT]
> 프리티어 제한을 고려하여 최소한의 DB 테이블과 효율적인 API 설계가 필요합니다.

---

## 프로젝트 디렉토리 구조 (예정)

```
studentm/
├── lib/
│   ├── main.dart                 # 앱 진입점
│   ├── app/
│   │   ├── app.dart              # 앱 설정
│   │   └── routes.dart           # 라우팅
│   ├── core/
│   │   ├── constants/            # 상수
│   │   ├── theme/                # 테마
│   │   └── utils/                # 유틸리티
│   ├── data/
│   │   ├── models/               # 데이터 모델
│   │   ├── repositories/         # 레포지토리
│   │   └── services/             # Supabase 서비스
│   ├── presentation/
│   │   ├── auth/                 # 인증 화면
│   │   ├── admin/                # 관리자 화면
│   │   │   ├── students/         # 학생 관리
│   │   │   ├── attendance/       # 출결 관리
│   │   │   ├── board/            # 게시판 관리
│   │   │   └── chat/             # 채팅 관리
│   │   └── student/              # 학생 화면
│   │       ├── board/            # 게시판
│   │       ├── attendance/       # 출석체크
│   │       └── chat/             # 채팅
│   └── providers/                # 상태 관리
├── docs/                         # 문서
│   ├── PROJECT_OVERVIEW.md       # 프로젝트 개요
│   ├── FEATURE_SPEC.md           # 기능 명세서
│   └── DB_SCHEMA.md              # DB 스키마
├── supabase/                     # Supabase 설정
│   └── migrations/               # DB 마이그레이션
├── pubspec.yaml                  # 의존성
└── README.md                     # 프로젝트 설명
```
