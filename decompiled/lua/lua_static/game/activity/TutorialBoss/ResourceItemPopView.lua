-- @Author: yanwei
-- @Date: 2022-08-08 18:18:27
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-08-08 18:18:27
-- 道具资源点菜单 WorldTilePopUp.ccb
local ResourceItemPopView = class('ResourceItemPopView', function()
    return NewBaseTileLuaInfo:call("create")
end
)
local ResourceTileState = {
    ResourceBlank = 0
    ,ResourceSelf = 1
    ,ResourceAlliance = 2
    ,ResourceOther = 3
};

function ResourceItemPopView:create(cityIndex)
    local view = ResourceItemPopView.new()
    if view:initView(cityIndex) then
        return view
    end
end

function ResourceItemPopView:initView( index )
    self:call("setCityIndex", index)
    if self:call("initTile", true) == false then
        return false
    end
    self.m_cityIndex = index
    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then
        return false
    end
    registerNodeEventHandler(self)
    
    self.m_cityInfo = cityInfo
    local luaMap = cityInfo:call("getLuaMap")
    self.m_luaMap = luaMap
    self.m_tileServerId = self.m_cityInfo:getProperty("tileServerId") -- 地块所属服务器ID
    self.m_inSelfServer = WorldController:call("isInSelfServer", self.m_tileServerId) -- 地块是否为当前服务器
    local configId = luaMap.configId
    self.m_resourceCfg = CCCommonUtilsForLua:getPropDictByIdGroup('field_resource', configId)
    self.m_playerUid = self.m_luaMap.uid

    self:updateView()

    self:call("addToParent")

    return true
end

function ResourceItemPopView:updateView()
    local itemId = self.m_resourceCfg.good_id
    self.m_state = self:getState()
    WorldController:call("getInstance"):setProperty("m_alertStateFlag", 0)
    -- playerName
    local playerName =self.m_cityInfo:getProperty('playerName')
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    if(not string.isNilOrEmpty(playerName) and playerName ~= playerInfo:getProperty('name'))then
        self:call('addNameNode')
    end
    -- icon
    self:call('setTitleString', CC_CMDITOA(self.m_resourceCfg.num))
    self:call('setTitleIcon', CCCommonUtilsForLua:call('getIcon', itemId))
    
    --button
    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end
    if not self.m_inSelfServer then
        self:call("setButtonCount", 1)
        if self.m_state == ResourceTileState.ResourceBlank then
            setCallBack(getLang("108730"), 1, self.Information, TileButtonState.ButtonInformation) -- 108730=说明
        else
            setCallBack(getLang("108742"), 1, self.Profile, TileButtonState.ButtonProfile) -- 108742=我的详情
        end
    else
        if self.m_state == ResourceTileState.ResourceSelf then
            self:call("setButtonCount", 2)
            setCallBack(getLang("108730"), 2, self.Information, TileButtonState.ButtonInformation) -- 108730=说明
            setCallBack(getLang("108725"), 3, self.GoHome, TileButtonState.ButtonGoHome) -- 108725=返回
        elseif self.m_state == ResourceTileState.ResourceAlliance then
            self:call("setButtonCount", 2)
            setCallBack(getLang("108721"), 2, self.Profile, TileButtonState.ButtonProfile) -- 108721=领主详情
            setCallBack(getLang("108730"), 3, self.Information, TileButtonState.ButtonInformation) -- 108730=说明
        elseif self.m_state == ResourceTileState.ResourceOther then
            self:call("setButtonCount", 4)
            setCallBack(getLang("108721"), 1, self.Profile, TileButtonState.ButtonProfile) -- 108721=领主详情
            setCallBack(getLang("108723"), 2, self.March, TileButtonState.ButtonMarch) -- 108723=攻击
            setCallBack(getLang("108730"), 3, self.Information, TileButtonState.ButtonInformation) -- 108730=说明
            setCallBack(getLang("108722"), 4, self.Scout, TileButtonState.ButtonScout) -- 108722=侦查
        else
            -- 空
            self:call("setButtonCount", 2)
            setCallBack(getLang("108730"), 2, self.Information, TileButtonState.ButtonInformation) -- 108730=说明
            setCallBack(getLang("108720"), 3, self.Occupy, TileButtonState.ButtonOccupy) -- 108720=占领
        end
    end

end

function ResourceItemPopView:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end

function ResourceItemPopView:Information( )
    -- 说明
    if self.m_state == ResourceTileState.ResourceSelf then
        local view = Drequire("game.activity.TutorialBoss.ResourceItemDetail"):create(self.m_cityIndex, self.m_detailData)
        PopupViewController:addPopupView(view)
    else
        local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("52567020"),{title = getLang(self.m_resourceCfg.desc)})
    PopupViewController:addPopupView(view)
    end

    self:closeTile()
end

function ResourceItemPopView:Profile()
    -- 个人信息
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("RoleInfoView"), "name")
    dict:setObject(CCString:create(self.m_playerUid), "uid")
    LuaController:call("openPopViewInLua", dict)

    self:closeTile()
end

function ResourceItemPopView:Occupy()
    -- 占领
    self:openMarchDeploy4Occupy()

    self:closeTile()
end

function ResourceItemPopView:GoHome()
    -- 返回
    local uuid = WorldController:call("getMyMarchUuidAtIndex", self.m_cityIndex)

    local dict = CCDictionary:create()
    dict:setObject(CCString:create(uuid), "marchId")
    local world = WorldMapView:call("instance")
    if nil == world then
        self:closeTile()
        return
    end
    world:call("afterMarchCancel", dict)
    self:closeTile()
end

function ResourceItemPopView:Scout()
    -- 侦查
    local current = WorldController:call("getCurrentMarchCount")
    local max = WorldController:call("getMaxMarchCount")

    if current >= max then
        WorldController:call("showMarchAlert", max)
    end

    local function doScout(  )
        WorldController:call("openScoutView", self.m_cityIndex)
    end

    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doScout))
    else
        doScout()
    end
    self:closeTile()
end

function ResourceItemPopView:March()
    -- 攻击
    local warningTips = ToolController:call("getBeforeBattleWarning")
    local function doMarch()
        self:openMarchDeploy4Attack()
    end
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doMarch))
    else
        doMarch()
    end
end

function ResourceItemPopView:openMarchDeploy4Occupy()
    -- 部署部队占领
    local uuid = self:getMarchId()
    if uuid ~= "" then
        WorldController:call("getInstance"):setProperty("m_alertStateFlag", 1)
    else
        WorldController:call("getInstance"):setProperty("m_alertStateFlag", 0)
    end

    WorldController:call("openMarchDeploy", self.m_cityIndex, 0)
end

-- 部署部队攻击
function ResourceItemPopView:openMarchDeploy4Attack(extParams)
    WorldController:call("getInstance"):setProperty("m_alertStateFlag", 2)
    WorldController:call("openMarchDeploy", self.m_cityIndex, 0, 0, -1, -1, "", 0, 1, 0, false, 0, 0, -1, false, 0.0, extParams)
end

function ResourceItemPopView:getMarchId(  )
    local marchUuid = ""
    local function func( marchInfo )
        if marchInfo:getProperty("stateType") == MarchStateType.StateMarch
                and marchInfo:getProperty("endPointIndex") == self.m_cityIndex
        then
            marchUuid = marchInfo:getProperty("uuid")
            return false
        end

        return true
    end
    local handler = self:registerHandler(func)
    WorldController:call("dumpMarchInfosForLua", handler)
    return marchUuid
end

function ResourceItemPopView:getState()
    local state = ResourceTileState.ResourceBlank
    local playerInfo = self.m_cityInfo:call("getPlayerInfo")
    local type = playerInfo:getProperty("type")
    local nameStr = self.m_cityInfo:getProperty('playerName')
    if not string.isNilOrEmpty(nameStr) then
        if type == PlayerType.PlayerSelf then
            state = ResourceTileState.ResourceSelf
        elseif type == PlayerType.PlayerAlliance then
            state = ResourceTileState.ResourceAlliance
        elseif type == PlayerType.PlayerOther then
            state = ResourceTileState.ResourceOther
        end
    end
    return state
end

function ResourceItemPopView:updateResource()
    local remainNum = tonumber(self.m_detailData.tq) or 0 --采集开始剩余量 
	local collectTime = tonumber(self.m_detailData.sdt) or 0 --采集开始时间
    collectTime = collectTime/1000
    local totalNum = tonumber(self.m_resourceCfg.num)
    local totalTime = tonumber(self.m_resourceCfg.time)
    local speed = totalNum/totalTime
    local nowTime = getTimeStamp()
    local dt = nowTime-collectTime
    local num = remainNum-speed*dt
    num = math.max(num, 0)
    self:call('setTitleString', CC_CMDITOA(num)) --剩余
    if num<=0 then
        if self.m_entry then
            unscheduleLuaScriptFunc(self.m_entry)
            self.m_entry = nil
        end
    end
end

function ResourceItemPopView:updateDetail()
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
    local remainNum = self.m_detailData.tq
    self:call('setTitleString', CC_CMDITOA(remainNum))
    if self.m_state ~= ResourceTileState.ResourceBlank then
        self.m_entry = scheduleLuaScriptFunc(self, self.updateResource)
    end
end

function ResourceItemPopView:onWorldDetail( dict )
	-- body
	if dict == nil then
        return
    end
    dict = tolua.cast(dict, "CCDictionary")
    local data = dictToLuaTable(dict)
    self.m_detailData = data
    self.m_playerUid = data.uid
    self:updateDetail()
end

function ResourceItemPopView:onEnter()
    registerScriptObserver(self, self.onWorldDetail, "GET_WORLD_DETAIL_CMD_BACK")
    --点击详情   
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.m_cityIndex, self.m_cityInfo:getProperty("tileServerId"))
    cmd:send()
end

function ResourceItemPopView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
end


function OpenResourceItemTile(cityIndex)
    local view = ResourceItemPopView:create(cityIndex)
    return view
end

return ResourceItemPopView