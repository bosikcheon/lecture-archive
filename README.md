# 행복천 교안 서재
HTML + CSS + 순수 JavaScript + Supabase. 개인용 강의교안 관리 웹앱.

## 1. 실행
- 이 GitHub 저장소에는 앱 코드만 공개됩니다. 실제 교안과 첨부파일은 공개 저장소에 커밋하지 말고 Supabase에 저장하세요.
- 로컬에서 Python이 있다면 `python -m http.server 8000` 후 http://localhost:8000 접속. 또는 VS Code Live Server 사용.
- Supabase 설정 전에는 '체험 모드'를 클릭합니다. 체험 데이터는 현재 브라우저의 localStorage와 IndexedDB에 저장되며 로그인 기능을 대체하지 않습니다.

## 2. Supabase 연결
1. https://supabase.com/dashboard 에서 새 프로젝트를 생성하거나 기존 프로젝트를 사용합니다. 운영 연결: happycheon-cardnews. 기존 카드뉴스 테이블과 별도의 la_ 접두사 테이블을 사용합니다.
2. 처음 설치하는 프로젝트에서만 SQL Editor → New query에서 `supabase/schema.sql` 전체를 붙여넣고 Run합니다. 운영 프로젝트에는 이미 설치했습니다.
3. Project Settings / API Keys 또는 Connect 화면에서 프로젝트 URL과 공개용 publishable key(기존 anon key도 가능)를 확인합니다.
4. `config.js`의 url, publishableKey를 입력합니다. **service_role 또는 secret key, DB 비밀번호는 절대 GitHub에 등록하지 마세요.**
5. Authentication → URL Configuration에서 Redirect URLs에 실제 앱 주소를 추가합니다. 공유 프로젝트는 기존 Site URL을 유지합니다. 운영 주소는 등록되어 있습니다.
6. 이메일 가입을 허용하고 첫 회원가입을 진행합니다. 이메일 인증 설정에 따라 메일 확인이 필요합니다. 공유 프로젝트의 가입 정책은 카드뉴스에도 영향을 주므로 변경하지 않습니다. 같은 이메일 계정과 암호를 사용할 수 있습니다. 교안 앱의 로그인 저장소는 분리합니다.
7. Storage → la-lecture-files가 Private인지 확인합니다. RLS가 켜져 있으며 다른 사용자의 교안과 첨부파일을 읽을 수 없어야 합니다. 프로젝트 파일 한도가 50MB보다 낮으면 실제 한도를 우선합니다.

## 3. 강의 중 사용
- 새 교안 등록 → 분류/과목 → 제목·차시·태그·본문·여러 첨부파일 저장
- 일반 텍스트와 Markdown 제목, 강조, 글머리, 코드 블록, 표를 안전하게 렌더링
- 전체/분류/과목/즐겨찾기/최근 열람, 본문·태그·과목 검색, 차시순 정렬
- 교안 읽기 화면 자동 목차, 본문 내 검색, 글자 크기, 수업 모드, 인쇄, 이전·다음 차시
- 이미지/영상/PDF는 가능한 브라우저에서 미리보기, 문서/ZIP은 다운로드
- 첨부파일은 50MB 이하. 큰 영상은 네트워크에 따라 업로드가 실패할 수 있으며 향후 재개 가능 업로드(TUS)를 추가할 수 있습니다.
- 텍스트 백업 JSON 가져오기/내보내기 (같은 과목의 제목·본문이 완전히 일치하면 건너뜀). 첨부파일은 별도 다운로드 필요.

## 4. Github Pages 자동 배포
저장소 Settings → Pages → Build and deployment → Source: Deploy from a branch → Branch: main, /(root) → Save.
main에 코드가 업데이트될 때 자동으로 갱신됩니다. 첫 배포 후 실제 URL은 Settings → Pages에서 확인하세요.
예상 주소: https://bosikcheon.github.io/lecture-archive/
Supabase Redirect URLs에도 배포 주소가 등록되어 있습니다.

## 5. Windows PC 지정 폴더에 연결
PowerShell에서 (Git 설치 필요):
```powershell
git clone https://github.com/bosikcheon/lecture-archive.git "P:\AI\자동화프로그램\강의교안관리"
```
폴더가 이미 Git 저장소로 존재한다면 덮어쓰지 말고 해당 폴더에서 `git pull`을 사용합니다.
원하는 코드 수정 후 검토 → git add → git commit → git push 하면 Pages가 재배포됩니다.
실제 교안 등록·수정은 앱에서 수행하며 Git commit은 필요하지 않습니다.

## 6. 검증 시나리오
- 가입 및 인증 확인, 로그아웃 후 비공개 데이터 접근 불가, 다른 계정에서 자료 미노출.
- 교안 작성/수정, 동일 과목 선택, 첨부 추가/삭제/다운로드, 검색/정렬/즐겨찾기.
- 새로고침 후 자료 유지, JSON 가져오기 중복 방지.
- 처음에는 테스트 계정과 테스트 파일로 확인한 다음 실제 교안을 가져오세요.

Supabase 공식 문서: https://supabase.com/docs/guides/auth
Storage: https://supabase.com/docs/guides/storage/security/access-control
