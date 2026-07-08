local BarracksStatus = {
    wild_new        = 1,    -- 新营地
    wild_attack     = 2,    -- 已被攻打过
    occupy          = 3,    -- 被占领
}

NationalWarResourcePopView = class("NationalWarResourcePopView",function()
    return NewBaseTileLuaInfo:call("create")
end
)

function NationalWarResourcePopView:create( index )
    local ret = NationalWarResourcePopView.new()
    if ret:initView(index) == false then
        ret = nil
    end
    return ret
end

--- "@@ luaMap" = {
---     "campId"              = "30390001"
---     "flushTime"           = "1527753211904.0"
---     "lastCampIncomeTimes" = "4"
---     "resLevel"            = "2"
---     "startOccupyTime"     = "1527735910400.0"
---     "uid"                 = "14552000421"
--- }

function NationalWarResourcePopView:initView( index )
    Dprint("@@ NationalWarResourcePopView:initView".. tostring(index))
    self.cityIndex = index
    self:call("setCityIndex", index)
    CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_2_face")
    if self:call("initTile", true) == false then
        return false
    end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then
        return false
    end
    self.m_cityInfo = cityInfo
    self.nwCtl = require("game.NationalWar.NationalWarController")
    self.tileServerId = self.m_cityInfo:getProperty("tileServerId") -- 地块所属服务器ID
    self.inSelfServer = WorldController:call("isInSelfServer", self.tileServerId) -- 地块是否为当前服务器

    local luaMap = cityInfo:call("getLuaMap")
    dump(luaMap,"@@ luaMap1111111")
    self.m_luaMap = luaMap
    self:initNodeEvent()
    self:call("addToParent")
    self:refreshView()
    return true
end

function NationalWarResourcePopView:initNodeEvent()
    local function onNodeEvent(event)
        Dprint("@@ onNodeEvent",event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end

function NationalWarResourcePopView:getData(ref)
    
    if ref == nil then return end
    local data = dictToLuaTable(ref)
    
    dump(data,"@@ NationalWarResourcePopView")

    local isInWorld = WorldController:call("getInstance"):getProperty("isInWorld")
    if not isInWorld then return end

    if data.ekResCount and data.ekPlunderCount then
        self.ekResCount = atoi(data.ekResCount)
        self.ekPlunderCount = atoi(data.ekPlunderCount)
        self.ekResMax = atoi(data.ekResMax)
    else
        self.ekResCount = atoi(data.saResCount)
        self.ekPlunderCount = atoi(data.saPlunderCount)
        self.ekResMax = atoi(data.saResMax)
        self.saResEcCount = atoi(data.saResEcCount)
        self.saResEcMax = atoi(data.saResEcMax)
        self.saEcItem = data.ecIt
    end
    
    --622004=每日剩余采集次数:{0}
    --52082013=每日剩余掠夺次数:{0}
    local str1 = getLang("52082013", tostring(self.ekPlunderCount))
    local str2 = getLang("622004", tostring(self.ekResCount))
    local posX = 90
    if CCCommonUtilsForLua:isFunOpenByKey("ek_plunder") 
    and not self.nwCtl:isNewSeaWar() then
        self:call("setAllianceString", str1 .. "\n" .. str2) 
    else
        -- self:call("setAllianceString", str2) 
        local lbl = cc.LabelTTF:create(str2, "Helvetica", 18)
        posX = lbl:getContentSize().width / 2 + 5
        lbl:setPosition(cc.p(-15, -110))
        self:call("addNewNodeToRootNode", lbl)
    end

    if self.saResEcMax > 0 then
        local extNode = cc.Node:create()
        self:call("addNewNodeToRootNode", extNode)
        local config = {
            "ICON_jiahao.png",
            cc.size(32,32),
            18,
            "",
            handler(self,self.addAttactTimes),
            cc.p(posX, -108)
        }
        local btn = utils.makeControlBtn( {config[1],config[2],config[3],config[4]}, config[5] )
        btn:setPosition(config[6])
        btn.m_oriPos = config[6]
        extNode:addChild(btn)
    end
end

function NationalWarResourcePopView:addAttactTimes()
    self:closeTile()
    local params = {
		saEcCount = self.saResEcCount,
		saEcMax = self.saResEcMax,
		saEcItem = self.saEcItem,
		typeStr = "res",
		type = 1
	}
	local view = Drequire("game.seaWar.boss.SeaWarAttactTimesGetView"):create(params)
    PopupViewController:addPopupView(view)
end

function NationalWarResourcePopView:onEnter()
    registerScriptObserver(self, self.getData, "GET_WORLD_DETAIL_CMD_BACK")

    Dprint("@@ WorldDetailCommand send",self.m_cityInfo:getProperty("tileServerId"))
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.m_cityInfo:getProperty("tileServerId"))
    cmd:send()
end

function NationalWarResourcePopView:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

function NationalWarResourcePopView:refreshView()

    local status = BarracksStatus.wild_new

    local playerInfo = self.m_cityInfo:call("getPlayerInfo")
    --dump(playerInfo, "@@ refreshView")
    local type = playerInfo:getProperty("type")
    Dprint("@@ NationalWarResourcePopView:refreshView - ",type)         

    WorldController:call("getInstance"):setProperty("m_alertStateFlag", 0)

    if tonumber(self.m_luaMap.startOccupyTime) <= 0 then
        status = BarracksStatus.wild_new
    elseif tonumber(self.m_luaMap.startOccupyTime) > 0 then
        if type == PlayerType.PlayerNone then
            status = BarracksStatus.wild_attack
        else
            status = BarracksStatus.occupy
        end
    end

    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end


    if self.inSelfServer == false then
        self:call("setButtonCount", 1) -- 守军详情，占领收益， 攻击
        setCallBack(getLang("102271"), 1, self.Information, TileButtonState.ButtonInformation) -- 守军详情 102271=详情
    else
        if status == BarracksStatus.wild_new then
            self:call("setButtonCount", 3) -- 守军详情，占领收益， 攻击
            setCallBack(getLang("9200842"), 1, self.Barracks_Reward, TileButtonState.ButtonBarracks_Reward) -- 占领收益 9200842=采集奖励
            setCallBack(getLang("102271"), 2, self.Information, TileButtonState.ButtonInformation) -- 守军详情 102271=详情
            setCallBack(getLang("103600"), 3, self.March, TileButtonState.ButtonMarch) -- 攻击 103600=攻击

        elseif status == BarracksStatus.wild_attack then
            self:call("setButtonCount", 2) -- 守军详情，占领收益，占领
            setCallBack(getLang("9200842"), 2, self.Barracks_Reward, TileButtonState.ButtonBarracks_Reward) -- 占领收益 9200842=采集奖励
            setCallBack(getLang("108720"), 3, self.March, TileButtonState.ButtonOccupy) -- 108720=占领

        elseif status == BarracksStatus.occupy then
            -- 自己占领
            if type == PlayerType.PlayerSelf then
                self:call("setButtonCount", 3)
                setCallBack(getLang("9200842"), 1, self.Barracks_Reward, TileButtonState.ButtonBarracks_Reward) -- 占领收益 9200842=采集奖励
                setCallBack(getLang("108724"), 2, self.TroopView, TileButtonState.ButtonViewTroop) -- 108724=部队详情
                setCallBack(getLang("108572"), 3, self.GoHome, TileButtonState.ButtonGoHome) -- 108572=返回

            elseif type == PlayerType.PlayerAlliance 
                or type == PlayerType.PlayerTeamMate then
                self:call("setButtonCount", 2)
                setCallBack(getLang("9200842"), 2, self.Barracks_Reward, TileButtonState.ButtonBarracks_Reward) -- 占领收益 9200842=采集奖励
                setCallBack(getLang("108721"), 3, self.LordInfo, TileButtonState.ButtonordLord) -- 108721=领主详情

            elseif type == PlayerType.PlayerOther then
                -- 敌方占领 领主详情，侦查，占领收益，攻击
                self:call("setButtonCount", 4)
                setCallBack(getLang("108721"), 2, self.LordInfo, TileButtonState.ButtonordLord) -- 108721=领主详情
                setCallBack(getLang("103600"), 3, self.MarchOtherPlayer, TileButtonState.ButtonMarch) -- 103600=攻击
                setCallBack(getLang("9200842"), 4, self.Barracks_Reward, TileButtonState.ButtonBarracks_Reward) -- 9200842=采集奖励
                setCallBack(getLang("108722"), 5, self.Scout, TileButtonState.ButtonScout) -- 108722=侦查

                if CCCommonUtilsForLua:isFunOpenByKey("ek_plunder") 
                and not self.nwCtl:isNewSeaWar() then
                    local function callback() self:Plunder() end
                    self:call("addOneButton", getLang("52082012"), TileButtonState.ButtonEkPlunder, cc.CallFunc:create(callback))
                end
            end
        end
    end
    
end

-- 部队详情
function NationalWarResourcePopView:TroopView()
    WorldController:call("openViewTroopInfo",self.cityIndex)
    self:closeTile()
end

function NationalWarResourcePopView:Barracks_Reward( )

    local playerInfo = self.m_cityInfo:call("getPlayerInfo")
    local type = playerInfo:getProperty("type")

    local view = Drequire("game.NationalWar.NationalWarResCollectRewardView"):create(self.m_luaMap)
    PopupViewController:addPopupView(view)
    self:closeTile()
end

function NationalWarResourcePopView:Information( )
    local view = Drequire("game.NationalWar.NationalWarResourceDetailView"):create(self.m_luaMap)
    PopupViewController:addPopupView(view)
    self:closeTile()
end

function NationalWarResourcePopView:LordInfo()

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("GeneralsPopupView"), "name")
    dict:setObject(CCString:create(self.m_luaMap.uid), "uid")
    LuaController:call("openPopViewInLua", dict)
    self:closeTile()
end

-- 侦查
function NationalWarResourcePopView:Scout()
    local current = WorldController:call("getCurrentMarchCount")
    local max = WorldController:call("getMaxMarchCount")

    if current >= max then
        WorldController:call("showMarchAlert", max)
    end

    local function doScout(  )
        WorldController:call("openScoutView", self.cityIndex)
    end

    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doScout))
    else
        doScout()
    end
    self:closeTile()
end

function NationalWarResourcePopView:getMarchId(  )
    local marchUuid = ""
    local function func( marchInfo )
        if marchInfo:getProperty("stateType") == MarchStateType.StateMarch
                and marchInfo:getProperty("endPointIndex") == self.cityIndex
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

-- 部署部队占领
function NationalWarResourcePopView:openMarchDeploy4Occupy()
    local uuid = self:getMarchId()
    if uuid ~= "" then
        WorldController:call("getInstance"):setProperty("m_alertStateFlag", 1)
    else
        WorldController:call("getInstance"):setProperty("m_alertStateFlag", 0)
    end

    WorldController:call("openMarchDeploy", self.cityIndex, 0)
end

-- 部署部队攻击
function NationalWarResourcePopView:openMarchDeploy4Attack(extParams)
    WorldController:call("getInstance"):setProperty("m_alertStateFlag", 2)
    WorldController:call("openMarchDeploy", self.cityIndex, 0, 0, -1, -1, "", 0, 1, 0, false, 0, 0, -1, false, 0.0, extParams)
end

-- 攻击野怪,占领
function NationalWarResourcePopView:March()
    if self.ekResCount then
        if self.ekResCount > 0 then
            self:openMarchDeploy4Occupy()
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("622005")) --622005=次数不足
        end
        self:closeTile()
    end
end

-- 攻击占领玩家
function NationalWarResourcePopView:MarchOtherPlayer( )
    if self.ekResCount then
        if self.ekResCount > 0 then
            self:openMarchDeploy4Attack(nil)
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("622005")) --622005=次数不足
        end
        self:closeTile()
    end
end

function NationalWarResourcePopView:GoHome()
    local uuid = WorldController:call("getMyMarchUuidAtIndex", self.cityIndex)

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

-- 掠夺
function NationalWarResourcePopView:Plunder()
    if self.ekPlunderCount then
        if self.ekPlunderCount > 0 then
            local extParams = CCDictionary:create()
            extParams:setObject(CCString:create(1), "ekPlunder")
            self:openMarchDeploy4Attack(extParams)
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("622005")) --622005=次数不足
        end
        self:closeTile()
    end
end

function NationalWarResourcePopView:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end
