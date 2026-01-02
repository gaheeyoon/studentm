# 📊 데이터베이스 스키마 (Database Schema)

> **문서 버전**: v1.0  
> **최종 수정일**: 2026-01-02  
> **프로젝트**: StudentM - 학생 관리 및 출결 관리 시스템

---

## 개요

Supabase 프리티어 제한(500MB DB, 1GB Storage)을 고려하여 최소한의 테이블과 효율적인 구조로 설계되었습니다.

---

## 테이블 구조

### 1. users (사용자)

Supabase Auth의 기본 `auth.users` 테이블을 활용하고, 추가 정보는 `profiles` 테이블에 저장합니다.

### 2. profiles (프로필)

| 컬럼명 | 타입 | 제약조건 | 설명 |
|--------|------|----------|------|
| id | UUID | PK, FK(auth.users) | 사용자 ID |
| name | VARCHAR(100) | NOT NULL | 이름 |
| email | VARCHAR(255) | NOT NULL, UNIQUE | 이메일 |
| role | VARCHAR(20) | NOT NULL | 역할 ('admin' / 'student') |
| memo | TEXT | NULLABLE | 메모 |
| is_active | BOOLEAN | DEFAULT true | 활성 상태 |
| created_at | TIMESTAMP | DEFAULT NOW() | 생성일시 |
| updated_at | TIMESTAMP | DEFAULT NOW() | 수정일시 |

> [!NOTE]
> 학생 정보에서 반(class), 학부모 연락처 정보는 제외되었습니다.

---

### 3. attendance (출결)

| 컬럼명 | 타입 | 제약조건 | 설명 |
|--------|------|----------|------|
| id | UUID | PK | 출결 ID |
| student_id | UUID | FK(profiles.id), NOT NULL | 학생 ID |
| date | DATE | NOT NULL | 출결 날짜 |
| status | VARCHAR(20) | NOT NULL | 상태 ('present' / 'absent' / 'late' / 'early_leave') |
| **check_in_time** | **TIMESTAMP** | **NULLABLE** | **출석체크 시각 (시:분:초 포함)** |
| memo | TEXT | NULLABLE | 메모 |
| modified_by | UUID | FK(profiles.id), NULLABLE | 수정자 ID |
| created_at | TIMESTAMP | DEFAULT NOW() | 생성일시 |
| updated_at | TIMESTAMP | DEFAULT NOW() | 수정일시 |

> [!IMPORTANT]
> `check_in_time` 컬럼은 학생이 출석체크를 수행한 정확한 시각을 기록합니다.  
> 이 시각은 학생과 관리자 모두 확인할 수 있습니다.

**인덱스:**
- `idx_attendance_student_date` : (student_id, date) - 학생별 날짜 조회 최적화
- `idx_attendance_date` : (date) - 날짜별 전체 조회 최적화

---

### 4. posts (게시물)

| 컬럼명 | 타입 | 제약조건 | 설명 |
|--------|------|----------|------|
| id | UUID | PK | 게시물 ID |
| author_id | UUID | FK(profiles.id), NOT NULL | 작성자 ID |
| title | VARCHAR(200) | NOT NULL | 제목 |
| **content** | **TEXT** | **NOT NULL** | **내용 (HTML 형식 저장)** |
| category | VARCHAR(50) | NULLABLE | 카테고리 |
| view_count | INTEGER | DEFAULT 0 | 조회수 |
| created_at | TIMESTAMP | DEFAULT NOW() | 생성일시 |
| updated_at | TIMESTAMP | DEFAULT NOW() | 수정일시 |

> [!IMPORTANT]
> `content` 컬럼은 HTML 에디터로 작성된 HTML 태그가 포함된 리치 텍스트를 저장합니다.  
> 지원되는 HTML 태그: `<b>`, `<i>`, `<u>`, `<ul>`, `<ol>`, `<li>`, `<a>`, `<img>`, `<table>`, `<h1>`~`<h6>`, `<p>`, `<br>` 등

**인덱스:**
- `idx_posts_created_at` : (created_at DESC) - 최신순 정렬 최적화

---

### 5. attachments (첨부파일)

| 컬럼명 | 타입 | 제약조건 | 설명 |
|--------|------|----------|------|
| id | UUID | PK | 첨부파일 ID |
| post_id | UUID | FK(posts.id), NOT NULL | 게시물 ID |
| file_name | VARCHAR(255) | NOT NULL | 원본 파일명 |
| file_path | VARCHAR(500) | NOT NULL | Storage 경로 |
| file_size | INTEGER | NOT NULL | 파일 크기 (bytes) |
| mime_type | VARCHAR(100) | NULLABLE | MIME 타입 |
| created_at | TIMESTAMP | DEFAULT NOW() | 생성일시 |

---

### 6. chat_rooms (채팅방)

| 컬럼명 | 타입 | 제약조건 | 설명 |
|--------|------|----------|------|
| id | UUID | PK | 채팅방 ID |
| student_id | UUID | FK(profiles.id), NOT NULL, UNIQUE | 학생 ID (1:1 채팅) |
| admin_id | UUID | FK(profiles.id), NOT NULL | 관리자 ID |
| created_at | TIMESTAMP | DEFAULT NOW() | 생성일시 |
| updated_at | TIMESTAMP | DEFAULT NOW() | 마지막 활동 시간 |

---

### 7. messages (메시지)

| 컬럼명 | 타입 | 제약조건 | 설명 |
|--------|------|----------|------|
| id | UUID | PK | 메시지 ID |
| room_id | UUID | FK(chat_rooms.id), NOT NULL | 채팅방 ID |
| sender_id | UUID | FK(profiles.id), NOT NULL | 발신자 ID |
| content | TEXT | NOT NULL | 메시지 내용 |
| is_read | BOOLEAN | DEFAULT false | 읽음 여부 |
| created_at | TIMESTAMP | DEFAULT NOW() | 생성일시 |

**인덱스:**
- `idx_messages_room_created` : (room_id, created_at) - 채팅방별 메시지 조회 최적화

---

## ERD (Entity Relationship Diagram)

```mermaid
erDiagram
    PROFILES {
        uuid id PK
        varchar name
        varchar email
        varchar role
        text memo
        boolean is_active
        timestamp created_at
        timestamp updated_at
    }
    
    ATTENDANCE {
        uuid id PK
        uuid student_id FK
        date date
        varchar status
        timestamp check_in_time
        text memo
        uuid modified_by FK
        timestamp created_at
        timestamp updated_at
    }
    
    POSTS {
        uuid id PK
        uuid author_id FK
        varchar title
        text content
        varchar category
        integer view_count
        timestamp created_at
        timestamp updated_at
    }
    
    ATTACHMENTS {
        uuid id PK
        uuid post_id FK
        varchar file_name
        varchar file_path
        integer file_size
        varchar mime_type
        timestamp created_at
    }
    
    CHAT_ROOMS {
        uuid id PK
        uuid student_id FK
        uuid admin_id FK
        timestamp created_at
        timestamp updated_at
    }
    
    MESSAGES {
        uuid id PK
        uuid room_id FK
        uuid sender_id FK
        text content
        boolean is_read
        timestamp created_at
    }
    
    PROFILES ||--o{ ATTENDANCE : "has"
    PROFILES ||--o{ POSTS : "writes"
    PROFILES ||--o{ CHAT_ROOMS : "participates"
    PROFILES ||--o{ MESSAGES : "sends"
    POSTS ||--o{ ATTACHMENTS : "has"
    CHAT_ROOMS ||--o{ MESSAGES : "contains"
```

---

## Supabase Storage 구조

```
storage/
├── posts/                    # 게시물 첨부파일
│   └── {post_id}/
│       └── {file_name}
└── avatars/                  # 프로필 이미지 (선택)
    └── {user_id}.jpg
```

---

## RLS (Row Level Security) 정책

### profiles
- **조회**: 관리자는 모든 프로필 조회 가능, 학생은 본인 프로필만 조회
- **수정**: 관리자는 모든 프로필 수정 가능, 학생은 본인만 수정 가능

### attendance
- **조회**: 관리자는 모든 출결 조회, 학생은 본인 출결만 조회
- **생성**: 학생은 본인 출석체크만 가능
- **수정**: 관리자만 가능

### posts
- **조회**: 모든 로그인 사용자
- **생성/수정/삭제**: 관리자만 가능

### attachments
- **조회**: 모든 로그인 사용자
- **생성/삭제**: 관리자만 가능

### chat_rooms, messages
- **조회/생성**: 해당 채팅방 참여자만

---

## 최적화 고려사항

1. **출결 데이터**: 학생당 하루 1건만 저장 (UNIQUE 제약조건)
2. **게시물 내용**: HTML 형식으로 저장하여 별도 변환 불필요
3. **채팅 메시지**: 오래된 메시지 자동 삭제 정책 고려 (Storage 절약)
4. **첨부파일**: 게시물 삭제 시 CASCADE로 함께 삭제
5. **인덱스**: 자주 사용되는 쿼리 패턴에 맞춰 인덱스 설정

---

## 테이블 수 요약

| 테이블명 | 설명 |
|----------|------|
| profiles | 사용자 프로필 (관리자/학생) |
| attendance | 출결 기록 |
| posts | 게시물 |
| attachments | 첨부파일 |
| chat_rooms | 채팅방 |
| messages | 채팅 메시지 |

**총 6개 테이블**로 프리티어에 최적화된 구조입니다.
