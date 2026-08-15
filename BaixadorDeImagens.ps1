Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

[System.Windows.Forms.Application]::EnableVisualStyles()

$form = New-Object System.Windows.Forms.Form
$form.Text = 'Baixador de imagens'
$form.Size = New-Object System.Drawing.Size(430, 205)
$form.StartPosition = 'CenterScreen'
$form.FormBorderStyle = 'FixedDialog'
$form.MaximizeBox = $false
$form.KeyPreview = $true

$title = New-Object System.Windows.Forms.Label
$title.Text = 'Cole uma imagem para salvar'
$title.Font = New-Object System.Drawing.Font('Segoe UI', 15, [System.Drawing.FontStyle]::Bold)
$title.AutoSize = $true
$title.Location = New-Object System.Drawing.Point(72, 30)

$instruction = New-Object System.Windows.Forms.Label
$instruction.Text = "Copie uma imagem e pressione Ctrl + V nesta janela.`r`nEm seguida, escolha o nome e a pasta para salvar."
$instruction.Font = New-Object System.Drawing.Font('Segoe UI', 10)
$instruction.AutoSize = $true
$instruction.Location = New-Object System.Drawing.Point(53, 72)
$instruction.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter

$button = New-Object System.Windows.Forms.Button
$button.Text = 'Salvar imagem da area de transferencia'
$button.Font = New-Object System.Drawing.Font('Segoe UI', 10)
$button.Size = New-Object System.Drawing.Size(300, 38)
$button.Location = New-Object System.Drawing.Point(57, 119)

function Save-ClipboardImage {
    if (-not [System.Windows.Forms.Clipboard]::ContainsImage()) {
        [System.Windows.Forms.MessageBox]::Show(
            'Nao encontrei uma imagem na area de transferencia. Copie uma imagem e tente novamente.',
            'Nenhuma imagem encontrada',
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Information
        )
        return
    }

    $dialog = New-Object System.Windows.Forms.SaveFileDialog
    $dialog.Title = 'Onde deseja salvar a imagem?'
    $dialog.Filter = 'Imagem PNG (*.png)|*.png|Imagem JPEG (*.jpg)|*.jpg|Bitmap (*.bmp)|*.bmp'
    $dialog.FilterIndex = 1
    $dialog.FileName = 'imagem-' + (Get-Date -Format 'yyyy-MM-dd-HHmmss') + '.png'
    $dialog.AddExtension = $true
    $dialog.OverwritePrompt = $true

    if ($dialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }

    $image = [System.Windows.Forms.Clipboard]::GetImage()
    try {
        switch ([System.IO.Path]::GetExtension($dialog.FileName).ToLowerInvariant()) {
            '.jpg' { $format = [System.Drawing.Imaging.ImageFormat]::Jpeg }
            '.jpeg' { $format = [System.Drawing.Imaging.ImageFormat]::Jpeg }
            '.bmp' { $format = [System.Drawing.Imaging.ImageFormat]::Bmp }
            default { $format = [System.Drawing.Imaging.ImageFormat]::Png }
        }
        $image.Save($dialog.FileName, $format)
        [System.Windows.Forms.MessageBox]::Show(
            "Imagem salva em:`r`n$($dialog.FileName)",
            'Imagem salva',
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Information
        )
    }
    catch {
        [System.Windows.Forms.MessageBox]::Show(
            "Nao foi possivel salvar a imagem.`r`n$($_.Exception.Message)",
            'Erro ao salvar',
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Error
        )
    }
    finally {
        if ($null -ne $image) { $image.Dispose() }
    }
}

$button.Add_Click({ Save-ClipboardImage })
$form.Add_KeyDown({
    param($sender, $event)
    if ($event.Control -and $event.KeyCode -eq [System.Windows.Forms.Keys]::V) {
        $event.SuppressKeyPress = $true
        Save-ClipboardImage
    }
})

$form.Controls.AddRange(@($title, $instruction, $button))
[void]$form.ShowDialog()
