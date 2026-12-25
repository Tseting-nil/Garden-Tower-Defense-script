-- ===== 輸出統一出口 =====
if not getgenv().GTD_Log then
	getgenv().GTD_LogBuffer = {}
	getgenv().GTD_Log = function(level, ...)
		local parts = table.pack(...)
		for i = 1, parts.n do
			parts[i] = tostring(parts[i])
		end
		local line = { level = level, text = table.concat(parts, " "), at = os.date("%H:%M:%S") }
		local buf = getgenv().GTD_LogBuffer
		buf[#buf + 1] = line
		if #buf > 300 then
			table.remove(buf, 1)
		end
		local sink = getgenv().GTD_LogSink
		if sink then
			pcall(sink, line)
		end
	end
end
-- 遊戲 1.76.0+：關卡屬性搬到 workspace.Contexts.<RunId>，先讀 Context、退回 workspace
local function GTD_GetContext()
	local ctxs = workspace:FindFirstChild("Contexts")
	if not ctxs then return nil end
	local children = ctxs:GetChildren()
	if #children == 0 then return nil end
	if #children == 1 then return children[1] end

	local best = nil
	local bestScore = -1
	for _, c in ipairs(children) do
		if c:IsA("Folder") or c:FindFirstChild("Entities") or c:GetAttribute("Config") or c:GetAttribute("RunId") then
			local score = 0
			local tdNum = tonumber(c.Name:match("(%d+)$"))
			if tdNum then score = tdNum * 1000 end
			local gst = c:GetAttribute("GameStartTime")
			if type(gst) == "number" then score = math.max(score, gst) end
			local voteEnd = c:GetAttribute("DifficultyVoteEnd")
			if type(voteEnd) == "number" then score = math.max(score, voteEnd) end
			local endT = c:GetAttribute("GameEndTime")
			local hp = c:GetAttribute("BaseHP_1")
			if endT == nil and (hp == nil or hp > 0) then
				score = score + 10000000000
			end
			if score > bestScore then
				bestScore = score
				best = c
			end
		end
	end
	return best or children[#children]
end

local function GTD_WA(name)
	local ctx = GTD_GetContext()
	if ctx then
		local v = ctx:GetAttribute(name)
		if v == nil and name == "BaseHP" then v = ctx:GetAttribute("BaseHP_1") end
		if v ~= nil then return v end
	end
	return workspace:GetAttribute(name)
end
-- 遊戲新版 ClientDataHandler 沒有 GetData()，改用 GetValueNow(欄位名)；回傳可用 data.Seeds 讀取的代理表（舊版仍走 GetData）
local function GTD_GetClientData()
	local rs = game:GetService("ReplicatedStorage")
	local loader = rs:FindFirstChild("ClientLoader")
	if not loader then
		local plr = game:GetService("Players").LocalPlayer
		local pg = plr and plr:FindFirstChild("PlayerGui")
		local lh = pg and pg:FindFirstChild("LogicHolder")
		loader = lh and lh:FindFirstChild("ClientLoader")
	end
	if not loader then
		loader = rs:WaitForChild("ClientLoader", 10)
	end
	local cdhMod = loader and loader:WaitForChild("Modules", 10):WaitForChild("ClientDataHandler", 10)
	local cdh = cdhMod and require(cdhMod)
	if not cdh then
		return nil
	end
	if type(cdh.GetData) == "function" then
		return cdh.GetData()
	end
	local getter = cdh.GetValueNow or cdh.GetValue
	if type(getter) ~= "function" then
		return nil
	end
	return setmetatable({}, {
		__index = function(_, key)
			local ok, v = pcall(getter, key)
			return ok and v or nil
		end,
	})
end
local function GTD_WAChanged(name)
	local ctx = GTD_GetContext()
	if ctx then return ctx:GetAttributeChangedSignal(name) end
	return workspace:GetAttributeChangedSignal(name)
end
local print = function(...) getgenv().GTD_Log("info", ...) end
local warn = function(...) getgenv().GTD_Log("warn", ...) end

-- 側邊通知模組
if not getgenv().NotificationModule then
	loadstring(game:HttpGet("https://gist.githubusercontent.com/Tseting-nil/08653e6aa9fc12a9f097bfb10e6654e7/raw/00001d614d928fc5dafce59133a012dd78419afd/%25E5%2581%25B4%25E9%2582%258A%25E9%2580%259A%25E7%259F%25A5%25E6%25A8%25A1%25E7%25B5%2584.lua"))()
end

if not getgenv().MOVEAPI then
  local MoveAPI = loadstring(game:HttpGet("https://gist.githubusercontent.com/Tseting-nil/494a4830fa6d3466596e4e01ca25bdee/raw/140ff1a64939d3ecec9ef11858dd2024bcb3bc7a/%25E5%25B7%25A1%25E8%25B7%25AF%25E6%25A8%25A1%25E7%25B5%2584"))()
  MoveAPI:SetJumpEnabled(false)
  MoveAPI:SetDirectMovementDistance(30)
  MoveAPI:SetPathVisualization(false) -- 新版預設會畫路徑點
  getgenv().MOVEAPI = MoveAPI
end
local Move = getgenv().MOVEAPI

-- 生成當前腳本執行的唯一實例 ID，用於清理舊線程，防重複運行
local myInstanceId = tostring(tick()) .. "_" .. tostring(math.random(1000, 9999))
getgenv().GTD_UI_InstanceId = myInstanceId

-- 局部掛機狀態控制（每個 UI 獨立，每次加載皆從 0 開始）
local matchCount = 0
local alrEnabled = true

-- i18n
local HttpService = game:GetService("HttpService")
local currentLang = "zh"
do
	local API_VAR_PATH = "Tsetingnil_script/keysystem.json"
	pcall(function()
		if isfile and isfile(API_VAR_PATH) and readfile then
			local raw = readfile(API_VAR_PATH)
			if raw and raw ~= "" then
				local ok, data = pcall(HttpService.JSONDecode, HttpService, raw)
				local scriptLang = nil
				if ok and type(data) == "table" then
					scriptLang = data.script_language or data.language
				else
					scriptLang = raw:match('"script_language"%s*:%s*"([^"]+)"') or raw:match('"language"%s*:%s*"([^"]+)"')
				end
				
				if scriptLang then
					local sl = tostring(scriptLang):lower()
					if sl:find("chinese") or sl:find("zh") then
						currentLang = "zh"
					elseif sl:find("english") or sl:find("en") then
						currentLang = "en"
					end
				end
			end
		end
	end)
end

local i18n = {
	zh = {
		windowTitle    = "遊戲內介面",
		tab_main       = "Main",
		tab_playinfo   = "玩家資訊",
		tab_localscript = "本地腳本",
		tab_event      = "Event",
		tab_log        = "日誌",
		event_collect_section = "自動撿取",
		event_collect_toggle = "自動撿取（Lucky Block／蛋／鑽石…）",
		event_collect_started = "自動撿取已啟動",
		event_collect_stopped = "自動撿取已停止",
		event_load_failed = "%s 載入失敗：%s",
		event_run_error = "%s 執行錯誤：%s",
		event_gift_section = "聖誕禮物尋寶（寶箱 ESP + MoveAPI）",
		event_gift_progress = "進度：總計 %d / %d｜本場未收 %d 個",
		event_gift_status_idle = "狀態：待機",
		event_gift_status_moving = "狀態：前往 %s（%.0f studs）",
		event_gift_status_wait = "狀態：已到達 %s，等待撿取...",
		event_gift_status_done = "狀態：本場可移動禮物已收集完成",
		event_gift_status_stopped = "狀態：已停止",
		event_gift_auto_toggle = "自動移動收集本場禮物（MoveAPI）",
		event_gift_esp_toggle = "顯示寶箱 ESP（位置與距離）",
		event_gift_esp_on = "已開啟聖誕禮物寶箱 ESP",
		event_gift_esp_off = "已關閉聖誕禮物寶箱 ESP",
		event_gift_stop_btn = "停止移動",
		event_gift_refresh_btn = "刷新",
		event_gift_select_label = "本場禮物",
		event_gift_select_ph = "選擇本場禮物...",
		event_gift_move_btn = "移動到選中禮物（MoveAPI）",
		event_gift_no_config = "無法讀取 GiftHunt 設定（需 1.83.0+）",
		event_gift_no_moveapi = "區域 MoveAPI 載入失敗",
		event_gift_no_char = "找不到角色或 HumanoidRootPart",
		event_gift_please_select = "請先選擇一個本場禮物",
		event_gift_no_pos = "目前場內找不到「%s」的座標",
		event_gift_collected_ok = "已收集：%s",
		event_gift_arrived = "已移動至：%s",
		event_gift_timeout = "移動逾時，略過：%s",
		event_gift_none_left = "本場目前沒有未收集的禮物",
		event_gift_empty_list = "（本場無未收集禮物）",
		sectionStatus  = "當前狀態",
		envChecking    = "環境檢查中...",
		gameState      = "遊戲當前狀態",
		autoReplay     = "重開",
		sectionControl = "控制按鈕",
		btnToggleAutoReplay = "控制自動重開",
		btnManualReplay     = "手動重開",
		btnLobby            = "回大廳",
		btnStopQueue        = "停止佇列",
		noEnv          = "無環境",
		cantLeave      = "遊戲限制未完成戰鬥無法離開",
		stateLobby     = "當前遊戲狀態：在大廳",
		stateCombat    = "當前遊戲狀態：戰鬥中",
		stateGameOver  = "當前遊戲狀態：結束",
		stateUnknown   = "當前遊戲狀態：未知",
		envExist       = "環境檢查：本地環境存在",
		envNotExist    = "環境檢查：本地環境不存在",
		apiInfoFmt     = "API 版本：v%s（遊戲 v%s）| 更新：%s",
		apiInfoNA      = "API 版本：---",
		autoReplayOn   = "自動重新戰鬥：已開啟",
		autoReplayOff  = "自動重新戰鬥：未開啟",
		queueRemaining = "佇列剩餘：",
		queueNA        = "---",
		queueOvertime  = "（超時）",
		localscript_path           = "路徑: ",
		localscript_list           = "腳本列表",
		localscript_refresh        = "重新整理",
		localscript_run            = "執行",
		localscript_no_scripts     = "目錄中無腳本",
		localscript_done           = "執行完成",
		localscript_error          = "執行錯誤",
		localscript_refreshed      = "清單已重新整理",
		localscript_delete         = "刪除",
		localscript_confirm_title  = "確認刪除?",
		localscript_confirm_title2 = "⚠ 此操作無法復原",
		localscript_confirm_yes    = "確認",
		localscript_confirm_no     = "取消",
		localscript_delete_final   = "永久刪除",
		localscript_deleted        = "已刪除",
		localscript_delete_error   = "刪除失敗",
		localscript_info           = "i",
		localscript_info_no_block  = "（無資訊區塊）",
		localscript_info_read_fail = "讀取失敗",
		localscript_info_close     = "關閉",
		localscript_info_copy      = "複製",
		localscript_info_copied    = "已複製到剪貼簿",
		localscript_save_running    = "儲存正在運行的腳本",
		localscript_save            = "儲存",
		localscript_save_name_title = "輸入儲存名稱",
		localscript_save_name_ph    = "腳本名稱...",
		localscript_save_success    = "已儲存",
		localscript_save_error      = "儲存失敗",
		localscript_save_no_running = "無正在運行的腳本",
		replayConfirm_title    = "確認手動重開?",
		lobbyConfirm_title     = "確認回到大廳?",
		stopQueueConfirm_title = "確認停止自動化佇列?",
		stopQueueNotRunning    = "目前沒有運行中的佇列",
		stopQueueSuccess       = "已送出停止佇列請求",
		alreadyRunning         = "自動化佇列已在運行中",
		playCashInit           = "金錢：---",
		playSeedsInit          = "種子：---",
		playTraitTokensInit    = "附魔代幣：---",
		playTotalSeedsInit     = "累計賺取種子：---",
		playGamesWonInit       = "贏得場數：---",
		playEnemiesKilledInit  = "總擊殺敵人：---",
		playTimePlayedInit     = "總遊戲時長：---",
		playBeggarDonatedInit  = "乞丐已捐贈：---",
		playCurrencyNotFound   = "找不到玩家貨幣資料",
		playCashFmt            = "金錢：%s",
		playSeedsFmt           = "種子：%s",
		playTraitTokensFmt     = "附魔代幣：%s",
		playTotalSeedsFmt      = "累計賺取種子：%s",
		playGamesWonFmt        = "贏得場數：%s",
		playEnemiesKilledFmt   = "總擊殺敵人：%s",
		playTimePlayedFmt      = "總遊戲時長：%s",
		playBeggarDonatedFmt   = "乞丐已捐贈：%s",
		tab_settings              = "設置",
		keyTimeLabel              = "密鑰剩餘時間：",
		keyTimePerm               = "永久",
		keyExpired                = "已過期",
		unitDay = "天", unitHour = "時", unitMin = "分",
		key_update_btn            = "更新密鑰",
		key_no_update_needed      = "密鑰剩餘時間大於 1 天，無需更新密鑰",
		instantUpdate             = "自動更新",
		onText = "開", offText = "關",
		instantUpdateConfirmTitle = "確認關閉自動更新？",
		instantUpdateConfirmDesc  = "關閉後主腳本只會在『大廳』更新，掛機中途不會被打斷。",
		tab_stats              = "統計",
		stats_section          = "累計統計",
		stats_wins             = "勝：",
		stats_losses           = "輸：",
		stats_total            = "總場：",
		stats_winrate          = "勝率：",
		stats_money            = "賺取種子：",
		stats_punish           = "懲罰計數：",
		stats_punish_active    = "%d（目前 -%d%%，剩 %ds）",
		stats_lastPunish       = "上次懲罰：",
		stats_never_punish     = "無",
		stats_lastReset        = "上次重置：",
		stats_reset            = "重置統計",
		stats_reset_confirm    = "確認重置統計？",
		stats_never_reset      = "從未重置",
		autoLobbyReplay_title = "自動重新開局設定",
		autoLobbyReplay_label = "自動重開場數：%d / %d",
		autoLobbyReplay_btn_on = "自動重開：已開啟",
		autoLobbyReplay_btn_off = "自動重開：已關閉",
		autoLobbyReplay_btn_reset = "手動重置場數",
		autoLobbyReplay_reset_msg = "場數已手動重設為 0",
		autoLobbyReplay_toggle = "自動重開",
		rotation_pool_header = "輪換腳本池（可多選，每 N 場換一支）",
		rotation_interval_label = "每幾場輪換",
		rotation_refresh_btn = "重新整理清單",
		rotation_save_btn = "儲存輪換設定",
		rotation_no_scripts = "Script 資料夾內沒有可用腳本",
		rotation_saved_msg = "輪換設定已儲存：%d 支腳本，每 %d 場輪換",
		rotation_empty_pool = "未選任何輪換腳本，將以同一支腳本重開",
		rotation_picked_msg = "本輪換到腳本：%s",
		rotation_apply_fail = "套用輪換腳本失敗，沿用目前腳本",
	},
	en = {
		windowTitle    = "In-Game UI",
		tab_main       = "Main",
		tab_playinfo   = "Player Info",
		tab_localscript = "Local Script",
		tab_event      = "Event",
		tab_log        = "Log",
		event_collect_section = "Auto Collect",
		event_collect_toggle = "Auto Collect (Lucky Block / Egg / Diamond...)",
		event_collect_started = "Auto Collect started",
		event_collect_stopped = "Auto Collect stopped",
		event_load_failed = "%s load failed: %s",
		event_run_error = "%s run error: %s",
		event_gift_section = "Christmas Gift Hunt (ESP + MoveAPI)",
		event_gift_progress = "Progress: Total %d / %d | Map Todo: %d",
		event_gift_status_idle = "Status: Idle",
		event_gift_status_moving = "Status: Moving to %s (%.0f studs)",
		event_gift_status_wait = "Status: Arrived at %s, collecting...",
		event_gift_status_done = "Status: Map gifts collected",
		event_gift_status_stopped = "Status: Stopped",
		event_gift_auto_toggle = "Auto Move & Collect Map Gifts (MoveAPI)",
		event_gift_esp_toggle = "Show Gift Box ESP (Position & Dist)",
		event_gift_esp_on = "Christmas Gift ESP enabled",
		event_gift_esp_off = "Christmas Gift ESP disabled",
		event_gift_stop_btn = "Stop Move",
		event_gift_refresh_btn = "Refresh",
		event_gift_select_label = "Map Gift",
		event_gift_select_ph = "Select a map gift...",
		event_gift_move_btn = "Move to Selected Gift (MoveAPI)",
		event_gift_no_config = "GiftHunt config unavailable (v1.83.0+)",
		event_gift_no_moveapi = "Local MoveAPI failed to load",
		event_gift_no_char = "Character / HumanoidRootPart not found",
		event_gift_please_select = "Please select a gift first",
		event_gift_no_pos = "Cannot find '%s' in this map",
		event_gift_collected_ok = "Collected: %s",
		event_gift_arrived = "Arrived at: %s",
		event_gift_timeout = "Move timeout, skipped: %s",
		event_gift_none_left = "No uncollected gifts detected in this map",
		event_gift_empty_list = "(No uncollected gifts in map)",
		sectionStatus  = "Current Status",
		envChecking    = "Checking environment...",
		gameState      = "Game State",
		autoReplay     = "Auto Replay",
		sectionControl = "Control Buttons",
		btnToggleAutoReplay = "Toggle Auto Replay",
		btnManualReplay     = "Replay",
		btnLobby            = "To Lobby",
		btnStopQueue        = "Stop Queue",
		noEnv          = "No Environment",
		cantLeave      = "Cannot leave mid-combat",
		stateLobby     = "Game State: In Lobby",
		stateCombat    = "Game State: In Combat",
		stateGameOver  = "Game State: Game Over",
		stateUnknown   = "Game State: Unknown",
		envExist       = "Environment: Local env exists",
		envNotExist    = "Environment: Local env missing",
		apiInfoFmt     = "API Ver: v%s (Game v%s) | Updated: %s",
		apiInfoNA      = "API Ver: ---",
		autoReplayOn   = "Auto Replay: Enabled",
		autoReplayOff  = "Auto Replay: Disabled",
		queueRemaining = "Queue Remaining: ",
		queueNA        = "---",
		queueOvertime  = " (overtime)",
		localscript_path           = "Path: ",
		localscript_list           = "Script List",
		localscript_refresh        = "Refresh",
		localscript_run            = "Run",
		localscript_no_scripts     = "No scripts in directory",
		localscript_done           = "Executed",
		localscript_error          = "Error",
		localscript_refreshed      = "List refreshed",
		localscript_delete         = "Delete",
		localscript_confirm_title  = "Confirm Delete?",
		localscript_confirm_title2 = "⚠ This cannot be undone",
		localscript_confirm_yes    = "Confirm",
		localscript_confirm_no     = "Cancel",
		localscript_delete_final   = "Delete Forever",
		localscript_deleted        = "Deleted",
		localscript_delete_error   = "Delete failed",
		localscript_info           = "i",
		localscript_info_no_block  = "(No info block)",
		localscript_info_read_fail = "Read failed",
		localscript_info_close     = "Close",
		localscript_info_copy      = "Copy",
		localscript_info_copied    = "Copied to clipboard",
		localscript_save_running    = "Save Running Script",
		localscript_save            = "Save",
		localscript_save_name_title = "Enter Save Name",
		localscript_save_name_ph    = "Script name...",
		localscript_save_success    = "Saved",
		localscript_save_error      = "Save failed",
		localscript_save_no_running = "No running script",
		replayConfirm_title    = "Confirm Replay?",
		lobbyConfirm_title     = "Confirm back to Lobby?",
		stopQueueConfirm_title = "Confirm stop automation queue?",
		stopQueueNotRunning    = "No queue is currently running",
		stopQueueSuccess       = "Stop queue request sent",
		alreadyRunning         = "Automation queue is already running",
		playCashInit           = "Cash: ---",
		playSeedsInit          = "Seeds: ---",
		playTraitTokensInit    = "Trait Tokens: ---",
		playTotalSeedsInit     = "Total Seeds Earned: ---",
		playGamesWonInit       = "Games Won: ---",
		playEnemiesKilledInit  = "Total Enemies Killed: ---",
		playTimePlayedInit     = "Total Time Played: ---",
		playBeggarDonatedInit  = "Seeds Donated to Beggar: ---",
		playCurrencyNotFound   = "Player currency data not found",
		playCashFmt            = "Cash: %s",
		playSeedsFmt           = "Seeds: %s",
		playTraitTokensFmt     = "Trait Tokens: %s",
		playTotalSeedsFmt      = "Total Seeds Earned: %s",
		playGamesWonFmt        = "Games Won: %s",
		playEnemiesKilledFmt   = "Total Enemies Killed: %s",
		playTimePlayedFmt      = "Total Time Played: %s",
		playBeggarDonatedFmt   = "Seeds Donated to Beggar: %s",
		tab_settings              = "Settings",
		keyTimeLabel              = "Key time left: ",
		keyTimePerm               = "Permanent",
		keyExpired                = "Expired",
		unitDay = "d", unitHour = "h", unitMin = "m",
		key_update_btn            = "Update Key",
		key_no_update_needed      = "Key remaining time is > 1 day, no need to update",
		instantUpdate             = "Auto Update",
		onText = "ON", offText = "OFF",
		instantUpdateConfirmTitle = "Disable auto update?",
		instantUpdateConfirmDesc  = "When off, the main script only updates in the LOBBY — farming won't be interrupted.",
		tab_stats              = "Stats",
		stats_section          = "Cumulative Stats",
		stats_wins             = "Wins: ",
		stats_losses           = "Losses: ",
		stats_total            = "Total: ",
		stats_winrate          = "Win Rate: ",
		stats_money            = "Seeds Earned: ",
		stats_punish           = "Punishments: ",
		stats_punish_active    = "%d (Active -%d%%, %ds left)",
		stats_lastPunish       = "Last Punishment: ",
		stats_never_punish     = "None",
		stats_lastReset        = "Last Reset: ",
		stats_reset            = "Reset Stats",
		stats_reset_confirm    = "Confirm Reset?",
		stats_never_reset      = "Never reset",
		autoLobbyReplay_title = "Auto Lobby Replay Config",
		autoLobbyReplay_label = "Auto Lobby Replay: %d / %d",
		autoLobbyReplay_btn_on = "Auto Replay: ON",
		autoLobbyReplay_btn_off = "Auto Replay: OFF",
		autoLobbyReplay_btn_reset = "Reset Match Count",
		autoLobbyReplay_reset_msg = "Match count has been reset to 0",
		autoLobbyReplay_toggle = "Auto Lobby Replay",
		rotation_pool_header = "Script Rotation Pool (multi-select, swap every N games)",
		rotation_interval_label = "Games per rotation",
		rotation_refresh_btn = "Refresh List",
		rotation_save_btn = "Save Rotation Config",
		rotation_no_scripts = "No scripts available in the Script folder",
		rotation_saved_msg = "Rotation saved: %d scripts, swap every %d games",
		rotation_empty_pool = "No rotation scripts selected; restarting with the same script",
		rotation_picked_msg = "Rotated to script: %s",
		rotation_apply_fail = "Failed to apply rotation script; keeping current script",
	},
}

local L = i18n[currentLang]
local fontSize = currentLang == "en" and 14 or nil

local Msg = getgenv().NotificationModule
local GTD_API = nil
local Scripttable = nil
local Mainfunction = nil

-- ========================================================================== --
-- GUI

local ReGui = loadstring(game:HttpGet("https://gist.githubusercontent.com/Tseting-nil/169b7303e1418cb301bad5ab427e9351/raw/93e90190f628387b545eef62b49e4ce146d1dad8/GUI:ReGui"))()

local UserInputService = game:GetService("UserInputService")
local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local windowSize = currentLang == "en" and UDim2.new(0, 325, 0, 280) or UDim2.new(0, 325, 0, 280)

local TabsWindow =  ReGui:TabsWindow({
	Title = L.windowTitle,
	Size = windowSize,
	NoScroll = true,
})

local Tabs = {}

for _, Name in ipairs({
	L.tab_main,
	L.tab_playinfo,
	L.tab_localscript,
	L.tab_settings,
	L.tab_event,
	L.tab_log
}) do
	local Tab = TabsWindow:CreateTab({
		Name = Name
	})
	table.insert(Tabs, Tab)
end

-- 修改 Tab 字體和大小
task.spawn(function()
	task.wait(0.1)
	for _, tab in ipairs(Tabs) do
		local tabButton = tab.TabButton.Button
		local label = tabButton:FindFirstChildWhichIsA("TextLabel")
		if label then
			label.TextSize = currentLang == "en" and 14 or 18
			label.Font = Enum.Font.Ubuntu
		end
	end
end)

local Tab_main = Tabs[1]:ScrollingCanvas({
	Fill = true,
	UiPadding = UDim.new(0, 0)
})

local Tab_playinfo = Tabs[2]:ScrollingCanvas({
	Fill = true,
	UiPadding = UDim.new(0, 0)
})

local Tab_Localscript = Tabs[3]:ScrollingCanvas({
	Fill = true,
	UiPadding = UDim.new(0, 0)
})

local Tab_settings = Tabs[4]:ScrollingCanvas({
	Fill = true,
	UiPadding = UDim.new(0, 0)
})

local Tab_event = Tabs[5]:ScrollingCanvas({
	Fill = true,
	UiPadding = UDim.new(0, 0)
})

-- ===== 活動分頁：聖誕禮物尋寶（寶箱 ESP + 區域 MoveAPI，直接移動 5 studs 其餘尋路搜索）=====
do
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local LocalPlayer = Players.LocalPlayer

	-- 區域 MoveAPI（獨立實例，僅 5 studs 內直接移動，其餘走尋路搜索，不覆寫全域 getgenv().MOVEAPI）
	local GiftMove = nil
	local function ensureGiftMove()
		if GiftMove then return GiftMove end
		local ok, api = pcall(function()
			return loadstring(game:HttpGet("https://gist.githubusercontent.com/Tseting-nil/494a4830fa6d3466596e4e01ca25bdee/raw/%25E5%25B7%25A1%25E8%25B7%25AF%25E6%25A8%25A1%25E7%25B5%2584"))()
		end)
		if ok and type(api) == "table" then
			pcall(function() api:SetJumpEnabled(false) end)
			pcall(function() api:SetDirectMovementDistance(5) end)
			if api.SetPathVisualization then
				pcall(function() api:SetPathVisualization(false) end)
			end
			GiftMove = api
			return GiftMove
		end
		return nil
	end

	local GiftState = {
		autoRunning = false,
		stopRequested = false,
		espEnabled = false,
		espEntries = {},
		espFolder = nil,
		selectedGiftId = nil,
		labelToGift = {},
		cachedCfg = nil,
		cachedCdh = nil,
	}

	local function safeRequire(mod)
		if not mod then return nil end
		local prevId
		if getthreadidentity and setthreadidentity then
			pcall(function() prevId = getthreadidentity() end)
			pcall(setthreadidentity, 2)
		end
		local ok, res = pcall(require, mod)
		if prevId and setthreadidentity then
			pcall(setthreadidentity, prevId)
		end
		return ok and res or nil
	end

	local function getGiftHuntConfig()
		if GiftState.cachedCfg then return GiftState.cachedCfg end
		local cl = ReplicatedStorage:FindFirstChild("ClientLoader")
		local sc = cl and cl:FindFirstChild("SharedConfig")
		local mod = sc and sc:FindFirstChild("GiftHunt")
		local cfg = safeRequire(mod)
		if type(cfg) == "table" and type(cfg.Gifts) == "table" then
			GiftState.cachedCfg = cfg
			return cfg
		end
		return nil
	end

	local function getCollectablesTable(collectionKey)
		collectionKey = collectionKey or "gift26"
		if not GiftState.cachedCdh then
			local cl = ReplicatedStorage:FindFirstChild("ClientLoader")
			local mods = cl and cl:FindFirstChild("Modules")
			local cdhMod = mods and mods:FindFirstChild("ClientDataHandler")
			local cdh = safeRequire(cdhMod)
			if type(cdh) == "table" and type(cdh.GetValueNow) == "function" then
				GiftState.cachedCdh = cdh
			end
		end
		if GiftState.cachedCdh then
			local ok, col = pcall(GiftState.cachedCdh.GetValueNow, "Collectables")
			if ok and type(col) == "table" and type(col[collectionKey]) == "table" then
				return col[collectionKey]
			end
		end
		if getgc then
			local found
			pcall(function()
				for _, t in ipairs(getgc(true)) do
					if type(t) == "table" then
						local g = rawget(t, collectionKey)
						if type(g) == "table" then
							found = g
							return
						end
					end
				end
			end)
			if found then return found end
		end
		return nil
	end

	local function isGiftCollected(giftId, collectedMap)
		if type(collectedMap) ~= "table" then return false end
		local v = collectedMap[giftId]
		return type(v) == "number" and v > 0
	end

	local function getGiftLivePart(giftId)
		local eh = workspace:FindFirstChild("EffectHolder")
		if not eh then return nil end
		local fallbackPart = nil
		for _, c in ipairs(eh:GetChildren()) do
			if c.Name == giftId then
				if c:IsA("BasePart") then
					return c
				elseif c:IsA("Model") and not fallbackPart then
					fallbackPart = c.PrimaryPart or c:FindFirstChildWhichIsA("BasePart", true)
				end
			end
		end
		return fallbackPart
	end

	-- 列出本場關卡中已生成於 EffectHolder 且未收集的禮物（附即時座標與 Part）
	local function getMapLiveGifts(includeCollected)
		local cfg = getGiftHuntConfig()
		if not cfg then return {} end
		local col = getCollectablesTable(cfg.Collection)
		local list = {}
		for _, g in ipairs(cfg.Gifts) do
			local live = getGiftLivePart(g.Id)
			if live then
				local got = isGiftCollected(g.Id, col)
				if includeCollected or not got then
					list[#list + 1] = {
						gift = g,
						part = live,
						pos = live.Position,
						collected = got,
					}
				end
			end
		end
		return list
	end

	local function stopGiftMove(reason)
		if GiftMove and GiftMove.CancelNavigation then
			pcall(function()
				GiftMove:CancelNavigation(reason or "gift_stop")
			end)
		end
		local char = LocalPlayer and LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and hrp then
			pcall(function() hum:MoveTo(hrp.Position) end)
		end
	end

	-- === 寶箱 ESP（BillboardGui + Terrain Attachment + 3D BoxHandleAdornment）=== --
	local function getEspRoot()
		if GiftState.espFolder and GiftState.espFolder.Parent then
			return GiftState.espFolder
		end
		local parent = nil
		if gethui then
			local ok, h = pcall(gethui)
			if ok and typeof(h) == "Instance" then parent = h end
		end
		if not parent then
			local ok, cg = pcall(function() return game:GetService("CoreGui") end)
			if ok and cg then parent = cg end
		end
		if not parent and LocalPlayer then
			parent = LocalPlayer:FindFirstChildOfClass("PlayerGui")
		end
		if not parent then return nil end
		local old = parent:FindFirstChild("GTD_InGame_GiftESP")
		if old then pcall(old.Destroy, old) end
		local folder = Instance.new("Folder")
		folder.Name = "GTD_InGame_GiftESP"
		folder.Parent = parent
		GiftState.espFolder = folder
		return folder
	end

	local function destroyEspEntry(entry)
		if not entry then return end
		if entry.billboard then pcall(entry.billboard.Destroy, entry.billboard) end
		if entry.box then pcall(entry.box.Destroy, entry.box) end
		if entry.attachment then pcall(entry.attachment.Destroy, entry.attachment) end
	end

	local function clearGiftEsp()
		for id, entry in pairs(GiftState.espEntries) do
			destroyEspEntry(entry)
			GiftState.espEntries[id] = nil
		end
		if GiftState.espFolder then
			pcall(GiftState.espFolder.Destroy, GiftState.espFolder)
			GiftState.espFolder = nil
		end
	end

	local function createEspEntry(gift, livePart, rootFolder)
		local terrain = workspace:FindFirstChildOfClass("Terrain")
		if not terrain then return nil end

		local att = Instance.new("Attachment")
		att.Name = "GTD_InGameGiftESP_" .. tostring(gift.Id)
		att.WorldPosition = livePart.Position
		att.Parent = terrain

		local bb = Instance.new("BillboardGui")
		bb.Name = "ESP_" .. tostring(gift.Id)
		bb.Adornee = att
		bb.AlwaysOnTop = true
		bb.Size = UDim2.fromOffset(180, 44)
		bb.StudsOffset = Vector3.new(0, 2.5, 0)
		bb.MaxDistance = 5000
		bb.Parent = rootFolder

		local textLbl = Instance.new("TextLabel")
		textLbl.Name = "Label"
		textLbl.BackgroundTransparency = 1
		textLbl.Size = UDim2.new(1, 0, 0, 22)
		textLbl.Font = Enum.Font.GothamBold
		textLbl.TextSize = 13
		textLbl.TextColor3 = Color3.fromRGB(255, 220, 80)
		textLbl.TextStrokeTransparency = 0.25
		textLbl.TextStrokeColor3 = Color3.fromRGB(20, 20, 20)
		textLbl.Text = tostring(gift.Title or gift.Id)
		textLbl.Parent = bb

		local marker = Instance.new("Frame")
		marker.Name = "Marker"
		marker.AnchorPoint = Vector2.new(0.5, 0)
		marker.Position = UDim2.new(0.5, 0, 0, 24)
		marker.Size = UDim2.fromOffset(12, 12)
		marker.BackgroundColor3 = Color3.fromRGB(255, 205, 55)
		marker.BackgroundTransparency = 0.25
		marker.BorderSizePixel = 0
		marker.Parent = bb

		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(255, 255, 255)
		stroke.Thickness = 1.5
		stroke.Parent = marker

		local box = Instance.new("BoxHandleAdornment")
		box.Name = "Box_" .. tostring(gift.Id)
		box.Adornee = livePart
		box.AlwaysOnTop = true
		box.ZIndex = 5
		box.Size = livePart.Size
		box.Color3 = Color3.fromRGB(255, 205, 55)
		box.Transparency = 0.55
		box.Parent = rootFolder

		return {
			gift = gift,
			attachment = att,
			billboard = bb,
			label = textLbl,
			box = box,
		}
	end

	local function syncGiftEsp()
		if not GiftState.espEnabled then return end
		local rootFolder = getEspRoot()
		if not rootFolder then return end

		local char = LocalPlayer and LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local playerPos = hrp and hrp.Position or nil

		local activeIds = {}
		for _, item in ipairs(getMapLiveGifts(false)) do
			local g = item.gift
			local livePart = item.part
			activeIds[g.Id] = true
			local entry = GiftState.espEntries[g.Id]
			if not entry or not entry.billboard or not entry.billboard.Parent then
				destroyEspEntry(entry)
				entry = createEspEntry(g, livePart, rootFolder)
				GiftState.espEntries[g.Id] = entry
			end
			if entry then
				if entry.attachment and entry.attachment.Parent then
					entry.attachment.WorldPosition = livePart.Position
				end
				if entry.box and entry.box.Parent then
					entry.box.Adornee = livePart
					entry.box.Size = livePart.Size
				end
				if entry.label then
					local distTxt = playerPos and string.format(" [%.0fm]", (livePart.Position - playerPos).Magnitude) or ""
					entry.label.Text = string.format("%s%s", tostring(g.Title or g.Id), distTxt)
				end
			end
		end

		for id, entry in pairs(GiftState.espEntries) do
			if not activeIds[id] then
				destroyEspEntry(entry)
				GiftState.espEntries[id] = nil
			end
		end
	end

	-- === 活動分頁 UI === --
	Tab_event:Separator({ Text = L.event_gift_section })
	local giftProgressLabel = Tab_event:Label({
		TextSize = fontSize,
		Text = string.format(L.event_gift_progress, 0, 53, 0),
	})
	local giftStatusLabel = Tab_event:Label({
		TextSize = fontSize,
		Text = L.event_gift_status_idle,
	})

	local function refreshGiftProgress()
		local cfg = getGiftHuntConfig()
		if not cfg then
			giftProgressLabel.Text = L.event_gift_no_config
			return
		end
		local col = getCollectablesTable(cfg.Collection)
		local total, totalGot = #cfg.Gifts, 0
		for _, g in ipairs(cfg.Gifts) do
			if isGiftCollected(g.Id, col) then
				totalGot = totalGot + 1
			end
		end
		local mapTodo = #getMapLiveGifts(false)
		giftProgressLabel.Text = string.format(L.event_gift_progress, totalGot, total, mapTodo)
	end

	local function navigateToGift(gift, timeoutSec)
		local move = ensureGiftMove()
		if not (move and move.NavigateToPosition) then
			Msg:Warning(L.event_gift_no_moveapi)
			return false, "no_moveapi"
		end
		local char = LocalPlayer and LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not (hrp and hum) then
			Msg:Warning(L.event_gift_no_char)
			return false, "no_char"
		end

		local livePart = getGiftLivePart(gift.Id)
		if not livePart then
			return false, "no_pos"
		end

		local cfg = getGiftHuntConfig()
		local collectionKey = cfg and cfg.Collection or "gift26"
		local pos = livePart.Position
		local deadline = os.clock() + (timeoutSec or 25)
		local lastPos = hrp.Position
		local lastProgressTime = os.clock()
		local lastNavTarget = pos
		local jumpWasEnabled = false

		local function cleanup(reason)
			stopGiftMove(reason)
			if jumpWasEnabled then
				jumpWasEnabled = false
				pcall(function() move:SetJumpEnabled(false) end)
			end
		end

		pcall(function() move:NavigateToPosition(pos) end)

		local arrivedAt = nil
		local waitAfterArrive = gift.Falls and 3.0 or 2.2

		while os.clock() < deadline do
			if GiftState.stopRequested or getgenv().GTD_UI_InstanceId ~= myInstanceId then
				cleanup("user_stop")
				return false, "stopped"
			end

			local curChar = LocalPlayer and LocalPlayer.Character
			local curHrp = curChar and curChar:FindFirstChild("HumanoidRootPart")
			if not curHrp then
				cleanup("no_char")
				return false, "no_char"
			end

			local col = getCollectablesTable(collectionKey)
			if isGiftCollected(gift.Id, col) then
				cleanup("collected")
				refreshGiftProgress()
				return true, "collected"
			end

			-- 動態更新目標位置（支援火車 train、上方傳送帶 overhead_conveyor 等移動禮物）
			local curLive = getGiftLivePart(gift.Id)
			if curLive then
				pos = curLive.Position
				if (pos - lastNavTarget).Magnitude > 6 then
					lastNavTarget = pos
					pcall(function() move:NavigateToPosition(pos) end)
				end
			end

			local delta = curHrp.Position - pos
			local horizDist = Vector3.new(delta.X, 0, delta.Z).Magnitude
			local totalDist = delta.Magnitude

			if horizDist <= 4.5 and math.abs(delta.Y) <= 8 then
				if not arrivedAt then
					arrivedAt = os.clock()
					giftStatusLabel.Text = string.format(L.event_gift_status_wait, gift.Title or gift.Id)
				end
				if os.clock() - arrivedAt >= waitAfterArrive then
					cleanup("arrived")
					refreshGiftProgress()
					local colAfter = getCollectablesTable(collectionKey)
					if isGiftCollected(gift.Id, colAfter) then
						return true, "collected"
					end
					return true, "arrived"
				end
			else
				arrivedAt = nil
				giftStatusLabel.Text = string.format(L.event_gift_status_moving, gift.Title or gift.Id, totalDist)

				if (curHrp.Position - lastPos).Magnitude > 1.5 then
					lastPos = curHrp.Position
					lastProgressTime = os.clock()
				elseif os.clock() - lastProgressTime > 2.5 then
					if not jumpWasEnabled then
						jumpWasEnabled = true
						pcall(function() move:SetJumpEnabled(true) end)
					end
					lastProgressTime = os.clock()
					lastNavTarget = pos
					pcall(function() move:NavigateToPosition(pos) end)
				end
			end

			task.wait(0.2)
		end

		cleanup("timeout")
		return false, "timeout"
	end

	-- 寶箱 ESP 開關
	Tab_event:Checkbox({
		Value = false,
		Label = L.event_gift_esp_toggle,
		Callback = function(self, on)
			if not on then
				GiftState.espEnabled = false
				clearGiftEsp()
				Msg:Info(L.event_gift_esp_off)
				return
			end
			if not getGiftHuntConfig() then
				Msg:Warning(L.event_gift_no_config)
				pcall(self.SetValue, self, false)
				return
			end
			GiftState.espEnabled = true
			pcall(syncGiftEsp)
			Msg:Success(L.event_gift_esp_on)
			task.spawn(function()
				while GiftState.espEnabled and getgenv().GTD_UI_InstanceId == myInstanceId do
					pcall(syncGiftEsp)
					task.wait(0.25)
				end
				clearGiftEsp()
			end)
		end,
	})

	-- 自動移動收集本場禮物開關
	local autoGiftBox
	autoGiftBox = Tab_event:Checkbox({
		Value = false,
		Label = L.event_gift_auto_toggle,
		Callback = function(self, on)
			if not on then
				GiftState.autoRunning = false
				GiftState.stopRequested = true
				stopGiftMove("auto_toggle_off")
				giftStatusLabel.Text = L.event_gift_status_stopped
				return
			end
			if not getGiftHuntConfig() then
				Msg:Warning(L.event_gift_no_config)
				pcall(self.SetValue, self, false)
				return
			end
			GiftState.autoRunning = true
			GiftState.stopRequested = false
			task.spawn(function()
				local movedAny = false
				while GiftState.autoRunning and not GiftState.stopRequested and getgenv().GTD_UI_InstanceId == myInstanceId do
					local char = LocalPlayer and LocalPlayer.Character
					local hrp = char and char:FindFirstChild("HumanoidRootPart")
					local originPos = hrp and hrp.Position or Vector3.zero

					local bestItem, bestDist = nil, math.huge
					for _, item in ipairs(getMapLiveGifts(false)) do
						local d = (item.pos - originPos).Magnitude
						if d < bestDist then
							bestDist = d
							bestItem = item
						end
					end

					if not bestItem then
						if not movedAny then
							Msg:Success(L.event_gift_none_left)
						end
						giftStatusLabel.Text = L.event_gift_status_done
						break
					end

					movedAny = true
					local okMove, reason = navigateToGift(bestItem.gift, 28)
					if reason == "stopped" or not GiftState.autoRunning then
						giftStatusLabel.Text = L.event_gift_status_stopped
						break
					elseif reason == "collected" then
						Msg:Success(string.format(L.event_gift_collected_ok, bestItem.gift.Title or bestItem.gift.Id))
					elseif reason == "timeout" then
						Msg:Warning(string.format(L.event_gift_timeout, bestItem.gift.Title or bestItem.gift.Id))
						break
					elseif not okMove then
						break
					end
					task.wait(0.35)
				end

				GiftState.autoRunning = false
				pcall(autoGiftBox.SetValue, autoGiftBox, false)
				refreshGiftProgress()
			end)
		end,
	})

	local giftCtrlRow = Tab_event:Row()
	giftCtrlRow:Button({
		Text = L.event_gift_stop_btn,
		BackgroundColor3 = Color3.fromRGB(200, 55, 55),
		Callback = function()
			GiftState.autoRunning = false
			GiftState.stopRequested = true
			pcall(autoGiftBox.SetValue, autoGiftBox, false)
			stopGiftMove("user_stop")
			giftStatusLabel.Text = L.event_gift_status_stopped
		end,
	})
	giftCtrlRow:Button({
		Text = L.event_gift_refresh_btn,
		Callback = function()
			refreshGiftProgress()
		end,
	})

	Tab_event:Combo({
		Label = L.event_gift_select_label,
		Placeholder = L.event_gift_select_ph,
		GetItems = function()
			local items = {}
			GiftState.labelToGift = {}
			local liveList = getMapLiveGifts(false)
			for _, entry in ipairs(liveList) do
				local g = entry.gift
				local label = string.format("%s (%s)", tostring(g.Title or g.Id), tostring(g.Id))
				items[#items + 1] = label
				GiftState.labelToGift[label] = g
			end
			if #items == 0 then
				items[1] = L.event_gift_empty_list
			end
			return items
		end,
		Callback = function(_, label)
			local g = GiftState.labelToGift and GiftState.labelToGift[label]
			GiftState.selectedGiftId = g and g.Id or nil
		end,
	})

	Tab_event:Button({
		Text = L.event_gift_move_btn,
		Callback = function()
			local cfg = getGiftHuntConfig()
			if not cfg then
				Msg:Warning(L.event_gift_no_config)
				return
			end
			if not GiftState.selectedGiftId then
				Msg:Warning(L.event_gift_please_select)
				return
			end
			local targetGift
			for _, g in ipairs(cfg.Gifts) do
				if g.Id == GiftState.selectedGiftId then
					targetGift = g
					break
				end
			end
			if not targetGift then
				Msg:Warning(L.event_gift_please_select)
				return
			end
			if not getGiftLivePart(targetGift.Id) then
				Msg:Warning(string.format(L.event_gift_no_pos, targetGift.Title or targetGift.Id))
				return
			end

			GiftState.autoRunning = false
			pcall(autoGiftBox.SetValue, autoGiftBox, false)
			GiftState.stopRequested = false
			task.spawn(function()
				local okMove, reason = navigateToGift(targetGift, 28)
				if reason == "collected" then
					Msg:Success(string.format(L.event_gift_collected_ok, targetGift.Title or targetGift.Id))
					giftStatusLabel.Text = L.event_gift_status_idle
				elseif reason == "arrived" then
					Msg:Success(string.format(L.event_gift_arrived, targetGift.Title or targetGift.Id))
					giftStatusLabel.Text = L.event_gift_status_idle
				elseif reason == "stopped" then
					giftStatusLabel.Text = L.event_gift_status_stopped
				elseif reason == "timeout" then
					Msg:Warning(string.format(L.event_gift_timeout, targetGift.Title or targetGift.Id))
					giftStatusLabel.Text = L.event_gift_status_idle
				elseif not okMove then
					giftStatusLabel.Text = L.event_gift_status_idle
				end
				refreshGiftProgress()
			end)
		end,
	})

	task.spawn(function()
		while getgenv().GTD_UI_InstanceId == myInstanceId do
			pcall(refreshGiftProgress)
			task.wait(2)
		end
		clearGiftEsp()
	end)
end

-- ===== 日誌分頁：腳本所有 print / warn 的輸出出口（不寫入 Roblox console，避免被遊戲偵測特殊字元後踢出）=====
do
	local LogConsole = Tabs[6]:Console({
		ReadOnly   = true,
		AutoScroll = true,
		RichText   = true,
		MaxLines   = 200,
		Border     = true,
		Size       = UDim2.new(1, 0, 0, 200),
	})
	local LOG_COLORS = { info = "#d0d0d0", warn = "#ffb347", error = "#ff6b6b" }
	local function appendLogLine(line)
		local text = tostring(line.text):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
		LogConsole:AppendText(string.format("<font color='%s'>[%s] %s</font>",
			LOG_COLORS[line.level] or LOG_COLORS.info, tostring(line.at or ""), text))
	end
	-- 先補上 UI 建立前累積的緩衝，再接上即時輸出
	for _, line in ipairs(getgenv().GTD_LogBuffer or {}) do
		pcall(appendLogLine, line)
	end
	getgenv().GTD_LogSink = function(line)
		if getgenv().GTD_UI_InstanceId ~= myInstanceId then
			getgenv().GTD_LogSink = nil -- 舊實例的 UI 已被新實例取代
			return
		end
		appendLogLine(line)
	end
end

-- ===== 設置分頁：密鑰剩餘時間 + 即時更新開關 =====
local SETTINGS_API_VAR = "Tsetingnil_script/keysystem.json"

local function readApiVarTable()
	local ok, data = pcall(function()
		if isfile and readfile and isfile(SETTINGS_API_VAR) then
			return HttpService:JSONDecode(readfile(SETTINGS_API_VAR))
		end
	end)
	return (ok and type(data) == "table") and data or {}
end

local function fmtKeyRemaining()
	local exp = tonumber(readApiVarTable().expires_at)
	if not exp then return L.keyTimeLabel .. L.keyTimePerm end
	if exp > 1e10 then exp = math.floor(exp / 1000) end -- 毫秒→秒
	local left = exp - os.time()
	if left <= 0 then return L.keyTimeLabel .. L.keyExpired end
	local d = math.floor(left / 86400)
	local h = math.floor((left % 86400) / 3600)
	local m = math.floor((left % 3600) / 60)
	return string.format("%s%d%s %d%s %d%s", L.keyTimeLabel, d, L.unitDay, h, L.unitHour, m, L.unitMin)
end

Tab_settings:Separator({ Text = L.tab_settings })

local KeyTime_Label = Tab_settings:Label({
	Text = fmtKeyRemaining(),
	TextSize = fontSize or 16,
	NoTheme = true,
	TextColor3 = Color3.fromRGB(240, 240, 240),
})

local KeyTime_UpdateBtn = Tab_settings:Button({
	Text = L.key_update_btn,
	Callback = function()
		getgenv().AutoVerify = false
		local exp = tonumber(readApiVarTable().expires_at)
		if exp then
			if exp > 1e10 then exp = math.floor(exp / 1000) end
			local currentLeft = exp - os.time()
			if currentLeft < 86400 then
				loadstring(game:HttpGet("https://raw.githubusercontent.com/Tseting-nil/Garden-Tower-Defense-script/refs/heads/main/%E5%AF%86%E9%91%B0%E7%B3%BB%E7%B5%B1.lua"))()
			else
				Msg:Warning(L.key_no_update_needed)
			end
		end
		getgenv().AutoVerify = true
	end
})
KeyTime_UpdateBtn.Visible = false

-- 初始更新按鈕顯示狀態
pcall(function()
	local exp = tonumber(readApiVarTable().expires_at)
	if exp then
		if exp > 1e10 then exp = math.floor(exp / 1000) end
		local left = exp - os.time()
		if left < 86400 then
			KeyTime_UpdateBtn.Visible = true
		end
	end
end)

Tab_main:Separator({
	Text = L.sectionStatus
})

local API_Check_Label = Tab_main:Label({
	Text = L.envChecking,
	TextSize = fontSize or 18,
	NoTheme = true,
	TextColor3 = Color3.fromRGB(240, 240, 240),
})

local API_Info_Label = Tab_main:Label({
	Text = L.apiInfoNA,
	TextSize = fontSize or 14,
	NoTheme = true,
	TextColor3 = Color3.fromRGB(180, 220, 180),
})

local GameState_Label = Tab_main:Label({
	Text = L.gameState,
	TextSize = fontSize or 16,
	NoTheme = true,
	TextColor3 = Color3.fromRGB(240, 240, 240),
})

local AutoReplay_Label = Tab_main:Label({
	Text = L.autoReplay,
	TextSize = fontSize or 16,
	NoTheme = true,
	TextColor3 = Color3.fromRGB(240, 240, 240),
})

local QueueRemaining_Label = Tab_main:Label({
	Text = L.queueRemaining .. L.queueNA,
	TextSize = fontSize or 16,
	NoTheme = true,
	TextColor3 = Color3.fromRGB(240, 240, 240),
})

Tab_main:Separator({
	Text = L.sectionControl
})

local ROW_QK = Tab_main:Row()

ROW_QK:Button({
	Text = L.btnToggleAutoReplay,
	TextSize = fontSize or 18,
	Callback = function()
		local GTD = getgenv().GTD
		if GTD and GTD.AutoReplay then
			local s = GTD.Scripttable
			local newState = not (s and s.autoReplay == true)
			GTD.AutoReplay(newState)
			AutoReplay_Label.Text = newState and L.autoReplayOn or L.autoReplayOff
		else
			Msg:Warning(L.noEnv)
		end
	end,
	DoubleClick = false,
})

ROW_QK:Button({
	Text = L.btnManualReplay,
	TextSize = fontSize or 18,
	Callback = function(btn)
		if getgenv().GTD then
			if Scripttable and Scripttable.running then
				Msg:Warning(L.alreadyRunning or "自動化佇列已在運行中")
				return
			end
			local Popup = Tab_main:PopupModal({ RelativeTo = btn })
			Popup:Separator({ Text = L.replayConfirm_title })
			local PopupRow = Popup:Row({ Expanded = true })
			PopupRow:Button({
				Text = L.localscript_confirm_yes,
				Callback = function()
					Popup:ClosePopup()
					task.spawn(function()
						-- 1. 獲取 RestartGame 遠端函數
						local RF = game:GetService("ReplicatedStorage"):WaitForChild("RemoteFunctions", 5)
						local RestartGame = RF and RF:WaitForChild("RestartGame", 3)

						if not RestartGame then
							Msg:Warning("找不到 RestartGame 遠端函數，改為直接執行佇列")
							pcall(Mainfunction.ExecuteQueue)
							return
						end

						-- 2. 檢查介面：如果遊戲已結束，等待結算面板/Actions 面板載入
						if Mainfunction.IsGameOver and Mainfunction.IsGameOver() then
							task.wait(1.0)
						end

						-- 3. 觸發重開
						local gstBefore = GTD_WA("GameStartTime")
						local success = false
						for attempt = 1, 3 do
							pcall(function()
								-- 1.76.0：需帶關卡 Context（取最新 td_N），與官方結算介面一致
								local ctx = GTD_GetContext()
								if ctx then
									RestartGame:InvokeServer(ctx, false)
								else
									RestartGame:InvokeServer()
								end
							end)
							
							local deadline = os.clock() + 10
							while os.clock() < deadline do
								local gstNow = GTD_WA("GameStartTime")
								if gstNow ~= gstBefore then
									success = true
									break
								end
								task.wait(0.5)
							end
							if success then break end
						end

						-- 4. 如果沒有重載，則在當前 VM 下啟動佇列
						if success then
							task.wait(1.0)
							pcall(Mainfunction.ExecuteQueue)
						else
							Msg:Warning("重開超時，直接嘗試在當前局執行佇列")
							pcall(Mainfunction.ExecuteQueue)
						end
					end)
				end,
			})
			PopupRow:Button({
				Text = L.localscript_confirm_no,
				Callback = function()
					Popup:ClosePopup()
				end,
			})
		else
			Msg:Warning(L.noEnv)
		end
	end,
	DoubleClick = false,
})

local function returnToLobby()
	pcall(function()
		game:GetService("TeleportService"):Teleport(108533757090220)
	end)
end

ROW_QK:Button({
	Text = L.btnLobby,
	TextSize = fontSize or 18,
	Callback = function(btn)
		if getgenv().GTD then
			local Popup = Tab_main:PopupModal({ RelativeTo = btn })
			Popup:Separator({ Text = L.lobbyConfirm_title or "確認回到大廳?" })
			local PopupRow = Popup:Row({ Expanded = true })
			PopupRow:Button({
				Text = L.localscript_confirm_yes,
				Callback = function()
					Popup:ClosePopup()
					returnToLobby()
				end,
			})
			PopupRow:Button({
				Text = L.localscript_confirm_no,
				Callback = function()
					Popup:ClosePopup()
				end,
			})
		else
			Msg:Warning(L.noEnv)
		end
	end,
	DoubleClick = false,
})

ROW_QK:Button({
	Text = L.btnStopQueue,
	TextSize = fontSize or 18,
	Callback = function(btn)
		local GTD = getgenv().GTD
		if GTD then
			local s = GTD.Scripttable or Scripttable
			if not (s and s.running) then
				Msg:Warning(L.stopQueueNotRunning or "目前沒有運行中的佇列")
				return
			end
			local Popup = Tab_main:PopupModal({ RelativeTo = btn })
			Popup:Separator({ Text = L.stopQueueConfirm_title or "確認停止自動化佇列?" })
			local PopupRow = Popup:Row({ Expanded = true })
			PopupRow:Button({
				Text = L.localscript_confirm_yes,
				Callback = function()
					Popup:ClosePopup()
					if type(GTD.StopQueue) == "function" then
						GTD.StopQueue()
					elseif s then
						s.stopRequested = true
					end
					Msg:Success(L.stopQueueSuccess or "已送出停止佇列請求")
				end,
			})
			PopupRow:Button({
				Text = L.localscript_confirm_no,
				Callback = function()
					Popup:ClosePopup()
				end,
			})
		else
			Msg:Warning(L.noEnv)
		end
	end,
	DoubleClick = false,
})

-- ===== 腳本輪換（每 N 場換一支錄製腳本，打散防巨集「每局同指紋」特徵）=====
-- 池 = 使用者在下方面板勾選的腳本（Script 資料夾內檔名，可多選）。達到 interval 場時：
-- 以隨機種子從池中挑一支（排除上次挑中的，避免連續重複）→ 把該腳本內容覆寫進
-- main_<UserId>.lua（queue_on_teleport 的 resume 會 loadfile 它）→ 存 lastPicked → 回大廳自動執行。
-- 設定持久化於 Rotation_Config.json，跨傳送有效（getgenv 不過傳送，故用檔案）。
local Rotation = {
	configPath = "Tsetingnil_script/GTD/Config/Rotation_Config.json",
	scriptDir  = "Tsetingnil_script/GTD/Script",
	pool       = {},   -- { "scriptA.lua", ... }
	interval   = 20,
	lastPicked = nil,
}

function Rotation.ensureFolder()
	pcall(function()
		if not isfolder or not makefolder then return end
		if not isfolder("Tsetingnil_script") then makefolder("Tsetingnil_script") end
		if not isfolder("Tsetingnil_script/GTD") then makefolder("Tsetingnil_script/GTD") end
		if not isfolder("Tsetingnil_script/GTD/Config") then makefolder("Tsetingnil_script/GTD/Config") end
	end)
end

-- 以玩家 UserId 當外層 key：同帳號在大廳/關卡內共用同一份（UserId 不隨場景變），
-- 不同帳號各自獨立（多帳號各有各的輪換設定）。
local function rotationUserKey()
	return tostring(game:GetService("Players").LocalPlayer.UserId)
end

function Rotation.load()
	local ok, data = pcall(function()
		if not (isfile and isfile(Rotation.configPath) and readfile) then return nil end
		return HttpService:JSONDecode(readfile(Rotation.configPath))
	end)
	if ok and type(data) == "table" then
		-- 外層為 UserId 的新格式
		local entry = data[rotationUserKey()]
		if type(entry) == "table" then
			Rotation.pool       = type(entry.pool) == "table" and entry.pool or {}
			Rotation.interval   = tonumber(entry.interval) or 20
			Rotation.lastPicked = entry.lastPicked
		end
	end
	if Rotation.interval < 1 then Rotation.interval = 1 end
end

function Rotation.save()
	pcall(function()
		if not writefile then return end
		Rotation.ensureFolder()
		-- 讀回現有檔案，保留其他 UserId 的設定，只覆寫本 UserId 區段
		local all = {}
		local ok, existing = pcall(function()
			if isfile and isfile(Rotation.configPath) and readfile then
				return HttpService:JSONDecode(readfile(Rotation.configPath))
			end
		end)
		if ok and type(existing) == "table" then
			all = existing
		end
		all[rotationUserKey()] = {
			pool       = Rotation.pool,
			interval   = Rotation.interval,
			lastPicked = Rotation.lastPicked,
		}
		writefile(Rotation.configPath, HttpService:JSONEncode(all))
	end)
end

-- 列出 Script 資料夾內可選腳本（.lua），回傳排序後的檔名陣列
function Rotation.listScripts()
	local names = {}
	local ok, files = pcall(listfiles, Rotation.scriptDir)
	if ok and files then
		for _, fp in ipairs(files) do
			local name = fp:match("([^/\\]+)$") or fp
			if name:match("%.lua$") or name:match("%.txt$") or name:match("%.text$") then
				names[#names + 1] = name
			end
		end
	end
	table.sort(names)
	return names
end

-- 清掉輪換池中「Script 資料夾已不存在」的檔名。
-- 舊版殘留項（腳本被刪/改名）不會出現在勾選清單裡、無法取消，卻仍計入 #pool 並可能被挑中：
-- 症狀＝只選 1 項卻顯示「已儲存 2 支腳本」，一項都不選還剩 1 支。
-- 列表取不到（listfiles 失敗/資料夾空）時不動池，避免誤清。
function Rotation.prune()
	local names = Rotation.listScripts()
	if #names == 0 then return end
	local exists = {}
	for _, n in ipairs(names) do exists[n] = true end
	local kept = {}
	for _, n in ipairs(Rotation.pool) do
		if exists[n] then kept[#kept + 1] = n end
	end
	Rotation.pool = kept
	if Rotation.lastPicked and not exists[Rotation.lastPicked] then
		Rotation.lastPicked = nil
	end
end

function Rotation.inPool(name)
	for _, n in ipairs(Rotation.pool) do
		if n == name then return true end
	end
	return false
end

function Rotation.setInPool(name, on)
	if on then
		if not Rotation.inPool(name) then Rotation.pool[#Rotation.pool + 1] = name end
	else
		for i = #Rotation.pool, 1, -1 do
			if Rotation.pool[i] == name then table.remove(Rotation.pool, i) end
		end
	end
end

-- 從池中隨機挑下一支（排除上次挑中的；池<=1 不排除）。回傳檔名或 nil（池為空）。
function Rotation.pickNext()
	Rotation.prune()
	local pool = Rotation.pool
	if #pool == 0 then return nil end
	if #pool == 1 then return pool[1] end
	local candidates = {}
	for _, n in ipairs(pool) do
		if n ~= Rotation.lastPicked then candidates[#candidates + 1] = n end
	end
	if #candidates == 0 then candidates = pool end
	math.randomseed(os.time() + math.floor((os.clock() % 1) * 1e6))
	return candidates[math.random(1, #candidates)]
end

-- 把選中的腳本內容覆寫進 main_<UserId>.lua（resume 的 loadfile 目標）。回傳 true/false。
-- 直接複製 Script/<name>（包裝啟動器）：resume 載入後它會自我 bootstrap GTD、
-- 並 SaveLocalScript(內層) 把 main 修正回內層腳本，與手動執行該存檔完全一致。
function Rotation.applyToMain(name)
	local applied = false
	pcall(function()
		local srcPath = Rotation.scriptDir .. "/" .. name
		if not (isfile and isfile(srcPath) and readfile) then return end
		local content = readfile(srcPath)
		if not content or content == "" then return end
		local userId = tostring(game:GetService("Players").LocalPlayer.UserId)
		local mainFW = "Tsetingnil_script/GTD/main_" .. userId .. ".lua"
		local mainBS = "Tsetingnil_script\\GTD\\main_" .. userId .. ".lua"
		local target = (isfile and isfile(mainBS) and not isfile(mainFW)) and mainBS or mainFW
		writefile(target, content)
		applied = true
	end)
	return applied
end

Rotation.load()
Rotation.prune()

-- === 自動重新開局 (防記憶體崩潰) GUI 元件 ===
Tab_main:Separator({
	Text = L.autoLobbyReplay_title
})

local AutoLobbyReplay_CountLabel = Tab_main:Label({
	Text = string.format(L.autoLobbyReplay_label, 0, Rotation.interval),
	TextSize = fontSize or 16,
	NoTheme = true,
	TextColor3 = Color3.fromRGB(240, 240, 240),
})

local AutoLobbyReplay_ROW = Tab_main:Row()
local AutoLobbyReplay_ToggleBox = AutoLobbyReplay_ROW:Radiobox({
	Value = alrEnabled,
	Label = L.autoLobbyReplay_toggle or "自動重開",
	Callback = function(self, Value)
		alrEnabled = Value
	end,
})

local AutoLobbyReplay_ResetBtn = AutoLobbyReplay_ROW:SmallButton({
	Text = L.autoLobbyReplay_btn_reset,
	TextSize = fontSize or 16,
	Callback = function()
		matchCount = 0
		if Msg and Msg.Success then
			Msg:Success(L.autoLobbyReplay_reset_msg)
		end
	end,
	DoubleClick = false,
})

-- === 腳本輪換池 UI（可折疊面板 = 多選下拉；每支錄製一個勾選框）===
do
	local rotHeader = Tab_main:CollapsingHeader({ Title = L.rotation_pool_header, Collapsed = true })

	rotHeader:InputInt({
		Value = Rotation.interval,
		Label = L.rotation_interval_label,
		Increment = 1,
		Minimum = 1,
		Maximum = 999,
		Callback = function(_, v)
			Rotation.interval = math.max(1, math.floor(tonumber(v) or 30))
		end,
	})

	local rotTable = rotHeader:Table()
	local function buildRotList()
		rotTable:ClearRows()
		local names = Rotation.listScripts()
		if #names == 0 then
			rotTable:NextRow():Column():Label({ Text = L.rotation_no_scripts })
			return
		end
		for _, name in ipairs(names) do
			rotTable:NextRow():Column():Checkbox({
				Value = Rotation.inPool(name),
				Label = name,
				Callback = function(_, on)
					Rotation.setInPool(name, on)
				end,
			})
		end
	end
	buildRotList()

	local rotBtnRow = rotHeader:Row()
	rotBtnRow:Button({
		Text = L.rotation_refresh_btn,
		Callback = function()
			buildRotList()
		end,
	})
	rotBtnRow:Button({
		Text = L.rotation_save_btn,
		Callback = function()
			Rotation.prune()
			Rotation.save()
			if Msg and Msg.Success then
				Msg:Success(string.format(L.rotation_saved_msg, #Rotation.pool, Rotation.interval))
			end
		end,
	})
end

if getgenv().GTD then
	GTD_API = getgenv().GTD
	Scripttable = getgenv().GTD.Scripttable
	Mainfunction = getgenv().GTD.Mainfunction
end

local function GetGameState()
	if not getgenv().GTD then return "Unknown" end
	if not Mainfunction.IsInGame() then return "Lobby" end
	if Mainfunction.IsGameOver() then return "GameOver" end
	return "Combat"
end

local function ReGameStateLabel()
	local GameState = GetGameState()
	if GameState == "Lobby" then
		GameState_Label.Text = L.stateLobby
	elseif GameState == "Combat" then
		GameState_Label.Text = L.stateCombat
	elseif GameState == "GameOver" then
		GameState_Label.Text = L.stateGameOver
	else
		GameState_Label.Text = L.stateUnknown
	end
end

local function UpdateQueueLabels()
	if GTD_API and GTD_API.GetQueueRemaining then
		local remaining = GTD_API.GetQueueRemaining()
		if remaining then
			if remaining < 0 then
				QueueRemaining_Label.Text = L.queueRemaining .. string.format("%d s", -remaining) .. L.queueOvertime
			else
				QueueRemaining_Label.Text = L.queueRemaining .. string.format("%d s", remaining)
			end
		else
			QueueRemaining_Label.Text = L.queueRemaining .. L.queueNA
		end
	else
		QueueRemaining_Label.Text = L.queueRemaining .. L.queueNA
	end
end

local updatePlayInfo

task.spawn(function()
	while true do
		if getgenv().GTD_UI_InstanceId ~= myInstanceId then break end
		if getgenv().GTD then
			GTD_API = getgenv().GTD
			Scripttable = getgenv().GTD.Scripttable
			Mainfunction = getgenv().GTD.Mainfunction
			API_Check_Label.Text = L.envExist
			pcall(function()
				if GTD_API and type(GTD_API.GetAPIinfo) == "function" then
					local info = GTD_API.GetAPIinfo()
					if type(info) == "table" then
						local apiVer = tostring(info.LastUpdateVersion or "?")
						local gameVer = tostring(info.CurrentGameVersion or "?")
						local updTime = tostring(info.LastUpdateTime or "-")
						API_Info_Label.Text = string.format(L.apiInfoFmt, apiVer, gameVer, updTime)
						if type(info.LastUpdateVersion) == "number" and type(info.CurrentGameVersion) == "number"
							and info.CurrentGameVersion > 0 and info.LastUpdateVersion ~= info.CurrentGameVersion then
							API_Info_Label.TextColor3 = Color3.fromRGB(255, 170, 0)
						else
							API_Info_Label.TextColor3 = Color3.fromRGB(180, 220, 180)
						end
					end
				else
					API_Info_Label.Text = L.apiInfoNA
				end
			end)
			if Scripttable.autoReplay then
				AutoReplay_Label.Text = L.autoReplayOn
			else
				AutoReplay_Label.Text = L.autoReplayOff
			end
			task.spawn(ReGameStateLabel)
			task.spawn(UpdateQueueLabels)
		else
			API_Check_Label.Text = L.envNotExist
			API_Info_Label.Text = L.apiInfoNA
			AutoReplay_Label.Text = L.noEnv
		end
		
		-- 定時更新自動重開場數 UI
		pcall(function()
			AutoLobbyReplay_CountLabel.Text = string.format(L.autoLobbyReplay_label, matchCount, Rotation.interval)
		end)

		pcall(function()
			KeyTime_Label.Text = fmtKeyRemaining()
			local exp = tonumber(readApiVarTable().expires_at)
			local visible = false
			if exp then
				if exp > 1e10 then exp = math.floor(exp / 1000) end
				local left = exp - os.time()
				if left < 86400 then
					visible = true
				end
			end
			KeyTime_UpdateBtn.Visible = visible
		end)
		pcall(function() if updatePlayInfo then updatePlayInfo() end end)
		task.wait(1)
	end
end)

-- ========================================================================== --
-- Tab_playinfo
local function formatWithCommas(n)
	if not n then return "---" end
	local s = tostring(math.floor(tonumber(n) or 0))
	return s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
end

local function formatDuration(seconds)
	if not seconds or seconds == 0 then return "---" end
	local d = math.floor(seconds / 86400)
	local h = math.floor((seconds % 86400) / 3600)
	local m = math.floor((seconds % 3600) / 60)
	if currentLang == "zh" then
		return string.format("%d天 %02d時 %02d分", d, h, m)
	else
		return string.format("%dd %02dh %02dm", d, h, m)
	end
end

local play_seeds = Tab_playinfo:Label({
	Text = L.playSeedsInit,
	TextSize = fontSize or 16,
	NoTheme = true,
	TextColor3 = Color3.fromRGB(240, 240, 240),
})

-- 附魔代幣（Trait Tokens）：塔附魔（RollableTrait）用的新貨幣，資料在 ClientDataHandler 的 TraitTokens
local play_trait_tokens = Tab_playinfo:Label({
	Text = L.playTraitTokensInit,
	TextSize = fontSize or 16,
	NoTheme = true,
	TextColor3 = Color3.fromRGB(240, 240, 240),
})

local play_time_played = Tab_playinfo:Label({
	Text = L.playTimePlayedInit,
	TextSize = fontSize or 16,
	NoTheme = true,
	TextColor3 = Color3.fromRGB(240, 240, 240),
})

updatePlayInfo = function()
	local lp = game:GetService("Players").LocalPlayer
	local leaderstats = lp:FindFirstChild("leaderstats")
	local seedsVal = leaderstats and leaderstats:FindFirstChild("Seeds")
	
	-- 獲取 Seeds (優先 ClientDataHandler，備用方案為 leaderstats)
	local seedsCount = nil
	local ok, data = pcall(function()
		return GTD_GetClientData()
	end)
	if ok and data and data.Seeds then
		seedsCount = data.Seeds
	elseif seedsVal then
		seedsCount = seedsVal.Value
	end
	
	local timePlayed = "---"
	if ok and data then
		if data.TotalTimePlayed then timePlayed = formatDuration(data.TotalTimePlayed) end
	end

	local seedsText = "---"
	if seedsCount then
		if type(seedsCount) == "number" then
			seedsText = formatWithCommas(seedsCount)
		else
			seedsText = tostring(seedsCount)
		end
	end
	play_seeds.Text = string.format(L.playSeedsFmt, seedsText)
	local tokensText = "---"
	if ok and data and type(data.TraitTokens) == "number" then
		tokensText = formatWithCommas(data.TraitTokens)
	end
	play_trait_tokens.Text = string.format(L.playTraitTokensFmt, tokensText)
	play_time_played.Text = string.format(L.playTimePlayedFmt, timePlayed)
end

task.spawn(function()
	local lp = game:GetService("Players").LocalPlayer
	local leaderstats = lp:WaitForChild("leaderstats", 15)
	if not leaderstats then
		warn(L.playCurrencyNotFound)
		return
	end
	
	local seedsVal = leaderstats:WaitForChild("Seeds", 5)
	if seedsVal then seedsVal:GetPropertyChangedSignal("Value"):Connect(updatePlayInfo) end
	updatePlayInfo()
end)

-- ========================================================================== --
-- Tab_stats (合併至 Tab_playinfo 底下)
-- ========================================================================== --
local STATS_DATA_PATH = "Tsetingnil_script/GTD/Config/Ingame_Data_Config.json"
local Stats_LocalPlayer = game:GetService("Players").LocalPlayer
local Stats_playerId    = tostring(Stats_LocalPlayer.UserId)

local function statsEnsureFolder()
	pcall(function()
		if not isfolder or not makefolder then return end
		if not isfolder("Tsetingnil_script") then makefolder("Tsetingnil_script") end
		if not isfolder("Tsetingnil_script/GTD") then makefolder("Tsetingnil_script/GTD") end
		if not isfolder("Tsetingnil_script/GTD/Config") then makefolder("Tsetingnil_script/GTD/Config") end
	end)
end

local function statsReadAll()
	local ok, data = pcall(function()
		if not (isfile and isfile(STATS_DATA_PATH) and readfile) then return {} end
		return HttpService:JSONDecode(readfile(STATS_DATA_PATH))
	end)
	return (ok and type(data) == "table") and data or {}
end

local function statsWriteAll(allData)
	pcall(function()
		if not writefile then return end
		statsEnsureFolder()
		writefile(STATS_DATA_PATH, HttpService:JSONEncode(allData))
	end)
end

local function statsGetOrInit(allData)
	if not allData[Stats_playerId] then
		allData[Stats_playerId] = {
			lastReset = os.time(),
			wins      = 0,
			losses    = 0,
			money     = 0,
		}
		statsWriteAll(allData)
	end
	return allData[Stats_playerId]
end

local function statsSave(isWin, earned)
	local allData = statsReadAll()
	local pd = statsGetOrInit(allData)
	if isWin then
		pd.wins = pd.wins + 1
	else
		pd.losses = pd.losses + 1
	end
	pd.money = pd.money + earned
	allData[Stats_playerId] = pd
	statsWriteAll(allData)
	return pd
end

local PUNISH_SUMMARY_PATH = "Tsetingnil_script/GTD/Config/MacroNerf_Summary.json"

local function punishDefaultEntry()
	return {
		everTriggered   = false,
		triggerCount    = 0,
		firstTrigger    = nil,
		lastTriggerAt   = 0,
		lastTrigger     = nil,
		lastExpireAt    = 0,
		dedupExpireAt   = 0,
		lastChange      = nil,
		currentActive   = false,
		currentPercent  = 0,
		currentMultiply = 1,
	}
end

local function punishReadAll()
	local ok, raw = pcall(function()
		if not (isfile and isfile(PUNISH_SUMMARY_PATH) and readfile) then return {} end
		return HttpService:JSONDecode(readfile(PUNISH_SUMMARY_PATH))
	end)
	if not (ok and type(raw) == "table") then
		return {}, false
	end

	-- 比照 Ingame_Data_Config.json：頂層僅以 UserId 字串作為多帳號 key
	local allData = {}
	local hasUserKeys = false
	local hadLegacyKeys = false

	for k, v in pairs(raw) do
		if type(k) == "string" and k:match("^%d+$") and type(v) == "table" then
			allData[k] = v
			hasUserKeys = true
		else
			hadLegacyKeys = true
		end
	end

	if type(raw.players) == "table" then
		for uid, v in pairs(raw.players) do
			local key = tostring(uid)
			if key:match("^%d+$") and type(v) == "table" and not allData[key] then
				allData[key] = v
				hasUserKeys = true
			end
		end
	end

	-- 舊版單帳號扁平檔一次性自動遷移至當前帳號
	if not hasUserKeys and raw.triggerCount ~= nil then
		allData[Stats_playerId] = {
			everTriggered   = raw.everTriggered == true,
			triggerCount    = tonumber(raw.triggerCount) or 0,
			firstTrigger    = raw.firstTrigger,
			lastTriggerAt   = tonumber(raw.lastTriggerAt) or 0,
			lastTrigger     = raw.lastTrigger or (raw.everTriggered and raw.lastChange or nil),
			lastExpireAt    = tonumber(raw.lastExpireAt) or 0,
			dedupExpireAt   = tonumber(raw.dedupExpireAt) or tonumber(raw.lastExpireAt) or 0,
			lastChange      = raw.lastChange,
			currentActive   = raw.currentActive == true,
			currentPercent  = tonumber(raw.currentPercent) or 0,
			currentMultiply = tonumber(raw.currentMultiply) or 1,
		}
		hadLegacyKeys = true
	end

	return allData, hadLegacyKeys
end

local function punishWriteAll(allData)
	pcall(function()
		if not writefile then return end
		statsEnsureFolder()
		writefile(PUNISH_SUMMARY_PATH, HttpService:JSONEncode(allData))
	end)
end

local function punishGetOrInit(allData, forceSave)
	local needWrite = forceSave == true
	if type(allData[Stats_playerId]) ~= "table" then
		allData[Stats_playerId] = punishDefaultEntry()
		needWrite = true
	end
	if needWrite then
		punishWriteAll(allData)
	end
	return allData[Stats_playerId]
end

local function statsReset()
	local allData = statsReadAll()
	allData[Stats_playerId] = {
		lastReset = os.time(),
		wins      = 0,
		losses    = 0,
		money     = 0,
	}
	statsWriteAll(allData)
	pcall(function()
		local pAll, hadLegacy = punishReadAll()
		local ps = punishGetOrInit(pAll, hadLegacy)
		ps.triggerCount = 0
		ps.lastTriggerAt = 0
		ps.lastTrigger = nil
		-- 保留目前尚未結束懲罰的 dedupExpireAt，防止重置統計後換場重載又把同一筆進行中的懲罰重複 +1
		ps.dedupExpireAt = math.max(tonumber(ps.dedupExpireAt) or 0, tonumber(ps.lastExpireAt) or 0)
		pAll[Stats_playerId] = ps
		punishWriteAll(pAll)

		local mn = getgenv().GTD_MacroNerf
		if type(mn) == "table" then
			mn.lastTriggerAt = 0
			mn.lastTrigger = nil
		end
	end)
	return allData[Stats_playerId]
end

local function statsParseEarned(frame)
	local earned = 0
	pcall(function()
		for _, child in ipairs(frame:GetDescendants()) do
			if child:IsA("TextLabel") then
				local text = child.Text
				local numStr = text:match("%+([%d,%.]+)")
				if numStr then
					local num = tonumber((numStr:gsub(",", "")))
					if num then
						earned = earned + num
					end
				end
			end
		end
	end)
	return earned
end

local function statsComma(n)
	local s = tostring(math.floor(n))
	return s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
end

local function statsFmtWinRate(wins, losses)
	local total = wins + losses
	if total == 0 then return "0.0%" end
	return string.format("%.1f%%", wins / total * 100)
end

local function statsFmtTime(ts)
	if not ts or ts == 0 then return L.stats_never_reset end
	return os.date("%Y-%m-%d %H:%M:%S", ts)
end

-- 初始載入
local _statsAllData = statsReadAll()
local _statsPd      = statsGetOrInit(_statsAllData)

-- UI (合併至 Tab_playinfo)
Tab_playinfo:Separator({ Text = L.stats_section })

local statsLabel_wins = Tab_playinfo:Label({
	Text = L.stats_wins .. _statsPd.wins,
	TextSize = fontSize or 16,
	NoTheme = true,
	TextColor3 = Color3.fromRGB(240, 240, 240),
})

local statsLabel_losses = Tab_playinfo:Label({
	Text = L.stats_losses .. _statsPd.losses,
	TextSize = fontSize or 16,
	NoTheme = true,
	TextColor3 = Color3.fromRGB(240, 240, 240),
})

local statsLabel_total = Tab_playinfo:Label({
	Text = L.stats_total .. (_statsPd.wins + _statsPd.losses),
	TextSize = fontSize or 16,
	NoTheme = true,
	TextColor3 = Color3.fromRGB(240, 240, 240),
})

local statsLabel_winrate = Tab_playinfo:Label({
	Text = L.stats_winrate .. statsFmtWinRate(_statsPd.wins, _statsPd.losses),
	TextSize = fontSize or 16,
	NoTheme = true,
	TextColor3 = Color3.fromRGB(240, 240, 240),
})

local statsLabel_money = Tab_playinfo:Label({
	Text = L.stats_money .. statsComma(_statsPd.money),
	TextSize = fontSize or 16,
	NoTheme = true,
	TextColor3 = Color3.fromRGB(240, 240, 240),
})

local function readMacroPunishInfo()
	local count = 0
	local lastPunishText = L.stats_never_punish
	local fileActive, filePct, fileExpireAt = false, 0, 0
	local now = os.time()

	pcall(function()
		local pAll, hadLegacy = punishReadAll()
		local ps = punishGetOrInit(pAll, hadLegacy)
		if type(ps.triggerCount) == "number" then
			count = ps.triggerCount
		end
		local trigAt = tonumber(ps.lastTriggerAt) or 0
		if trigAt > 0 then
			lastPunishText = os.date("%Y-%m-%d %H:%M:%S", trigAt)
		elseif type(ps.lastTrigger) == "string" and ps.lastTrigger ~= "" then
			lastPunishText = ps.lastTrigger
		end
		fileActive = ps.currentActive == true
		filePct = tonumber(ps.currentPercent) or 0
		fileExpireAt = tonumber(ps.lastExpireAt) or 0
	end)

	local mn = getgenv().GTD_MacroNerf
	local active, pct, timeLeft = false, 0, 0
	if type(mn) == "table" and mn.active == true then
		pct = tonumber(mn.percent) or 0
		local expAt = tonumber(mn.expireAt) or 0
		if expAt > 0 then
			timeLeft = math.max(0, math.floor(expAt - now))
			active = timeLeft > 0
		else
			timeLeft = math.max(0, math.floor(tonumber(mn.timeLeft) or 0))
			active = true
		end
		if lastPunishText == L.stats_never_punish then
			local memTrigAt = tonumber(mn.lastTriggerAt) or 0
			if memTrigAt > 0 then
				lastPunishText = os.date("%Y-%m-%d %H:%M:%S", memTrigAt)
			elseif type(mn.lastTrigger) == "string" and mn.lastTrigger ~= "" then
				lastPunishText = mn.lastTrigger
			end
		end
	elseif fileActive and fileExpireAt > now then
		active = true
		pct = filePct
		timeLeft = math.max(0, math.floor(fileExpireAt - now))
	end
	return count, active, pct, timeLeft, lastPunishText
end

local statsLabel_punish = Tab_playinfo:Label({
	Text = L.stats_punish .. "0",
	TextSize = fontSize or 16,
	NoTheme = true,
	TextColor3 = Color3.fromRGB(240, 240, 240),
})

local statsLabel_lastPunish = Tab_playinfo:Label({
	Text = L.stats_lastPunish .. L.stats_never_punish,
	TextSize = fontSize or 14,
	NoTheme = true,
	TextColor3 = Color3.fromRGB(180, 180, 180),
})

local function refreshPunishLabel()
	local count, active, pct, timeLeft, lastPunishText = readMacroPunishInfo()
	if active then
		statsLabel_punish.Text = L.stats_punish .. string.format(L.stats_punish_active, count, pct, timeLeft)
		statsLabel_punish.TextColor3 = Color3.fromRGB(255, 170, 0)
	else
		statsLabel_punish.Text = L.stats_punish .. tostring(count)
		statsLabel_punish.TextColor3 = Color3.fromRGB(240, 240, 240)
	end
	statsLabel_lastPunish.Text = L.stats_lastPunish .. tostring(lastPunishText)
end
refreshPunishLabel()

task.spawn(function()
	while task.wait(2) do
		if getgenv().GTD_UI_InstanceId ~= myInstanceId then break end
		pcall(refreshPunishLabel)
	end
end)

local statsLabel_lastReset = Tab_playinfo:Label({
	Text = L.stats_lastReset .. statsFmtTime(_statsPd.lastReset),
	TextSize = fontSize or 14,
	NoTheme = true,
	TextColor3 = Color3.fromRGB(180, 180, 180),
})

local function refreshStatsUI(pd)
	statsLabel_wins.Text      = L.stats_wins      .. pd.wins
	statsLabel_losses.Text    = L.stats_losses    .. pd.losses
	statsLabel_total.Text     = L.stats_total     .. (pd.wins + pd.losses)
	statsLabel_winrate.Text   = L.stats_winrate   .. statsFmtWinRate(pd.wins, pd.losses)
	statsLabel_money.Text     = L.stats_money     .. statsComma(pd.money)
	refreshPunishLabel()
	statsLabel_lastReset.Text = L.stats_lastReset .. statsFmtTime(pd.lastReset)
end

Tab_playinfo:Button({
	Text = L.stats_reset,
	TextSize = fontSize or 16,
	Callback = function(btn)
		local Popup = Tab_playinfo:PopupModal({ RelativeTo = btn })
		Popup:Separator({ Text = L.stats_reset_confirm })
		local PopupRow = Popup:Row({ Expanded = true })
		PopupRow:Button({
			Text = L.localscript_confirm_yes,
			Callback = function()
				Popup:ClosePopup()
				local pd = statsReset()
				refreshStatsUI(pd)
			end,
		})
		PopupRow:Button({
			Text = L.localscript_confirm_no,
			Callback = function()
				Popup:ClosePopup()
			end,
		})
	end,
})

-- ========================================================================== --
-- Tab_Localscript
local Localscript = {
	path = "Tsetingnil_script/GTD/Script",
	ScriptListTable = nil,
	Excluded = {"_Venus", "_Saturn", "_Mars"},
}

local BuildScriptList
BuildScriptList = function()
	Localscript.ScriptListTable:ClearRows()
	local path = Localscript.path
	local ok, files = pcall(listfiles, path)
	local scripts = {}
	if ok and files then
		for _, filePath in ipairs(files) do
			local name = filePath:match("([^/\\]+)$") or filePath
			if name:match("%.lua$") or name:match("%.txt$") or name:match("%.text$") then
				local excluded = false
				for _, suffix in ipairs(Localscript.Excluded) do
					if name:match(suffix .. "%.lua$") or name:match(suffix .. "%.txt$") or name:match(suffix .. "%.text$") then
						excluded = true; break
					end
				end
				if not excluded then
					scripts[#scripts + 1] = { name = name, path = filePath }
				end
			end
		end
	end
	if #scripts == 0 then
		local EmptyRow = Localscript.ScriptListTable:NextRow()
		EmptyRow:Column():Label({ Text = L.localscript_no_scripts })
		return
	end
	for _, script in ipairs(scripts) do
		local Row = Localscript.ScriptListTable:NextRow()

		local NameCol = Row:Column()
		NameCol:Label({ Text = script.name })

		local ActionsCol = Row:Column()
		local actionsFrame = ActionsCol.RawObject
		local actionsFlex = Instance.new("UIFlexItem", actionsFrame)
		actionsFlex.FlexMode = Enum.UIFlexMode.None
		actionsFrame.Size = UDim2.new(0, 75, 1, 0)

		local ActionRow = ActionsCol:Row({ Expanded = true })

		ActionRow:SmallButton({
			Text = L.localscript_info,
			Callback = function()
				local content
				local ok3, raw = pcall(readfile, script.path)
				if ok3 and raw then
					local map, diff, mod, timeStr
					local towers = {}
					local seenTowers = {}
					local inTowers = false
					for line in (raw .. "\n"):gmatch("([^\n]*)\n") do
						line = line:gsub("\r", "")
						local m, d, mo = line:match(
							"Map:%s*([^|]+)%s*|%s*Difficulty:%s*([^|]+)%s*|%s*Modifier:%s*(.-)%s*$"
						)
						if not m then
							m, d = line:match("Map:%s*([^|]+)%s*|%s*Difficulty:%s*(.-)%s*$")
						end
						if not m then
							m = line:match("地圖:%s*([^|]+)")
							d = line:match("難度:%s*([^|]+)")
						end
						if m then
							map = m:match("^%s*(.-)%s*$")
						end
						if d then
							diff = d:match("^%s*(.-)%s*$")
						end
						if mo then
							mod = mo:match("^%s*(.-)%s*$")
						end
						
						if line:find("Time:") then
							timeStr = line:match("Time:%s*(.-)%s*%(") or line:match("Time:%s*(.-)%s*$")
							if timeStr then timeStr = timeStr:match("^%s*(.-)%s*$") end
						elseif line:find("Towers used") or line:find("使用塔") or line:find("Towers") then
							inTowers = true
						elseif inTowers and (line:find("%-%s+%S") or line:find("•%s+%S")) then
							local tower = line:match("[%-%s•]+(.-)%s*$")
							if tower and tower ~= "" and not seenTowers[tower] then
								seenTowers[tower] = true
								towers[#towers + 1] = tower
							end
						elseif inTowers then
							inTowers = false
						end
					end
					local out = {}
					if map and diff then
						local row1 = "Map: " .. map .. " | Difficulty: " .. diff
						if timeStr then row1 = row1 .. " | Time: " .. timeStr end
						out[#out + 1] = row1
					end
					if mod and mod ~= "" then
						out[#out + 1] = "<font color='#FFB347'>Modifier:</font>"
						for part in (mod .. ","):gmatch("([^,]+),") do
							local trimmed = part:match("^%s*(.-)%s*$")
							if trimmed ~= "" then
								out[#out + 1] = "  " .. trimmed
							end
						end
					end
					if #towers > 0 then
						out[#out + 1] = "<font color='#5BC8F5'>Towers used:</font>"
						for _, t in ipairs(towers) do
							out[#out + 1] = "  - " .. t
						end
					end
					content = #out > 0 and table.concat(out, "\n") or L.localscript_info_no_block
				else
					content = L.localscript_info_read_fail
				end
				local InfoModal = TabsWindow:PopupModal({ Title = script.name })
				local BtnRow = InfoModal:Row({ Expanded = true })
				BtnRow:Button({
					Text     = L.localscript_info_close,
					Callback = function() InfoModal:ClosePopup() end,
				})
				BtnRow:Button({
					Text     = L.localscript_info_copy,
					Callback = function()
						if raw and pcall(setclipboard, raw) then
							Msg:Success(L.localscript_info_copied)
						end
					end,
				})
				InfoModal:Console({
					Value    = content,
					ReadOnly = true,
					RichText = true,
					Border   = true,
					Size     = UDim2.new(1, 0, 0, isMobile and 110 or 150),
				})
			end,
		})


		ActionRow:SmallButton({
			Text = L.localscript_delete,
			Callback = function(delBtn)
				local Popup1 = Tab_Localscript:PopupModal({
					RelativeTo = delBtn,
				})
				Popup1:Separator({ Text = L.localscript_confirm_title })
				Popup1:Label({ Text = script.name, TextWrapped = true })
				local Row1 = Popup1:Row({ Expanded = true })
				Row1:Button({
					Text = L.localscript_confirm_yes,
					Callback = function()
						Popup1:ClosePopup()
						local Popup2 = Tab_Localscript:PopupModal({
							RelativeTo = delBtn,
						})
						Popup2:Separator({ Text = L.localscript_confirm_title2 })
						local Row2 = Popup2:Row({ Expanded = true })
						Row2:Button({
							Text = L.localscript_delete_final,
							Callback = function()
								Popup2:ClosePopup()
								local ok2, err = pcall(delfile, script.path)
								if ok2 then
									Msg:Success(L.localscript_deleted .. ": " .. script.name)
									BuildScriptList()
								else
									Msg:Warning(L.localscript_delete_error .. ": " .. tostring(err))
								end
							end,
						})
						Row2:Button({
							Text = L.localscript_confirm_no,
							Callback = function()
								Popup2:ClosePopup()
							end,
						})
					end,
				})
				Row1:Button({
					Text = L.localscript_confirm_no,
					Callback = function()
						Popup1:ClosePopup()
					end,
				})
			end,
		})
	end
end

Tab_Localscript:Label({
	Text = L.localscript_path .. Localscript.path,
	TextSize = fontSize,
})

Tab_Localscript:Separator({ Text = L.localscript_list })

local HeaderRow = Tab_Localscript:Row()

HeaderRow:Button({
	Text = L.localscript_refresh,
	Callback = function()
		BuildScriptList()
		Msg:Success(L.localscript_refreshed)
	end,
})

HeaderRow:Button({
	Text = L.localscript_save_running,
	Callback = function()
		local userId = tostring(game.Players.LocalPlayer.UserId)
		local mainPathBS = "Tsetingnil_script\\GTD\\main_" .. userId .. ".lua"
		local mainPathFW = "Tsetingnil_script/GTD/main_" .. userId .. ".lua"
		local useFW = isfile and isfile(mainPathFW) and not isfile(mainPathBS)
		local mainPath = useFW and mainPathFW or mainPathBS
		local ok3, raw = pcall(readfile, mainPath)
		if not ok3 or not raw or raw == "" then
			ok3, raw = pcall(readfile, useFW and mainPathBS or mainPathFW)
		end
		if not ok3 or not raw or raw == "" then
			Msg:Warning(L.localscript_save_no_running)
			return
		end
		local content
		local block = raw:match("%-%-%[%[(.-)%]%]")
		if block then
			local map, diff, mod, timeStr
			local towers = {}
			local inTowers = false
			for line in (block .. "\n"):gmatch("([^\n]*)\n") do
				line = line:gsub("\r", "")
				local m, d, mo
				if line:find("Modifier:") then
					m, d, mo = line:match("Map:%s*(.-)%s*|%s*Difficulty:%s*(.-)%s*|%s*Modifier:%s*(.-)%s*$")
				else
					m, d = line:match("Map:%s*(.-)%s*|%s*Difficulty:%s*(.-)%s*$")
					mo = ""
				end
				if m then
					map, diff, mod = m, d, mo
				elseif line:find("^%s*Time:") then
					timeStr = line:match("Time:%s*(.-)%s*%(") or line:match("Time:%s*(.-)%s*$")
					if timeStr then timeStr = timeStr:match("^%s*(.-)%s*$") end
				elseif line:find("Towers used") then
					inTowers = true
				elseif inTowers and line:find("%-%s+%S") then
					local tower = line:match("%-%s+(.-)%s*$")
					if tower and tower ~= "" then towers[#towers + 1] = tower end
				end
			end
			local out = {}
			if map and diff then
				local row1 = "Map: " .. map .. " | Difficulty: " .. diff
				if timeStr then row1 = row1 .. " | Time: " .. timeStr end
				out[#out + 1] = row1
			end
			if mod and mod ~= "" then
				out[#out + 1] = "<font color='#FFB347'>Modifier:</font>"
				for part in (mod .. ","):gmatch("([^,]+),") do
					local trimmed = part:match("^%s*(.-)%s*$")
					if trimmed ~= "" then out[#out + 1] = "  " .. trimmed end
				end
			end
			if #towers > 0 then
				out[#out + 1] = "<font color='#5BC8F5'>Towers used:</font>"
				for _, t in ipairs(towers) do out[#out + 1] = "  - " .. t end
			end
			content = #out > 0 and table.concat(out, "\n") or L.localscript_info_no_block
		else
			content = L.localscript_info_no_block
		end
		local scriptTitle = "main_" .. userId
		local InfoModal = TabsWindow:PopupModal({ Title = scriptTitle })
		local BtnRow = InfoModal:Row({ Expanded = true })
		BtnRow:Button({
			Text = L.localscript_save,
			Callback = function()
				local inputName = ""
				local NameModal = TabsWindow:PopupModal({ Title = L.localscript_save_name_title })
				NameModal:InputText({
					Placeholder = L.localscript_save_name_ph,
					Value = "",
					Callback = function(_, text)
						inputName = text
					end,
				})
				local NRow = NameModal:Row({ Expanded = true })
				NRow:Button({
					Text = L.localscript_confirm_yes,
					Callback = function()
						local name = inputName:match("^%s*(.-)%s*$")
						if name == "" then return end
						local sep = useFW and "/" or "\\"
						local savePath = "Tsetingnil_script" .. sep .. "GTD" .. sep .. "Script" .. sep .. name .. ".lua"
						local outerBlock = raw:match("%-%-%[%[(.-)%]%]") or ""
						local mapVal = outerBlock:match("Map:%s*([^|%\n]+)") or ""
						local diffVal = outerBlock:match("Difficulty:%s*([^|%\n]+)") or ""
						local timeVal = outerBlock:match("Time:%s*([^|%\n]+)") or ""
						
						mapVal = mapVal:gsub("^%s*(.-)%s*$", "%1")
						diffVal = diffVal:gsub("^%s*(.-)%s*$", "%1")
						timeVal = timeVal:gsub("^%s*(.-)%s*$", "%1")
						
						local newHeader = "--[[\n" ..
							"  Script By: GTD Place Tracker script \n" ..
							'  URL: loadstring(game:HttpGet("https://raw.githubusercontent.com/Tseting-nil/Garden-Tower-Defense-script/refs/heads/main/Tool/%E6%94%BE%E7%BD%AE%E8%BF%BD%E8%B9%A4%E5%99%A8.lua"))()\n'
						if mapVal ~= "" and diffVal ~= "" then
							newHeader = newHeader .. "  Map: " .. mapVal .. "  |  Difficulty: " .. diffVal .. "\n"
						end
						if timeVal ~= "" then
							newHeader = newHeader .. "  Time: " .. timeVal .. "\n"
						end
						newHeader = newHeader .. "]]"

						local wrappedContent = newHeader .. "\n\n" ..
							"local fullScript = [=[\n" ..
							raw ..
							"\n]=]\n\n" ..
							"local GTD = getgenv().GTD\n" ..
							"if not GTD or not GTD.ExecuteQueue then\n" ..
							'\tloadstring(game:HttpGet("https://raw.githubusercontent.com/Tseting-nil/Garden-Tower-Defense-script/refs/heads/main/%E5%AF%86%E9%91%B0%E7%B3%BB%E7%B5%B1.lua"))()\n' ..
							"\trepeat\n" ..
							"\t\tGTD = getgenv().GTD\n" ..
							"\t\tif not (GTD and GTD.SaveLocalScript) then task.wait(0.5) end\n" ..
							"\tuntil GTD and GTD.SaveLocalScript\n" ..
							"end\n\n" ..
							"GTD.SaveLocalScript(fullScript)\n" ..
							"loadstring(fullScript)()\n"
						if not isfolder("Tsetingnil_script") then makefolder("Tsetingnil_script") end
						if not (isfolder("Tsetingnil_script\\GTD") or isfolder("Tsetingnil_script/GTD")) then makefolder("Tsetingnil_script" .. sep .. "GTD") end
						if not (isfolder("Tsetingnil_script\\GTD\\Script") or isfolder("Tsetingnil_script/GTD/Script")) then makefolder("Tsetingnil_script" .. sep .. "GTD" .. sep .. "Script") end
						local ok4, err = pcall(writefile, savePath, wrappedContent)
						if ok4 then
							Msg:Success(L.localscript_save_success .. ": " .. name)
							NameModal:ClosePopup()
							InfoModal:ClosePopup()
							BuildScriptList()
						else
							Msg:Warning(L.localscript_save_error .. ": " .. tostring(err))
						end
					end,
				})
				NRow:Button({
					Text = L.localscript_confirm_no,
					Callback = function()
						NameModal:ClosePopup()
					end,
				})
			end,
		})
		BtnRow:Button({
			Text = L.localscript_info_close,
			Callback = function() InfoModal:ClosePopup() end,
		})
		InfoModal:Console({
			Value    = content,
			ReadOnly = true,
			RichText = true,
			Border   = true,
			Size     = UDim2.new(1, 0, 0, isMobile and 110 or 150),
		})
	end,
})

Localscript.ScriptListTable = Tab_Localscript:Table({
	RowBackground = true,
	Border = true,
})

BuildScriptList()



-- 統計數據自動追蹤（基於 GameStartTime / GameEndTime 屬性與種子差值）
task.spawn(function()
	local lastGameStart = nil
	local initialSeeds = nil
	local trackingActive = false

	-- 獲取種子數量的輔助函數（資料尚未就緒時回傳 nil，避免誤當成 0）
	local function getSeeds()
		local seedsCount = nil
		local ok, data = pcall(function()
			return GTD_GetClientData()
		end)
		if ok and data and type(data.Seeds) == "number" then
			seedsCount = data.Seeds
		else
			local lp = game:GetService("Players").LocalPlayer
			local leaderstats = lp and lp:FindFirstChild("leaderstats")
			local seedsVal = leaderstats and leaderstats:FindFirstChild("Seeds")
			if seedsVal and type(seedsVal.Value) == "number" then
				seedsCount = seedsVal.Value
			end
		end
		return seedsCount
	end

	-- 定期檢測屬性變化
	while true do
		task.wait(1)
		if getgenv().GTD_UI_InstanceId ~= myInstanceId then break end
		pcall(function()
			local gst = GTD_WA("GameStartTime")
			local get = GTD_WA("GameEndTime")

			-- 若開局當下資料尚未就緒，於戰鬥進行中補抓初始種子數
			if trackingActive and initialSeeds == nil then
				initialSeeds = getSeeds()
			end
			
			-- 1. 檢測到遊戲結束：有 GameEndTime 且目前處於追蹤狀態，或本地檔案中寫入了 tempResult
			local tempResult = nil
			local allData = statsReadAll()
			if allData and allData.tempResult then
				tempResult = allData.tempResult
			end

			local isGameEnded = false
			if trackingActive then
				if tempResult == "victory" or tempResult == "defeat" then
					isGameEnded = true
				elseif type(get) == "number" and get > 0 then
					isGameEnded = true
				end
			elseif tempResult == "victory" or tempResult == "defeat" then
				-- 保底：若 tempResult 已寫入，即便 trackingActive 因時序未開，也視為結束並結算
				isGameEnded = true
			end

			if isGameEnded then
				trackingActive = false -- 立即關閉追蹤，防止重複觸發
				local willRotateToLobby = alrEnabled and ((matchCount + 1) >= Rotation.interval)
				-- 關鍵防競態：若本場結束即將觸發輪換回大廳，必須在 task.wait(2.0)「之前」立刻鎖定並關閉 AutoReplay，
				-- 否則 完整.lua 的 performRestartGame 會在我們等待 2 秒結算種子期間搶先送出 RestartGame 開新局！
				if willRotateToLobby then
					getgenv().__GTD_RotatingToLobby = true
					if getgenv().GTD then
						pcall(function()
							local mf = getgenv().GTD.Mainfunction or Mainfunction
							if mf and mf.AutoReplay then
								mf.AutoReplay(false)
							end
						end)
					end
				end
				
				-- 等待 2.0 秒讓伺服器結算並發放種子獎勵
				task.wait(2.0)
				
				local finalSeeds = getSeeds()
				local earned = 0
				if type(initialSeeds) == "number" and type(finalSeeds) == "number" then
					earned = finalSeeds - initialSeeds
					if earned < 0 then earned = 0 end
				end
				
				-- 判斷勝負：優先讀取 完整.lua 寫入本地的 tempResult（防止重開後 BaseHP 重置），否則才用 BaseHP 判斷
				local isWin = true
				if tempResult == "victory" or tempResult == "defeat" then
					isWin = (tempResult == "victory")
					-- 讀取後清除 JSON 中的 tempResult
					pcall(function()
						local currentData = statsReadAll()
						currentData.tempResult = nil
						statsWriteAll(currentData)
					end)
				else
					local hp = GTD_WA("BaseHP")
					if type(hp) == "number" and hp <= 0 then
						isWin = false
					end
				end
				
				-- 儲存並刷新 UI
				local pd = statsSave(isWin, earned)
				refreshStatsUI(pd)
				print(string.format("[GTD統計] 🏁 戰鬥結束！勝負: %s，賺取種子: +%d (初始: %s -> 結束: %s)", 
					isWin and "勝利" or "失敗", earned, tostring(initialSeeds), tostring(finalSeeds)))
				initialSeeds = nil

				-- 記憶體防崩潰 + 反巨集輪換：累計場數，達 interval 場時換腳本並回大廳重開
				matchCount = matchCount + 1
				print(string.format("[GTD統計] 📊 當前掛機累計場數: %d / %d", matchCount, Rotation.interval))

				if alrEnabled and matchCount >= Rotation.interval then
					print(string.format("[GTD統計] 🚨 累計達到 %d 場，自動返回大廳以釋放記憶體！", Rotation.interval))
					matchCount = 0 -- 重置計數
					getgenv().__GTD_RotatingToLobby = true
					
					-- 再次確認關閉 AutoReplay 以防重播核心在傳送前執行 RestartGame
					if getgenv().GTD then
						pcall(function()
							local mf = getgenv().GTD.Mainfunction or Mainfunction
							if mf and mf.AutoReplay then
								mf.AutoReplay(false)
							end
						end)
					end
					
					-- 反巨集輪換：從池中隨機挑一支（排除上次）覆寫進 main_<UserId>.lua，
					-- 換陣型/地圖/時序打散「每局同指紋」；resume(queue_on_teleport) 會載入新 main。
					local picked = Rotation.pickNext()
					if picked then
						if Rotation.applyToMain(picked) then
							Rotation.lastPicked = picked
							Rotation.save()
							print("[GTD統計] 🔀 " .. string.format(L.rotation_picked_msg, picked))
							if Msg and Msg.Success then
								Msg:Success(string.format(L.rotation_picked_msg, picked))
							end
						else
							warn("[GTD統計] " .. tostring(L.rotation_apply_fail))
						end
					else
						print("[GTD統計] " .. tostring(L.rotation_empty_pool))
					end

					-- 帶重試與 queue 補掛保護的返回大廳流程：
					-- 運作數小時後單次 Teleport 可能因網路抖動或節流失敗（且部分執行器在 TeleportInitFailed 時會吃掉 queue_on_teleport），
					-- 因此每次嘗試前都重新確認掛載 TPChange 版 queue；若 5 次傳送皆失敗，自動恢復關卡內 AutoReplay 避免掛機停擺！
					local function armRotationQueue()
						local gtd = getgenv().GTD
						local mf = (gtd and gtd.Mainfunction) or Mainfunction
						if mf then
							pcall(function()
								getgenv().__GTD_QueueArmedMode = nil
								if mf.Queueload_TPChangeQueue then
									mf.Queueload_TPChangeQueue("4-30場輪換")
								elseif mf.Queueload then
									mf.Queueload(true, "4-30場輪換")
								end
							end)
						end
					end

					local tpWaitSchedule = { 12, 15, 18, 22, 25 }
					for tpAttempt = 1, #tpWaitSchedule do
						armRotationQueue()
						task.wait(0.8)
						print(string.format("[GTD統計] 🚀 發送返回大廳傳送請求 (第 %d/%d 次)...", tpAttempt, #tpWaitSchedule))
						returnToLobby()
						task.wait(tpWaitSchedule[tpAttempt])
						if tostring(game.PlaceId) == "108533757090220" then
							break
						end
						warn(string.format("[GTD統計] ⚠️ 返回大廳尚未完成 (第 %d/%d 次)，準備補掛 queue 並重試...", tpAttempt, #tpWaitSchedule))
					end

					-- 安全網：若 5 次傳送全因 Roblox Teleport 服務異常留在原關卡，恢復原關卡 AutoReplay 繼續刷，絕不發呆歸 0
					if tostring(game.PlaceId) ~= "108533757090220" then
						warn("[GTD統計] ⚠️ 多次傳送回大廳失敗，自動恢復關卡內 AutoReplay 繼續掛機！")
						getgenv().__GTD_RotatingToLobby = false
						armRotationQueue()
						pcall(function()
							local gtd = getgenv().GTD
							local mf = (gtd and gtd.Mainfunction) or Mainfunction
							if mf and mf.AutoReplay then
								mf.AutoReplay(true)
							end
							if mf and mf.ResumeAutoReplay then
								mf.ResumeAutoReplay()
							end
						end)
					end
				end
			end

			-- 2. 檢測到新局開始：GameStartTime 改變且大於 0，且目前非追蹤狀態（確保前一局完全結算）
			if not trackingActive and type(gst) == "number" and gst > 0 and gst ~= lastGameStart then
				lastGameStart = gst
				initialSeeds = getSeeds()
				trackingActive = true
				print(string.format("[GTD統計] 🎮 新局開始！記錄初始種子數: %s", tostring(initialSeeds)))
			end
		end)
	end
end)
