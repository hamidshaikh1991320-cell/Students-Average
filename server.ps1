# PowerShell Light-Weight Static Web Server using HttpListener
$port = 8080
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
$listener.Start()
Write-Host "Server started. Listening on http://localhost:$port/"

try {
    while ($listener.IsListening) {
        try {
            $context = $listener.GetContext()
            $request = $context.Request
            $response = $context.Response
            
            $urlPath = $request.RawUrl.Split('?')[0]
            if ($urlPath -eq "/") {
                $urlPath = "/index.html"
            }
            
            # Translate URL path to local file path
            # Remove leading slash for Join-Path
            $relPath = $urlPath.Substring(1)
            $filePath = Join-Path (Get-Location) $relPath
            
            if (Test-Path $filePath -PathType Leaf) {
                # Determine content type
                if ($filePath.EndsWith(".html")) {
                    $response.ContentType = "text/html; charset=utf-8"
                } elseif ($filePath.EndsWith(".css")) {
                    $response.ContentType = "text/css; charset=utf-8"
                } elseif ($filePath.EndsWith(".js")) {
                    $response.ContentType = "text/javascript; charset=utf-8"
                } elseif ($filePath.EndsWith(".webp")) {
                    $response.ContentType = "image/webp"
                } elseif ($filePath.EndsWith(".png")) {
                    $response.ContentType = "image/png"
                }
                
                # Read and write file bytes
                $bytes = [System.IO.File]::ReadAllBytes($filePath)
                $response.ContentLength64 = $bytes.Length
                $response.OutputStream.Write($bytes, 0, $bytes.Length)
            } else {
                # File Not Found
                $response.StatusCode = 404
                $errBytes = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found")
                $response.ContentLength64 = $errBytes.Length
                $response.OutputStream.Write($errBytes, 0, $errBytes.Length)
            }
            $response.OutputStream.Close()
        } catch {
            Write-Host "Request error: $_"
            if ($null -ne $response) {
                try { $response.Close() } catch {}
            }
        }
    }
} catch {
    Write-Host "Server encountered an error: $_"
} finally {
    $listener.Stop()
    Write-Host "Server stopped."
}
