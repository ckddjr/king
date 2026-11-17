# 네이버 블로그 자동화 키트 설치 (Windows PowerShell)
# 사용법: 압축을 푼 폴더에서 PowerShell을 열고
#   powershell -ExecutionPolicy Bypass -File .\install.ps1
$ErrorActionPreference = 'Stop'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path

if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
  Write-Host 'Node.js가 필요합니다: https://nodejs.org 에서 LTS 버전을 설치한 뒤 PowerShell을 다시 여세요.'
  exit 1
}

Write-Host '1) Playwright CLI 설치'
npm install -g '@playwright/cli@latest'

Write-Host '2) 스킬을 ~\.claude\skills 에 복사 (다른 폴더에서도 쓰기 위함)'
$Skills = Join-Path $HOME '.claude\skills'
New-Item -ItemType Directory -Force -Path $Skills | Out-Null
Get-ChildItem -Directory (Join-Path $Here '.claude\skills') | ForEach-Object {
  $dest = Join-Path $Skills $_.Name
  if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
  Copy-Item -Recurse $_.FullName $dest
  Write-Host "   - $($_.Name)"
}

$Data = Join-Path $HOME '.claude\naver-blog'
New-Item -ItemType Directory -Force -Path (Join-Path $Data 'drafts'), (Join-Path $Data 'samples') | Out-Null

Write-Host ''
Write-Host '완료! Claude를 다시 시작한 뒤 "네이버 블로그 글 써줘"라고 해보세요.'
Write-Host '처음 쓸 때 가게 정보를 물어보고, 브라우저 창이 뜨면 네이버에 한 번만 직접 로그인하면 됩니다.'
