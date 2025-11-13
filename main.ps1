# version: 1.0.0
# author: Ben Morgan
# date: 2025-07-31

# PowerShell Web Server
# ---------------------
# This script sets up a simple HTTP server using PowerShell's HttpListener class.
# It serves static files from a specified directory and handles basic HTTP requests.
# Ensure you run this script with administrative privileges to bind to the HTTP port.

# ----------------------------------------------------------------------------------------------------------------------------

# How to run:
# 1. Open PowerShell as Administrator.
# 2. Navigate to the directory containing this script.
# 3. Run the script using: .\main.ps1

# How to serve your own site:
# 1. Change the $RootPath variable to point to the directory that contains your 'Site' folder.
# 2. Change the $port variable to your desired port number.
# 3. Ensure your site has an index.html file or specify a different default file in $MainHTML.
# 4. Access your site in a web browser at http://localhost:<port>/Site/<MainHTML>

# If you wish to serve to a URL other than localhost, you will need to set up URL ACLs using the following command:
# netsh http add urlacl url=http://<URL>:<port>/ user=Everyone
# Replace <port> with your desired port number.
# Replace <URL> with the desired URL or IP address (e.g., *, +, or a specific IP).
# Note: Using * or + may have security implications. Use with caution.
# You may also need to allow the port through your firewall:
# netsh advfirewall firewall add rule name="PowerShell Web Server" dir=in action=allow protocol=TCP localport=<port>

# ---------------------------------------------------------------------------------------------------------------------------

# Important Notes:
# - This script uses the HttpListener class, which requires administrative privileges to bind to ports below 1024.
# - It requires PowerShell 3.0 or later due to the use of HttpListener.
# - Ensure the HttpListener service is enabled on your system:
#     Run `Get-Service -Name HttpListener` to check.
#     If it is not running, start it with `Start-Service -Name HttpListener`.
# - The script serves static files and handles basic HTTP methods: GET, POST, PUT, DELETE, OPTIONS, and HEAD.
# - Basic security checks prevent directory traversal attacks.
# - Logs basic request and response info to the console.
# - The 'Site' folder must exist inside the directory pointed to by $RootPath.
# - The script is designed to be simple and educational; it does NOT include SSL, authentication, or robust error handling.
# - Not intended for production use without enhancements.
# - For production, consider IIS, Nginx, or Apache.
# - You can extend this script to add more MIME types, API endpoints, HTTPS support, etc.
# - Always validate and sanitize user input if extending functionality.
# - This script must be run with administrative privileges to bind to the specified port.
# - Designed to run in a PowerShell environment with necessary permissions.
# - currently, it does not support HTTPS or advanced features like routing, sessions, or database connections.
# - currently this script only serves static files from the 'Site' folder.
# - currently this script can only handle the following HTTP methods: GET, POST, PUT, DELETE, OPTIONS, and HEAD. feel free to add more methods if you wish to do so.

# --------------------------------------------------------------------------------------------------------------------------

# Disclaimer:
# This script is provided "as is" without warranty of any kind. Use it at your own risk.
# The author and any contributors are not responsible for any damages or issues arising from use.
# BY USING THIS SCRIPT, YOU AGREE TO THESE TERMS AND ACCEPT FULL RESPONSIBILITY FOR ANY CONSEQUENCES.
# if for some reason you do not agree with this disclaimer, please do not use this script.
# if for some reason you use this script in a production environment, you do so at your own risk.
# Therefore if this script causes any issues or damages to your system or data, you agree that the author and any contributors are not liable for any damages or losses incurred.
# Ensure you understand that the script:
# - Does NOT implement HTTPS or encryption.
# - Does NOT sanitize POST/PUT/DELETE data beyond simple checks.
# - Is for local development or educational use ONLY.
# - Is not intended for production use without further enhancements.

# --------------------------------------------------------------------------------------------------------------------------

# Final Note:
# This script is a basic example of how to create a web server in PowerShell.
# This is not a full-fledged web server and should not be used in production environments.
# Ensure you have the necessary permissions to run this script and bind to the specified port.
# This script is intended for educational purposes and to demonstrate the capabilities of PowerShell's HttpListener class.
# By running this script, you acknowledge that you understand its limitations and the risks involved.
# This script contains many comments throughout it to allow anyone to set it up and run it with ease.
# Logs are printed to the console for debugging and informational purposes.
# Avoid running this script where sensitive data is involved, as it does not implement security features like HTTPS or authentication.

#--------------------------------------------------------------------------------------------------------------------------

# Logging Format:
# The script uses a simple logging format to output messages to the console.
# If you are expanding this code, please use the following format for logging:
# Warn "Your warning message here"
# Debug "Your debug message here"
# Info "Your info message here"
# Error "Your error message here"
# This will help maintain consistency and readability in the code.
# Hopefully, this will make it easier to understand and maintain the code in the future.
# The usecase for logging is as follows:
# - Warn: Use for non-critical issues that may require attention but do not stop execution.
# - Debug: Use for detailed information that is useful during development or troubleshooting will not display in any log files.
# - Info: Use for general information about the server's operation, such as successful requests or server status updates.
# - Error: Use for critical issues that prevent the server from functioning correctly.
# This format is used throughout the script to ensure that all messages are logged consistently.
# Please ensure that any new logging follows this format to keep the codebase consistent.

# Thank you for your understanding and cooperation in maintaining a clean and understandable codebase.

#--------------------------------------------------------------------------------------------------------------------------

# Commenting Style:
# The script uses a consistent commenting style to explain the purpose of each function and section.
# Comments are used to describe the functionality of each part of the code, making it easier to understand and maintain.
# Comments should be clear and concise, explaining the purpose of the code without being overly verbose.
# The commenting style is as follows:
# - Use single-line comments for brief explanations of specific lines or sections.
# - Use multi-line comments for more detailed explanations of functions or complex logic.
# - Ensure comments are relevant to the code they describe and provide context where necessary.
# - Avoid redundant comments that simply restate what the code does; instead, focus on why it does it.
# - Use comments to clarify complex logic or decisions made in the code.
# - Ensure comments are updated if the code changes to maintain accuracy.
# The commenting stlye may appear to be too much for some, but it is intended to help anyone who may not be familiar with PowerShell or web servers to understand the code.
# This will help maintain a clean and understandable codebase, especially for those who may not be familiar with PowerShell or web servers.
# Anyway please stick to this commenting style if you are expanding the code or adding new features that you wish to commit to the repository.

#--------------------------------------------------------------------------------------------------------------------------

# If expanding this code you must remember to use the correct http status codes for the responses.
# A list of common HTTP status codes can be found here: https://developer.mozilla.org/en-US/docs/Web/HTTP/Status





# below are variables that you can change to suit your needs

$RootPath = "E:\Code\powershell webserver\"  # Change this to the path where your 'Site' folder is located
$MainHTML = "index.html"  # Default file to serve at root

$port = 4531  # Change this to your desired port number

$ErrorActionPreference = "Stop"  # Stop on any error


# Basic setup for the HTTP listener

$scriptPath = $MyInvocation.MyCommand.Path
$scriptDirectory = Split-Path -Path $scriptPath -Parent
$timestampOfStart = (Get-Date).ToString("yyyy-MM-dd_HH-mm-ss")

$currentSessionLog = new-item -type file -path "$scriptDirectory\logs\$($timestampOfStart).txt" -force

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
$listener.Start()

function Warn {
    param (
        [string]$message,
        [System.Net.HttpListenerContext]$context
    )
    $timestamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    if (-not $context) {
        $context = $null
        Write-Output "[WARN] [$timestamp] $message"
        Add-Content -Path $currentSessionLog -Value "[WARN] [$timestamp] $message"
        return
    } else {
        Write-Output "[WARN] [$timestamp] $message (ip: $($context.Request.RemoteEndPoint.Address))"
        Add-Content -Path $currentSessionLog -Value "[WARN] [$timestamp] $message (ip: $($context.Request.RemoteEndPoint.Address))"
    }
}

function Debug {
    param (
        [string]$message,
        [System.Net.HttpListenerContext]$context
    )
    $timestamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    if (-not $context) {
        $context = $null
        Write-Output "[DEBUG] [$timestamp] $message"
        return
    } else {
        Write-Output "[DEBUG] [$timestamp] $message (ip: $($context.Request.RemoteEndPoint.Address))"
    }
}

function Info {
    param (
        [string]$message,
        [System.Net.HttpListenerContext]$context
    )
    $timestamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    if (-not $context) {
        $context = $null
        Write-Output "[INFO] [$timestamp] $message"
        Add-Content -Path $currentSessionLog -Value "[INFO] [$timestamp] $message"
        return
    } else {
        Write-Output "[INFO] [$timestamp] $message (ip: $($context.Request.RemoteEndPoint.Address))"
        Add-Content -Path $currentSessionLog -Value "[INFO] [$timestamp] $message (ip: $($context.Request.RemoteEndPoint.Address))"
    }
}

function Error {
    param (
        [string]$message,
        [System.Net.HttpListenerContext]$context
    )
    $timestamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    if (-not $context) {
        $context = $null
        Write-Output "[ERROR] [$timestamp] $message"
        Add-Content -Path $currentSessionLog -Value "[ERROR] [$timestamp] $message"
    } else {
        Write-Output "[ERROR] [$timestamp] $message (ip: $($context.Request.RemoteEndPoint.Address))"
        Add-Content -Path $currentSessionLog -Value "[ERROR] [$timestamp] $message (ip: $($context.Request.RemoteEndPoint.Address))"
    }
    
    
}

# litterally just a function that takes a message the context which is consistent throughout a status code and content type
# and replies to the request with that message.

function Reply {
    param (
        [string]$message,
        [System.Net.HttpListenerContext]$context,
        [int16]$statusCode = 200,
        [string]$contentType = "text/plain"
    )

    $bytes = [System.Text.Encoding]::UTF8.GetBytes($message)
    $context.Response.StatusCode = $statusCode
    $context.Response.ContentType = $contentType
    $context.Response.ContentLength64 = $bytes.Length
    $context.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    $context.Response.Close()
    
    Info "Reply sent ($statusCode): $message" $context
    Write-Output ""
    Add-Content -Path $currentSessionLog -Value " "
}

# legit just takes a path and a context and sends the file to the client
# it also sets the content type based on the file extension

function ServeFile {
    param (
        [string]$filePath,
        [System.Net.HttpListenerContext]$context
    )

    if (Test-Path $filePath) {
        $extension = [System.IO.Path]::GetExtension($filePath).ToLower()
        switch ($extension) {
            ".html" { $contentType = "text/html" }
            ".css"  { $contentType = "text/css" }
            ".js"   { $contentType = "application/javascript" }
            ".json" { $contentType = "application/json" }
            ".png"  { $contentType = "image/png" }
            ".jpg"  { $contentType = "image/jpeg" }
            ".jpeg" { $contentType = "image/jpeg" }
            ".ico"  { $contentType = "image/x-icon" }
            default { $contentType = "application/octet-stream" }
        }

        $bytes = [System.IO.File]::ReadAllBytes($filePath)
        $context.Response.StatusCode = 200
        $context.Response.ContentType = $contentType
        $context.Response.ContentLength64 = $bytes.Length
        $context.Response.Headers.Add("Connection", "close")
        $context.Response.OutputStream.Write($bytes, 0, $bytes.Length)
        $context.Response.Close()
        
        Info "File served: $filePath" $context
        Write-Output ""
        Add-Content -Path $currentSessionLog -Value " "
    } else {
        
        Warn "File not found: $filePath"
        Reply "File not found" $context 404 "text/plain"
    }
}

function HandleGetRequest {
    param (
        [string]$requestDecoded,
        [System.Net.HttpListenerContext]$context,
        [string]$RootPath
    )

    # here we handle the GET request
    # if it is the root path, we redirect to the main HTML file
    # if it is a path that starts with /Site, we serve the file from the Site folder
    # if it is a path that starts with /api, we handle the API request
    # if it is a path that starts with /.well-known, we block it as it is not supported
    # if it is a path that does not match any of the above, we return a 404 Not Found
    # very simple and easy to understand

    if ($requestDecoded -eq "/") {
        
        Warn "Access to root path requested." $context
        
        Info "Redirecting to /Site/$MainHTML" $context

        $redirectUrl = "http://localhost:$port/Site/$MainHTML"
        $context.Response.Redirect($redirectUrl)
        
        Info "Redirected to: $redirectUrl" $context
        return
    }

    if ($requestDecoded -like "/Site*") {
        $relativePath = $requestDecoded.TrimStart('/')

        if ($relativePath -like "*/") {
            $relativePath += "$MainHTML"
        }

        $filePath = Join-Path $RootPath $relativePath
        try {
            # Get the full paths to ensure they exist
            $rootFullPath = (Get-Item -LiteralPath $RootPath).FullName
            $fileFullPath = (Get-Item -LiteralPath $filePath).FullName
        } catch {
            Warn "Path does not exist: $filePath"
            Reply "File not found" $context 404 "text/plain"
            return
        }

        
        Debug "RootPath: $rootFullPath"
        
        Debug "RelativePath: $relativePath"
        
        Debug "Combined Path: $fileFullPath"

        if (-not $fileFullPath.StartsWith($rootFullPath)) {
            
            # Prevent directory traversal attacks

            Warn "Blocked traversal attempt: $fileFullPath" $context
            Reply "403 Forbidden - Invalid path" $context 403 "text/plain"
            return
        }

        ServeFile $fileFullPath $context
        return
    }

    if ($requestDecoded -like "/.well-known/*") {
        
        Warn "Blocked .well-known path: $requestDecoded" $context
        Reply "Not supported" $context 404 "text/plain"
        return
    }

    if ($requestDecoded -like "/api/*") {
        
        Debug "API request received." $context

        switch ($requestDecoded) {
            
            # more API GET request handling can be added here
            # for example:
            # "/api/users" {
            #     Reply '{ "users": ["user1", "user2"] }' $context 200 "application/json"
            #     return
            # }
            # however this would actually access a database or some other data source
            # which is not included here as it is not relevant to the current code

            default {
                
                Warn "Unknown API path: $requestDecoded" $context
                Reply "Unknown API path: $requestDecoded" $context 404 "text/plain"
                return
            }
        }
    }

    
    Warn "Unknown path: $requestDecoded"
    Reply "Unknown path: $requestDecoded" $context 404 "text/plain"
}



function HandlePostRequest {
    param (
        [string]$requestDecoded,
        [System.Net.HttpListenerContext]$context
    )

    # here we handle the POST request
    # we read the body of the request and process it based on the request path
    # if it is a path that has been defined in the switch statement, we process it accordingly
    # if it is a path that has not been defined in th switch statement, we return a 400 Bad Request
    # once again, very simple and easy to understand

    $body = $context.Request.InputStream
    $reader = New-Object System.IO.StreamReader $body
    $postData = $reader.ReadToEnd()
    $reader.Close()
    
    Debug "POST data: $postData"

    switch ($requestDecoded) {
        # Example endpoint
        # "/api/submit" {
        #     if ($postData) {
        #         
        #         Debug "Processing POST data: $postData"
        #         Reply '{ "status": "Data received successfully" }' $context 200 "application/json"
        #     } else {
        #         
        #         Warn "No data received in POST request." $context
        #         Reply "No data received" $context 400 "text/plain"
        #     }
        #     return
        # }

        default {
            
            Warn "Unsupported POST request: $requestDecoded" $context
            Reply "Unsupported POST request" $context 400 "text/plain"
            return
        }
    }
}

function HandlePutRequest {
    param (
        [string]$requestDecoded,
        [System.Net.HttpListenerContext]$context
    )

    # here we handle the PUT request
    # we read the body of the request and process it based on the request path
    # if it is a path that has been defined in the switch statement, we process it accordingly
    # if it is a path that has not been defined in th switch statement, we return a 400 Bad Request
    # this is a very dangerous function so ensure that any critical files are not allowed to be updated or deleted

    $body = $context.Request.InputStream
    $reader = New-Object System.IO.StreamReader $body
    $putData = $reader.ReadToEnd()
    $reader.Close()
    
    Debug "PUT data: $putData"

    switch ($requestDecoded) {
        # Example endpoint
        # "/api/update" {
        #     if ($putData) {
        #         
        #         Debug "Processing PUT data: $putData"
        #         Reply '{ "status": "Data updated successfully" }' $context 200 "application/json"
        #     } else {
        #         
        #         Warn "No data received in PUT request." $context
        #         Reply "No data received" $context 400 "text/plain"
        #     }
        #     return
        # }

        default {
            
            Warn "Unsupported PUT request: $requestDecoded" $context
            Reply "Unsupported PUT request" $context 400 "text/plain"
            return
        }
    }
}

function HandleDeleteRequest {
    param (
        [string]$requestDecoded,
        [System.Net.HttpListenerContext]$context
    )

    # here we handle the DELETE request
    # we process the request based on the request path
    # if it is a path that has been defined in the switch statement, we process it accordingly
    # if it is a path that has not been defined in th switch statement, we return a 400 Bad Request
    # this is a very dangerous function so ensure that any critical files are not allowed to be deleted


    Debug "DELETE request received." $context

    switch ($requestDecoded) {
        # Example endpoint
        # "/api/users/*" {
        #     $userId = $requestDecoded -replace "/api/users/", ""
        #     
        #     Debug "Deleting user with ID: $userId"
        #     Reply '{ "status": "Resource deleted successfully" }' $context 200 "application/json"
        #     return
        # }

        default {
            
            Warn "Unsupported DELETE request: $requestDecoded" $context
            Reply "Unsupported DELETE request" $context 400 "text/plain"
            return
        }
    }
}

function HandleOptionsRequest {
    param (
        [System.Net.HttpListenerContext]$context
    )

    $allowedMethods = "GET, POST, PUT, DELETE, OPTIONS, HEAD"

    # here we handle the OPTIONS request
    # we respond with the allowed methods for the request
    # this is useful for CORS requests and other preflight requests

    
    Debug "OPTIONS request received." $context
    $context.Response.StatusCode = 200
    $context.Response.Headers.Add("Allow", $allowedMethods)
    $context.Response.Close()
    
    Info "OPTIONS response sent with Allow header." $context
}

function HandleHeadRequest {
    param (
        [string]$requestDecoded,
        [System.Net.HttpListenerContext]$context
    )

    # here we handle the HEAD request
    # we respond with the headers for the request without the body as per the HTTP specification
    # this is useful for checking if a resource exists without downloading it
    # we can also use this to check the headers of a resource without downloading it

    
    Debug "HEAD request received for: $requestDecoded" $context

    switch ($requestDecoded) {

        # Add more HEAD request handling as needed
        # for example:
        # "/api/resource" {
        #     $context.Response.StatusCode = 200
        #     $context.Response.Headers.Add("Content-Type", "application/json")
        #     $context.Response.Headers.Add("Content-Length", "0")
        #     $context.Response.Close()
        #     
        #     Info "HEAD response sent for /api/resource" $context
        #     return
        # }
        #
        # or:
        # "/Site/somefile.html" {
        #     $filePath = Join-Path $RootPath $requestDecoded.TrimStart('/')
        #     if (Test-Path $filePath) {
        #         $fileInfo = Get-Item $filePath
        #         $context.Response.StatusCode = 200
        #         $context.Response.Headers.Add("Content-Type", "text/html")
        #         $context.Response.Headers.Add("Content-Length", $fileInfo.Length.ToString())
        #         $context.Response.Close()
        #         
        #         Info "HEAD response sent for $filePath" $context
        #         return
        #     } else { 
        #         
        #         Warn "File not found for HEAD request: $filePath" $context
        #         Reply "File not found" $context 404 "text/plain"
        #         return
        #     }
        # }

        default {
            
            Warn "Unsupported HEAD request: $requestDecoded" $context
            Reply "Unsupported HEAD request" $context 400 "text/plain"
            return
        }
    }
}

function HTTPParser {
    param (
        [string]$request,
        [System.Net.HttpListenerContext]$context
    )

    # this function is called to parse the HTTP request
    # it extracts the request path and method, decodes the request, and calls the appropriate handler function
    # if the method is not supported, it returns a 405 Method Not Allowed response
    # if you add support for more HTTP methods, ensure to add them here and make sure they are handled the same way as the others


    $method = $context.Request.HttpMethod.ToUpper()

    
    Debug "HTTPParser called with request: $request, method: $method" $context

    $requestDecoded = [System.Uri]::UnescapeDataString($request)
    
    Debug "Decoded request: $requestDecoded"

    switch ($method) {
        "GET"    { HandleGetRequest $requestDecoded $context $RootPath }
        "POST"   { HandlePostRequest $requestDecoded $context }
        "PUT"    { HandlePutRequest $requestDecoded $context }
        "DELETE" { HandleDeleteRequest $requestDecoded $context }
        "OPTIONS" { HandleOptionsRequest $context }
        "HEAD"   { HandleHeadRequest $requestDecoded $context }
        default {
            
            Warn "Unsupported HTTP method: $method" $context
            Reply "Unsupported HTTP method: $method" $context 405 "text/plain"
        }
    }
}

try {
    while ($true) {
        try {

            # here we begin the main loop of the server
            # we wait for a request to come in and then handles it

            $context = $listener.GetContext()
            HTTPParser $context.Request.RawUrl $context

        } catch {
            
            Error "Exception in request handler: $_"
        }
    }
}
finally {
    $listener.Stop()
    
    Info "Listener stopped."
}
