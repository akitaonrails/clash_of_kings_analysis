-- @File:   UnlockPresenter.lua
-- @Desc:   明细表对应的 UI：灰态锁标、锁定提示文案；全解锁可走 ConfigUnlockCelebrateView 庆贺弹框 + 飘字兜底
-- @Note:   服务端开关 unlock_condition（见 UnlockController.isUnlockConditionEnabled）关闭时不展示锁定态 / 庆贺

local UnlockController = require("unlock_system.UnlockController")
local UnlockTrace = require("unlock_system.UnlockTrace")

local UnlockPresenter = {}

UnlockPresenter.TAG_LOCK_SPRITE = 9100822

UnlockPresenter.DEFAULT_LOCK_ICON = "ICON_suo02.png"

--[[
    resolveTableToken("kingdom_biography_book;pic", lookupId):
    lookupId 通常用 UnlockConditionDetail 行的 id（与策划表对齐），若不配则无法用 getPropByIdGroup。
]]
function UnlockPresenter.resolveTableToken(token, lookupId)
    if type(token) ~= "string" or token == "" then
        return ""
    end
    local grp, fld = string.match(token, "^([^;]+);([^;]+)$")
    if not grp or not fld then
        return ""
    end
    local sid = tostring(lookupId or "")
    if sid == "" then
        return ""
    end
    local ok, val = pcall(function()
        return CCCommonUtilsForLua:call("getPropByIdGroup", grp, sid, fld)
    end)
    if ok and val and val ~= "" then
        return tostring(val)
    end
    return ""
end

--- getLang(langId). 若 lock_dialog 为数字文案 id（如 "53110532"），占位符通常为 {0}，带入散落表阈值
function UnlockPresenter.getLockTip(detailFailInfo)
    if not UnlockController.isUnlockConditionEnabled() then
        return ""
    end
    local row = detailFailInfo and detailFailInfo.detail_row
    if not row then
        return ""
    end
    if tostring(row.locked_show_type or "1") == "0" then
        return ""
    end
    local langKey = row.lock_dialog
    if not langKey or langKey == "" then
        return ""
    end
    local threshold = tonumber(detailFailInfo.threshold) or 0
    local ok, text = pcall(function()
        return getLang(langKey, threshold)
    end)
    if ok then
        return text or ""
    end
    return ""
end

function UnlockPresenter.onLockedClick(showHintFunc, detailFailInfo)
    if not UnlockController.isUnlockConditionEnabled() then
        return false
    end
    if not detailFailInfo or not detailFailInfo.detail_row then
        return false
    end
    local st = tostring(detailFailInfo.detail_row.locked_show_type or "1")
    if st == "0" then
        return false
    end
    local tip = UnlockPresenter.getLockTip(detailFailInfo)
    if tip == "" then
        return false
    end
    showHintFunc = showHintFunc
        or function(msg)
            if CCCommonUtilsForLua and CCCommonUtilsForLua.call then
                CCCommonUtilsForLua:call("flyHint", "", "", msg)
            end
        end
    showHintFunc(tip)
    return true
end

function UnlockPresenter.applySpriteGray(sprite, gray)
    if not sprite or tolua.isnull(sprite) then
        return
    end
    if CCCommonUtilsForLua and CCCommonUtilsForLua.call then
        CCCommonUtilsForLua:call("setSpriteGray", sprite, gray and true or false)
    end
end

local function removeLock(holder)
    if not holder or tolua.isnull(holder) then
        return
    end
    local old = holder:getChildByTag(UnlockPresenter.TAG_LOCK_SPRITE)
    if old and not tolua.isnull(old) then
        old:removeFromParent()
    end
end

function UnlockPresenter.setLockedVisual(spriteNode, lockHolderNode, locked, lockedShowType, lockIcon)
    if not UnlockController.isUnlockConditionEnabled() then
        UnlockPresenter.applySpriteGray(spriteNode, false)
        removeLock(lockHolderNode)
        return
    end
    lockedShowType = tostring(lockedShowType or "1")
    if not locked then
        UnlockPresenter.applySpriteGray(spriteNode, false)
        removeLock(lockHolderNode)
        return
    end
    if lockedShowType ~= "1" then
        UnlockPresenter.applySpriteGray(spriteNode, false)
        removeLock(lockHolderNode)
        return
    end
    UnlockPresenter.applySpriteGray(spriteNode, true)
    removeLock(lockHolderNode)
    if not lockHolderNode or tolua.isnull(lockHolderNode) then
        return
    end
    lockIcon = lockIcon or UnlockPresenter.DEFAULT_LOCK_ICON
    local sp = CCLoadSprite:call("createSprite", lockIcon)
    if not sp then
        return
    end
    sp:setTag(UnlockPresenter.TAG_LOCK_SPRITE)
    sp:setAnchorPoint(cc.p(0.5, 0.5))
    local anchor = cc.p(0.5, 0.5)
    sp:setPosition(
        cc.p(
            lockHolderNode:getContentSize().width * anchor.x,
            lockHolderNode:getContentSize().height * anchor.y
        )
    )
    lockHolderNode:addChild(sp, 999)
end

--- 打开配置驱动庆贺弹框（按需 Drequire，避免 UnlockPresenter ↔ 视图模块顶层循环引用）
function UnlockPresenter.openCelebratePopup(detailRow, lookupId)
    if not UnlockController.isUnlockConditionEnabled() then
        UnlockTrace.print("presenter_celebrate", "skip", "reason=unlock_switch_off")
        return false
    end
    if not detailRow then
        UnlockTrace.print("presenter_celebrate", "skip", "reason=no_detail_row")
        return false
    end
    UnlockTrace.print(
        "presenter_celebrate",
        "open",
        "detail_id=" .. tostring(detailRow.id)
    )
    if not PopupViewController or type(PopupViewController.call) ~= "function" then
        UnlockTrace.print("presenter_celebrate", "skip", "reason=no_PopupViewController")
        return false
    end
    lookupId = lookupId ~= nil and lookupId or detailRow.id
    local nid = tonumber(lookupId) or tonumber(detailRow.id) or 0
    local ViewMod = Drequire("game.CommonPopup.ConfigUnlockCelebrateView")
    if not ViewMod or type(ViewMod.create) ~= "function" then
        UnlockTrace.print("presenter_celebrate", "skip", "reason=Drequire_View_fail")
        return false
    end
    local view = ViewMod:create(detailRow, nid)
    if not view then
        UnlockTrace.print("presenter_celebrate", "skip", "reason=create_view_nil")
        return false
    end
    local ok = pcall(function()
        PopupViewController:call("addPopupView", view)
    end)
    UnlockTrace.print("presenter_celebrate", "addPopupView", "ok=" .. tostring(ok), "lookupId=" .. tostring(nid))
    return ok
end

--- 构建批量庆贺弹框 view（不展示），返回 view 或 nil
--- 调用方自行通过 PopupViewController:addPopupView(view) 展示
function UnlockPresenter.buildCelebratePopupBatch(entries, onCloseCallback)
    if not UnlockController.isUnlockConditionEnabled() then
        return nil
    end
    if not entries or #entries == 0 then
        return nil
    end
    local ViewMod = Drequire("game.CommonPopup.ConfigUnlockCelebrateView")
    if not ViewMod or type(ViewMod.createBatch) ~= "function" then
        UnlockTrace.print("presenter_build_batch", "skip", "reason=Drequire_View_fail")
        return nil
    end
    local view = ViewMod:createBatch(entries, onCloseCallback)
    if not view then
        UnlockTrace.print("presenter_build_batch", "skip", "reason=create_nil")
        return nil
    end
    return view
end

--- 多条明细合并一板；entries: { { detailRow=..., lookupId=... }, ... }
function UnlockPresenter.openCelebratePopupBatch(entries, onCloseCallback)
    if not PopupViewController or type(PopupViewController.call) ~= "function" then
        UnlockTrace.print("presenter_celebrate_batch", "skip", "reason=no_PopupViewController")
        return false
    end
    local view = UnlockPresenter.buildCelebratePopupBatch(entries, onCloseCallback)
    if not view then
        return false
    end
    local ok = pcall(function()
        PopupViewController:call("addPopupView", view)
    end)
    UnlockTrace.print("presenter_celebrate_batch", "addPopupView", "ok=" .. tostring(ok), "n=" .. tostring(#entries))
    return ok
end

return UnlockPresenter
