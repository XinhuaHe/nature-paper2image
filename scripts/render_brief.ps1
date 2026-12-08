param([Parameter(Mandatory=$true)][string]$SpecPath,[Parameter(Mandatory=$true)][string]$OutDir)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$specFile=(Resolve-Path -LiteralPath $SpecPath).Path
$base=Split-Path $specFile
$spec=Get-Content -LiteralPath $specFile -Raw -Encoding UTF8 | ConvertFrom-Json
$cw=6000;$ch=4000
if($spec.width){$cw=[int]$spec.width};if($spec.height){$ch=[int]$spec.height}
if($cw -lt 1 -or $ch -lt 1 -or $cw -gt 16000 -or $ch -gt 16000){throw 'Invalid canvas dimensions'}
New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
$dest=(Resolve-Path -LiteralPath $OutDir).Path
$report=@();$names=@{}
foreach($page in $spec.pages){
 if($page.name -notmatch '^[A-Za-z0-9_-]+$' -or $names.ContainsKey($page.name)){throw 'Page names must be unique safe filenames'}
 $names[$page.name]=$true
 $bitmap=[Drawing.Bitmap]::new($cw,$ch);$bitmap.SetResolution(300,300)
 $g=[Drawing.Graphics]::FromImage($bitmap);$g.Clear([Drawing.Color]::White)
 $g.SmoothingMode='AntiAlias';$g.TextRenderingHint='AntiAliasGridFit';$g.InterpolationMode='HighQualityBicubic'
 $counts=@()
 try {
 foreach($e in $page.elements){
  $x=[single]$e.x;$y=[single]$e.y;$w=[single]$e.w;$h=[single]$e.h
  if($x -lt 0 -or $y -lt 0 -or $w -le 0 -or $h -le 0 -or $x+$w -gt $cw -or $y+$h -gt $ch){throw "Out-of-bounds element on $($page.name)"}
  if($e.type -eq 'image'){
   $path=$e.path;if(-not [IO.Path]::IsPathRooted($path)){$path=Join-Path $base $path}
   $im=[Drawing.Image]::FromFile($path)
   try {$ratio=[Math]::Min($w/$im.Width,$h/$im.Height);$iw=$im.Width*$ratio;$ih=$im.Height*$ratio;$g.DrawImage($im,[Drawing.RectangleF]::new($x+($w-$iw)/2,$y+($h-$ih)/2,$iw,$ih))}finally{$im.Dispose()}
  } elseif($e.type -eq 'box'){
   $brush=[Drawing.SolidBrush]::new([Drawing.ColorTranslator]::FromHtml($e.color));try{$g.FillRectangle($brush,$x,$y,$w,$h)}finally{$brush.Dispose()}
  } elseif($e.type -eq 'text'){
   $size=76;if($e.size){$size=[single]$e.size};$family='SimSun';if($e.font){$family=$e.font}
   $style=[Drawing.FontStyle]::Bold;if($null -ne $e.bold -and -not $e.bold){$style=[Drawing.FontStyle]::Regular}
   $font=[Drawing.Font]::new($family,$size,$style,[Drawing.GraphicsUnit]::Pixel)
   if($font.FontFamily.Name -ne $family -and $font.FontFamily.GetName(1033) -ne $family){$font.Dispose();throw "Font unavailable: $family"}
   $color='#111111';if($e.color){$color=$e.color};$brush=[Drawing.SolidBrush]::new([Drawing.ColorTranslator]::FromHtml($color))
   $factor=1.5;if($e.lineHeight){$factor=[single]$e.lineHeight};$step=[Math]::Max($font.GetHeight($g),$size*$factor)
   $fmt=[Drawing.StringFormat]::GenericTypographic.Clone();$fmt.FormatFlags=$fmt.FormatFlags -bor [Drawing.StringFormatFlags]::MeasureTrailingSpaces
   try {
    $lines=[Collections.Generic.List[string]]::new()
    foreach($paragraph in ([string]$e.text -split "`n",0,'SimpleMatch')){
     $line=''
     foreach($char in $paragraph.ToCharArray()){
      $candidate=$line+$char
      if($g.MeasureString($candidate,$font,100000,$fmt).Width -gt $w){
       if($line.Length -eq 0){throw 'Text column too narrow for a character'}
       $lines.Add($line);$line=[string]$char
      }else{$line=$candidate}
     }
     $lines.Add($line)
    }
    $needed=($lines.Count-1)*$step+$font.GetHeight($g)
    if($needed -gt $h){throw "Text overflow on $($page.name): needs $needed px, box $h px"}
    for($i=0;$i -lt $lines.Count;$i++){$g.DrawString($lines[$i],$font,$brush,[Drawing.PointF]::new($x,$y+$i*$step),$fmt)}
    $counts+=@{lines=$lines.Count;font_size=$size;required_height=$needed}
   }finally{$fmt.Dispose();$brush.Dispose();$font.Dispose()}
  }else{throw "Unknown element type: $($e.type)"}
 }
 $bitmap.Save((Join-Path $dest ($page.name+'.png')),[Drawing.Imaging.ImageFormat]::Png)
 $preview=[Drawing.Bitmap]::new([int]($cw*0.3),[int]($ch*0.3));$pg=[Drawing.Graphics]::FromImage($preview)
 try{$pg.InterpolationMode='HighQualityBicubic';$pg.DrawImage($bitmap,0,0,$preview.Width,$preview.Height);$preview.Save((Join-Path $dest ($page.name+'_preview.png')),[Drawing.Imaging.ImageFormat]::Png)}finally{$pg.Dispose();$preview.Dispose()}
 $report+=@{page=$page.name;width=$cw;height=$ch;text=$counts}
 }finally{$g.Dispose();$bitmap.Dispose()}
}
$report | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $dest 'render_report.json') -Encoding UTF8
