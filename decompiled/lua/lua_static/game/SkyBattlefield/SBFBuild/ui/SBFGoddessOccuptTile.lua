local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController")
SBFGoddessOccuptTile = class("SBFGoddessOccuptTile", function()
    return NewBaseTileLuaInfo:call("create")
end
)

function SBFGoddessOccuptTile:create( index )
    local tile = SBFGoddessOccuptTile.new(index)
    if tile:initView(index) then
        return tile
    end
end

function SBFGoddessOccuptTile:ctor(index)
    self.cityIndex = index
end

function SBFGoddessOccuptTile:initView( index )
    self:call("setCityIndex", index)
    if self:call("initTile", true) == false then return false  end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then return false end

    self.cityInfo = cityInfo
    self.luaMap = cityInfo:call("getLuaMap")
    -- dump(self.luaMap)
   
    if  tonumber(self.luaMap["sky_build_state"]) ==   skyController .BuildState.destroy then 
        return false 
    end 

    self.dataBack = false
    registerNodeEventHandler(self)
    self:call("addToParent")
    self:refreshView()

    return true
end

function SBFGoddessOccuptTile:onEnter()

end

function SBFGoddessOccuptTile:onExit()
   
end

function SBFGoddessOccuptTile:refreshView()
   
    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end
    
    self:call("setButtonCount", 0)
    -- if self.luaMap.sky_can_fight == "0" then 
    --     self:call("setButtonCount", 0)
    --     return 
    -- end 
   
end

function SBFGoddessOccuptTile:clickDetail()
	-- 详情
    local cmdData = {}
    cmdData.index = 2
    cmdData.type = 3
    SBFMController.getInstance():test(cmdData)
    self:closeTile()
end

function SBFGoddessOccuptTile:clickTroopDetail( ... )
    -- 部队详情
    -- SoundController:call("playEffects", Music_Sfx_click_button)
    
    local uuid = ""
    local marchInfo = WorldController:call("getInstance"):getProperty("m_marchInfo")
    for k, v in pairs(marchInfo) do
        if v:getProperty("ownerType") == PlayerType.PlayerSelf and v:getProperty("endPointIndex") == self.cityIndex then
            uuid = v:getProperty("uuid")

            if v:getProperty("teamUid") ~= "" then
                uuid = v:getProperty("teamUid")
            end
        end
    end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("TroopBuildingDetailView"), "name")
    dict:setObject(CCString:create(uuid), "uuid")--marchId
    dict:setObject(CCString:create(tostring(self.cityIndex)), "pointId")
    LuaController:call("openPopViewInLua", dict)
    self:closeTile()
end
function SBFGoddessOccuptTile:clickTeamHelp( ... )
    local function doTeamWar(  )
        local FactionRallyView = Drequire('game.NewWorld.FactionRallyView')
        local view = FactionRallyView:create(self.cityIndex, MarchMethodType.METHOD_CLASH_CIV_ATTACK)
        PopupViewController:addPopupView(view)
        self:closeTile()
    end

    local cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    local isOpen = self.m_ctrl:isViewOpen()

    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doTeamWar))
    else
        doTeamWar()
    end
end

function SBFGoddessOccuptTile:goHome()
    local uuid = WorldController:call("getMyMarchUuidAtIndex", self.cityIndex)
    if uuid == "" then
        dump("occur error")
        return 
    end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(uuid)), "marchId")
    WorldMapView:call("afterMarchCancel", dict)

    self:closeTile()
end


function SBFGoddessOccuptTile:clickDetect( ... )
    -- 侦查
    -- 破罩
    local detect = function ()
        WorldController:call("openScoutView", self.cityIndex)
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(detect))
    else
        detect()
    end
    self:closeTile()
end

function SBFGoddessOccuptTile:onClickSurpport( ... )
    local function doMarch()
        SoundController:call("playEffects", Music_Sfx_click_button)
        YuanJunTipView:call("openYuanYunView", self.cityIndex, self.m_cityInfo:getProperty("luaType"), 0)
        self:closeTile()
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    local cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    local isOpen = self.m_ctrl:isViewOpen()

    if warningTips ~= "" then
         YesNoDialog:call("show", warningTips, cc.CallFunc:create(doMarch))
    else
        doMarch()
    end
end

function SBFGoddessOccuptTile:clickDeclareWar( ... )
    self:clickTeamHelp()
end

function SBFGoddessOccuptTile:clickAttack()
    local warningTips = ToolController:call("getBeforeBattleWarning")
    local function doMarch()
        WorldController:call("openMarchDeploy", self.cityIndex, 1, 0, MarchMethodType.MethodBattle)
        self:closeTile()
    end
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doMarch))
    else
        doMarch()
    end
end
function SBFGoddessOccuptTile:Occupy()
    -- 占领
    WorldController:call("openMarchDeploy", self.cityIndex, 1, 0, MarchMethodType.WORLD_TERRITORY_RESOURCE)
    self:closeTile()
end


function SBFGoddessOccuptTile:scout()
    local cmdData = {}
    cmdData.index = 2
    cmdData.type = 3
    SBFMController.getInstance():test(cmdData)
    self:closeTile()

    -- if CCCommonUtilsForLua:isFunOpenByKey("bodyguard") then
    --     if not GlobalData:call("getPlayerInfo"):call("isInAlliance") then
    --         CCCommonUtilsForLua:call("flyHint", "", "", getLang("133032"))
    --         self:closeTile()
    --         return
    --     end

    --     local index = atoi(self.luaMap.index)
    --     SBFEController.getInstance():scout(index, nil, getLang(StationName[index]))
    -- else
    --     CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    -- end
    self:closeTile()
end

function SBFGoddessOccuptTile:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    
    self:call("closeThis")
end
