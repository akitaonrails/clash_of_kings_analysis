-- @Author:fenghaibin 
-- @Date: 2020-04-02
-- @Description: 新订阅功能 信息管理类
local NewSubscribeMgr = class("NewSubscribeMgr")
local _NewSubscribeMgr = _NewSubscribeMgr or nil

local PropertyOriType = "300"
local DressPackageType = "302"

function NewSubscribeMgr:ctor()
	CCLoadSprite:call("loadDynamicResourceByName", "NewSubscribe_face")
end

function NewSubscribeMgr.getInstance()
    if not _NewSubscribeMgr then 
        _NewSubscribeMgr = NewSubscribeMgr.new() 
    end
    return _NewSubscribeMgr
end

function NewSubscribeMgr:OpenView(dict)
	if not require("game.ImperialScene.ImperialSceneZoneUnlockManager").getInstance():isOpen("52121004") then
		return
	end
	if not self:isSubscribeOpen() then
		return
	end
    if FunOpenController:isUnlock("fun_subscribe", true) == false then
        return
    end

	local lua_path = "game.LiBao.LuaSubscribeView" 
	if CCCommonUtilsForLua:isFunOpenByKey("new_subscribe") then
		lua_path = "game.LiBao.NewSubscribe.NewSubscribeView"
		if not self:isResReady() then
			self:getResNoticer():showNotice()
			return
		end
	end
	local view = Drequire(lua_path):create(dict)
	PopupViewController:addPopupView(view)
end

function NewSubscribeMgr:getExchangeItemData( tab_index )
	local data = self:getLocalXmlData(tab_index)
	if data then
		return LiBaoController.getInstance():getGoldExchangeItemById(data.exchange_id)
	end
end

function NewSubscribeMgr:getLocalXmlData(tab_index)
	local data
	if tab_index < 3 then
		local xmlDataTbl = CCCommonUtilsForLua:getGroupByKey("subscribe")
		data = table.find(xmlDataTbl, function(cur)
			return cur.type == tostring(tab_index)
		end)
	else
		local xmlDataTbl = CCCommonUtilsForLua:getGroupByKey("new_subscribe")
		local select_type = tab_index - 2
		data = table.find(xmlDataTbl, function(cur)
			return cur.type == tostring(select_type)
		end)
	end
	return data
end

function NewSubscribeMgr:getMonthCardBuy(exchange_id)
	local monthcardList = GlobalDataCtr.getMonthCardInfoList()
	-- utils.dump(monthcardList,"getMonthCardBuy~~~~")
	local monthCardInfo = monthcardList and monthcardList[exchange_id] or nil
	if monthCardInfo then
		return monthCardInfo:call("getBuy")
	end
end

function NewSubscribeMgr:isResReady()
    return CCLoadSprite:call("loadDynamicResourceByName", "NewSubscribe_face")
end

function NewSubscribeMgr:getResNoticer(  )
    local noticer = self.m_noticer
    if not noticer then
        noticer = utils.getExtendClass("resNotReadyNotice"):create()
        self.m_noticer = noticer
    end
    return noticer
end

function NewSubscribeMgr:getLocalMarkKey()
    local uid = utils.getSelfUid()
    return uid and "NewSubscribeMarkKey"..uid or "NewSubscribeMarkKey"
end

function NewSubscribeMgr:getRedDotCount()
    local lastMarkTime = cc.UserDefault:getInstance():getIntegerForKey(self:getLocalMarkKey(), 0)
    local timestamp = GlobalDataCtr.getTimeStamp()
    if lastMarkTime == 0 or timestamp > lastMarkTime then 
        return 1
    else
        return 0
    end
end

function NewSubscribeMgr:isSubscribeOpen()
	if not CCCommonUtilsForLua:isFunOpenByKey("subscribe") 
	or isCrossServerNow() 
	or cc.FileUtils:getInstance():isFileExist(CATAPPULT_PLATFORM_CONFIG_FILE) then
		return false
	end

	if isIOS() 
	or LiBaoController.getInstance():getExchangeItemByType("300")
	or LiBaoController.getInstance():getExchangeItemByType("302") then
		return true
	end

	return false
end

return NewSubscribeMgr