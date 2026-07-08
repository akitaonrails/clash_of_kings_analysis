-- @Author:fenghaibin 
-- @Date: 2020-12-11
-- @Description: 皮肤缩放功能 信息管理类

local SkinScaleMgr = class("SkinScaleMgr")
local _SkinScaleMgr = _SkinScaleMgr or nil
function SkinScaleMgr.getInstance()
    if not _SkinScaleMgr then 
        _SkinScaleMgr = SkinScaleMgr.new() 
        guiCommonGlobal.controllerAutoPurge(_SkinScaleMgr)
    end
    return _SkinScaleMgr
end

function SkinScaleMgr:purge()
    self.m_curData = nil
end

function SkinScaleMgr:reqData( )
    local pbIns = require("game.controller.ProbufferMgr").getInstance()
    pbIns:requestServerWithPb(
    {},'SkinScaleDataUp',pbIns:getCommandId().SkinScaleDataUp,'SkinScaleDataDown',function ( tbl )
        self.m_curData = tbl.content
        self:getRefreshViewEvent():emit()
    end)
end

function SkinScaleMgr:reqResetData( skinScales )
    local pbIns = require("game.controller.ProbufferMgr").getInstance()
    pbIns:requestServerWithPb(
    { sSkinScale = skinScales },'SkinScaleResetUp',pbIns:getCommandId().SkinScaleResetUp,'SkinScaleResetDown',function ( tbl )
        if tbl.content and tbl.content.result == 1 then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("115894")) --115894=保存成功
            self.m_curData.sSkinScale = skinScales
            self:getRefreshPreviewEvent():emit()
        end
    end)
end

function SkinScaleMgr:getSavePrice()
    return self.m_curData and self.m_curData.gold
end

function SkinScaleMgr:getSaveSkinScales()
    return self.m_curData and self.m_curData.sSkinScale or ''
end

function SkinScaleMgr:clearSkinScales()
    if self.m_curData then
        self.m_curData.sSkinScale = ''
    end
end

function SkinScaleMgr:getRefreshViewEvent()
    local refrehViewEvent = self.m_refrehViewEvent
    if not refrehViewEvent then
        refrehViewEvent = utils.getEventClass():create()
        self.m_refrehViewEvent = refrehViewEvent
    end
    return refrehViewEvent
end

function SkinScaleMgr:getRefreshPreviewEvent()
    local refrehPreviewEvent = self.m_refrehPreviewEvent
    if not refrehPreviewEvent then
        refrehPreviewEvent = utils.getEventClass():create()
        self.m_refrehPreviewEvent = refrehPreviewEvent
    end
    return refrehPreviewEvent
end

function SkinScaleMgr:OpenView()
	if not self:isOpen() then
		return false
	end		
    if not self:isAllForeverStatus() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52092117"))
        return false
    end
    local lua_path = "game.skinScale.SkinScaleView" 
    local view = Drequire(lua_path):create()
    PopupViewController:addPopupInView(view)
    return true
end

function SkinScaleMgr:OpenPreview()
	if not self:isOpen() then
		return
	end		
    local lua_path = "game.skinScale.SkinScalePreview" 
    local view = Drequire(lua_path):create()
    if PopupViewController:call("getCurrViewCount") > 0 then
        PopupViewController:call("pushPop", view, true)
    else
        PopupViewController:addPopupView(view)
    end
end

function SkinScaleMgr:setPreviewScale(tbl)
    self.m_previewScale = ""
    if table.isNilOrEmpty(tbl) then
        return
    end
    local previewScale = self:parseSkinScalesToStr(tbl)
    self.m_previewScale = previewScale
end

function SkinScaleMgr:getPreviewScale()
    return self.m_previewScale or "" 
end

function SkinScaleMgr:isOpen()
    if CCCommonUtilsForLua:isFunOpenByKey("skin_scale") then
        return true
    end
    return false
end

function SkinScaleMgr:getAllCurStatus()
    local curActStatus = {}
    local statusTypeTbl = self:getScaleSkinAvatarTypes()

    local actStatusCastle = AvatarController:call("getActiveStatusByType", AvatarType_Castle)
    local actStatusWings = AvatarController:call("getActiveStatusByType", AvatarType_Wings)
    if actStatusCastle > 0 and actStatusWings > 0 then
        local groupCityStatusId = self:tryGetGroupCityStatus(actStatusCastle, actStatusWings)
        if groupCityStatusId > 0 then
            table.insert(curActStatus, groupCityStatusId)
            statusTypeTbl = {AvatarType_Aura, AvatarType_CastleEffect} 
        end
    end

    for _,v in ipairs(statusTypeTbl) do
        local actStatus = AvatarController:call("getActiveStatusByType", v)
        if actStatus > 0 then
            table.insert(curActStatus, actStatus)
        end
    end
    return curActStatus
end

function SkinScaleMgr:checkIsAllMatchStatus(skinScales)
    local saveSkinScales = skinScales
    if string.isNilOrEmpty(skinScales) then
        saveSkinScales = self:getSaveSkinScales()
    end
    if string.isNilOrEmpty(saveSkinScales) then
        return false
    end
    local curActStatus = self:getAllCurStatus()
    if table.isNilOrEmpty(curActStatus) then
        return false
    end
    local saveSkinScaleTbl = string.splitNSep(saveSkinScales, '|;')
    if #saveSkinScaleTbl ~= #curActStatus then
        return false
    end
    for _,v in ipairs(curActStatus) do
        local info = table.find(saveSkinScaleTbl, function(cur)
            local statusId = cur[1]
            if statusId == tostring(v) then
                return true
            end
        end)
        if table.isNilOrEmpty(info) then
            return false
        end
    end
    return true
end

function SkinScaleMgr:parseSkinScalesToStr(tbl)
    local skinScales = ''
    local curActStatus = self:getAllCurStatus()
    for _,v in ipairs(curActStatus) do
        local info,idx = table.find(tbl, function(cur)
            local statusId = cur['status_id']
            if statusId == v then
                return true
            end
        end)
        local scale = 1
        if not table.isNilOrEmpty(info) then
            scale = info['scale']
        end
        if string.isNilOrEmpty(skinScales) then
            skinScales = table.concat({v,';',scale})
        else
            skinScales = table.concat({skinScales,'|',v,';',scale})
        end
    end
    return skinScales
end

function SkinScaleMgr:tryGetGroupCityStatus(statusid, wingsStatus)
    local groupCityStatusId = AvatarController:getInstance():call("getGroupCityStatus", statusid, wingsStatus)
    return groupCityStatusId
end

function SkinScaleMgr:isAllForeverStatus()
    local curActStatus = self:getAllCurStatus()
    for _,v in ipairs(curActStatus) do
        local isForever = luaXmlController:getPropByIdGroup('status', tostring(v), 'isForever')
        if string.isNilOrEmpty(isForever) or isForever == '0' then
            return false
        end
    end
    return true
end

function SkinScaleMgr:checkIsSkinScaleType(avatarType)
    local statusTypeTbl = self:getScaleSkinAvatarTypes()
    return table.findVar(statusTypeTbl, avatarType)
end

function SkinScaleMgr:getScaleSkinAvatarTypes()
    return {AvatarType_Aura, AvatarType_Castle, AvatarType_CastleEffect, AvatarType_Wings, AvatarType_Title}
end

function SkinScaleMgr:getConfirmKey()
    return "SKIN_SCALE_CHANGE_CONFIRM"
end

function SkinScaleMgr:isInConfirmTime()
    local saveTime = atoi(cc.UserDefault:getInstance():getStringForKey(self:getConfirmKey(), ""))
    local curTime = getTimeStamp()
    return curTime < saveTime 
end

function SkinScaleMgr:tryShowConfirmView(itemId)
    if self:isInConfirmTime() or not self:checkIsAllMatchStatus() then
        self:uesToolByItemId(itemId)
    else
        local function callback()
            self:uesToolByItemId(itemId)
        end
        local params = {
            strTip = getLang("52092118"), 
            strCheckIsNotShowToday = self:getConfirmKey(),
            onOkChkCallback = callback
        }
        local view = Drequire("game.activity.GoldDigTreasure.GoldDigTreasureConfirm"):create(params)
        PopupViewController:addPopupView(view)
    end
end

function SkinScaleMgr:uesToolByItemId(itemId)
    ToolController:call("useTool", itemId, 1, true)
    self:clearSkinScales()
end

return SkinScaleMgr