-- KingBiography：kingdom_biography_book 散表 unlock_condition（明细散落，无建筑等级包装）
-- 展示：未配置条件 或 已满足条件；隐藏：有条件且未满足
-- 首次达成：进入界面时批量 pullBatchDetailFirstUnlocks，合并为**一块**庆贺板（非每本一弹）
--
-- 测试每进界面重复弹链：_G.KING_BIOGRAPHY_UNLOCK_TEST_CHAIN = true（会清 king_biography.book.* 明细缓存）
-- 关闭弹板后回调：KingBiographyUnlock.setAfterCelebrateCloseHandler(fn) 或 tryFire 参数 afterClose

local UnlockController = require("unlock_system.UnlockController")
local UnlockPresenter = require("unlock_system.UnlockPresenter")

local KingBiographyUnlock = {}

local FEAT_PREFIX = "king_biography.book."

--- 弹板关闭后执行（业务传入；脚本系统接入前先留桩）
KingBiographyUnlock._afterCelebrateClose = nil

function KingBiographyUnlock.setAfterCelebrateCloseHandler(handler)
    KingBiographyUnlock._afterCelebrateClose = type(handler) == "function" and handler or nil
end

--- 脚本/剧情预留：庆贺弹板关闭后统一入口（在 afterClose 之后调用，可后续接 GNS/脚本）
function KingBiographyUnlock.triggerCelebrateScriptStub()
    -- 示例：if StoryScriptRunner and StoryScriptRunner.play then ... end
end

local function fetchUnlockScatter(bookType)
    local key = tostring(bookType or "")
    if key == "" then
        return ""
    end
    local ok, v = pcall(function()
        if CCCommonUtilsForLua and CCCommonUtilsForLua.call then
            return CCCommonUtilsForLua:call("getPropByIdGroup", "kingdom_biography_book", key, "unlock_condition")
        end
        if CCCommonUtilsForLua and CCCommonUtilsForLua.getPropByIdGroup then
            return CCCommonUtilsForLua:getPropByIdGroup("kingdom_biography_book", key, "unlock_condition")
        end
        return ""
    end)
    if not ok or v == nil or type(v) ~= "string" then
        return ""
    end
    v = string.gsub(v, "^%s+", "")
    v = string.gsub(v, "%s+$", "")
    return v
end

local function bookTypeFromFeatureKey(fk)
    if type(fk) ~= "string" then
        return nil
    end
    if string.sub(fk, 1, #FEAT_PREFIX) ~= FEAT_PREFIX then
        return nil
    end
    local rest = string.sub(fk, #FEAT_PREFIX + 1)
    return tonumber(rest) or rest
end

--- 是否应在列传主界面展示该书（与服务器下发的 book 条目对应）
--- @param bookType number|string 书籍type
--- @param configId number|string|nil 配置表主键id，传入时优先用id查unlock_condition
function KingBiographyUnlock.shouldShowBook(bookType, configId)
    if not UnlockController.isUnlockConditionEnabled() then
        return true
    end
    local lookupKey = configId or bookType
    local spec = fetchUnlockScatter(lookupKey)
    if spec == "" then
        return true
    end
    local passed = UnlockController.getInstance():checkWithDetail({
        scatter_spec_detail = spec,
    })
    return passed == true
end

--- @param bookTypes table  需要检测解锁的书籍 type 列表
--- @param opt table|nil
---   onEntriesReady  function(entries, onClose)  解锁条目就绪后的回调，调用方可统一收集后弹出
---                     若不传，则默认直接弹出 ConfigUnlockCelebrateView
---   getConfigId     function(bt) -> configId
---   afterClose      function        弹窗关闭后回调
---   onFirstUnlock   function(info)  每条首次解锁通知
---   testIgnoreDetailCache  bool  测试用，清除明细缓存
function KingBiographyUnlock.tryFireFirstUnlockForBookTypes(bookTypes, opt)
    if not UnlockController.isUnlockConditionEnabled() then
        return
    end
    opt = opt or {}

    local UC = UnlockController.getInstance()
    local testChain = opt.testIgnoreDetailCache == true
        or (_G.KING_BIOGRAPHY_UNLOCK_TEST_CHAIN and true or false)
    if testChain then
        UC:purgeDetailUnlockCacheByPrefix(FEAT_PREFIX)
    end

    local items = {}
    for _, bookType in ipairs(bookTypes or {}) do
        local bt = tonumber(bookType) or bookType
        local configId = opt.getConfigId and opt.getConfigId(bt) or bt
        local spec = fetchUnlockScatter(configId)
        if spec ~= "" then
            table.insert(items, {
                feature_key = FEAT_PREFIX .. tostring(bt),
                scatter_spec = spec,
            })
        end
    end
    if #items == 0 then
        -- 没有需要检测的项，回调空列表以便调用方完成流程
        if type(opt.onEntriesReady) == "function" then
            pcall(opt.onEntriesReady, {}, nil)
        end
        return
    end

    local unlockedList = UC:pullBatchDetailFirstUnlocks(items, nil, nil)
    if not unlockedList or #unlockedList == 0 then
        if type(opt.onEntriesReady) == "function" then
            pcall(opt.onEntriesReady, {}, nil)
        end
        return
    end

    local entries = {}
    for _, u in ipairs(unlockedList) do
        local row = u.unlock_present_detail
        if row then
            -- 没有配置解锁弹框图片的项不进入提示面板（默认解锁无需展示）
            local hasPopupPic = row.unlock_popup_pic and row.unlock_popup_pic ~= ""
            if hasPopupPic then
                local bt = bookTypeFromFeatureKey(u.feature_key)
                -- lookupId: 配置了解锁条件的唯一 key（散落模块自己提供）
                -- 未提供 getConfigId 则不展示解锁提示
                if not opt.getConfigId then
                    return
                end
                local lookupId = opt.getConfigId(bt)
                if not lookupId then
                    return
                end

                -- 散落模块提供 pic/name，支持嵌套字段（如 xml.pic）
                local bookPic, bookName
                if type(opt.getBookConfig) == "function" then
                    local bookCfg = opt.getBookConfig(bt)
                    if bookCfg then
                        bookPic = bookCfg.pic or (bookCfg.xml and bookCfg.xml.pic)
                        bookName = bookCfg.name or (bookCfg.xml and bookCfg.xml.name)
                    end
                end

                table.insert(entries, {
                    detailRow = row,
                    lookupId = lookupId,
                    pic = bookPic,
                    name = bookName,
                })
                if type(opt.onFirstUnlock) == "function" then
                    pcall(opt.onFirstUnlock, {
                        bookType = bt,
                        feature_key = u.feature_key,
                        scatter_spec = u.scatter_spec,
                        unlock_present_detail = row,
                        full = u.full,
                        is_first_unlock = u.is_first_unlock,
                    })
                end
            end
        end
    end

    -- 构建关闭回调
    local userAfter = opt.afterClose
    local function onClose()
        if type(userAfter) == "function" then
            pcall(userAfter)
        elseif KingBiographyUnlock._afterCelebrateClose then
            pcall(KingBiographyUnlock._afterCelebrateClose)
        end
        pcall(KingBiographyUnlock.triggerCelebrateScriptStub)
    end

    if #entries == 0 then
        if type(opt.onEntriesReady) == "function" then
            pcall(opt.onEntriesReady, {}, nil)
        end
        return
    end

    -- 有 onEntriesReady 时交给调用方统一弹出；否则默认弹出
    if type(opt.onEntriesReady) == "function" then
        pcall(opt.onEntriesReady, entries, onClose)
    else
        UnlockPresenter.openCelebratePopupBatch(entries, onClose)
    end
end

function KingBiographyUnlock.getFeatPrefix()
    return FEAT_PREFIX
end

--- 已改为批量合板，不再依赖 unlock.unlocked 逐条弹窗；保留空实现防旧代码误调
function KingBiographyUnlock.onUnlockedPayload(p)
end

return KingBiographyUnlock
