# 醫療大數據分析期末報告
## GitHub Desktop × SAS 三人協作 SOP

適用於已安裝 GitHub Desktop、已有本機 `term_paper` 資料夾的小組。三人使用同一個私人 GitHub repository，各自在自己的電腦或 SAS 環境執行程式。

## 1. 建立共用 repository｜由資料夾建立者操作一次

1. 若資料夾內已有原始健保資料或個人層級的分析資料，先把這些資料移至 repo 外。SAS 的 `LIBNAME` 可以直接指向原始資料所在的資料夾。
2. 在現有 `term_paper` 根目錄新增 `.gitignore`。Windows 用記事本另存時，檔案類型選「所有檔案」，檔名填 `.gitignore`。

   ```gitignore
   *.sas7bdat
   *.sas7bcat
   *.sas7bvew
   *.log
   *.lst
   /data/
   /output/
   /config.local.sas
   ```

3. 在 GitHub Desktop 選 **File → Add local repository… → Choose…**，選現有的 `term_paper`。若可以直接加入，按 **Add repository**。若跳出 **create a repository here**，點該連結，使用名稱 `term_paper`，確認最終位置只有一層 `term_paper` 再按 **Create repository**。用 **Repository → Show in Explorer** 核對開啟的是原資料夾。
4. 把這份 SOP 放進資料夾並存為 `README.md`。若已有 README，把 SOP 存為 `SOP.md`。在 Desktop 的 **Changes** 檢查本次檔案清單，並在 **History** 確認既有提交也未包含原始資料。若資料曾被提交，先暫停發佈，因為 `.gitignore` 只會排除尚未追蹤的檔案。
5. 有待提交的檔案時，在 **Summary** 輸入 `Add collaboration SOP and ignore SAS data`，按 **Commit to main**（以畫面顯示的分支名稱為準）。按 **Publish repository**，保留 **Keep this code private** 勾選。若已連到 GitHub，直接開該 repo 網頁確認是 **Private**，再推送本機提交。
6. 在 GitHub repo 頁面開 **Settings → Collaborators → Add people**，輸入兩位組員的 GitHub 帳號並發出邀請。

完成標準：GitHub 網頁顯示 **Private**，且能看到 README（或 SOP）與 `.gitignore`。

## 2. 加入專案｜每位組員操作一次

1. 使用收到邀請的 GitHub 帳號接受邀請，GitHub Desktop 也登入同一帳號。
2. 選 **File → Clone repository…**，在清單選組長的 `term_paper`。也可切到 **URL** 貼上 repo 網址。
3. 選電腦上的一個新路徑，按 **Clone**。在 Desktop 確認 **Current Repository** 是 `term_paper`，並能打開 README。
4. 將課程提供的 SAS 資料留在自己的資料位置。若組員使用 SAS Studio，資料和要執行的程式須位於 SAS 伺服器可存取的位置。Windows 本機路徑只適用於能讀取該路徑的 SAS 環境。

完成標準：組員能開啟同一份 README，且能用自己的 SAS 環境讀取課程資料。

## 3. 每次改程式｜三人都使用同一流程

| 步驟 | 操作 |
|---|---|
| 1. 同步 | 在 Desktop 切到 `main`，按 **Fetch origin**。若按鈕變成 **Pull origin**，再按一次下載更新。 |
| 2. 開分支 | 從更新後的 `main` 選 **Current Branch → New Branch**。用任務命名，例如 `data/link-enrolment`。 |
| 3. 修改與重跑 | 在 SAS 修改程式，存回本機 clone 的同名 `.sas` 檔。若在 SAS Studio 修改，先把修改後的程式下載或複製回 clone。重跑受影響的步驟，檢查 SAS Log 是否有錯誤或異常警告，並確認筆數或輸出表。 |
| 4. 提交與上傳 | 在 **Changes** 檢查差異，在 **Summary** 寫明改了什麼後按 **Commit**。第一次上傳該分支按 **Publish branch**，後續按 **Push origin**。 |
| 5. 開合併請求 | 在 Desktop 按 **Create Pull Request**，或在 GitHub 網頁開啟 Pull Request。確認目標分支為 `main`。說明改了什麼、怎麼驗證、下游程式是否受影響。 |
| 6. 審查與合併 | 由另一位組員核對後，具權限的人在 GitHub 按 **Merge pull request**。合併後大家切回 `main`，再 Fetch／Pull。 |

若 Pull Request 顯示衝突，先找另一位修改同一段程式的組員確認要保留的差異，修正後重跑受影響的 SAS 步驟，再繼續合併。

### Pull Request 說明範本

```text
修改內容：
輸入與輸出資料表：
已重跑的 SAS 步驟：
核對結果（例如筆數、欄位或報告表格）：
需要另一位組員確認的地方：
```

## 4. SAS 程式交接

下表是建議檔名與中間表，三人可在第一個 Pull Request 一起確認。

| 程式 | 建議主責 | 輸入 | 輸出 |
|---|---|---|---|
| `01_prepare_data.sas` | 資料處理 | 課程原始 SAS 資料 | `WORK.CLEAN_CLAIMS` |
| `02_define_variables.sas` | 變項定義 | `WORK.CLEAN_CLAIMS` | `WORK.ANALYSIS_DATA` |
| `03_analysis.sas` | 統計分析 | `WORK.ANALYSIS_DATA` | 報告用的彙總表與圖 |

- 每人的資料路徑集中寫在自己的 `config.local.sas`，例如 `libname nhi "C:\NHIRD";`。開始前先跑本機設定，然後在**同一個 SAS 工作階段**依序執行 01、02、03，三支程式才能共用 `WORK`。
- GitHub 放 `.sas`、README 及變項定義。原始資料、個人層級輸出、SAS Log 及個人路徑設定留在各自的 SAS 環境。
- 若調整欄位名稱、納入條件或輸出表，請在合併前通知下游負責人並更新本表。
- 交件前由另一位組員從 GitHub 同一版 `main`，在新的 SAS 工作階段依序重跑三支程式。核對正文樣本數與主要表格，並記下交件版的 commit。

## 官方操作說明

- [加入現有本機 repository](https://docs.github.com/en/desktop/adding-and-cloning-repositories/adding-a-repository-from-your-local-computer-to-github-desktop)
- [從 GitHub Desktop 發佈專案](https://docs.github.com/en/desktop/adding-and-cloning-repositories/adding-an-existing-project-to-github-using-github-desktop)
- [邀請個人 repository 的協作者](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/repository-access-and-collaboration/inviting-collaborators-to-a-personal-repository)
- [用 GitHub Desktop 複製 repository](https://docs.github.com/en/desktop/adding-and-cloning-repositories/cloning-and-forking-repositories-from-github-desktop)
- [分支、提交及 Pull Request 流程](https://docs.github.com/en/get-started/start-your-journey/writing-and-storing-your-code)
