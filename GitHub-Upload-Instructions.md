# 將 PowerShell 密碼檢查腳本上傳到 GitHub 的步驟

## 第一步：在 GitHub 上創建新儲存庫

1. 前往 [GitHub.com](https://github.com) 並登入您的帳號 (seiyalee@gmail.com)
2. 點擊右上角的 "+" 號，選擇 "New repository"
3. 填寫儲存庫資訊：
   - **Repository name**: `powershell-password-expiry-checker`
   - **Description**: `PowerShell script to check user password expiration status for local and Active Directory users`
   - **Visibility**: 選擇 Public 或 Private（建議選 Public）
   - **不要勾選** "Add a README file"（我們已經有了）
   - **不要勾選** "Add .gitignore"
   - **不要勾選** "Choose a license"
4. 點擊 "Create repository"

## 第二步：連接本地儲存庫到 GitHub

創建儲存庫後，GitHub 會顯示一個頁面，請複製 "…or push an existing repository from the command line" 部分的指令。

通常會是這樣的格式：
```bash
git remote add origin https://github.com/seiyalee/powershell-password-expiry-checker.git
git branch -M main
git push -u origin main
```

## 第三步：執行推送指令

在 PowerShell 中執行以下指令（請替換為您實際的儲存庫 URL）：

```powershell
# 添加遠端儲存庫
git remote add origin https://github.com/seiyalee/powershell-password-expiry-checker.git

# 推送到 GitHub
git push -u origin main
```

## 如果遇到認證問題

如果推送時要求認證，您有幾個選項：

### 選項 1：使用 Personal Access Token（推薦）
1. 前往 GitHub Settings > Developer settings > Personal access tokens > Tokens (classic)
2. 點擊 "Generate new token (classic)"
3. 選擇適當的權限（至少需要 `repo` 權限）
4. 複製生成的 token
5. 在推送時，使用您的 GitHub 使用者名稱和 token 作為密碼

### 選項 2：使用 GitHub Desktop
1. 下載並安裝 [GitHub Desktop](https://desktop.github.com/)
2. 登入您的 GitHub 帳號
3. 將本地儲存庫添加到 GitHub Desktop
4. 使用 GitHub Desktop 進行推送

## 完成後

成功推送後，您的 PowerShell 腳本就會出現在 GitHub 上，其他人可以：
- 查看和下載您的腳本
- 提出問題或建議
- Fork 您的專案進行修改
- 給您的專案加星標

## 儲存庫結構

您的 GitHub 儲存庫將包含：
```
powershell-password-expiry-checker/
├── Check-PasswordExpiry.ps1    # 主要腳本檔案
├── README.md                   # 使用說明文件
└── GitHub-Upload-Instructions.md  # 這個指引檔案
```

## 後續維護

- 當您修改腳本時，使用 `git add`, `git commit`, `git push` 來更新 GitHub 上的版本
- 可以使用 GitHub 的 Issues 功能來追蹤問題和功能請求
- 可以使用 GitHub 的 Releases 功能來發布新版本
