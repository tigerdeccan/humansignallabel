# PowerShell script to convert Markdown to Word document
param(
    [string]$InputFile = "Infrastructure_Design_Document.md",
    [string]$OutputFile = "Infrastructure_Design_Document.docx"
)

try {
    # Create Word Application
    $Word = New-Object -ComObject Word.Application
    $Word.Visible = $false
    
    # Read the markdown content
    $MarkdownContent = Get-Content -Path $InputFile -Raw -Encoding UTF8
    
    # Create new document
    $Document = $Word.Documents.Add()
    
    # Add content to document
    $Selection = $Word.Selection
    
    # Process the markdown content
    $ProcessedContent = $MarkdownContent
    
    # Replace markdown headers with Word formatting
    $ProcessedContent = $ProcessedContent -replace '^# (.+)$', '$1'
    $ProcessedContent = $ProcessedContent -replace '^## (.+)$', '$1'
    $ProcessedContent = $ProcessedContent -replace '^### (.+)$', '$1'
    $ProcessedContent = $ProcessedContent -replace '^#### (.+)$', '$1'
    
    # Remove markdown syntax
    $ProcessedContent = $ProcessedContent -replace '\*\*(.+?)\*\*', '$1'
    $ProcessedContent = $ProcessedContent -replace '\*(.+?)\*', '$1'
    $ProcessedContent = $ProcessedContent -replace '`(.+?)`', '$1'
    
    # Add content to Word document
    $Selection.TypeText($ProcessedContent)
    
    # Save the document
    $Document.SaveAs2($OutputFile, 16) # 16 = Word document format
    
    # Close document and quit Word
    $Document.Close()
    $Word.Quit()
    
    # Release COM objects
    [System.Runtime.Interopservices.Marshal]::ReleaseComObject($Document) | Out-Null
    [System.Runtime.Interopservices.Marshal]::ReleaseComObject($Word) | Out-Null
    
    Write-Host "Document successfully converted to: $OutputFile" -ForegroundColor Green
    
} catch {
    Write-Error "Error converting document: $($_.Exception.Message)"
    if ($Word) {
        $Word.Quit()
        [System.Runtime.Interopservices.Marshal]::ReleaseComObject($Word) | Out-Null
    }
}