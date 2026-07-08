CraftBuildingTile = class("CraftBuildingTile", 
    function()
        return NewBaseTileLuaInfo:call("create")
    end
)

function CraftBuildingTile:create( index )
    local tile = CraftBuildingTile.new(index)
    if tile:initView(index) then
        return tile
    end
end

function CraftBuildingTile:ctor(index)
    self.ctrl = require("game.worldCraft.battle.WorldCraftController").getInstance()
    self.cityIndex = index
    --能否攻击
    self.canFight = false
    --所属阵营
    self.camp = 0
end

function CraftBuildingTile:initView( index )
    self:call("setCityIndex", index)
    if self:call("initTile", true) == false then return false  end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then return false end

    self.cityInfo = cityInfo

    registerNodeEventHandler(self)
    self:call("addToParent")
    self:setVisible(false)

    return true
end

function CraftBuildingTile:onEnter()
    registerScriptObserver(self, self.refreshView, "GET_WORLD_DETAIL_CMD_BACK")

    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.cityInfo:getProperty("tileServerId"))
    cmd:send()
end

function CraftBuildingTile:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

function CraftBuildingTile:refreshView(params)
    self:setVisible(true)

    local data = dictToLuaTable(params)
    self.camp = atoi(data.camp)
    self.canFight = (data.canFight == "1")
    --占领者uid
    self.uid = data.uid or ""
    --占领者小队uuid
    self.teamUuid = data.teamUuid or ""

    dump(data, "CraftBuildingTile:refreshView")

    local mineUid = PlayerInfoController:getUid()
    
    if self.uid == "" and self.teamUuid == "" then
        self.ownerType = PlayerType.PlayerNone
    elseif mineUid == self.uid then
        self.ownerType = PlayerType.PlayerSelf
    elseif self.ctrl:isTeamMine(self.teamUuid) then
        self.ownerType = PlayerType.PlayerTeamMate
    else
        self.ownerType = PlayerType.PlayerOther
    end

    --是否能集结
    local watchTowerEnabel = FunBuildController:call("isExistBuildByTypeLv", 417000, 2)

    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end

    if self.ownerType == PlayerType.PlayerNone then
        -- if self.canFight then
            self:call("setButtonCount", 3)
            setCallBack(getLang("110076"), 2, self.information, TileButtonState.ButtonInformation) 
            setCallBack(getLang("108726"), 3, self.rally, TileButtonState.ButtonRally)
            setCallBack(getLang("108720"), 1, self.attack, TileButtonState.ButtonOccupy)
        -- else
        --     self:call("setButtonCount", 1)
        --     setCallBack(getLang("110076"), 1, self.information, TileButtonState.ButtonInformation) 
        -- end
            if not self.canFight then
                self:call("setButtonEnable", 1, false)
                self:call("setButtonEnable", 3, false)
            end
    elseif self.ownerType == PlayerType.PlayerSelf or self.ownerType == PlayerType.PlayerTeamMate then
        local marchUuid = WorldController:call("isSelfMarchAtCityIndex", self.cityIndex)
        if marchUuid == "" then
            self:call("setButtonCount", 3)
            setCallBack(getLang("110076"), 2, self.information, TileButtonState.ButtonInformation)
            -- setCallBack(getLang("108724"), 3, self.troopView, TileButtonState.ButtonViewTroop)
            setCallBack(getLang("108728"), 3, self.support, TileButtonState.ButtonSupport)
            setCallBack(getLang("110067"), 1, self.rally, TileButtonState.ButtonRally)
        else
            self:call("setButtonCount", 5)
            setCallBack(getLang("623934"), 1, self.homeback, TileButtonState.ButtonGoHome)
            setCallBack(getLang("110076"), 2, self.information, TileButtonState.ButtonInformation)
            setCallBack(getLang("108724"), 3, self.troopView, TileButtonState.ButtonViewTroop)
            setCallBack(getLang("108728"), 4, self.support, TileButtonState.ButtonSupport)
            setCallBack(getLang("110067"), 5, self.rally, TileButtonState.ButtonRally)

        end
    else 
        if watchTowerEnabel then
            -- if self.canFight then
                self:call("setButtonCount", 4)
                setCallBack(getLang("110076"), 2, self.information, TileButtonState.ButtonInformation)
                setCallBack(getLang("108726"), 3, self.rally, TileButtonState.ButtonRally)
                setCallBack(getLang("108607"), 4, self.attack, TileButtonState.ButtonMarch)
                setCallBack(getLang("108539"), 5, self.scout, TileButtonState.ButtonScout)
            -- else
            --     self:call("setButtonCount", 1)
            --     setCallBack(getLang("110076"), 1, self.information, TileButtonState.ButtonInformation) 
            -- end
                if not self.canFight then
                    self:call("setButtonEnable", 3, false)
                    self:call("setButtonEnable", 4, false)
                    self:call("setButtonEnable", 5, false)
                end
        else
            -- if self.canFight then
                self:call("setButtonCount", 3)
                setCallBack(getLang("110076"), 2, self.information, TileButtonState.ButtonInformation)
                setCallBack(getLang("108726"), 3, self.rally, TileButtonState.ButtonRally)
                setCallBack(getLang("108607"), 1, self.attack, TileButtonState.ButtonMarch)
            -- else
            --     self:call("setButtonCount", 1)
            --     setCallBack(getLang("110076"), 1, self.information, TileButtonState.ButtonInformation) 
            -- end
                if not self.canFight then
                    self:call("setButtonEnable", 1, false)
                    self:call("setButtonEnable", 3, false)
                end
        end
    end
end

function CraftBuildingTile:attack()
    local curTime = getWorldTime()
    local protectTime = ActivityController:call("getInstance"):getProperty("ckfProtectTime")
    if curTime < protectTime then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000780"))
        self:closeTile()
        return
    end

    if self.canFight then
        WorldController:call("openMarchDeploy", self.cityIndex, 1, 0, MarchMethodType.MethodTeamRally, -1)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000777"))
    end
    self:closeTile()
end

function CraftBuildingTile:homeback()
    local marchUuid = WorldController:call("isSelfMarchAtCityIndex", self.cityIndex)
    if marchUuid ~= "" then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(marchUuid), "marchId")
        
        
        local world = WorldMapView:call("instance")
        if nil == world then
            self:closeTile()
            return
        end
        world:call("afterMarchCancel", dict)
    end
    self:closeTile()
end

function CraftBuildingTile:information()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(self.cityIndex)), "cityIndex")
    dict:setObject(CCString:create("WarBuildInfoPopUpView"), "name")
    LuaController:call("openPopViewInLua", dict)

    self:closeTile()
end

function CraftBuildingTile:support()
    YuanJunTipView:call("openYuanYunView", self.cityIndex, WorldCityType.craft_building, 0)
    self:closeTile()
end

function CraftBuildingTile:scout()
    if self.canFight then
        WorldController:call("openScoutView", self.cityIndex)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000778"))
    end
    self:closeTile()
end

function CraftBuildingTile:rally()
    local curTime = getWorldTime()
    local protectTime = ActivityController:call("getInstance"):getProperty("ckfProtectTime")
    if curTime < protectTime then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000780"))
        self:closeTile()
        return
    end
    
    if self.canFight then
        AllianceManager:call("openAllianceMassView",self.cityIndex)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000777"))
    end
    self:closeTile()
end

function CraftBuildingTile:troopView()
    WorldController:call("openViewTroopInfo",self.cityIndex)
    self:closeTile()
end

function CraftBuildingTile:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    
    self:call("closeThis")
end
