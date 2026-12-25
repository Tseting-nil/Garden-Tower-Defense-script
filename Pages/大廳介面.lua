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
local print = function(...) getgenv().GTD_Log("info", ...) end
local warn = function(...) getgenv().GTD_Log("warn", ...) end

if getgenv().Islobbyguiloaded then
  --return
end
getgenv().Islobbyguiloaded = true
getgenv().Islobbyguiload = true
-- 側邊通知模組
if not getgenv().NotificationModule then
	loadstring(game:HttpGet("https://gist.githubusercontent.com/Tseting-nil/08653e6aa9fc12a9f097bfb10e6654e7/raw/00001d614d928fc5dafce59133a012dd78419afd/%25E5%2581%25B4%25E9%2582%258A%25E9%2580%259A%25E7%259F%25A5%25E6%25A8%25A1%25E7%25B5%2584.lua"))()
end
local Msg = getgenv().NotificationModule

-- 移動模組（區域定義：僅 5 studs 內直接移動，其餘皆走尋路搜索）
local Move = loadstring(game:HttpGet("https://gist.githubusercontent.com/Tseting-nil/494a4830fa6d3466596e4e01ca25bdee/raw/%25E5%25B7%25A1%25E8%25B7%25AF%25E6%25A8%25A1%25E7%25B5%2584"))()
Move:SetJumpEnabled(false)
Move:SetDirectMovementDistance(5)
if Move.SetPathVisualization then
	Move:SetPathVisualization(false)
end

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
		title = "大廳介面",
		tab_main = "Main",
		tab_summon = "抽取",
		tab_localscript = "本地腳本",
    tab_trait = "附魔",
		tab_settings = "設定",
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
		localscript_save_running    = "儲存上次運行的腳本",
		localscript_save            = "儲存",
		localscript_save_name_title = "輸入儲存名稱",
		localscript_save_name_ph    = "腳本名稱...",
		localscript_save_success    = "已儲存",
		localscript_save_error      = "儲存失敗",
		localscript_save_no_running = "無正在運行的腳本",
		rotation_pool_header = "輪換腳本池（可多選，每 N 場換一支）",
		rotation_interval_label = "每幾場輪換",
		rotation_refresh_btn = "重新整理清單",
		rotation_save_btn = "儲存輪換設定",
		rotation_no_scripts = "Script 資料夾內沒有可用腳本",
		rotation_saved_msg = "輪換設定已儲存：%d 支腳本，每 %d 場輪換",

		-- 新增大廳與金鑰資訊
		key_info_section = "密鑰資訊",
		key_time_init = "密鑰剩餘時間: ---",
		key_update_btn = "更新密鑰",
		key_no_update_needed = "密鑰剩餘時間大於 1 天，無需更新密鑰",
		script_info_section = "腳本資訊",
		gtd_env_loaded = "GTD 環境: 已加載",
    gtd_env_loading = "GTD 環境: 加載中",
    gtd_env_keysystem = "請先完成驗證密鑰系統",
		gtd_env_not_loaded = "GTD 環境: 未加載",
		equipped_towers_section = "當前裝配塔",
		empty_slot = "空",
		unequip_btn = "解除裝配",
		gtd_not_loaded_unequip = "GTD 環境未加載，無法解除裝配",
		unequip_success = "已解除裝配：",
		unequip_fail = "解除裝配失敗：",
		unequip_all_btn = "解除全部",
		gtd_not_loaded_unequip_all = "GTD 環境未加載，無法解除全部",
		unequip_all_success = "已解除全部裝配：%d 座",
		unequip_all_incomplete = "解除全部未完成（已卸 %d 座）",
		refresh_btn = "刷新",
		refresh_equipped_success = "已刷新當前裝配塔",
		key_time_format = "%d天 %02d小時 %02d分 %02d秒",
		key_time_label = "密鑰剩餘時間: ",
		key_expired = "密鑰已過期",
		key_fetch_error = "無法獲取密鑰資訊",

		-- 新增抽取 (Gacha) 資訊
		summon_box_select = "抽取箱選擇",
		summon_choose_box = "選擇箱子",
		summon_click_select = "點此選箱",
		gtd_not_loaded_parentheses = "（GTD 未加載）",
		summon_please_select = "請先選擇箱子",
		summon_available_units = "可抽取塔",
		summon_box_items = "箱子物品",
		summon_owned = "擁有",
		summon_chance = "機率",
		summon_auto_delete = "自動刪除",
		summon_lock_failed = "封鎖設定失敗",
		gtd_not_loaded = "GTD 環境未加載",
		summon_box_info_format = "%s | 貨幣: %s | x1: %s | x10: %s",
		summon_settings = "抽取設定",
		summon_qty_x1 = "x1",
		summon_qty_x10 = "x10",
		summon_start_checkbox = "開始抽取（每 0.3 秒）",
		summon_stop_failed = "抽取停止：購買失敗（貨幣不足或箱已下架）",

		-- 控制台資訊解析標籤
		info_map = "地圖",
		info_difficulty = "難度",
		info_time = "時間",
		info_modifier = "修飾符",
		info_towers_used = "使用塔",
    -- 附魔
    trait_currency = "附魔代幣：%s",
    trait_header = "附魔",
    trait_daily = "今日免費領取：%s / %s",
    trait_daily_reset = "重置倒數：%s",
    trait_op = "操作",
    trait_auto_claim = "自動領取",
    trait_refresh = "每日獎勵：---",
    trait_ui = "UI",
    trait_ui_free = "免費附魔UI",
    trait_ui_paid = "付費附魔UI",
    trait_ui_missing = "找不到介面：%s",
    trait_allow_replace = "允許覆蓋既有特性",
    trait_unlock_auto = "解鎖自動滾動",
    trait_unlock_owned = "已購買自動滾動通行證，使用遊戲原生功能",
    trait_unlock_spoofed = "已解鎖：請關掉並重新打開自動滾動視窗",
    trait_unlock_hook_already = "自動滾動已解鎖",
    trait_unlock_err_no_cdh = "解鎖失敗：ClientDataHandler 不可用",
    trait_unlock_err_no_gamepasses = "解鎖失敗：取不到 GamePasses 資料",
    trait_unlock_err_unsupported = "此執行器不支援 hook（缺 hookmetamethod）",
    trait_unlock_err_hook_failed = "hook 安裝失敗",
    trait_log_header = "刷特性記錄",
    trait_roll_start = "自製滾動 - ",
    trait_roll_stop = "停止滾動 - ",
    trait_roll_no_unit = "找不到目前選中的單位",
    trait_roll_no_target = "請先勾選要滾的附魔",
    trait_roll_result_fail = "自動滾動出錯：%s",
    trait_log_roll_hit = "#%d 滾到 %s ✅ 命中（累計花費 %d）",
    trait_log_roll_miss = "#%d 滾到 %s ✗ 未命中（累計花費 %d）",
    trait_log_hit = "✅ 刷到目標特性 %s！共 %d 次，花費 %d",
    trait_log_stopped = "已停止刷特性（%d 次，花費 %d，最後 %s）",
    trait_log_budget = "❌ 沒刷到目標特性（%d 次，花費 %d，最後 %s）",
    trait_log_already_has = "單位已經有目標特性 %s",
    trait_log_has_other_trait = "該單位已有特性 %s，重骰會取代它；確定要覆蓋請先勾選解鎖",
    trait_log_abort = "❌ 刷特性中止：%s",
    trait_err_not_lobby = "僅限大廳使用",
    trait_err_busy = "已有滾動進行中",
    trait_err_no_remote = "找不到 InstantRollUnitTrait remote",
    trait_err_bad_args = "未指定單位或目標特性",
    trait_err_call_failed = "呼叫失敗：%s",
    trait_err_server_rejected = "伺服器拒絕（可能貨幣不足）：%s",
    trait_hook_intercepted = "攔截到 PreviewAutoRollUnitTrait（已擋下，未送出伺服器）",
    trait_hook_bad_args = "攔截到的參數格式不符，略過",
    trait_none = "無",
    trait_refresh_claimed = "每日獎勵：已領取",
    trait_refresh_unclaimed = "每日獎勵：未領取",
    trait_claim_ok = "已領取每日附魔獎勵",
    trait_claim_fail = "領取失敗：%s",
    trait_wait_api = "等待 API 載入...",
    trait_wait_data = "資料載入中...",
    trait_data_unavailable = "無法取得玩家資料（資料未載入，或此執行器不支援）",
		-- 活動 (Event) 分頁
		tab_event = "活動",
		tab_log = "日誌",
		event_flower_section = "自動採花",
		event_flower_toggle = "自動採花（走路採全場花）",
		event_flower_started = "自動採花已啟動",
		event_flower_stopped = "自動採花已停止",
		event_collect_section = "自動撿取",
		event_collect_toggle = "自動撿取（Lucky Block／蛋／鑽石…）",
		event_collect_started = "自動撿取已啟動",
		event_collect_stopped = "自動撿取已停止",
		event_load_failed = "%s 載入失敗：%s",
		event_run_error = "%s 執行錯誤：%s",
		event_gift_section = "聖誕禮物尋寶（53 個隱藏禮物）",
		event_gift_progress = "進度：總計 %d / %d｜大廳 %d / %d",
		event_gift_status_idle = "狀態：待機",
		event_gift_status_moving = "狀態：前往 %s（%.0f studs）",
		event_gift_status_wait = "狀態：已到達 %s，等待撿取...",
		event_gift_status_done = "狀態：已完成大廳可移動禮物收集",
		event_gift_status_stopped = "狀態：已停止",
		event_gift_auto_toggle = "自動移動收集大廳禮物（MoveAPI）",
		event_gift_stop_btn = "停止移動",
		event_gift_refresh_btn = "刷新進度",
		event_gift_filter_lobby = "只顯示大廳未收集",
		event_gift_select_label = "選擇禮物",
		event_gift_select_ph = "點此選擇禮物...",
		event_gift_move_btn = "移動到選中禮物（MoveAPI）",
		event_gift_no_config = "無法讀取 GiftHunt 設定（請確認已更新至 1.83.0）",
		event_gift_no_moveapi = "MoveAPI 未就緒",
		event_gift_no_char = "找不到角色或 HumanoidRootPart",
		event_gift_please_select = "請先選擇一個禮物",
		event_gift_not_lobby = "「%s」位於 %s，不在大廳地圖內",
		event_gift_menu_hint = "「%s」藏在遊戲選單（%s）內，請直接開啟對應介面點擊",
		event_gift_snowball_hint = "「%s」為雪球落點禮物，請先在大廳丟雪球觸發後再移動",
		event_gift_no_pos = "目前找不到「%s」的座標",
		event_gift_collected_ok = "已收集：%s",
		event_gift_arrived = "已移動至：%s",
		event_gift_timeout = "移動逾時，略過：%s",
		event_gift_none_left = "大廳可移動禮物皆已收集完成",
		event_gift_tag_done = "已收",
		event_gift_tag_todo = "未收",
		event_gift_map_lobby = "大廳",
		event_gift_map_menu = "選單",
		event_gift_empty_list = "（無符合條件的禮物）",
		event_gift_esp_toggle = "顯示禮物 ESP（繪製箱子位置）",
		event_gift_esp_on = "已開啟聖誕禮物 ESP",
		event_gift_esp_off = "已關閉聖誕禮物 ESP"
	},
	en = {
		title = "Lobby UI",
		tab_main = "Main",
		tab_summon = "Summon",
		tab_localscript = "localscript",
		tab_trait = "Trait",
		tab_settings = "Setting",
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
		localscript_save_running    = "Save Last Run Script",
		localscript_save            = "Save",
		localscript_save_name_title = "Enter Save Name",
		localscript_save_name_ph    = "Script name...",
		localscript_save_success    = "Saved",
		localscript_save_error      = "Save failed",
		localscript_save_no_running = "No running script",
		rotation_pool_header = "Script Rotation Pool (multi-select, swap every N games)",
		rotation_interval_label = "Games per rotation",
		rotation_refresh_btn = "Refresh List",
		rotation_save_btn = "Save Rotation Config",
		rotation_no_scripts = "No scripts available in the Script folder",
		rotation_saved_msg = "Rotation saved: %d scripts, swap every %d games",

		-- Main & Key Info & Script Info (English)
		key_info_section = "Key Info",
		key_time_init = "Key Remaining Time: ---",
		key_update_btn = "Update Key",
		key_no_update_needed = "Key remaining time is > 1 day, no need to update",
		script_info_section = "Script Info",
		gtd_env_loaded = "GTD Env: Loaded",
		gtd_env_not_loaded = "GTD Env: Not Loaded",
    gtd_env_loading = "GTD Env: Loading",
		gtd_env_keysystem = "Please complete the key verification system first",
		equipped_towers_section = "Equipped Towers",
		empty_slot = "Empty",
		unequip_btn = "Unequip",
		gtd_not_loaded_unequip = "GTD environment not loaded, cannot unequip",
		unequip_success = "Unequipped: ",
		unequip_fail = "Unequip failed: ",
		unequip_all_btn = "Unequip All",
		gtd_not_loaded_unequip_all = "GTD environment not loaded, cannot unequip all",
		unequip_all_success = "Successfully unequipped all: %d units",
		unequip_all_incomplete = "Unequip all incomplete (unequipped %d units)",
		refresh_btn = "Refresh",
		refresh_equipped_success = "Refreshed equipped towers",
		key_time_format = "%dD %02dH %02dM %02dS",
		key_time_label = "Key Remaining: ",
		key_expired = "Key Expired",
		key_fetch_error = "Unable to get key info",

		-- Gacha info (English)
		summon_box_select = "Gacha Box Selection",
		summon_choose_box = "Select Box",
		summon_click_select = "Click to select box",
		gtd_not_loaded_parentheses = "(GTD Not Loaded)",
		summon_please_select = "Please select a box first",
		summon_available_units = "Available Units",
		summon_box_items = "Box Items",
		summon_owned = "Owned",
		summon_chance = "Chance",
		summon_auto_delete = "Auto Delete",
		summon_lock_failed = "Banning failed",
		gtd_not_loaded = "GTD environment not loaded",
		summon_box_info_format = "%s | Currency: %s | x1: %s | x10: %s",
		summon_settings = "Gacha Settings",
		summon_qty_x1 = "x1",
		summon_qty_x10 = "x10",
		summon_start_checkbox = "Start Gacha (Every 0.3s)",
		summon_stop_failed = "Gacha stopped: Purchase failed (insufficient currency or box expired)",

		-- Console info block key-value labels
		info_map = "Map",
		info_difficulty = "Difficulty",
		info_time = "Time",
		info_modifier = "Modifier",
		info_towers_used = "Towers used",
    -- Trait
    trait_currency = "Trait Tokens: %s",
    trait_header = "Trait",
    trait_daily = "Free today: %s / %s",
    trait_daily_reset = "Resets in: %s",
    trait_op = "Actions",
    trait_auto_claim = "Auto Claim",
    trait_refresh = "Daily reward: ---",
    trait_ui = "UI",
    trait_ui_free = "Free Trait UI",
    trait_ui_paid = "Paid Trait UI",
    trait_ui_missing = "UI not found: %s",
    trait_allow_replace = "Allow overwriting existing trait",
    trait_unlock_auto = "Unlock auto roll",
    trait_unlock_owned = "Auto roll pass owned, using the game's native feature",
    trait_unlock_spoofed = "Unlocked: close and reopen the auto roll window",
    trait_unlock_hook_already = "Auto roll already unlocked",
    trait_unlock_err_no_cdh = "Unlock failed: ClientDataHandler unavailable",
    trait_unlock_err_no_gamepasses = "Unlock failed: GamePasses data unavailable",
    trait_unlock_err_unsupported = "Executor does not support hooks (hookmetamethod missing)",
    trait_unlock_err_hook_failed = "Hook installation failed",
    trait_log_header = "Trait roll log",
    trait_roll_start = "Custom Roll - ",
    trait_roll_stop = "Stop Roll - ",
    trait_roll_no_unit = "No unit selected",
    trait_roll_no_target = "Select the traits to roll for first",
    trait_roll_result_fail = "Auto roll error: %s",
    trait_log_roll_hit = "#%d rolled %s ✅ hit (total spent %d)",
    trait_log_roll_miss = "#%d rolled %s ✗ miss (total spent %d)",
    trait_log_hit = "✅ Got target trait %s! %d rolls, %d spent",
    trait_log_stopped = "Stopped rolling (%d rolls, %d spent, last %s)",
    trait_log_budget = "❌ Target trait not rolled (%d rolls, %d spent, last %s)",
    trait_log_already_has = "Unit already has the target trait %s",
    trait_log_has_other_trait = "Unit already has trait %s; rolling will replace it. Tick 'Allow overwriting existing trait' first to overwrite",
    trait_log_abort = "❌ Rolling aborted: %s",
    trait_err_not_lobby = "Lobby only",
    trait_err_busy = "A roll is already running",
    trait_err_no_remote = "InstantRollUnitTrait remote not found",
    trait_err_bad_args = "No unit or target trait specified",
    trait_err_call_failed = "Call failed: %s",
    trait_err_server_rejected = "Server rejected (maybe not enough currency): %s",
    trait_hook_intercepted = "Intercepted PreviewAutoRollUnitTrait (blocked, not sent to server)",
    trait_hook_bad_args = "Intercepted call has unexpected arguments, skipped",
    trait_none = "None",
    trait_refresh_claimed = "Daily reward: Claimed",
    trait_refresh_unclaimed = "Daily reward: Not claimed",
    trait_claim_ok = "Daily trait reward claimed",
    trait_claim_fail = "Claim failed: %s",
    trait_wait_api = "Waiting for API...",
    trait_wait_data = "Loading data...",
    trait_data_unavailable = "Player data unavailable (not loaded, or executor unsupported)",
		-- Event tab
		tab_event = "Event",
		tab_log = "Log",
		event_flower_section = "Auto Flower",
		event_flower_toggle = "Auto Flower (walk & harvest all)",
		event_flower_started = "Auto Flower started",
		event_flower_stopped = "Auto Flower stopped",
		event_collect_section = "Auto Collect",
		event_collect_toggle = "Auto Collect (Lucky Block / Egg / Diamond...)",
		event_collect_started = "Auto Collect started",
		event_collect_stopped = "Auto Collect stopped",
		event_load_failed = "%s load failed: %s",
		event_run_error = "%s run error: %s",
		event_gift_section = "Christmas Gift Hunt (53 Hidden Gifts)",
		event_gift_progress = "Progress: Total %d / %d | Lobby %d / %d",
		event_gift_status_idle = "Status: Idle",
		event_gift_status_moving = "Status: Moving to %s (%.0f studs)",
		event_gift_status_wait = "Status: Arrived at %s, collecting...",
		event_gift_status_done = "Status: All reachable lobby gifts collected",
		event_gift_status_stopped = "Status: Stopped",
		event_gift_auto_toggle = "Auto Move & Collect Lobby Gifts (MoveAPI)",
		event_gift_stop_btn = "Stop Move",
		event_gift_refresh_btn = "Refresh",
		event_gift_filter_lobby = "Only uncollected lobby gifts",
		event_gift_select_label = "Select Gift",
		event_gift_select_ph = "Click to select a gift...",
		event_gift_move_btn = "Move to Selected Gift (MoveAPI)",
		event_gift_no_config = "GiftHunt config unavailable (requires v1.83.0+)",
		event_gift_no_moveapi = "MoveAPI not ready",
		event_gift_no_char = "Character / HumanoidRootPart not found",
		event_gift_please_select = "Please select a gift first",
		event_gift_not_lobby = "'%s' is in %s, not in Lobby",
		event_gift_menu_hint = "'%s' is hidden in UI menu (%s); open that menu to click it",
		event_gift_snowball_hint = "'%s' spawns where a snowball lands; throw a snowball first",
		event_gift_no_pos = "Cannot resolve position for '%s'",
		event_gift_collected_ok = "Collected: %s",
		event_gift_arrived = "Arrived at: %s",
		event_gift_timeout = "Move timeout, skipped: %s",
		event_gift_none_left = "All reachable lobby gifts are already collected",
		event_gift_tag_done = "Done",
		event_gift_tag_todo = "Todo",
		event_gift_map_lobby = "Lobby",
		event_gift_map_menu = "Menu",
		event_gift_empty_list = "(No matching gifts)",
		event_gift_esp_toggle = "Show Gift ESP (Highlight Boxes)",
		event_gift_esp_on = "Christmas Gift ESP enabled",
		event_gift_esp_off = "Christmas Gift ESP disabled"
	}
}

local Scripttable = {
	GUI = {
		Modules = {
			Tab_main = {},
			Tab_summon = {},
			Tab_trait = {},
			Tab_Localscript = {},
			Tab_settings = {},
			Tab_event = {}
		}
	},
}
local Mainfunction = {}

local L = i18n[currentLang]
local fontSize = currentLang == "en" and 14 or 16
local UserInputService = game:GetService("UserInputService")
local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
-- === GUI ==== --
local ReGui = loadstring(game:HttpGet("https://gist.githubusercontent.com/Tseting-nil/169b7303e1418cb301bad5ab427e9351/raw/93e90190f628387b545eef62b49e4ce146d1dad8/GUI:ReGui"))()
local TabsWindow = ReGui:TabsWindow({
	Title = L.title,
	Visible = true,
	Size = UDim2.fromOffset(450, 300)
})

local Tabs = {}

for _, Name in ipairs({
	L.tab_main,
	L.tab_summon,
	L.tab_localscript,
	L.tab_settings,
  L.tab_trait,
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

local Tab_summon = Tabs[2]:ScrollingCanvas({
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

local Tab_trait = Tabs[5]:ScrollingCanvas({
	Fill = true,
	UiPadding = UDim.new(0, 0)
})

local Tab_event = Tabs[6]:ScrollingCanvas({
	Fill = true,
	UiPadding = UDim.new(0, 0)
})

-- ===== 日誌分頁：腳本所有 print / warn 的輸出出口（不寫入 Roblox console，避免被遊戲偵測特殊字元後踢出）=====
do
	local LogConsole = Tabs[7]:Console({
		ReadOnly   = true,
		AutoScroll = true,
		RichText   = true,
		MaxLines   = 300,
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
	getgenv().GTD_LogSink = appendLogLine
end

-- 獲取密鑰系統資訊 { saved_at: number, script_language: string, key: string, expires_at: number, language: string }
Mainfunction.GetkeyInfo = function()
	local API_VAR_PATH = "Tsetingnil_script/keysystem.json"
	local keyInfo = {}
	pcall(function()
		if isfile and isfile(API_VAR_PATH) and readfile then
			local raw = readfile(API_VAR_PATH)
			if raw and raw ~= "" then
				local ok, data = pcall(game:GetService("HttpService").JSONDecode, game:GetService("HttpService"), raw)
				if ok and type(data) == "table" then
					keyInfo = data
				end
			end
		end
	end)
	return keyInfo
end

-- === Tab_main === --
Tab_main:Separator({
	Text = L.key_info_section
})
Scripttable.GUI.Modules.Tab_main._keyinfo = Tab_main:Label({
	TextSize = fontSize,
	Text = L.key_time_init
})
if Mainfunction.GetkeyInfo then
	local keyInfo = Mainfunction.GetkeyInfo()
	if keyInfo and keyInfo.expires_at then
		local expires = tonumber(keyInfo.expires_at)
		if expires and expires > 9999999999 then
			expires = expires / 1000
		end
		local remainingTime = expires - os.time()
		if remainingTime < 86400 then
			Tab_main:Button({
				Text = L.key_update_btn,
				Callback = function()
					getgenv().AutoVerify = false
					if remainingTime < 86400 then
						loadstring(game:HttpGet("https://raw.githubusercontent.com/Tseting-nil/Garden-Tower-Defense-script/refs/heads/main/%E5%AF%86%E9%91%B0%E7%B3%BB%E7%B5%B1.lua"))()
					else
						Msg:Warning(L.key_no_update_needed)
						print(L.key_no_update_needed)
					end
					getgenv().AutoVerify = true
				end
			})
		end
	end
end


Tab_main:Separator({
	Text = L.script_info_section
})
Scripttable.GUI.Modules.Tab_main._ISAPIload = Tab_main:Label({
	TextSize = fontSize,
	Text = L.gtd_env_not_loaded
})

Tab_main:Separator({
	Text = L.equipped_towers_section
})

-- === 當前裝配塔：預繪 7 個空欄位（最大裝配容量），用 2 欄表格對齊；左 Label 右 解除裝配 按鈕 === --
local EQUIP_SLOT_COUNT = 7
Scripttable.GUI.Modules.Tab_main._equipSlots = {}
local EquipTable = Tab_main:Table({
	MaxColumns = 2,
	RowBackground = true
})
for i = 1, EQUIP_SLOT_COUNT do
	local Row = EquipTable:NextRow()

	-- 第 1 欄：塔名稱（不加 UIFlexItem → 自動填滿剩餘寬度）
	local nameCol = Row:NextColumn()
	local label = nameCol:Label({
		TextSize = fontSize,
		Text = string.format("%d. %s", i, L.empty_slot)
	})

	-- 第 2 欄：解除裝配按鈕（固定 80px 寬，使各列按鈕對齊）
	local btnCol = Row:NextColumn()
	local btnFrame = btnCol.RawObject
	if btnFrame then
		local flex = Instance.new("UIFlexItem")
		flex.FlexMode = Enum.UIFlexMode.None
		flex.Parent = btnFrame
		btnFrame.Size = UDim2.new(0, 80, 1, 0)
	end
	local button = btnCol:Button({
		Text = L.unequip_btn,
		Disabled = true,
		Callback = function()
			local slot = Scripttable.GUI.Modules.Tab_main._equipSlots[i]
			if not (slot and slot.Unique) then
				return
			end
			local GTD = getgenv().GTD
			if not (GTD and GTD.SetEquipped) then
				Msg:Warning(L.gtd_not_loaded_unequip)
				return
			end
			local towerName = slot.Name or slot.Unique
			slot.Button:SetDisabled(true)
			local ok = GTD.SetEquipped(slot.Unique, false)
			if ok then
				Msg:Success(L.unequip_success .. tostring(towerName))
			else
				Msg:Warning(L.unequip_fail .. tostring(towerName))
			end
			pcall(Mainfunction.RefreshEquippedTowers)
		end
	})
	-- 預設為空位 → 隱藏解除按鈕（有裝塔時由 RefreshEquippedTowers 顯示）
	button.Visible = false
	Scripttable.GUI.Modules.Tab_main._equipSlots[i] = {
		Row = Row,
		Label = label,
		Button = button,
		Unique = nil,
		Name = nil
	}
end

-- 解除全部（紅色）+ 刷新：同一橫排
local equipBtnRow = Tab_main:Row()
Scripttable.GUI.Modules.Tab_main._unequipAllBtn = equipBtnRow:Button({
	Text = L.unequip_all_btn,
	BackgroundColor3 = Color3.fromRGB(200, 55, 55),
	Callback = function()
		local GTD = getgenv().GTD
		if not (GTD and GTD.UnequipAll) then
			Msg:Warning(L.gtd_not_loaded_unequip_all)
			return
		end
		task.spawn(function()
			local ok, count = GTD.UnequipAll()
			if ok then
				Msg:Success(string.format(L.unequip_all_success, count))
			else
				Msg:Warning(string.format(L.unequip_all_incomplete, count))
			end
			pcall(Mainfunction.RefreshEquippedTowers)
		end)
	end
})
equipBtnRow:Button({
	Text = L.refresh_btn,
	Callback = function()
		pcall(Mainfunction.RefreshEquippedTowers)
		Msg:Success(L.refresh_equipped_success)
	end
})

-- 依 GTD.GetEquipped() 更新 7 個欄位（有塔顯示名稱+啟用按鈕，空位顯示「空」+禁用按鈕）
Mainfunction.RefreshEquippedTowers = function()
	local slots = Scripttable.GUI.Modules.Tab_main._equipSlots
	if not slots then
		return
	end
	local equipped = {}
	local GTD = getgenv().GTD
	if GTD and GTD.GetEquipped then
		local ok, res = pcall(GTD.GetEquipped)
		if ok and type(res) == "table" then
			equipped = res
		end
	end

	-- 取每座塔的放置金錢，依金錢由小到大排序（無金錢者排最後）
	for _, e in ipairs(equipped) do
		local cost
		if GTD and GTD.GetUnitCost and e.ID then
			local ok, c = pcall(GTD.GetUnitCost, e.ID)
			if ok then
				cost = c
			end
		end
		e.Cost = cost
	end
	table.sort(equipped, function(a, b)
		local ca, cb = a.Cost, b.Cost
		if ca == cb then
			return (a.UniqueOrder or 0) < (b.UniqueOrder or 0)
		end
		if ca == nil then
			return false
		end
		if cb == nil then
			return true
		end
		return ca < cb
	end)

	for i = 1, EQUIP_SLOT_COUNT do
		local slot = slots[i]
		local e = equipped[i]
		if e then
			slot.Unique = e.Unique
			slot.Name = e.Name or e.Unique
			slot.Label.Text = string.format("%d. %s", i, slot.Name)
			slot.Button.Visible = true
			slot.Button:SetDisabled(false)
		else
			slot.Unique = nil
			slot.Name = nil
			slot.Label.Text = string.format("%d. %s", i, L.empty_slot)
			slot.Button:SetDisabled(true)
			slot.Button.Visible = false
		end
	end
end

-- === 初始化 === --
local gtdLoadingStarted = false
local gtdLoadingTime = 0

Mainfunction.RefreshkeyInfo = function()
	local keyInfo = Mainfunction.GetkeyInfo()
	if keyInfo and keyInfo.expires_at then
		local expires = tonumber(keyInfo.expires_at)
		if expires and expires > 9999999999 then
			expires = expires / 1000
		end
		local remainingTime = expires - os.time()

		if remainingTime > 0 then
			local days = math.floor(remainingTime / 86400)
			local hours = math.floor((remainingTime % 86400) / 3600)
			local mins = math.floor((remainingTime % 3600) / 60)
			local secs = math.floor(remainingTime % 60)
			
			local timeStr = string.format(L.key_time_format, days, hours, mins, secs)
			Scripttable.GUI.Modules.Tab_main._keyinfo.Text = (L.key_time_label .. timeStr)
		else
			Scripttable.GUI.Modules.Tab_main._keyinfo.Text = (L.key_expired)
		end
	else
		Scripttable.GUI.Modules.Tab_main._keyinfo.Text = (L.key_fetch_error)
	end

	-- 檢測 GTD 環境加載狀態（修正原本每秒重複 HttpGet 載入塔效果翻譯的問題）
	if getgenv().GTDAPI and getgenv().GTDAPI.__loaded then
		Scripttable.GUI.Modules.Tab_main._ISAPIload.Text = L.gtd_env_loaded
		if not getgenv().__GTD_TowerTransLoaded then
			getgenv().__GTD_TowerTransLoaded = true
			task.spawn(function()
				pcall(function()
					loadstring(game:HttpGet("https://raw.githubusercontent.com/Tseting-nil/Garden-Tower-Defense-script/refs/heads/main/Pages/%E5%A1%94%E6%95%88%E6%9E%9C%E7%BF%BB%E8%AD%AF.lua"))()
				end)
			end)
		end
	else
		if not gtdLoadingStarted then
			gtdLoadingStarted = true
			gtdLoadingTime = os.time()
			Scripttable.GUI.Modules.Tab_main._ISAPIload.Text = L.gtd_env_loading
			task.spawn(function()
				pcall(function()
					loadstring(game:HttpGet("https://raw.githubusercontent.com/Tseting-nil/Garden-Tower-Defense-script/refs/heads/main/%E5%AF%86%E9%91%B0%E7%B3%BB%E7%B5%B1.lua"))()
					if not getgenv().__GTD_TowerTransLoaded then
						getgenv().__GTD_TowerTransLoaded = true
						loadstring(game:HttpGet("https://raw.githubusercontent.com/Tseting-nil/Garden-Tower-Defense-script/refs/heads/main/Pages/%E5%A1%94%E6%95%88%E6%9E%9C%E7%BF%BB%E8%AD%AF.lua"))()
					end
				end)
			end)
		end

		if os.time() - gtdLoadingTime > 5 then
			Scripttable.GUI.Modules.Tab_main._ISAPIload.Text = L.gtd_env_keysystem
		else
			Scripttable.GUI.Modules.Tab_main._ISAPIload.Text = L.gtd_env_loading
		end
	end
end

-- 每秒更新密鑰與環境資訊
task.spawn(function()
	while true do
		pcall(Mainfunction.RefreshkeyInfo)
		pcall(Mainfunction.RefreshEquippedTowers)
		task.wait(1)
	end
end)

-- === Tab_summon（抽取）=== --
do
	local Summon = {
		selectedBox = nil, -- 當前選的箱 id
		qty = 1,           -- 1 或 10
		drawing = false,   -- 是否正在連抽
		bannedSet = {}     -- 當前箱已封鎖塔 set
	}
	Scripttable.GUI.Modules.Tab_summon._state = Summon

	Tab_summon:Separator({ Text = L.summon_box_select })

	-- 前向宣告（Combo 的 Callback 需要）
	local onSelectBox

	-- 下拉選單（箱清單；用 GetItems 動態取，避免 GTD 尚未載入）
	Tab_summon:Combo({
		Label = L.summon_choose_box,
		Placeholder = L.summon_click_select,
		GetItems = function()
			local items = {}
			Summon._nameToId = {}
			Summon._boxInfoById = {}
			local GTD = getgenv().GTD
			if GTD and GTD.GetBoxList then
				local ok, list = pcall(GTD.GetBoxList)
				if ok and type(list) == "table" then
					for _, b in ipairs(list) do
						local disp = b.Name or b.ID
						items[# items + 1] = disp
						Summon._nameToId[disp] = b.ID
						Summon._boxInfoById[b.ID] = b
					end
				end
			end
			if # items == 0 then
				items[1] = L.gtd_not_loaded_parentheses
			end
			return items
		end,
		Callback = function(_, name)
			local boxId = Summon._nameToId and Summon._nameToId[name]
			if boxId and onSelectBox then
				onSelectBox(boxId, Summon._boxInfoById[boxId])
			end
		end
	})

	-- 箱資訊（名稱 + 貨幣 + x1/x10 價格）
	local boxInfoLabel = Tab_summon:Label({ TextSize = fontSize, Text = L.summon_please_select })

	-- 可抽取塔表格（4 欄：箱子物品 | 是否擁有 | 機率 | 自動刪除）
	Tab_summon:Separator({ Text = L.summon_available_units })
	local itemTable = Tab_summon:Table({ MaxColumns = 4, RowBackground = true })
	Summon._itemTable = itemTable

	-- 欄寬控制：固定某欄寬度（退出 flex 平均分配）；不套用 fixCol 的欄會自動填滿剩餘。
	-- 調這三個數字即可微調：擁有/機率/自動刪除 欄寬(px)；箱子物品=填滿（最寬）。
	local W_OWN, W_CHANCE, W_BAN = 42, 72, 70
	local function fixCol(col, widthPx)
		local frame = col.RawObject
		if frame then
			local flex = Instance.new("UIFlexItem")
			flex.FlexMode = Enum.UIFlexMode.None
			flex.Parent = frame
			frame.Size = UDim2.new(0, widthPx, 1, 0)
		end
		return col
	end

	-- 重建掉落塔表
	local function rebuildItems(boxId)
		itemTable:ClearRows()
		Summon.bannedSet = {}

		-- 標題列（箱子物品欄填滿、其餘固定窄寬）
		local hdr = itemTable:NextRow()
		hdr:NextColumn():Label({ TextSize = fontSize, Bold = true, Text = L.summon_box_items })
		fixCol(hdr:NextColumn(), W_OWN):Label({ TextSize = fontSize, Bold = true, Text = L.summon_owned })
		fixCol(hdr:NextColumn(), W_CHANCE):Label({ TextSize = fontSize, Bold = true, Text = L.summon_chance })
		fixCol(hdr:NextColumn(), W_BAN):Label({ TextSize = fontSize, Bold = true, Text = L.summon_auto_delete })

		local GTD = getgenv().GTD
		if not (GTD and GTD.GetBoxItems) then
			return
		end
		-- 已封鎖塔（初始狀態）
		if GTD.GetBannedUnits then
			local ok, banned = pcall(GTD.GetBannedUnits, boxId)
			if ok and type(banned) == "table" then
				for _, u in ipairs(banned) do
					Summon.bannedSet[u] = true
				end
			end
		end
		-- 持有的 unit_id（一次掃，給「是否擁有」查詢）
		local owned = {}
		if GTD.GetOwnedUnitIDs then
			local ok, set = pcall(GTD.GetOwnedUnitIDs)
			if ok and type(set) == "table" then
				owned = set
			end
		end
		local ok, items = pcall(GTD.GetBoxItems, boxId)
		if not (ok and type(items) == "table") then
			return
		end
		for _, it in ipairs(items) do
			local unitId = it.ID
			local row = itemTable:NextRow()
			-- 第 1 欄：物品名稱（填滿，最寬）
			row:NextColumn():Label({ TextSize = fontSize, Text = it.Name or unitId })
			-- 第 2 欄：是否擁有（✓ = 已持有；窄欄）
			fixCol(row:NextColumn(), W_OWN):Label({ TextSize = fontSize, Text = owned[unitId] and "✓" or "" })
			-- 第 3 欄：機率（窄欄）
			fixCol(row:NextColumn(), W_CHANCE):Label({ TextSize = fontSize, Text = tostring(it.Chance) .. "%" })
			-- 第 4 欄：自動刪除（Radiobox 不顯示標籤，開=封鎖該塔抽不到；窄欄）
			local rbLockRow = false
			fixCol(row:NextColumn(), W_BAN):Radiobox({
				Label = "",
				Value = Summon.bannedSet[unitId] == true,
				Callback = function(self, v)
					if rbLockRow then
						return
					end
					local g = getgenv().GTD
					if not (g and g.SetUnitBanned) or not g.SetUnitBanned(boxId, unitId, v) then
						Msg:Warning(g and L.summon_lock_failed or L.gtd_not_loaded)
						rbLockRow = true
						self:SetValue(not v) -- 還原
						rbLockRow = false
						return
					end
					Summon.bannedSet[unitId] = v or nil
				end
			})
		end
	end

	-- 選箱
	onSelectBox = function(boxId, info)
		Summon.selectedBox = boxId
		-- 切箱時停止連抽
		Summon.drawing = false
		if Summon._startToggle then
			Summon._startToggle:SetValue(false)
		end
		if info then
			boxInfoLabel.Text = string.format(L.summon_box_info_format,
				info.Name or boxId, tostring(info.Currency), tostring(info.Price), tostring(info.Price10))
		else
			boxInfoLabel.Text = tostring(boxId)
		end
		rebuildItems(boxId)
	end

	-- === 抽取設定 === --
	Tab_summon:Separator({ Text = L.summon_settings })

	-- x1 / x10 單選（MaxColumns=2，必須保持一個開啟）
	local qtyRow = Tab_summon:Table({ MaxColumns = 2 }):NextRow()
	local rbX1, rbX10
	local rbLock = false
	local function selectQty(q)
		if rbLock then
			return
		end
		rbLock = true
		Summon.qty = q
		if rbX1 then rbX1:SetValue(q == 1) end
		if rbX10 then rbX10:SetValue(q == 10) end
		rbLock = false
	end
	rbX1 = qtyRow:NextColumn():Radiobox({
		Label = L.summon_qty_x1,
		Value = true,
		Callback = function(self, v)
			if rbLock then return end
			if v then selectQty(1) else self:SetValue(true) end -- 不允許關掉自己
		end
	})
	rbX10 = qtyRow:NextColumn():Radiobox({
		Label = L.summon_qty_x10,
		Value = false,
		Callback = function(self, v)
			if rbLock then return end
			if v then selectQty(10) else self:SetValue(true) end
		end
	})

	-- 開始抽取（每 0.3 秒一抽，失敗自動停）
	Summon._startToggle = Tab_summon:Checkbox({
		Label = L.summon_start_checkbox,
		Value = false,
		Callback = function(self, v)
			if v and not Summon.selectedBox then
				Msg:Warning(L.summon_please_select)
				self:SetValue(false)
				return
			end
			Summon.drawing = v
			if v then
				task.spawn(function()
					while Summon.drawing do
						local box = Summon.selectedBox
						if not box then break end
						local GTD = getgenv().GTD
						if not (GTD and GTD.BuyBox) then
							Msg:Warning(L.gtd_not_loaded)
							Summon.drawing = false
							break
						end
						local okBuy = GTD.BuyBox(box, Summon.qty)
						if not okBuy then
							Summon.drawing = false
							Msg:Warning(L.summon_stop_failed)
							break
						end
						task.wait(0.3)
					end
					Summon.drawing = false
					if Summon._startToggle then
						Summon._startToggle:SetValue(false)
					end
				end)
			end
		end
	})
end


-- === Tab_Localscript（本地腳本，從遊戲內介面複製）=== --
-- Tab_Localscript
local Localscript = {
	path = "Tsetingnil_script/GTD/Script",
	ScriptListTable = nil,
	Excluded = {"_Venus", "_Saturn", "_Mars"},
}

-- 執行按鈕 0.2 秒攔截：所有列的「執行」共用同一個時間戳，連點/雙擊觸發只算一次，避免腳本重複執行
local RUN_DEBOUNCE_SEC = 0.2
local lastRunClock = 0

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
		actionsFrame.Size = UDim2.new(0, 150, 1, 0)

		local ActionRow = ActionsCol:Row({ Expanded = true })

		-- 執行（Run）：讀檔 → loadstring → 背景執行
		ActionRow:SmallButton({
			Text = L.localscript_run,
			Callback = function()
				local now = os.clock()
				if now - lastRunClock < RUN_DEBOUNCE_SEC then
					return
				end
				lastRunClock = now
				local okR, raw = pcall(readfile, script.path)
				if not okR or not raw then
					Msg:Warning(L.localscript_error .. ": " .. script.name)
					return
				end
				local fn, lerr = loadstring(raw)
				if not fn then
					Msg:Warning(L.localscript_error .. ": " .. tostring(lerr))
					return
				end
				task.spawn(function()
					local okE, eerr = pcall(fn)
					if okE then
						Msg:Success(L.localscript_done .. ": " .. script.name)
					else
						Msg:Warning(L.localscript_error .. ": " .. tostring(eerr))
					end
				end)
			end,
		})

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
						local row1 = L.info_map .. ": " .. map .. " | " .. L.info_difficulty .. ": " .. diff
						if timeStr then row1 = row1 .. " | " .. L.info_time .. ": " .. timeStr end
						out[#out + 1] = row1
					end
					if mod and mod ~= "" then
						out[#out + 1] = "<font color='#FFB347'>" .. L.info_modifier .. ":</font>"
						for part in (mod .. ","):gmatch("([^,]+),") do
							local trimmed = part:match("^%s*(.-)%s*$")
							if trimmed ~= "" then
								out[#out + 1] = "  " .. trimmed
							end
						end
					end
					if #towers > 0 then
						out[#out + 1] = "<font color='#5BC8F5'>" .. L.info_towers_used .. ":</font>"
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
				local row1 = L.info_map .. ": " .. map .. " | " .. L.info_difficulty .. ": " .. diff
				if timeStr then row1 = row1 .. " | " .. L.info_time .. ": " .. timeStr end
				out[#out + 1] = row1
			end
			if mod and mod ~= "" then
				out[#out + 1] = "<font color='#FFB347'>" .. L.info_modifier .. ":</font>"
				for part in (mod .. ","):gmatch("([^,]+),") do
					local trimmed = part:match("^%s*(.-)%s*$")
					if trimmed ~= "" then out[#out + 1] = "  " .. trimmed end
				end
			end
			if #towers > 0 then
				out[#out + 1] = "<font color='#5BC8F5'>" .. L.info_towers_used .. ":</font>"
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

-- === Tab_settings：反巨集輪換設定（與遊戲內共用設定檔）===
-- 設定檔以「玩家 UserId」為外層 key：UserId 不隨場景變，同帳號大廳/關卡共用同一份，
-- 故大廳編輯即關卡內輪換生效；不同帳號各自獨立（多帳號）。
do
	local ROTATION_KEY = tostring(game:GetService("Players").LocalPlayer.UserId)

	local Rotation = {
		configPath = "Tsetingnil_script/GTD/Config/Rotation_Config.json",
		scriptDir  = "Tsetingnil_script/GTD/Script",
		pool       = {},
		interval   = 30,
		lastPicked = nil,
	}

	local function ensureFolder()
		pcall(function()
			if not isfolder or not makefolder then return end
			if not isfolder("Tsetingnil_script") then makefolder("Tsetingnil_script") end
			if not isfolder("Tsetingnil_script/GTD") then makefolder("Tsetingnil_script/GTD") end
			if not isfolder("Tsetingnil_script/GTD/Config") then makefolder("Tsetingnil_script/GTD/Config") end
		end)
	end

	local function load()
		local ok, data = pcall(function()
			if not (isfile and isfile(Rotation.configPath) and readfile) then return nil end
			return HttpService:JSONDecode(readfile(Rotation.configPath))
		end)
		if ok and type(data) == "table" then
			local entry = data[ROTATION_KEY]
			if type(entry) == "table" then
				Rotation.pool       = type(entry.pool) == "table" and entry.pool or {}
				Rotation.interval   = tonumber(entry.interval) or 30
				Rotation.lastPicked = entry.lastPicked
			end
		end
		if Rotation.interval < 1 then Rotation.interval = 1 end
	end

	local function save()
		pcall(function()
			if not writefile then return end
			ensureFolder()
			-- 讀回現有檔，保留其他 PlaceId 區段；lastPicked 用磁碟最新值（避免覆蓋遊戲內輪換進度）
			local all = {}
			local prevLast = Rotation.lastPicked
			local ok, existing = pcall(function()
				if isfile and isfile(Rotation.configPath) and readfile then
					return HttpService:JSONDecode(readfile(Rotation.configPath))
				end
			end)
			if ok and type(existing) == "table" then
				all = existing
				local e = existing[ROTATION_KEY]
				if type(e) == "table" and e.lastPicked ~= nil then
					prevLast = e.lastPicked
				end
			end
			all[ROTATION_KEY] = {
				pool       = Rotation.pool,
				interval   = Rotation.interval,
				lastPicked = prevLast,
			}
			writefile(Rotation.configPath, HttpService:JSONEncode(all))
		end)
	end

	local function listScripts()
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

	-- 清掉輪換池中「Script 資料夾已不存在」的檔名（腳本被刪/改名後殘留，勾選清單看不到、取消不了，
	-- 卻仍計入 #pool → 只選 1 項顯示 2 支、一項都不選還剩 1 支）。列表取不到時不動池，避免誤清。
	local function prunePool()
		local names = listScripts()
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

	local function inPool(name)
		for _, n in ipairs(Rotation.pool) do
			if n == name then return true end
		end
		return false
	end
	local function setInPool(name, on)
		if on then
			if not inPool(name) then Rotation.pool[#Rotation.pool + 1] = name end
		else
			for i = #Rotation.pool, 1, -1 do
				if Rotation.pool[i] == name then table.remove(Rotation.pool, i) end
			end
		end
	end

	load()
	prunePool()

	Tab_settings:Separator({ Text = L.rotation_pool_header })

	Tab_settings:InputInt({
		Value = Rotation.interval,
		Label = L.rotation_interval_label,
		Increment = 1,
		Minimum = 1,
		Maximum = 999,
		Callback = function(_, v)
			Rotation.interval = math.max(1, math.floor(tonumber(v) or 30))
		end,
	})

	local rotTable = Tab_settings:Table()
	local function buildRotList()
		rotTable:ClearRows()
		local names = listScripts()
		if #names == 0 then
			rotTable:NextRow():Column():Label({ Text = L.rotation_no_scripts })
			return
		end
		for _, name in ipairs(names) do
			rotTable:NextRow():Column():Checkbox({
				Value = inPool(name),
				Label = name,
				Callback = function(_, on)
					setInPool(name, on)
				end,
			})
		end
	end
	buildRotList()

	local rotBtnRow = Tab_settings:Row()
	rotBtnRow:Button({
		Text = L.rotation_refresh_btn,
		Callback = function()
			buildRotList()
		end,
	})
	rotBtnRow:Button({
		Text = L.rotation_save_btn,
		Callback = function()
			prunePool()
			save()
			if Msg and Msg.Success then
				Msg:Success(string.format(L.rotation_saved_msg, #Rotation.pool, Rotation.interval))
			end
		end,
	})
end
-- === Tab_trait（附魔）
do
	local TraitGUI = Scripttable.GUI.Modules.Tab_trait

	Tab_trait:Separator({ Text = L.trait_header })

	-- 附魔代幣（目前持有）
	TraitGUI.currency = Tab_trait:Label({
		Text = L.trait_wait_api,
		TextSize = 16,
	})

	-- 今日免費領取進度（每日上限只計免費領取，商店買的不算）
	TraitGUI.Daily = Tab_trait:Label({
		Text = L.trait_wait_api,
		TextSize = 16,
	})

	-- 下次重置倒數
	TraitGUI.Reset = Tab_trait:Label({
		Text = "",
		TextSize = 16,
	})

	-- 領取每日獎勵（手動與自動共用；claiming 防止同時送出兩次）
	local claiming = false
	local function claimDaily(quietOnFail)
		local api = getgenv().GTDAPI
		if not (api and api.__loaded and api.ClaimFertilizerDaily) then
			if not quietOnFail then Msg:Warning(L.trait_wait_api) end
			return
		end
		if claiming then return end
		claiming = true
		task.spawn(function()
			local okCall, ok, msg = pcall(api.ClaimFertilizerDaily)
			claiming = false
			if okCall and ok then
				Msg:Success(L.trait_claim_ok .. (msg and (": " .. tostring(msg)) or ""))
			elseif not quietOnFail then
				Msg:Warning(string.format(L.trait_claim_fail, tostring(okCall and msg or ok)))
			end
			pcall(Mainfunction.RefreshTraitInfo)
		end)
	end

	-- 操作：自動領取開關 + 刷新狀態
	Tab_trait:Separator({ Text = L.trait_op })
	local opRow = Tab_trait:Row()
	-- 自動領取開關：本地儲存（以 UserId 分帳號，多帳號各自獨立），重載介面後自動還原
	local TRAIT_CFG_PATH = "Tsetingnil_script/GTD/Config/Trait_Config.json"
	local TRAIT_CFG_KEY = tostring(game:GetService("Players").LocalPlayer.UserId)

	local function readTraitCfg()
		local ok, data = pcall(function()
			if isfile and isfile(TRAIT_CFG_PATH) and readfile then
				return HttpService:JSONDecode(readfile(TRAIT_CFG_PATH))
			end
		end)
		return (ok and type(data) == "table") and data or {}
	end

	local function saveAutoClaim(on)
		pcall(function()
			if not writefile then return end
			if makefolder and isfolder then
				if not isfolder("Tsetingnil_script") then makefolder("Tsetingnil_script") end
				if not isfolder("Tsetingnil_script/GTD") then makefolder("Tsetingnil_script/GTD") end
				if not isfolder("Tsetingnil_script/GTD/Config") then makefolder("Tsetingnil_script/GTD/Config") end
			end
			local all = readTraitCfg() -- 讀回整檔，保留其他帳號的設定
			local entry = type(all[TRAIT_CFG_KEY]) == "table" and all[TRAIT_CFG_KEY] or {}
			entry.autoClaim = on == true
			all[TRAIT_CFG_KEY] = entry
			writefile(TRAIT_CFG_PATH, HttpService:JSONEncode(all))
		end)
	end

	local savedEntry = readTraitCfg()[TRAIT_CFG_KEY]
	TraitGUI.autoClaim = type(savedEntry) == "table" and savedEntry.autoClaim == true
	TraitGUI.AutoClaimBox = opRow:Checkbox({
		Value = TraitGUI.autoClaim,
		Label = L.trait_auto_claim,
		Callback = function(_, on)
			TraitGUI.autoClaim = on == true
			saveAutoClaim(TraitGUI.autoClaim)
		end,
	})
	-- 每日獎勵領取狀態：純文字（每秒自動更新），不是按鈕
	TraitGUI.RefreshBtn = opRow:Label({
		Text = L.trait_refresh,
		TextSize = 16,
	})

	-- UI：直接切換遊戲內附魔介面的 Visible（免費刷新 TraitRoll / 付費附魔 InstantTraitRoll）
	Tab_trait:Separator({ Text = L.trait_ui })
	local uiRow = Tab_trait:Row()
	-- 遊戲自己的選單管理器：GUI.Sections[名稱] 有 Open/Close/IsOpen/Toggle。
	-- 只切 Frame.Visible 不會跑該選單的 OnOpen（那裡才會載入玩家單位清單/重置 PickUnit/Roll 面板），
	-- 所以付費附魔 UI 打開是空的。改走 Sections.Open()，會一併關閉其他中間選單並載入資料。
	-- 管理器表只存在記憶體（沒有 ModuleScript 路徑可取），用 getgc 掃一次後快取。
	local gameGuiMgr = nil
	local function findGameGuiMgr()
		if gameGuiMgr then return gameGuiMgr end
		local ok = pcall(function()
			for _, v in ipairs(getgc(true)) do
				if type(v) == "table" then
					local s = rawget(v, "Sections")
					if type(s) == "table" and rawget(s, "InstantTraitRoll") ~= nil and rawget(s, "TraitRoll") ~= nil then
						gameGuiMgr = v
						return
					end
				end
			end
		end)
		return ok and gameGuiMgr or nil
	end

	local function toggleGameUI(name)
		task.spawn(function()
			local mgr = findGameGuiMgr()
			local section = mgr and mgr.Sections[name]
			if section and type(section.Open) == "function" then
				local isOpen = false
				pcall(function() isOpen = section.IsOpen() end)
				local okCall = pcall(isOpen and section.Close or section.Open)
				if okCall then return end
			end
			-- 退路：找不到管理器時直接切 Visible（內容可能是空的）
			local ok, gui = pcall(function()
				return game:GetService("Players").LocalPlayer.PlayerGui.GameGui.Screen.Middle:FindFirstChild(name)
			end)
			if not (ok and gui) then
				Msg:Warning(string.format(L.trait_ui_missing, name))
				return
			end
			gui.Visible = not gui.Visible
		end)
	end
	TraitGUI.FreeUIBtn = uiRow:Button({
		Text = L.trait_ui_free,
		Callback = function() toggleGameUI("TraitRoll") end,
	})
	TraitGUI.PaidUIBtn = uiRow:Button({
		Text = L.trait_ui_paid,
		Callback = function() toggleGameUI("InstantTraitRoll") end,
	})

	local function fmtDuration(sec)
		sec = math.max(0, math.floor(sec))
		return string.format("%02d:%02d:%02d", math.floor(sec / 3600), math.floor((sec % 3600) / 60), sec % 60)
	end

	Mainfunction.RefreshTraitInfo = function()
		local api = getgenv().GTDAPI
		if not (api and api.__loaded and api.GetFertilizerStatus) then
			TraitGUI.currency.Text = L.trait_wait_api
			TraitGUI.Daily.Text = L.trait_wait_api
			TraitGUI.Reset.Text = ""
			TraitGUI.RefreshBtn.Text = L.trait_refresh
			return
		end
		-- pcall：API 內部出錯時不讓整個更新迴圈停在舊文字（先前就是拋錯 → 一直卡在「等待 API 載入」）
		local okS, s = pcall(api.GetFertilizerStatus) -- 僅大廳有值；資料未載入回 nil
		if not okS then
			TraitGUI.currency.Text = L.trait_wait_data
			TraitGUI.Daily.Text = tostring(s)
			TraitGUI.Reset.Text = ""
			TraitGUI.RefreshBtn.Text = L.trait_refresh
			return
		end
		if not s then
			-- 資料不可用：剛進大廳還在載入，或執行器 require 不到遊戲正在用的資料模組（如 Solara 缺 getgc）
			TraitGUI.dataNilSince = TraitGUI.dataNilSince or os.clock()
			local waited = os.clock() - TraitGUI.dataNilSince
			local txt = waited > 20 and L.trait_data_unavailable or L.trait_wait_data
			TraitGUI.currency.Text = txt
			TraitGUI.Daily.Text = txt
			TraitGUI.Reset.Text = ""
			TraitGUI.RefreshBtn.Text = L.trait_refresh
			return
		end
		TraitGUI.dataNilSince = nil
		-- 刷新按鈕文字直接顯示今日每日獎勵是否已領取
		TraitGUI.RefreshBtn.Text = s.claimedToday and L.trait_refresh_claimed or L.trait_refresh_unclaimed
		TraitGUI.currency.Text = string.format(L.trait_currency, tostring(s.tokens))
		TraitGUI.Daily.Text = string.format(L.trait_daily, tostring(s.earned), tostring(s.cap))
		TraitGUI.Reset.Text = string.format(L.trait_daily_reset, fmtDuration(s.secondsLeft))
		-- 自動領取：可領（今日未領且未達上限）時才送出；失敗不彈通知，避免每秒洗版
		if TraitGUI.autoClaim and s.canClaim then
			claimDaily(true)
		end
	end

	task.spawn(function()
		while true do
			pcall(Mainfunction.RefreshTraitInfo)
			task.wait(1)
		end
	end)

  TraitGUI.allowReplace = false
	local replaceRow = Tab_trait:Row()
	TraitGUI.AllowReplaceBox = replaceRow:Checkbox({
		Value = false,
		Label = L.trait_allow_replace,
		Callback = function(_, on)
			TraitGUI.allowReplace = on == true
		end,
	})

	local unlockRow = Tab_trait:Row()
	TraitGUI.UnlockBox = unlockRow:Checkbox({
		Value = false,
		Label = L.trait_unlock_auto,
		Callback = function(box, on)
			if not on then return end
			local function fail(msg)
				Msg:Warning(msg)
				pcall(box.SetValue, box, false)
			end
			local api = getgenv().GTDAPI
			if not (api and api.__loaded and api.SpoofAutoRollPass and api.EnableAutoRollHook) then
				return fail(L.trait_wait_api)
			end
			local okPass, spoofOk, passCode = pcall(api.SpoofAutoRollPass)
			if not okPass then
				return fail(tostring(spoofOk))
			end
			if not spoofOk then
				return fail(L["trait_unlock_err_" .. tostring(passCode)] or tostring(passCode))
			end
			if passCode == "owned" then
				Msg:Success(L.trait_unlock_owned)
				return
			end
			local okHook, hooked, hookCode = pcall(api.EnableAutoRollHook)
			if not okHook then
				return fail(tostring(hooked))
			end
			if not hooked and hookCode ~= "owns_pass" then
				return fail(L["trait_unlock_err_" .. tostring(hookCode)] or tostring(hookCode))
			end
			Msg:Success(hookCode == "already" and L.trait_unlock_hook_already or L.trait_unlock_spoofed)
		end,
	})

	Tab_trait:Separator({ Text = L.trait_log_header })
	TraitGUI.LogConsole = Tab_trait:Console({
		ReadOnly   = true,
		AutoScroll = true,
		RichText   = true,
		MaxLines   = 300,
		Border     = true,
		Size       = UDim2.new(1, 0, 0, isMobile and 110 or 150),
	})
	local TRAIT_LOG_COLORS = {
		success = "#64dc78",
		warning = "#ffb43c",
		error = "#ff5050",
		dim = "#a0a0a0",
	}
	-- 寫一行到 Console（含時間與顏色）；Console 寫入失敗時退回 Msg
	local function traitConsoleLog(kind, text)
		local ok = pcall(function()
			local line = string.format("%s  %s", os.date("%H:%M:%S"), text)
			local color = TRAIT_LOG_COLORS[kind]
			TraitGUI.LogConsole:AppendText(color and string.format("<font color='%s'>%s</font>", color, line) or line)
		end)
		if not ok then
			Msg:Warning(text)
		end
	end

  --[[
    特性名稱表(game.Players.LocalPlayer.PlayerGui.LogicHolder.ClientLoader.GameHandler.Access:Invoke("SharedItemData"))
    local sid = game.Players.LocalPlayer.PlayerGui.LogicHolder.ClientLoader.GameHandler.Access:Invoke("SharedItemData")
    for _, v in pairs(sid.GetCategory("RollableTraits")) do print(v.ID, v.Params.Name) end
  ]]

	local TRAIT_NAMES = {
		tr_blastzone = { zh = "爆破區", en = "Blastzone" },
		tr_deadeye = { zh = "神射手", en = "Deadeye" },
		tr_evergreen = { zh = "常青", en = "Evergreen" },
		tr_fertilised = { zh = "施肥", en = "Fertilised" },
		tr_high_roller = { zh = "豪賭客", en = "High Roller" },
		tr_overbloom = { zh = "盛放", en = "Overbloom" },
		tr_propagation = { zh = "蔓延", en = "Propagation" },
	}
	for _, def in ipairs({
		{ "power", "力量", "Power" },
		{ "sight", "視野", "Sight" },
		{ "speed", "速度", "Speed" },
		{ "thrifty", "節儉", "Thrifty" },
		{ "withering", "凋零", "Withering" },
	}) do
		for lv, roman in ipairs({ "I", "II", "III" }) do
			TRAIT_NAMES["tr_" .. def[1] .. "_" .. lv] = { zh = def[2] .. " " .. roman, en = def[3] .. " " .. roman }
		end
	end
	local function traitName(id)
		local n = TRAIT_NAMES[id]
		return n and n[currentLang] or tostring(id)
	end

	local DONE_TEXT = {
		hit = { "success", function(e) return string.format(L.trait_log_hit, traitName(e.traitId), e.rolls, e.spent) end },
		stopped = { "info", function(e) return string.format(L.trait_log_stopped, e.rolls, e.spent, e.traitId and traitName(e.traitId) or L.trait_none) end },
		budget = { "warning", function(e) return string.format(L.trait_log_budget, e.rolls, e.spent, e.traitId and traitName(e.traitId) or L.trait_none) end },
		already_has = { "success", function(e) return string.format(L.trait_log_already_has, traitName(e.traitId)) end },
		has_other_trait = { "warning", function(e) return string.format(L.trait_log_has_other_trait, traitName(e.traitId)) end },
	}
	local function onTraitEvent(e)
		if e.type == "roll" then
			local fmt = e.hit and L.trait_log_roll_hit or L.trait_log_roll_miss
			traitConsoleLog(e.hit and "success" or "dim", string.format(fmt, e.n, traitName(e.traitId), e.spent))
		elseif e.type == "done" then
			local entry = DONE_TEXT[e.code]
			if entry then
				traitConsoleLog(entry[1], entry[2](e))
				return
			end
			-- 其他 code 皆為中止類錯誤：trait_err_<code>（%s = detail）
			local errFmt = L["trait_err_" .. tostring(e.code)] or tostring(e.code)
			traitConsoleLog("error", string.format(L.trait_log_abort, string.format(errFmt, tostring(e.detail or ""))))
		elseif e.type == "hook" then
			traitConsoleLog("dim", L["trait_hook_" .. tostring(e.code)] or tostring(e.code))
		end
	end
	task.spawn(function()
		while true do
			local api = getgenv().GTDAPI
			if api and api.__loaded and api.SetTraitListener then
				pcall(api.SetTraitListener, onTraitEvent)
				return
			end
			task.wait(1)
		end
	end)

	local rolling = false
	local hookBtn = nil

	local function getRollPanel()
		local ok, f = pcall(function()
			return game:GetService("Players").LocalPlayer.PlayerGui.GameGui.Screen.Middle.InstantTraitRoll
		end)
		return ok and f or nil
	end

	local function getActionsItems(f)
		local node = f
		for _, n in ipairs({ "AutoRoll", "Frame", "Inventory", "Inventory", "Frame", "Actions", "Items" }) do
			node = node and node:FindFirstChild(n)
		end
		return node
	end

	local function setHookText(label, price)
		if not hookBtn then return end
		pcall(function()
			local frame = hookBtn:FindFirstChild("Frame")
			local lbl = frame and frame:FindFirstChild("Label")
			local prc = frame and frame:FindFirstChild("Price")
			if lbl then lbl.Text = label end
			if prc then prc.Text = price end
		end)
	end

  local function readAutoRollSelection(f)
		local unit
		pcall(function()
			unit = f.Roll.Frame.Details.Button.Frame.Item:FindFirstChild("Unit")
		end)
		local invId = unit and unit:GetAttribute("InventoryId")
		local currentTrait = unit and unit:GetAttribute("RollableTraitId")
		local items = getActionsItems(f)
		local grid
		pcall(function()
			grid = items.Parent.Parent.Items.Items.ScrollingFrame
		end)
		local targets = {}
		if grid then
			for _, card in ipairs(grid:GetChildren()) do
				if card:IsA("GuiButton") and card.Name:match("^tr_") then
					local mark = card:FindFirstChild("Checkmark", true)
					if mark and mark.Visible then
						targets[#targets + 1] = card.Name
					end
				end
			end
		end
		local maxRolls
		pcall(function()
			local txt = items.Parent.Spend.Items.Rolls.Text
			maxRolls = tonumber(txt:match("(%d+)"))
		end)
		return invId, targets, maxRolls, currentTrait
	end

	local function onHookClicked()
		local api = getgenv().GTDAPI
		if not (api and api.__loaded and api.AutoRollTrait and api.StopAutoRollTrait) then
			Msg:Warning(L.trait_wait_api)
			return
		end
		if rolling then
			api.StopAutoRollTrait()
			return
		end
		local f = getRollPanel()
		if not f then return end
		local invId, targets, maxRolls, currentTrait = readAutoRollSelection(f)
		if type(invId) ~= "string" or invId == "" then
			traitConsoleLog("warning", L.trait_roll_no_unit)
			return
		end
		if #targets == 0 then
			traitConsoleLog("warning", L.trait_roll_no_target)
			return
		end
		rolling = true
		setHookText(L.trait_roll_stop, " 0")
		task.spawn(function()
			local okCall, res = pcall(api.AutoRollTrait, invId, targets, {
				maxRolls = maxRolls or 10,
				allowReplace = TraitGUI.allowReplace,
				onRoll = function(n)
					setHookText(L.trait_roll_stop, " " .. tostring(n))
				end,
			})
			rolling = false
			setHookText(L.trait_roll_start, "")
			if not okCall then
				traitConsoleLog("error", string.format(L.trait_roll_result_fail, tostring(res)))
			end
		end)
	end

	task.spawn(function()
		while true do
			pcall(function()
				local f = getRollPanel()
				local items = f and getActionsItems(f)
				local start = items and items:FindFirstChild("Start")
				if not start then return end
				if not (hookBtn and hookBtn.Parent == items) then
					hookBtn = start:Clone()
					hookBtn.Name = "GTDStart"
					hookBtn.LayoutOrder = 0
					hookBtn.Parent = items
					hookBtn.Activated:Connect(onHookClicked)
					setHookText(L.trait_roll_start, "")
				end
				hookBtn.Visible = not start.Visible
				local buy = items:FindFirstChild("BuyPass")
				if buy and hookBtn.Visible then
					buy.Visible = false
				end
			end)
			task.wait(0.5)
		end
	end)
end


-- === Tab_event（活動）=== --
do
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local LocalPlayer = Players.LocalPlayer

	local EventState = {
		autoRunning = false,
		movingSingle = false,
		stopRequested = false,
		onlyLobbyUncollected = true,
		espEnabled = false,
		espEntries = {},
		espFolder = nil,
		selectedGiftId = nil,
		labelToGift = {},
		cachedCfg = nil,
		cachedCdh = nil,
	}
	Scripttable.GUI.Modules.Tab_event._state = EventState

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
		if EventState.cachedCfg then return EventState.cachedCfg end
		local cl = ReplicatedStorage:FindFirstChild("ClientLoader")
		local sc = cl and cl:FindFirstChild("SharedConfig")
		local mod = sc and sc:FindFirstChild("GiftHunt")
		local cfg = safeRequire(mod)
		if type(cfg) == "table" and type(cfg.Gifts) == "table" then
			EventState.cachedCfg = cfg
			return cfg
		end
		return nil
	end

	local function getCollectablesTable(collectionKey)
		collectionKey = collectionKey or "gift26"
		-- 優先走 ClientDataHandler.GetValueNow("Collectables")
		if not EventState.cachedCdh then
			local cl = ReplicatedStorage:FindFirstChild("ClientLoader")
			local mods = cl and cl:FindFirstChild("Modules")
			local cdhMod = mods and mods:FindFirstChild("ClientDataHandler")
			local cdh = safeRequire(cdhMod)
			if type(cdh) == "table" and type(cdh.GetValueNow) == "function" then
				EventState.cachedCdh = cdh
			end
		end
		if EventState.cachedCdh then
			local ok, col = pcall(EventState.cachedCdh.GetValueNow, "Collectables")
			if ok and type(col) == "table" and type(col[collectionKey]) == "table" then
				return col[collectionKey]
			end
		end
		-- 退路：掃描 getgc 取得含 gift26 的表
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

	-- 與 ReplicatedStorage.Modules.Others.GiftHuntRules.pick 相同演算法，算出該 UserId 專屬點位
	local function pickPlayerSpot(gift, list)
		if type(list) ~= "table" or #list == 0 then return nil end
		local idStr = tostring(gift.Id or "")
		local h = LocalPlayer and LocalPlayer.UserId or 0
		for i = 1, #idStr do
			h = (h * 31 + string.byte(idStr, i)) % 2147483647
		end
		return list[(h % #list) + 1]
	end

	local function toVector3(v)
		if typeof(v) == "Vector3" then return v end
		if typeof(v) == "CFrame" then return v.Position end
		if type(v) == "vector" then
			return Vector3.new(v.X, v.Y, v.Z)
		end
		return nil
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

	-- 解析禮物目標座標：優先取 EffectHolder 內即時生成的位置，其次用 Spots 算出專屬座標
	local function resolveGiftPosition(gift)
		if not gift then return nil end
		local live = getGiftLivePart(gift.Id)
		if live then
			return live.Position, true
		end
		if type(gift.Spots) == "table" and #gift.Spots > 0 then
			local spot = pickPlayerSpot(gift, gift.Spots)
			local vec = toVector3(spot)
			if vec then
				return vec, false
			end
		end
		if type(gift.Path) == "table" and #gift.Path > 0 then
			local vec = toVector3(gift.Path[1])
			if vec then
				return vec, false
			end
		end
		return nil, false
	end

	local function getGiftLocationLabel(gift)
		if gift.Map == "map_lobby" then
			return L.event_gift_map_lobby
		elseif gift.Menus then
			return L.event_gift_map_menu
		elseif gift.Mode then
			return "Mode:" .. tostring(gift.Mode)
		elseif gift.Map then
			return tostring(gift.Map):gsub("^map_", "")
		end
		return "?"
	end

	local function stopMoveApi(reason)
		local move = Move
		if move and move.CancelNavigation then
			pcall(function()
				move:CancelNavigation(reason or "gift_stop")
			end)
		end
		local char = LocalPlayer and LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and hrp then
			pcall(function() hum:MoveTo(hrp.Position) end)
		end
	end

	-- UI 區塊
	Tab_event:Separator({ Text = L.event_gift_section })
	local giftProgressLabel = Tab_event:Label({
		TextSize = fontSize,
		Text = string.format(L.event_gift_progress, 0, 53, 0, 26),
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
		local lobbyTotal, lobbyGot = 0, 0
		for _, g in ipairs(cfg.Gifts) do
			local got = isGiftCollected(g.Id, col)
			if got then totalGot = totalGot + 1 end
			if g.Map == "map_lobby" then
				lobbyTotal = lobbyTotal + 1
				if got then lobbyGot = lobbyGot + 1 end
			end
		end
		giftProgressLabel.Text = string.format(L.event_gift_progress, totalGot, total, lobbyGot, lobbyTotal)
	end

	-- 使用 MoveAPI 移動到單一禮物，並等待遊戲原生距離觸發自動撿取
	local function navigateToGift(gift, timeoutSec)
		local move = Move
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

		local pos = resolveGiftPosition(gift)
		if not pos then
			return false, "no_pos"
		end

		local cfg = getGiftHuntConfig()
		local collectionKey = cfg and cfg.Collection or "gift26"
		local deadline = os.clock() + (timeoutSec or 25)
		local lastPos = hrp.Position
		local lastProgressTime = os.clock()
		local lastNavTarget = pos
		local jumpWasEnabled = false

		local function cleanup(reason)
			stopMoveApi(reason)
			if jumpWasEnabled then
				jumpWasEnabled = false
				pcall(function() move:SetJumpEnabled(false) end)
			end
		end

		pcall(function() move:NavigateToPosition(pos) end)

		local arrivedAt = nil
		local isDynamic = (gift.Ride == "strip" or gift.Ride == "reindeer" or gift.Ride == "snowball")
		local waitAfterArrive = gift.Falls and 3.0 or 2.2

		while os.clock() < deadline do
			if EventState.stopRequested then
				cleanup("user_stop")
				return false, "stopped"
			end

			local curChar = LocalPlayer and LocalPlayer.Character
			local curHrp = curChar and curChar:FindFirstChild("HumanoidRootPart")
			if not curHrp then
				cleanup("no_char")
				return false, "no_char"
			end

			-- 檢查是否已入帳收集
			local col = getCollectablesTable(collectionKey)
			if isGiftCollected(gift.Id, col) then
				cleanup("collected")
				refreshGiftProgress()
				return true, "collected"
			end

			-- 若是動態禮物（傳送帶／馴鹿）或進入視距後出現即時 Part，動態更新目標座標
			local livePos = resolveGiftPosition(gift)
			if livePos then
				pos = livePos
				if isDynamic and (pos - lastNavTarget).Magnitude > 6 then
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

				-- 卡住偵測：超過 2.5 秒移動小於 1.5 studs 時暫時開啟跳躍並重新導航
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

	-- === 聖誕禮物 ESP（BillboardGui + 3D 透視方框 BoxHandleAdornment）=== --
	local function getEspRoot()
		if EventState.espFolder and EventState.espFolder.Parent then
			return EventState.espFolder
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
		local old = parent:FindFirstChild("GTD_GiftHunt_ESP")
		if old then pcall(old.Destroy, old) end
		local folder = Instance.new("Folder")
		folder.Name = "GTD_GiftHunt_ESP"
		folder.Parent = parent
		EventState.espFolder = folder
		return folder
	end

	local function destroyEspEntry(entry)
		if not entry then return end
		if entry.billboard then pcall(entry.billboard.Destroy, entry.billboard) end
		if entry.box then pcall(entry.box.Destroy, entry.box) end
		if entry.attachment then pcall(entry.attachment.Destroy, entry.attachment) end
	end

	local function clearGiftEsp()
		for id, entry in pairs(EventState.espEntries) do
			destroyEspEntry(entry)
			EventState.espEntries[id] = nil
		end
		if EventState.espFolder then
			pcall(EventState.espFolder.Destroy, EventState.espFolder)
			EventState.espFolder = nil
		end
	end

	local function createEspEntry(gift, pos, livePart, rootFolder)
		local terrain = workspace:FindFirstChildOfClass("Terrain")
		if not terrain then return nil end

		local att = Instance.new("Attachment")
		att.Name = "GTD_GiftESP_" .. tostring(gift.Id)
		att.WorldPosition = pos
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
		textLbl.Position = UDim2.new(0, 0, 0, 0)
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

		local box = nil
		if livePart then
			box = Instance.new("BoxHandleAdornment")
			box.Name = "Box_" .. tostring(gift.Id)
			box.Adornee = livePart
			box.AlwaysOnTop = true
			box.ZIndex = 5
			box.Size = livePart.Size
			box.Color3 = Color3.fromRGB(255, 205, 55)
			box.Transparency = 0.55
			box.Parent = rootFolder
		end

		return {
			gift = gift,
			attachment = att,
			billboard = bb,
			label = textLbl,
			box = box,
		}
	end

	local function syncGiftEsp()
		if not EventState.espEnabled then return end
		local cfg = getGiftHuntConfig()
		if not cfg then return end
		local rootFolder = getEspRoot()
		if not rootFolder then return end

		local col = getCollectablesTable(cfg.Collection)
		local char = LocalPlayer and LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local playerPos = hrp and hrp.Position or nil

		local activeIds = {}
		for _, g in ipairs(cfg.Gifts) do
			if g.Map == "map_lobby" and not isGiftCollected(g.Id, col) then
				local livePart = getGiftLivePart(g.Id)
				local pos = livePart and livePart.Position or resolveGiftPosition(g)
				if pos then
					activeIds[g.Id] = true
					local entry = EventState.espEntries[g.Id]
					if not entry or not entry.billboard or not entry.billboard.Parent then
						destroyEspEntry(entry)
						entry = createEspEntry(g, pos, livePart, rootFolder)
						EventState.espEntries[g.Id] = entry
					end
					if entry then
						if entry.attachment and entry.attachment.Parent then
							entry.attachment.WorldPosition = pos
						end
						-- 動態補掛或更新 3D 透視方框（當禮物進入視距生成於 EffectHolder 時）
						if livePart then
							if not entry.box or not entry.box.Parent then
								local box = Instance.new("BoxHandleAdornment")
								box.Name = "Box_" .. tostring(g.Id)
								box.Adornee = livePart
								box.AlwaysOnTop = true
								box.ZIndex = 5
								box.Size = livePart.Size
								box.Color3 = Color3.fromRGB(255, 205, 55)
								box.Transparency = 0.55
								box.Parent = rootFolder
								entry.box = box
							else
								entry.box.Adornee = livePart
								entry.box.Size = livePart.Size
							end
						elseif entry.box then
							pcall(entry.box.Destroy, entry.box)
							entry.box = nil
						end
						if entry.label then
							local distTxt = playerPos and string.format(" [%.0fm]", (pos - playerPos).Magnitude) or ""
							entry.label.Text = string.format("%s%s", tostring(g.Title or g.Id), distTxt)
						end
					end
				end
			end
		end

		-- 移除已收集或不再存在的禮物 ESP
		for id, entry in pairs(EventState.espEntries) do
			if not activeIds[id] then
				destroyEspEntry(entry)
				EventState.espEntries[id] = nil
			end
		end
	end

	-- 自動移動收集大廳禮物開關
	local autoGiftBox
	autoGiftBox = Tab_event:Checkbox({
		Value = false,
		Label = L.event_gift_auto_toggle,
		Callback = function(self, on)
			if not on then
				EventState.autoRunning = false
				EventState.stopRequested = true
				stopMoveApi("auto_toggle_off")
				giftStatusLabel.Text = L.event_gift_status_stopped
				return
			end
			local cfg = getGiftHuntConfig()
			if not cfg then
				Msg:Warning(L.event_gift_no_config)
				pcall(self.SetValue, self, false)
				return
			end
			EventState.autoRunning = true
			EventState.stopRequested = false
			task.spawn(function()
				local movedAny = false
				while EventState.autoRunning and not EventState.stopRequested do
					local col = getCollectablesTable(cfg.Collection)
					local char = LocalPlayer and LocalPlayer.Character
					local hrp = char and char:FindFirstChild("HumanoidRootPart")
					local originPos = hrp and hrp.Position or Vector3.zero

					-- 挑出大廳內「未收集且有座標」的最近禮物（略過需手動丟雪球的 snowball_landing）
					local bestGift, bestDist = nil, math.huge
					for _, g in ipairs(cfg.Gifts) do
						if g.Map == "map_lobby" and not isGiftCollected(g.Id, col) then
							local pos = resolveGiftPosition(g)
							if pos then
								local d = (pos - originPos).Magnitude
								if d < bestDist then
									bestDist = d
									bestGift = g
								end
							end
						end
					end

					if not bestGift then
						if not movedAny then
							Msg:Success(L.event_gift_none_left)
						end
						giftStatusLabel.Text = L.event_gift_status_done
						break
					end

					movedAny = true
					local okMove, reason = navigateToGift(bestGift, 28)
					if reason == "stopped" or not EventState.autoRunning then
						giftStatusLabel.Text = L.event_gift_status_stopped
						break
					elseif reason == "collected" then
						Msg:Success(string.format(L.event_gift_collected_ok, bestGift.Title or bestGift.Id))
					elseif reason == "timeout" then
						Msg:Warning(string.format(L.event_gift_timeout, bestGift.Title or bestGift.Id))
						-- 避免同一顆卡死無限重試：逾時後跳出讓使用者檢查或手動選
						break
					elseif not okMove then
						break
					end
					task.wait(0.35)
				end

				EventState.autoRunning = false
				pcall(autoGiftBox.SetValue, autoGiftBox, false)
				refreshGiftProgress()
			end)
		end,
	})

	-- 顯示禮物 ESP（繪製大廳未收集箱子位置與距離）
	Tab_event:Checkbox({
		Value = false,
		Label = L.event_gift_esp_toggle,
		Callback = function(self, on)
			if not on then
				EventState.espEnabled = false
				clearGiftEsp()
				Msg:Info(L.event_gift_esp_off)
				return
			end
			local cfg = getGiftHuntConfig()
			if not cfg then
				Msg:Warning(L.event_gift_no_config)
				pcall(self.SetValue, self, false)
				return
			end
			EventState.espEnabled = true
			pcall(syncGiftEsp)
			Msg:Success(L.event_gift_esp_on)
			task.spawn(function()
				while EventState.espEnabled do
					pcall(syncGiftEsp)
					task.wait(0.25)
				end
				clearGiftEsp()
			end)
		end,
	})

	-- 控制按鈕列：停止移動 + 刷新進度
	local giftCtrlRow = Tab_event:Row()
	giftCtrlRow:Button({
		Text = L.event_gift_stop_btn,
		BackgroundColor3 = Color3.fromRGB(200, 55, 55),
		Callback = function()
			EventState.autoRunning = false
			EventState.movingSingle = false
			EventState.stopRequested = true
			pcall(autoGiftBox.SetValue, autoGiftBox, false)
			stopMoveApi("user_stop")
			giftStatusLabel.Text = L.event_gift_status_stopped
		end,
	})
	giftCtrlRow:Button({
		Text = L.event_gift_refresh_btn,
		Callback = function()
			refreshGiftProgress()
		end,
	})

	-- 篩選：只顯示大廳未收集（取消勾選即可查看全部 53 個禮物）
	Tab_event:Checkbox({
		Value = true,
		Label = L.event_gift_filter_lobby,
		Callback = function(_, on)
			EventState.onlyLobbyUncollected = on == true
		end,
	})

	-- 選擇指定禮物（涵蓋全部 53 個，依「大廳未收集優先」排序）
	Tab_event:Combo({
		Label = L.event_gift_select_label,
		Placeholder = L.event_gift_select_ph,
		GetItems = function()
			local items = {}
			EventState.labelToGift = {}
			local cfg = getGiftHuntConfig()
			if not cfg then
				items[1] = L.event_gift_no_config
				return items
			end
			local col = getCollectablesTable(cfg.Collection)
			local list = {}
			for idx, g in ipairs(cfg.Gifts) do
				local got = isGiftCollected(g.Id, col)
				local isLobby = g.Map == "map_lobby"
				if (not EventState.onlyLobbyUncollected) or (isLobby and not got) then
					list[#list + 1] = {
						idx = idx,
						gift = g,
						got = got,
						isLobby = isLobby,
					}
				end
			end
			table.sort(list, function(a, b)
				if a.isLobby ~= b.isLobby then return a.isLobby end
				if a.got ~= b.got then return not a.got end
				return a.idx < b.idx
			end)
			for _, entry in ipairs(list) do
				local g = entry.gift
				local statusTag = entry.got and L.event_gift_tag_done or L.event_gift_tag_todo
				local locTag = getGiftLocationLabel(g)
				local label = string.format("[%s][%s] %s (%s)", statusTag, locTag, tostring(g.Title or g.Id), tostring(g.Id))
				items[#items + 1] = label
				EventState.labelToGift[label] = g
			end
			if #items == 0 then
				items[1] = L.event_gift_empty_list
			end
			return items
		end,
		Callback = function(_, label)
			local g = EventState.labelToGift and EventState.labelToGift[label]
			EventState.selectedGiftId = g and g.Id or nil
		end,
	})

	-- 單獨移動到選中禮物
	Tab_event:Button({
		Text = L.event_gift_move_btn,
		Callback = function()
			local cfg = getGiftHuntConfig()
			if not cfg then
				Msg:Warning(L.event_gift_no_config)
				return
			end
			if not EventState.selectedGiftId then
				Msg:Warning(L.event_gift_please_select)
				return
			end
			local targetGift
			for _, g in ipairs(cfg.Gifts) do
				if g.Id == EventState.selectedGiftId then
					targetGift = g
					break
				end
			end
			if not targetGift then
				Msg:Warning(L.event_gift_please_select)
				return
			end
			if targetGift.Menus then
				local menuName = pickPlayerSpot(targetGift, targetGift.Menus) or table.concat(targetGift.Menus, "/")
				Msg:Warning(string.format(L.event_gift_menu_hint, targetGift.Title or targetGift.Id, tostring(menuName)))
				return
			end
			if targetGift.Map ~= "map_lobby" then
				Msg:Warning(string.format(L.event_gift_not_lobby, targetGift.Title or targetGift.Id, getGiftLocationLabel(targetGift)))
				return
			end
			local pos = resolveGiftPosition(targetGift)
			if not pos then
				if targetGift.Ride == "snowball" then
					Msg:Warning(string.format(L.event_gift_snowball_hint, targetGift.Title or targetGift.Id))
				else
					Msg:Warning(string.format(L.event_gift_no_pos, targetGift.Title or targetGift.Id))
				end
				return
			end

			-- 若先前在自動收集，先停止
			EventState.autoRunning = false
			pcall(autoGiftBox.SetValue, autoGiftBox, false)
			EventState.stopRequested = false
			EventState.movingSingle = true

			task.spawn(function()
				local okMove, reason = navigateToGift(targetGift, 28)
				EventState.movingSingle = false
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

	-- 定時刷新進度（每 2 秒）
	task.spawn(function()
		while true do
			pcall(refreshGiftProgress)
			task.wait(2)
		end
	end)
end
