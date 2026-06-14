[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$reader = New-Object System.IO.StreamReader([Console]::OpenStandardInput(), [System.Text.Encoding]::UTF8)
$raw = $reader.ReadToEnd()
try { $p = ($raw | ConvertFrom-Json).prompt } catch { $p = $raw }

$pattern = 'PPT|피피티|슬라이드|발표|장표|덱|deck|레이아웃|와이어프레임|멘트|스피커\s*노트|이미지\s*프롬프트|아이콘|디자인\s*시스템|프레젠테이션|presentation|keynote'

if ($p -match $pattern) {
  $msg = 'PPT/슬라이드 관련 요청입니다. 반드시 .claude/skills의 ppt-* 스킬을 호출해 처리하세요 (광의 요청은 ppt-design-director를 먼저). 스킬 없이 프리핸드로 레이아웃·발표 멘트·이미지 프롬프트를 만들지 마세요. 의미 게이트→3안→가독성 규칙을 따르세요.'
  $out = @{ hookSpecificOutput = @{ hookEventName = 'UserPromptSubmit'; additionalContext = $msg } } | ConvertTo-Json -Compress
  $bytes = [System.Text.Encoding]::UTF8.GetBytes($out)
  $stdout = [Console]::OpenStandardOutput()
  $stdout.Write($bytes, 0, $bytes.Length)
  $stdout.Flush()
}
exit 0
