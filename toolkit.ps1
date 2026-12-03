# ==========================================================
#  Toolkit do Danilo
#  Menu unico para os programas de assistencia tecnica
#  Feito por Danilo Américo
#
#  Uso:
#  irm https://raw.githubusercontent.com/theamerico-hub/Toolkit/main/toolkit.ps1 | iex
# ==========================================================

& {

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$ToolkitUrl = 'https://raw.githubusercontent.com/theamerico-hub/Toolkit/main/toolkit.ps1'

# ----------------------------------------------------------
#  FERRAMENTAS
#  Para adicionar um programa novo, copie um bloco e troque
#  Nome, Desc e Url. O resto do menu se ajusta sozinho.
# ----------------------------------------------------------
$Ferramentas = @(
    [pscustomobject]@{
        Nome = 'Diagnóstico de PC'
        Desc = 'DiagPC — testa RAM, SSD, CPU/GPU e temperaturas e gera relatório'
        Url  = 'https://raw.githubusercontent.com/theamerico-hub/Diagpc/main/iniciar.ps1'
    }
    [pscustomobject]@{
        Nome = 'Backup Padrão Automático'
        Desc = 'BackupPC — pastas do usuário, navegadores e Outlook, com restauração'
        Url  = 'https://raw.githubusercontent.com/theamerico-hub/Backup-PC/main/Backup-Automatico.ps1'
    }
    [pscustomobject]@{
        Nome = 'Instalação Pós-Formatação'
        Desc = 'SetupPC — programas, Office, debloat, modo gamer e otimização'
        Url  = 'https://raw.githubusercontent.com/theamerico-hub/SetupPC/main/instalar.ps1'
    }
)

# ----------------------------------------------------------
#  Garante modo administrador (os programas filhos herdam)
# ----------------------------------------------------------
$identidade = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal  = New-Object Security.Principal.WindowsPrincipal($identidade)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'Reabrindo o Toolkit como administrador...' -ForegroundColor Yellow
    if ($PSCommandPath) {
        $argumentos = "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    } else {
        $cmd = "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; irm '$ToolkitUrl' | iex"
        $enc = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($cmd))
        $argumentos = "-NoProfile -ExecutionPolicy Bypass -EncodedCommand $enc"
    }
    try {
        Start-Process powershell.exe -Verb RunAs -ArgumentList $argumentos
    } catch {
        Write-Host 'O Toolkit precisa ser executado como administrador.' -ForegroundColor Red
    }
    return
}

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

# ----------------------------------------------------------
#  Funcoes
# ----------------------------------------------------------
function Get-ComandoIrm($url) {
    return "irm $url | iex"
}

function Iniciar-Ferramenta($f) {
    $lblStatus.Text = "Verificando conexão para $($f.Nome)..."
    $form.Refresh()

    try {
        Invoke-WebRequest -Uri $f.Url -Method Head -UseBasicParsing -TimeoutSec 10 | Out-Null
    } catch {
        $lblStatus.Text = 'Falha ao acessar o GitHub.'
        [System.Windows.Forms.MessageBox]::Show(
            "Não foi possível acessar o programa `"$($f.Nome)`".`n`nVerifique a internet do computador.`n`nLink: $($f.Url)",
            'Toolkit do Danilo', 'OK', 'Warning') | Out-Null
        return
    }

    $cmd = @"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
`$Host.UI.RawUI.WindowTitle = '$($f.Nome) — Toolkit do Danilo'
try {
    irm '$($f.Url)' | iex
} catch {
    Write-Host ''
    Write-Host "Erro ao executar: `$_" -ForegroundColor Red
    Read-Host 'Pressione Enter para fechar'
}
"@
    $enc = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($cmd))
    Start-Process powershell.exe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -EncodedCommand $enc"
    $lblStatus.Text = "$($f.Nome) aberto em outra janela."
}

# ----------------------------------------------------------
#  Informacoes do PC
# ----------------------------------------------------------
$infoPC = 'Não foi possível ler as informações do PC.'
try {
    $cs   = Get-CimInstance Win32_ComputerSystem
    $os   = Get-CimInstance Win32_OperatingSystem
    $cpu  = (Get-CimInstance Win32_Processor | Select-Object -First 1).Name.Trim()
    $bios = Get-CimInstance Win32_BIOS
    $ram  = [math]::Round($cs.TotalPhysicalMemory / 1GB)
    $infoPC = "$($cs.Manufacturer) $($cs.Model)   |   Série: $($bios.SerialNumber)`n" +
              "$($os.Caption) (build $($os.BuildNumber))`n" +
              "$cpu   |   $ram GB RAM"
} catch {}

# ----------------------------------------------------------
#  Interface
# ----------------------------------------------------------
$corFundo   = [System.Drawing.Color]::FromArgb(245, 246, 248)
$corTopo    = [System.Drawing.Color]::FromArgb(31, 41, 55)
$corBotao   = [System.Drawing.Color]::FromArgb(37, 99, 235)
$corCartao  = [System.Drawing.Color]::White
$corTextoSe = [System.Drawing.Color]::FromArgb(100, 110, 125)

$fonte       = New-Object System.Drawing.Font('Segoe UI', 9)
$fonteNegr   = New-Object System.Drawing.Font('Segoe UI', 10.5, [System.Drawing.FontStyle]::Bold)
$fonteTitulo = New-Object System.Drawing.Font('Segoe UI', 16, [System.Drawing.FontStyle]::Bold)

$largura = 600

$form = New-Object System.Windows.Forms.Form
$form.Text = 'Toolkit do Danilo'
$form.StartPosition = 'CenterScreen'
$form.FormBorderStyle = 'FixedSingle'
$form.MaximizeBox = $false
$form.BackColor = $corFundo
$form.Font = $fonte

# Topo
$painelTopo = New-Object System.Windows.Forms.Panel
$painelTopo.Location = New-Object System.Drawing.Point(0, 0)
$painelTopo.Size = New-Object System.Drawing.Size($largura, 110)
$painelTopo.BackColor = $corTopo
$form.Controls.Add($painelTopo)

$lblTitulo = New-Object System.Windows.Forms.Label
$lblTitulo.Text = 'Toolkit do Danilo'
$lblTitulo.Font = $fonteTitulo
$lblTitulo.ForeColor = [System.Drawing.Color]::White
$lblTitulo.Location = New-Object System.Drawing.Point(20, 12)
$lblTitulo.AutoSize = $true
$painelTopo.Controls.Add($lblTitulo)

$lblInfo = New-Object System.Windows.Forms.Label
$lblInfo.Text = $infoPC
$lblInfo.ForeColor = [System.Drawing.Color]::FromArgb(200, 210, 225)
$lblInfo.Location = New-Object System.Drawing.Point(22, 50)
$lblInfo.Size = New-Object System.Drawing.Size(($largura - 40), 55)
$painelTopo.Controls.Add($lblInfo)

# Cartoes das ferramentas
$y = 125
foreach ($f in $Ferramentas) {
    $cartao = New-Object System.Windows.Forms.Panel
    $cartao.Location = New-Object System.Drawing.Point(15, $y)
    $cartao.Size = New-Object System.Drawing.Size(($largura - 46), 70)
    $cartao.BackColor = $corCartao
    $cartao.BorderStyle = 'FixedSingle'

    $lblNome = New-Object System.Windows.Forms.Label
    $lblNome.Text = $f.Nome
    $lblNome.Font = $fonteNegr
    $lblNome.Location = New-Object System.Drawing.Point(12, 10)
    $lblNome.AutoSize = $true
    $cartao.Controls.Add($lblNome)

    $lblDesc = New-Object System.Windows.Forms.Label
    $lblDesc.Text = $f.Desc
    $lblDesc.ForeColor = $corTextoSe
    $lblDesc.Location = New-Object System.Drawing.Point(12, 36)
    $lblDesc.Size = New-Object System.Drawing.Size(400, 20)
    $cartao.Controls.Add($lblDesc)

    $btnAbrir = New-Object System.Windows.Forms.Button
    $btnAbrir.Text = 'Abrir'
    $btnAbrir.Size = New-Object System.Drawing.Size(100, 30)
    $btnAbrir.Location = New-Object System.Drawing.Point(($cartao.Width - 115), 10)
    $btnAbrir.FlatStyle = 'Flat'
    $btnAbrir.FlatAppearance.BorderSize = 0
    $btnAbrir.BackColor = $corBotao
    $btnAbrir.ForeColor = [System.Drawing.Color]::White
    $btnAbrir.Cursor = [System.Windows.Forms.Cursors]::Hand
    $btnAbrir.Tag = $f
    $btnAbrir.Add_Click({ Iniciar-Ferramenta $this.Tag })
    $cartao.Controls.Add($btnAbrir)

    $lnkCopiar = New-Object System.Windows.Forms.LinkLabel
    $lnkCopiar.Text = 'Copiar comando'
    $lnkCopiar.Location = New-Object System.Drawing.Point(($cartao.Width - 112), 45)
    $lnkCopiar.AutoSize = $true
    $lnkCopiar.Tag = $f
    $lnkCopiar.Add_LinkClicked({
        [System.Windows.Forms.Clipboard]::SetText((Get-ComandoIrm $this.Tag.Url))
        $lblStatus.Text = "Comando de $($this.Tag.Nome) copiado."
    })
    $cartao.Controls.Add($lnkCopiar)

    $form.Controls.Add($cartao)
    $y += 80
}

# Rodape
$lblStatus = New-Object System.Windows.Forms.Label
$lblStatus.Text = 'Pronto. Escolha um programa.'
$lblStatus.ForeColor = $corTextoSe
$lblStatus.Location = New-Object System.Drawing.Point(17, ($y + 5))
$lblStatus.Size = New-Object System.Drawing.Size(($largura - 50), 20)
$form.Controls.Add($lblStatus)

$lblAutor = New-Object System.Windows.Forms.Label
$lblAutor.Text = 'Feito por Danilo Américo'
$lblAutor.ForeColor = $corTextoSe
$lblAutor.Location = New-Object System.Drawing.Point(17, ($y + 32))
$lblAutor.AutoSize = $true
$form.Controls.Add($lblAutor)

$lnkToolkit = New-Object System.Windows.Forms.LinkLabel
$lnkToolkit.Text = 'Copiar comando do Toolkit'
$lnkToolkit.AutoSize = $true
$lnkToolkit.Location = New-Object System.Drawing.Point(($largura - 190), ($y + 32))
$lnkToolkit.Add_LinkClicked({
    [System.Windows.Forms.Clipboard]::SetText((Get-ComandoIrm $ToolkitUrl))
    $lblStatus.Text = 'Comando do Toolkit copiado.'
})
$form.Controls.Add($lnkToolkit)

$form.ClientSize = New-Object System.Drawing.Size(($largura - 16), ($y + 62))
$form.Topmost = $false
[void]$form.ShowDialog()
$form.Dispose()

}
