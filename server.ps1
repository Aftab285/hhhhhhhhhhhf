$root = "C:\Users\Tesla Laptops\.gemini\antigravity\scratch\hey-contact-heroes"
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:8080/")
$listener.Start()
Write-Host "Server running on http://localhost:8080"

while ($listener.IsListening) {
    $ctx = $listener.GetContext()
    $url = $ctx.Request.Url.LocalPath
    if ($url -eq "/") { $url = "/index.html" }
    $file = Join-Path $root $url.TrimStart("/")
    
    $mimeTypes = @{
        ".html" = "text/html;charset=utf-8"
        ".css"  = "text/css"
        ".js"   = "application/javascript"
        ".png"  = "image/png"
        ".jpg"  = "image/jpeg"
        ".svg"  = "image/svg+xml"
    }
    
    $ext = [System.IO.Path]::GetExtension($file)
    
    if (Test-Path $file) {
        $bytes = [System.IO.File]::ReadAllBytes($file)
        $contentType = $mimeTypes[$ext]
        if (-not $contentType) { $contentType = "application/octet-stream" }
        $ctx.Response.ContentType = $contentType
        $ctx.Response.ContentLength64 = $bytes.Length
        $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    } else {
        $ctx.Response.StatusCode = 404
        $notFound = [System.Text.Encoding]::UTF8.GetBytes("Not found")
        $ctx.Response.OutputStream.Write($notFound, 0, $notFound.Length)
    }
    
    $ctx.Response.Close()
}
