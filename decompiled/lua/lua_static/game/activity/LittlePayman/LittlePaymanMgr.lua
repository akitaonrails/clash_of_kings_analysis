-- @Author: tangwen
-- @Date:   2019-07-04 16:09:00
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-08-19 11:25:53
local LittlePaymanMgr = class("LittlePaymanMgr")

local _instance = nil
function LittlePaymanMgr.getInstance()
    if _instance == nil then
        _instance = LittlePaymanMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function LittlePaymanMgr:ctor()
	self.m_actId = "57435"
	self.m_infoEvent = utils.getEventClass():new()

	self.m_infoEvent:add(self.onInfoResp,self)
end

function LittlePaymanMgr:isOpen(  )
    if self.m_openFlag then
        return self.m_openFlag
    end

    self.m_openFlag = CCCommonUtilsForLua:isFunOpenByKey("pay_process")
    return self.m_openFlag
end

function LittlePaymanMgr:purge()
	self.m_openFlag = nil
	self.m_data = nil
end

function LittlePaymanMgr:getInfoEvent(  )
	return self.m_infoEvent
end

--[[
	req & resp
]]

local GetInfoCmd = class("GetInfoCmd", LuaCommandBase)
function GetInfoCmd.create(from)
    local ret = GetInfoCmd.new()
    ret:initWithName("processpay.data")
    ret._from = from
    -- ret._callBack = callBack
    -- ret:putParam("level", CCInteger:create(level))
    -- dump(" GetInfoCmd.create() ~~~~~~~~~~")
    return ret
end

function GetInfoCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    -- utils.dump(tbl," GetInfoCmd.handleReceive() ~~~~~~~~~~")

    tbl._from = self._from
    LittlePaymanMgr.getInstance().m_data = tbl
    LittlePaymanMgr.getInstance().m_infoEvent:emit(tbl)
    -- LittlePaymanMgr.getInstance():showView()
    -- if self._callBack then
    --     self._callBack(tbl)
    -- end

    return true
end

--[[
]]

function LittlePaymanMgr:requestInfo( from )
	GetInfoCmd.create(from):send()
end

function LittlePaymanMgr:tempEntry(  )
	self:requestInfo()
end

function LittlePaymanMgr:showView(  )
	local view = nil
	if self:isOpen() and not isCrossServerNow() then
		view = Drequire("game.activity.LittlePayman.LittlePaymanView"):create(self.m_data)
    	PopupViewController:addPopupInView(view)
	end
	return view
end

function LittlePaymanMgr:makeResReadyById( id )
	if string.isNilOrEmpty(id) or not self:isOpen() or self.m_hadLoadedRes then
		return
	end
	local res = self.m_activityPage
	if not res then
		res = CCCommonUtilsForLua:getGroupByKey("activity_page")
		self.m_activityPage = res
	end
	local pageInfo = res[id]
	if not pageInfo then
		return
	end

	local actId = pageInfo.call_activity
	if not string.isNilOrEmpty(actId) and actId == self.m_actId then
		self.m_hadLoadedRes = true
		CCLoadSprite:call("loadDynamicResourceByName", "LittlePayman_face")
		return true
	end
end

function LittlePaymanMgr:onInfoResp( tbl )
	if tbl._from ~= "LittlePaymanView" then
		self:showView()
	end
end

return LittlePaymanMgr