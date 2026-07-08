-- @Author: tangwen
-- @Date:   2019-07-04 16:09:00
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-08-19 11:25:53
local MasterArcherMgr = class("MasterArcherMgr")

local _instance = nil
function MasterArcherMgr.getInstance()
    if _instance == nil then
        _instance = MasterArcherMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function MasterArcherMgr:ctor()
	self.m_actId = "57443"
    self.m_infoEvent = utils.getEventClass():new()
	self.m_shootEvent = utils.getEventClass():new()

	self.m_infoEvent:add(self.onInfoResp,self)
end

function MasterArcherMgr:isOpen(  )
    if self.m_openFlag then
        return self.m_openFlag
    end

    self.m_openFlag = CCCommonUtilsForLua:isFunOpenByKey("shooter")
    return self.m_openFlag
end

function MasterArcherMgr:purge()
	self.m_openFlag = nil
	self.m_data = nil
end

function MasterArcherMgr:getInfoEvent(  )
	return self.m_infoEvent
end

function MasterArcherMgr:getShootEvent(  )
    return self.m_shootEvent
end

function MasterArcherMgr:getActId(  )
    return self.m_actId
end

--[[
	req & resp
]]

local GetInfoCmd = class("GetInfoCmd", LuaCommandBase)
function GetInfoCmd.create()
    local ret = GetInfoCmd.new()
    ret:initWithName("shooter.data")
    return ret
end

function GetInfoCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    utils.dump(tbl," GetInfoCmd.handleReceive() ~~~~~~~~~~")

    tbl._from = self._from
    if tbl.shooterGroupArray then
        table.sort(tbl.shooterGroupArray,function ( f,s )
            return tonumber(f.groupId) < tonumber(s.groupId)
        end)
    end
    MasterArcherMgr.getInstance().m_data = tbl
    MasterArcherMgr.getInstance().m_infoEvent:emit(tbl)
    -- MasterArcherMgr.getInstance():showView()
    -- if self._callBack then
    --     self._callBack(tbl)
    -- end

    return true
end

local GetRewardCmd = class("GetRewardCmd", LuaCommandBase)
function GetRewardCmd.create(group,num)
    local ret = GetRewardCmd.new()
    ret:initWithName("shooter.lottery")

    ret:putParam("group",CCInteger:create(group))
    ret:putParam("num",CCInteger:create(num))

    return ret
end

function GetRewardCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    MasterArcherMgr.getInstance():_mergeData(tbl)
    utils.dump(tbl," GetRewardCmd.handleReceive() ~~~~~~~~~~")
    MasterArcherMgr.getInstance().m_shootEvent:emit(tbl)
    return true
end

function MasterArcherMgr:_mergeData( tbl )
    self.m_data = self.m_data or {}
    self.m_data.allGroupOver = tbl.allGroupOver
    local copy_keys = {"medalNumMapStr","medalIdNumLimitMapStr","groupOver"}
    local group_str = tostring(tbl.infoDic.group)
    local find_info = table.find(self.m_data.shooterGroupArray,function ( cur )
        return cur.groupId == group_str
    end)

    utils.dump(find_info,"_mergeData ,,,")
    if find_info then
        for _,v in ipairs(copy_keys) do
            find_info[v] = tbl[v]
        end
    end
end

--[[
]]

function MasterArcherMgr:requestInfo( from )
	GetInfoCmd.create(from):send()
end

function MasterArcherMgr:requestShoot( group,num )
    num = num or 1
    GetRewardCmd.create(group,num):send()
end

function MasterArcherMgr:tempEntry(  )
	self:requestInfo()
end

function MasterArcherMgr:showView(  )
	local view = nil
	if self:isOpen() and not isCrossServerNow() then
        local skinname = "MasterArcher_face"
        if utils.isSpineResReady(skinname) then
    		view = Drequire("game.activity.MasterArcher.MasterArcherView"):create(self.m_data)
        	PopupViewController:addPopupInView(view)
        else
            utils.flyHint(string.format("%s not ready",skinname))
        end
	end
	return view
end

function MasterArcherMgr:isSpineResReady( skinname )
    return utils.isSpineResReady(skinname)
end

function MasterArcherMgr:makeResReadyById( id )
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
		CCLoadSprite:call("loadDynamicResourceByName", "MasterShooterFun_face")
		return true
	end
end

function MasterArcherMgr:onInfoResp( tbl )
	-- if tbl._from ~= "LittlePaymanView" then
		self:showView()
	-- end
end

function MasterArcherMgr:tryShoot( shootNum,group )
    local _,mygold = utils.getItemNameByItemId(self:getTicketId())
    mygold = mygold and mygold:call("getCNT") or 0
    local coinNum = shootNum * self:getShootPrice(group)
    if mygold >= coinNum  then
        self:requestShoot(group,shootNum)
        return true
    else
        -- local ShopMallController = require("game.shop.ShopMallController")
        -- ShopMallController.showBuyTicketView(ShopMallController.getTicketType().MasterShooter)
        self:showItemGetMethodView()
    end

    return false
end

function MasterArcherMgr:getShootPrice( group )
    local group_str = tostring(group)
    local r = self.m_data and self.m_data.shooterGroupArray and table.find(self.m_data.shooterGroupArray,function ( cur )
        return cur.groupId == group_str
    end)

    if r then
        return tonumber(r.ticketNum)
    else
        local r = {5,10,20}
        return r[group]
    end
end

function MasterArcherMgr:getTicketId(  )
    -- local t_str = self:getCurrentData("ticketId")
    -- return t_str and tonumber(t_str) or 36001349
    return 36001349
end

function MasterArcherMgr:getCurrentData(  )
    return self.m_data
end

function MasterArcherMgr:showItemGetMethodView(  )
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(self:getTicketId()))
end

return MasterArcherMgr