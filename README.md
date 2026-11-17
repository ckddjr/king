# 네이버 블로그 자동화 키트

Claude Code가 네이버 블로그 글을 쓰고, 사진을 넣고, **임시저장**까지 하도록 만드는 스킬 모음입니다.
발행은 하지 않습니다. 임시저장된 글을 확인한 뒤 직접 발행하세요.

## 들어 있는 스킬 (`.claude/skills/`)

| 스킬 | 하는 일 | 출처 |
|---|---|---|
| `naver-blog-post` | 글 작성 → 확인 → 네이버 에디터 입력 → 임시저장 | 이 저장소 |
| `playwright-cli` | 브라우저 조작 방법 | [microsoft/playwright-cli](https://github.com/microsoft/playwright-cli) |
| `humanizer-ko` | 한국어 글의 AI 티 제거 | [IsaacEryn/humanizer-ko](https://github.com/IsaacEryn/humanizer-ko) (MIT) |
| `copywriting`, `copy-editing` | 문구 작성·다듬기 | [coreyhaines31/marketingskills](https://github.com/coreyhaines31/marketingskills) (MIT) |

이 저장소를 Claude Code로 열면 위 스킬이 **자동으로** 불러와집니다. 따로 복사할 필요가 없습니다.

## 쓰는 곳별 방법

### 클라우드 세션 (claude.ai/code, 휴대폰 Claude 앱)

1. 새 세션을 만들 때 저장소로 `ckddjr/king`을 고르고, 환경은 **Default**를 고릅니다.
   (Default 환경에 네이버 접속 허용 주소와 Playwright CLI 설치 스크립트가 저장되어 있습니다.)
2. 주제와 사진을 보내며 "네이버 블로그 글 써줘"라고 합니다.
3. 글을 확인한 뒤, 요청받으면 **네이버 앱의 일회용 로그인 번호**를 바로 보냅니다.
   (네이버 앱 → 메뉴 → 설정 → 일회용 로그인 번호. 몇 분 안에 만료됩니다.)

클라우드 서버에서는 QR 로그인이 막히고 일회용 번호 로그인만 됩니다. 네이버의 해외 로그인 차단은 꺼져 있어야 합니다.

> ⚠️ **주의 (2026-11 확인):** 네이버 로그인 페이지에 "일회용 번호 로그인은 종료 예정"이라는 공지가 떠 있습니다.
> 종료되면 클라우드 세션에서는 로그인할 방법이 없어질 수 있습니다. 그때는 아래 「내 컴퓨터」 방법을 쓰세요.

### 내 컴퓨터 (Claude 데스크톱 앱 / Claude Code)

1. [Node.js](https://nodejs.org) LTS를 설치합니다.
2. 이 저장소를 내려받습니다: `git clone https://github.com/ckddjr/king`
3. 설치:
   - Windows: `install.cmd` 더블클릭
   - Mac/Linux: `bash install.sh`
4. Claude Code에서 아무 폴더나 열고 "네이버 블로그 글 써줘"라고 합니다.
   처음 한 번 열리는 브라우저 창에서 네이버에 직접 로그인하면, 이후로는 로그인 상태가 유지됩니다.

## 클라우드 환경에 필요한 네트워크 허용 주소

```
blog.naver.com  nid.naver.com  www.naver.com  static.nid.naver.com  ncpt.naver.com
section.blog.naver.com  platform.editor.naver.com  blog.upphoto.naver.com  apis.naver.com
ssl.pstatic.net  editor-static.pstatic.net  feblog.pstatic.net  blogfiles.pstatic.net
blogimgs.pstatic.net  blogthumb.pstatic.net  blogpfthumb-phinf.pstatic.net  dthumb-phinf.pstatic.net
```

## 스킬 고치기

`.claude/skills/naver-blog-post/SKILL.md`를 고친 뒤 커밋·푸시하면, 다음에 이 저장소로 여는 세션부터 바로 적용됩니다.
네이버 에디터 화면이 바뀌어 버튼을 못 찾으면 이 파일의 「4. 에디터에 입력」 표를 고치면 됩니다.
