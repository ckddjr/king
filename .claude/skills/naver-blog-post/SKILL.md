---
name: naver-blog-post
description: |
  가게·사업 홍보용 네이버 블로그 글을 한국어로 쓰고, playwright-cli로 네이버 블로그 에디터(스마트에디터 ONE)에
  제목·본문·사진을 넣은 뒤 임시저장까지 한다. 발행은 절대 하지 않는다. "네이버 블로그 글 써줘",
  "블로그 포스팅 임시저장해줘", "가게 홍보 글 올려줘" 같은 요청에 사용. 글만 원하면 에디터 단계는 건너뛴다.
argument-hint: "<주제> [사진 폴더]"
---

# 네이버 블로그 포스트

가게 정보를 바탕으로 네이버 블로그 글을 쓰고, 사용자가 확인한 뒤 네이버 에디터에 **임시저장**한다.

## 절대 규칙

- **발행 버튼은 누르지 않는다.** 마지막 단계는 "저장"(임시저장)이다. 사용자가 직접 확인하고 발행한다.
- **비밀번호를 입력하거나 묻지 않는다.** 로그인은 사용자가 브라우저 창에서 직접 한다.
- **사실을 지어내지 않는다.** 가격, 메뉴, 영업시간, 후기, 수상 경력, 숫자는 가게 정보 파일이나 사용자에게서 온 것만 쓴다. 없으면 묻거나 빼고 쓴다.
- 손님 후기나 체험담을 꾸며 쓰지 않는다. 사장이 직접 쓰는 글이라는 시점을 지킨다.

## 1. 가게 정보 불러오기

`~/.claude/naver-blog/store.md`를 읽는다. 파일이 없거나 비어 있는 칸이 있으면 아래를 한 번에 물어보고 파일에 저장한다.
다음부터는 묻지 않는다.

```markdown
# 가게 정보
- 상호:
- 업종:
- 위치(동네, 찾아오는 길):
- 영업시간 / 휴무:
- 대표 메뉴·서비스와 가격:
- 우리 가게만의 특징(사장이 자랑하고 싶은 점):
- 주 고객층:
- 예약·문의 방법(전화, 네이버 예약, 톡톡 등):
- 블로그 ID (blog.naver.com/ 뒤의 아이디):
- 말투: (예: 친근한 해요체 / 담백한 합쇼체)
- 자주 쓰는 해시태그:
```

사용자가 예전에 쓴 블로그 글을 주면 `~/.claude/naver-blog/samples/`에 저장하고, 말투를 맞출 때 참고한다.

## 2. 글쓰기

네이버 블로그는 구글 SEO와 다르다. 다음을 따른다.

- **제목**: 25~35자. 검색할 법한 핵심어(동네 + 업종/메뉴)를 앞쪽에 넣는다. 예: "망원동 수제버거 ○○, 이번 주 새 메뉴 나왔어요"
- **분량**: 본문 1,500~2,500자. 짧은 문단(1~3문장)으로 끊고, 문단 사이에 빈 줄을 둔다. 모바일 독자가 대부분이다.
- **구조**: 인사·이번 글 주제 → 본론(메뉴/서비스, 사진 설명) → 방문 정보(위치·영업시간·예약) → 짧은 마무리.
- **핵심어**: 제목의 핵심어를 본문에 3~5번 자연스럽게 넣는다. 억지 반복은 하지 않는다.
- **사진 자리**: 사진이 들어갈 곳에 `[사진: 파일명 - 한 줄 설명]`을 표시한다. 사진 1장당 그 사진 이야기를 2~4문장 쓴다.
- **해시태그**: 글 끝에 5~10개. 동네, 업종, 메뉴, 상호.
- **소제목**: 필요하면 `■ 소제목` 처럼 짧게 둔다.

초안을 쓴 뒤 **humanizer-ko 스킬**의 기준으로 AI 티(홍보성 과장, 상투적 마무리, 번역투, 줄표 남용, 대구 연쇄 등)를 걷어낸다.
말투 샘플이 있으면 샘플을 우선한다.

완성본을 사용자에게 보여주고 **확인을 받은 뒤에** 3단계로 넘어간다. 글만 원하면 여기서 끝낸다.
완성본은 `~/.claude/naver-blog/drafts/YYYY-MM-DD-주제.md`에 저장한다.

## 3. 브라우저 준비 (playwright-cli)

로그인 정보는 전용 브라우저 프로필 `~/.claude/naver-blog/profile`에 보관한다. 실제 Chrome의 쿠키를 꺼내 옮기지 않는다.

```bash
playwright-cli -s=naver open "https://blog.naver.com/<블로그ID>?Redirect=Write" --headed --profile="$HOME/.claude/naver-blog/profile"
playwright-cli -s=naver snapshot
```

- 스냅샷에 로그인 화면이 보이면 멈추고 사용자에게 말한다: "열린 브라우저 창에서 네이버에 직접 로그인해 주세요. 로그인 상태 유지를 체크하면 다음부터는 이 단계가 없습니다. 끝나면 알려주세요." 사용자가 알려주면 글쓰기 주소로 다시 이동한다.

### 클라우드 모드 (화면이 없는 서버에서 실행할 때)

화면이 없으면 사용자가 브라우저 창에서 로그인할 수 없다. 이때는 **일회용 로그인 번호**로 로그인한다.
QR 로그인은 서버 IP에서 "네트워크가 불안정합니다"로 막히므로 쓰지 않는다. 비밀번호는 절대 받지 않는다.

1. `--headed` 없이, 프로필은 `/home/user/naver-blog/profile`로 연다.
   `playwright-cli -s=naver open "https://nid.naver.com/nidlogin.login?mode=number" --profile=/home/user/naver-blog/profile`
2. 사용자에게 안내한다: "휴대폰 네이버 앱 → 왼쪽 위 메뉴(≡) → 오른쪽 위 설정(톱니) → 로그인 아이디 관리 아래의 **일회용 로그인 번호**에서 8자리 번호를 받아 바로 보내주세요. 번호는 몇 분 안에 만료됩니다."
3. 번호를 받으면 snapshot으로 "일회용 번호" 칸 ref를 찾아 `type`으로 입력하고 **로그인**을 누른다. 번호는 파일이나 로그에 남기지 않는다.
4. snapshot으로 로그인 성공을 확인한다. 추가 인증(새 기기 알림, 해외 로그인 차단 등) 화면이 나오면 그 문구를 그대로 사용자에게 전하고 멈춘다.
5. 로그인되면 `https://blog.naver.com/<블로그ID>?Redirect=Write`로 이동해 4단계를 진행한다.
6. 사진은 사용자가 대화에 올린 파일을 쓴다. 결과 확인용 `screenshot`은 사용자에게 파일로 보낸다.
7. 클라우드 컨테이너는 임시라서 세션이 끝나면 로그인도 사라진다. 다음 세션에서는 1번부터 다시 한다.

- 이미 세션이 열려 있으면(`playwright-cli list`로 확인) `open` 대신 `-s=naver goto`를 쓴다.

## 4. 에디터에 입력

에디터는 `https://blog.naver.com/PostWriteForm.naver?blogId=<블로그ID>`로 **직접** 연다.
`?Redirect=Write` 주소는 에디터가 iframe 안에 들어가 snapshot에 본문이 안 잡힌다.
에디터 본문은 접근성 트리(snapshot)에 잘 안 나오므로 아래 **CSS 셀렉터**를 쓴다(2026-11 실제 동작 확인).
모든 명령에 `-s=naver`를 붙인다. 페이지를 연 뒤 10초쯤 기다린다.

| 할 일 | 명령 |
|---|---|
| 로딩 확인 | `eval "() => document.body.innerText.includes('글을 불러오고')"` 가 false여야 함 |
| 알림 창 닫기 | `.se-popup-alert` 가 있으면 `click '.se-popup-alert button >> visible=true'` |
| 작성 중 글 복구 창 | "작성 중인 글이 있습니다"가 뜨면 **취소**(새로 쓰기) |
| 제목 | `click ".se-title-text"` → `type "제목"` |
| 본문 | `click ".se-component.se-text .se-text-paragraph"` → 문단마다 `type "..."` + `press Enter` |
| 사진 | `press End` → `press Enter` → `click 'button[data-name="image"] >> visible=true'` → "File chooser" 표시 확인 → `upload <파일 경로>` → 10초 대기 |
| 사진 확인 | `eval "() => document.querySelectorAll('.se-component.se-image img').length"` |
| 입력 확인 | `eval "() => JSON.stringify({title: document.querySelector('.se-title-text')?.innerText, body: [...document.querySelectorAll('.se-component.se-text .se-text-paragraph')].map(p=>p.innerText)})"` |
| **임시저장** | `click 'button:has-text("저장") >> visible=true'` (발행 버튼 아님) |
| 저장 확인 | `eval "() => document.querySelector('[class^=save_btn]')?.parentElement?.innerText"` 의 숫자가 1 늘었는지 |

- 사진 아래로 글을 이어 쓸 때는 사진 업로드 뒤 `press Enter` 후 `type`.
- 도움말·라이브러리 패널이 열려 있어도 입력에는 지장이 없으니 닫지 않아도 된다.
- 사진 업로드가 "파일 전송 오류"로 실패하면 알림을 닫고 한 번 더 시도한다. 그래도 안 되면 `requests`로 실패한 주소를 확인한다.
- 해시태그는 본문 끝 문단에 `#태그 #태그` 형태로 입력한다.
- 마지막에 `screenshot`을 찍어 사용자에게 보낸다. 세션은 닫지 않는다.

### 클라우드 세션에서 필요한 네트워크 허용 주소

blog.naver.com, nid.naver.com, www.naver.com, static.nid.naver.com, ncpt.naver.com, section.blog.naver.com,
platform.editor.naver.com, blog.upphoto.naver.com, apis.naver.com, ssl.pstatic.net, editor-static.pstatic.net,
feblog.pstatic.net, blogfiles.pstatic.net, blogimgs.pstatic.net, blogthumb.pstatic.net,
blogpfthumb-phinf.pstatic.net, dthumb-phinf.pstatic.net
(ntm/wtm.pstatic.net, nlog, fe-collector, sentry, scv-blog.io 는 통계용이라 막혀 있어도 된다.)

## 5. 마무리 보고

- 임시저장 여부, 제목, 들어간 사진 수와 빠진 사진, 저장한 초안 파일 경로를 알린다.
- "네이버 블로그 → 글쓰기 → 임시저장 글"에서 확인 후 직접 발행하라고 안내한다.

## 문제 해결

- 입력이 엉뚱한 칸에 들어가면: `snapshot`으로 포커스 위치를 다시 확인하고, 잘못 들어간 글은 `press Control+z`(Mac은 `Meta+z`, Windows는 `Control+z`)로 되돌린다.
- 에디터가 iframe 안에 있어 ref가 안 보이면: `snapshot`을 다시 찍고, 그래도 없으면 `goto "https://blog.naver.com/PostWriteForm.naver?blogId=<블로그ID>"`로 에디터 페이지를 직접 연다.
- 로그인이 계속 풀리면: `playwright-cli -s=naver delete-data` 후 3단계부터 다시 로그인한다.
