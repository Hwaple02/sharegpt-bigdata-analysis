# ShareGPT Big Data Analysis

## 프로젝트 개요

본 프로젝트는 공개 대화형 AI 데이터셋인 ShareGPT 데이터를 활용하여 실제 사용자들의 ChatGPT 사용 패턴을 분석하는 빅데이터 분석 프로젝트이다.

주요 분석 목표

* 사용자는 어떤 목적으로 ChatGPT를 사용하는가?
* 질문 유형에 따라 GPT 응답 길이는 어떻게 달라지는가?
* 사용자는 AI와 얼마나 긴 대화를 이어가는가?
* 실제 대화형 AI 사용 패턴은 어떤 특징을 가지는가?

---

# 기술 스택

| 구성 요소  | 기술              |
| ------ | --------------- |
| 데이터 수집 | Bash, wget      |
| 분산 저장  | HDFS            |
| 데이터 처리 | Apache Spark    |
| 저장 포맷  | Parquet         |
| 데이터 분석 | Apache Hive     |
| 시각화    | Apache Zeppelin |
| 자동화    | Shell Script    |

---

# 데이터셋

Dataset: ShareGPT52K

Source:
https://huggingface.co/datasets/RyokoAI/ShareGPT52K

원본 데이터 구성

| 파일                | 크기      |
| ----------------- | ------- |
| sg_90k_part1.json | 약 879MB |
| sg_90k_part2.json | 약 890MB |
| 총 데이터             | 약 1.7GB |

프로젝트에서는 약 7,000개의 대화를 랜덤 샘플링하여 사용하였습니다.

샘플 데이터 크기

* 약 125MB


---

# 시스템 아키텍처

<img src="./img/architecture.png">

---

# 프로젝트 구조

```text
sharegpt_project/

├── run_pipeline.sh
├── run_analysis.sh
│
├── data/
│   ├── raw/
│   └── sample/
│
├── src/
│   ├── ingest/
│   │   └── make_sample.py
│   │
│   ├── pipeline/
│   │   └── preprocess.py
│   │
│   └── analyze/
│       ├── create_table.sql
│       └── analysis.sql
│
├── results/
│   └── hive_analysis_result.txt
│
└── README.md
```

---

# 실행 방법

## 1. 데이터 수집 및 전처리

```bash
chmod +x run_pipeline.sh

./run_pipeline.sh
```

수행 내용

1. ShareGPT 데이터 다운로드
2. 랜덤 샘플링
3. HDFS 업로드
4. Spark 전처리
5. Parquet 생성

---

## 2. Hive 테이블 생성

```bash
hive -f src/analyze/create_table.sql
```

---

## 3. 데이터 분석

```bash
chmod +x run_analysis.sh

./run_analysis.sh
```

분석 결과는 아래 파일에 저장된다.

```text
results/hive_analysis_result.txt
```

---

# 분석 질문

## Q1. 사용자는 어떤 목적으로 ChatGPT를 사용하는가?

질문 유형별 메시지 수 분석

사용 SQL

* GROUP BY
* COUNT

---

## Q2. 질문 유형에 따라 GPT 응답 길이는 어떻게 달라지는가?

질문 유형별 평균 응답 길이 분석

사용 SQL

* GROUP BY
* AVG

---

## Q3. 사용자는 얼마나 긴 대화를 이어가는가?

대화 Turn 수 분포 분석

사용 SQL

* Subquery
* GROUP BY

---

## Q4. 질문 길이와 응답 길이의 관계는 무엇인가?

사용자 질문과 GPT 응답을 JOIN하여 분석

사용 SQL

* WITH
* JOIN
* AVG

---

# 주요 결과

## 질문 유형 분포

* Other 유형이 가장 많음
* Programming과 Explanation 비중이 높음
* Summary 요청은 상대적으로 적음

---

## 응답 길이 분석

* Summary 질문이 가장 긴 응답을 생성
* Programming 질문 역시 매우 긴 응답을 생성
* 일반 질문(other)은 상대적으로 짧은 응답 생성

---

## 대화 길이 분석

* 대부분의 대화는 2~10 turn 이내에 종료
* 일부 사용자는 수백 turn 이상의 장기 대화를 수행

---

# 과제 요구사항 충족 여부

| 요구사항              | 충족 |
| ----------------- | -- |
| 데이터 수집 단계 포함      | O  |
| 100MB 이상 데이터 사용   | O  |
| 자동화 파이프라인         | O  |
| Spark 사용          | O  |
| Hive 사용           | O  |
| 분석 질문 3개 이상       | O  |
| 시각화 수행            | O  |
| GitHub 정리         | O  |
| HDP Sandbox 실행 가능 | O  |

---

# 한계점

* 전체 90K 대화를 사용하지 못하고 7000개 샘플 사용
* 규칙 기반 Question Type 분류
* 감정 분석 및 토픽 모델링 미적용

---

# 향후 확장 방향

* 전체 데이터셋 분석
* Spark MLlib 기반 클러스터링
* 토픽 모델링
* 감정 분석
* GPT 응답 품질 분석

---

# AI 도구 사용 내역

ChatGPT

* Spark/Hive 환경 디버깅
* 데이터셋 구조 이해
* SQL 분석 설계
* 보고서 구조 정리
* 발표 자료 이미지 생성
* 발표 자료 구조 정리

생성된 내용은 직접 검증 및 수정 후 사용하였습니다.
