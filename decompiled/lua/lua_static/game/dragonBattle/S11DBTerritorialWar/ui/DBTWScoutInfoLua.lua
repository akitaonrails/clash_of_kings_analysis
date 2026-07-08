-- DBTWScoutInfoLua侦查马车
local DBTWScoutInfoLua = class("DBTWScoutInfoLua", function() return PopupBaseView:create() end)
DBTWScoutInfoLua.__index = DBTWScoutInfoLua
-----------------------------------------------------------------
local WorldScoutDetailCommand = class("WorldScoutDetailCommand",LuaCommandBase)
function WorldScoutDetailCommand.create(index, callBack)
    local ret = WorldScoutDetailCommand.new()
    ret:initWithName("world.scout.detail")
    ret:putParam("point", CCInteger:create(index))
    ret.callBack = callBack
    return ret
end

function WorldScoutDetailCommand:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self.callBack then
        self.callBack(tbl)
    end
    gNotifierCenter:trigger("MsgDragonBattleTWScoutDetail", tbl)
    return true
end
-----------------------------------------------------------------

function DBTWScoutInfoLua:create(param)
	local view = DBTWScoutInfoLua.new()
	Drequire("game.CommonPopup.ScoutInfoLua_ui"):create(view, 1)
	if view:initView(param) == false then
		return nil
	end
  	return view
end

function DBTWScoutInfoLua:initView(param)
    self.param = param
    self.m_cityIndex = param.cityIndex
    self.m_cityType = param.cityType or -1
    self.targetUuid = param.targetUuid
    self.m_mailUid = ""
    self.m_cityInfo = WorldController:call("getCityInfoByIndex", param.cityIndex)
    local nameStr,playerName = self:getNameStr()
    if self.m_cityInfo then
        playerName = self.m_cityInfo.playerName
        local cityTilePoint = WorldController:call("getPointByIndex", tonumber(self.m_cityIndex))
        self.m_point = cityTilePoint
    end
    
    local dict = MailController:call("getDetectMailByName", playerName)
    local data = dictToLuaTable(dict)
    if data then
        self.m_mailUid = data.mailUid
    end
    self:initMailInfo()
    self.m_costFood = 1000

    self:initUI()
    self:reqScoutDetail()
    registerNodeEventHandler(self)
	registerTouchHandler(self)
	return true
end

function DBTWScoutInfoLua:getNameStr()
    local nameStr = ""
    local playerName = ""
    if self.m_cityType == WorldCityType.DB_TERRITORIAL_WAR_CARRIAGE_POINT then
        self.carrCtl = DBTerritorialWarController.getInstance().carrCtl
        local marchInfo = self.carrCtl:getMarchInfo(self.targetUuid)
        if marchInfo then
            playerName = marchInfo.playerName
            if not string.isNilOrEmpty(marchInfo.leagueAsn) then
                nameStr = "(" .. marchInfo.leagueAsn .. ")" .. playerName
            end
        end
    end
    return nameStr,playerName
end

function DBTWScoutInfoLua:reqScoutDetail()
    WorldScoutDetailCommand.create(self.m_cityIndex):send()
end

function DBTWScoutInfoLua:onDetailCallback(tbl)
    local info_uid = ""
    local info_pic = tbl.pic
    local info_picVer = tbl.picVer
    local info_picfraId = tbl.picfraId
    self.point = atoi(tbl.point)
    self.m_costFood = atoi(tbl.scoutCost)
    self.m_costTime = atoi(tbl.scoutTime)/1000
    
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 95)
    self.ui.m_picContainer:removeAllChildren()
    self.ui.m_picContainer:addChild(headIcon)

    self.ui.m_hideNode:setVisible(true)
    self.ui.m_cost:setString(CC_ITOA(self.m_costFood))
    self.ui.m_time:setString(CCCommonUtilsForLua:call("timeLeftToCountDown",  self.m_costTime))
end

function DBTWScoutInfoLua:initUI()
    -- self.ui.m_subNode:setVisible(false)
    self.ui.m_titleNew:setString(_lang("108539"))
    self.ui.m_owner:setString(_lang("108563"))
    self.ui.m_scoutTime:setString(_lang("137425")..":")
    self.ui.m_buttonName:setString(_lang("108539"))
    self.ui.m_country:setString("")
    self.ui.m_information:setString(_lang("108738"))
    
    self:setTargetPos()
    self.ui.m_hideNode:setVisible(false)
    local nameStr = self:getNameStr()
    self.ui.m_name:setString(nameStr)
end

function DBTWScoutInfoLua:setTargetPos()
    local str = ""
    if self.m_point then
        str = getLang("108502",self.m_point.x,self.m_point.y)
    end
    if self.m_cityType == WorldCityType.DB_TERRITORIAL_WAR_CARRIAGE_POINT then
        self.carrCtl = DBTerritorialWarController.getInstance().carrCtl
        local marchInfo = self.carrCtl:getMarchInfo(self.targetUuid)
        local pos = marchInfo:getLocation()
        if pos then
            local point  = WorldController:call("getTilePointByViewPoint", pos)
            str = getLang("108502",point.x,point.y)
        end
    end
    self.ui.m_tilePoint:setString(str)
end

function DBTWScoutInfoLua:initMailInfo()
    local passTime = self:getLastTime()
    local scoutTime = WorldController:call("getInstance"):getProperty("scoutTime")
    if not string.isNilOrEmpty(self.m_mailUid) and passTime < scoutTime * 60  then
        self.ui.m_mailNode:setVisible(true)
        self.ui.m_mailBtnLb:setString(_lang("108804"))
        self.ui.m_scoutNode:setPositionY(self.ui.m_scoutNode:getPositionY() + 50)
        self.entry = scheduleLuaScriptFunc(self, self.onGameTick)
        self:onGameTick(0)
    else 
        self.ui.m_mailNode:setVisible(false)
    end
end

function DBTWScoutInfoLua:getLastTime()
    local timeNow =  WorldController:call("getTime") / 1000
    local scoutTime =  0
    local nameStr = self.playerName or ""
    local dict = MailController:call("getDetectMailByName", nameStr)
    local data = dictToLuaTable(dict)
    if data then
        scoutTime = data.scoutTime
    end
    local lastTime = timeNow - scoutTime
    return lastTime
end

function DBTWScoutInfoLua:onGameTick(dt)
    local lastTime = self:getLastTime()
    if lastTime < 0 then
        unscheduleLuaScriptFunc(self.entry)
		self.entry = nil
    elseif lastTime < 60 then
        self.ui.m_lastScoutTimeLb:setString(_lang_1("108798", CC_ITOA(lastTime)))
    else
        self.ui.m_lastScoutTimeLb:setString(_lang_1("108799", CC_ITOA(lastTime / 60)))
    end
end

function DBTWScoutInfoLua:onEnter()
    gNotifierCenter:listen("MsgDragonBattleTWScoutDetail", self.onDetailCallback, self)
end

function DBTWScoutInfoLua:onExit()
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
    gNotifierCenter:ignoreScope(self)
end

function DBTWScoutInfoLua:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_bg, x, y) then
        self.touchType = 1
    end
    return true
end

function DBTWScoutInfoLua:onTouchMoved(x, y)
end

function DBTWScoutInfoLua:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_bg, x, y)==false then
        PopupViewController:call("removePopupView", self)
    end
end

function DBTWScoutInfoLua:onClickButtonScout()
    local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	local totalFood = resourceInfo:call("totalFood")
    local current = WorldController:call("getCurrentMarchCount")
    local max = WorldController:call("getMaxMarchCount")
    
    -- 是否有空余的行军队列
    if current >= max then
        WorldController:call("showMarchAlert", max)
        return
    end
    
    -- 108654=粮食不足，不能发起侦查
    if totalFood < self.m_costFood then
        CCCommonUtilsForLua:call("flyText", getLang("108654"))
        return
    end
    
    -- 向服务器请求发起侦查行军
    resourceInfo:call("reduceFood", self.m_costFood)
    self:reqWorldMarch(self.m_cityIndex, MarchMethodType.MethodScout)
    CCSafeNotificationCenter:postNotification(MSG_CITY_RESOURCES_UPDATE)
    PopupViewController:call("removePopupView", self)
end

function DBTWScoutInfoLua:onMialBtnCilck()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo then
        MailController:call("showMailPopupFromAnroid", mailInfo, 1) 
        PopupViewController:call("removePopupView", self)          
    end
end

function DBTWScoutInfoLua:reqWorldMarch(index, marchType, res)
    local key = index .. '1021' .. ((marchType + 1) * 1000) .. 'wNSc5Mm8YwiOhAab'
    local md5Key = c_calculateMd5(key)
    local params = {
        {'point', CCInteger:create(atoi(index))},
        {'type', CCInteger:create(atoi(marchType))},
        {'marchKey', CCString:create(md5Key)},
        {'carriageId', CCString:create(self.param.targetUuid)},
    }
    if res then
        table.insert(params, {'res', res})
    end
    utils.requestServer('world.march', params, nil, function ( tbl )
	end )
end

return DBTWScoutInfoLua