# PowerShell 密碼過期檢查腳本

這是一個用於檢查使用者密碼過期狀態的 PowerShell 腳本，支援本地使用者和 Active Directory 使用者查詢。

## 功能特色

- ✅ 查詢本地使用者密碼過期狀態
- ✅ 查詢 Active Directory 使用者密碼過期狀態
- ✅ 支援單一使用者或批量查詢
- ✅ 彩色輸出和統計資訊
- ✅ 自動警告過期或即將過期的密碼
- ✅ 詳細的錯誤處理

## 系統需求

- Windows PowerShell 5.1 或更高版本
- 對於 AD 查詢：需要安裝 RSAT (Remote Server Administration Tools)
- 適當的權限來查詢使用者資訊

## 使用方法

### 基本用法

```powershell
# 查詢所有本地使用者
.\Check-PasswordExpiry.ps1

# 查詢特定本地使用者
.\Check-PasswordExpiry.ps1 -UserName "john"

# 查詢所有 Active Directory 使用者
.\Check-PasswordExpiry.ps1 -Domain

# 查詢特定 AD 使用者
.\Check-PasswordExpiry.ps1 -Domain -UserName "john"
```

### 參數說明

| 參數 | 類型 | 必填 | 說明 |
|------|------|------|------|
| `-UserName` | String | 否 | 指定要查詢的使用者名稱，不指定則查詢所有使用者 |
| `-Domain` | Switch | 否 | 指定查詢 Active Directory 使用者，預設查詢本地使用者 |

## 輸出說明

腳本會顯示以下資訊：

### 使用者資訊表格
- **UserName**: 使用者名稱
- **PasswordLastSet**: 密碼最後設定時間
- **PasswordExpires**: 密碼過期時間
- **DaysRemaining**: 剩餘天數
- **Status**: 狀態（Normal/Expires Soon/Expires Today/Expired/Never Expires）

### 統計資訊
- **Total Users**: 總使用者數
- **Expired**: 已過期的使用者數
- **Expiring Soon**: 即將過期的使用者數（7天內）
- **Never Expires**: 永不過期的使用者數
- **Normal**: 正常狀態的使用者數

## 狀態說明

| 狀態 | 說明 | 顏色 |
|------|------|------|
| Normal | 密碼正常，距離過期超過7天 | 綠色 |
| Expires Soon | 密碼將在7天內過期 | 黃色 |
| Expires Today | 密碼今天過期 | 黃色 |
| Expired | 密碼已過期 | 紅色 |
| Never Expires | 密碼永不過期 | 青色 |

## 範例輸出

```
=== User Password Expiration Status Check ===

Querying local users...

UserName PasswordLastSet     PasswordExpires     DaysRemaining Status      
-------- ---------------     ---------------     ------------- ------      
seiya    2025-08-01 21:18:09 2025-08-31 21:18:09             5 Expires Soon
john     2025-07-15 10:30:00 2025-08-14 10:30:00            -12 Expired     
admin    2025-06-01 14:20:00 Never                           N/A Never Expires

=== Statistics ===
Total Users: 3
Expired: 1
Expiring Soon: 1
Never Expires: 1
Normal: 0

⚠️  WARNING: Some user passwords have expired or will expire soon!

Query completed.
```

## 注意事項

1. **權限要求**: 執行腳本需要適當的權限來查詢使用者資訊
2. **執行原則**: 可能需要調整 PowerShell 執行原則：
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```
3. **RSAT 工具**: 查詢 AD 使用者需要安裝 RSAT 工具
4. **密碼原則**: 本地使用者的密碼過期天數預設為42天，可根據實際原則調整

## 疑難排解

### 常見問題

**Q: 執行時出現「無法載入檔案，因為這個系統上已停用指令碼執行」**
A: 需要調整 PowerShell 執行原則：
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

**Q: 查詢 AD 使用者時出現「未安裝 Active Directory PowerShell 模組」**
A: 需要安裝 RSAT 工具：
- Windows 10/11: 透過「設定」→「應用程式」→「選用功能」安裝 RSAT
- Windows Server: 透過「新增角色及功能」安裝

**Q: 統計資訊顯示不正確**
A: 確保腳本有足夠權限讀取使用者資訊，並檢查使用者帳戶狀態

## 技術細節

### 本地使用者查詢
- 使用 `Get-LocalUser` cmdlet
- 從登錄檔讀取密碼原則設定
- 預設密碼有效期為42天

### Active Directory 查詢
- 使用 `Get-ADUser` cmdlet
- 查詢 `msDS-UserPasswordExpiryTimeComputed` 屬性
- 自動處理 AD 密碼原則

## 版本資訊

- **版本**: 1.0
- **作者**: Cline AI Assistant
- **最後更新**: 2025-08-26
- **相容性**: Windows PowerShell 5.1+

## 授權

此腳本為開源軟體，可自由使用和修改。
