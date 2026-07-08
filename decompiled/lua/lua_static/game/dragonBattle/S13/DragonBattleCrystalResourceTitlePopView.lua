-- 巨龙晶矿资源点菜单
DragonBattleCrystalResourceTitlePopView = class("DragonBattleCrystalResourceTitlePopView",function()
    return NewBaseTileLuaInfo:call("create")
end)

function DragonBattleCrystalResourceTitlePopView:create( index )
    local ret = DragonBattleCrystalResourceTitlePopView.new()
    if ret:initView(index) == false then
        ret = nil
    end
    return ret
end

function DragonBattleCrystalResourceTitlePopView:initView( index )
    self.dbs13ctrl = require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance()
    self.dbCrystalCtrl = require("game.dragonBattle.DragonBattleCrystalController").getInstance()

    self.cityIndex = index
    self.matchType = MarchMethodType.DRAGON_BATTLE_GAIN_CRYSTAL
    self:call("setCityIndex", index)
    if self:call("initTile", true) == false then
        return false
    end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then
        return false
    end
    self.m_cityInfo = cityInfo
    local luaMap = cityInfo:call("getLuaMap")
    self.m_luaMap = luaMap
    self.m_crystalValue = luaMap.crystalValue

    local cfgStr = CCCommonUtilsForLua:getPropByIdGroup("data_config", "dragon_S13", "k4")
    local tmpVec = string.split(cfgStr, "|")
    self.m_tipDesc = tmpVec[1] or "53139825"
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR 
		or serverType == ServerType.SERVER_DRAGON_PLAYOFF_TERRITORIAL_WAR then
        self.m_tipDesc = tmpVec[3] or "53139897"   
    end

    self.dataBack = false
    self:initNodeEvent()
    self:call("addToParent")
    self:refreshView(nil)
    return true
end

function DragonBattleCrystalResourceTitlePopView:initNodeEvent()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end

function DragonBattleCrystalResourceTitlePopView:onEnter()
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.m_cityInfo:getProperty("tileServerId"))
    cmd:send()
end

function DragonBattleCrystalResourceTitlePopView:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

function DragonBattleCrystalResourceTitlePopView:refreshDetail(ref)
    local data = dictToLuaTable(ref)
    if ref == nil then
        return
    end
    
    local isInWorld = WorldController:call("getInstance"):getProperty("isInWorld")
    if not isInWorld then 
        return 
    end
    local crystalValue = data.dragonBattleCrystal and data.dragonBattleCrystal.crystalValue or nil
    if crystalValue then
        self.m_crystalValue = crystalValue 
    end

    self:refreshView()
end

function DragonBattleCrystalResourceTitlePopView:refreshView()
    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end

    if require("game.dragonBattle.DragonBattleOBController").getInstance():isNewOBOpen() then
        self:call("setButtonCount", 1)
        setCallBack(getLang("102271"), 1, self.clickInfo, TileButtonState.ButtonInformation) --详情
    else
        self:call("setButtonCount", 2)
        setCallBack(getLang("102271"), 2, self.clickInfo, TileButtonState.ButtonInformation) --详情
        setCallBack(getLang("115386"), 3, self.clickGather, TileButtonState.ButtonGather) -- 115386=采集
    end

    -- icon
    local pic = self.dbs13ctrl:getCrystalPic()
    self:call('setTitleString', CC_CMDITOA(self.m_crystalValue))
    self:call('setTitleIcon', pic)
end

function DragonBattleCrystalResourceTitlePopView:clickInfo()
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(self.m_tipDesc))
	PopupViewController:addPopupView(view)
    self:closeTile()
end

function DragonBattleCrystalResourceTitlePopView:clickGather()
    self.dbCrystalCtrl:reqGather(self.cityIndex)
    self:closeTile()
end

function DragonBattleCrystalResourceTitlePopView:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end