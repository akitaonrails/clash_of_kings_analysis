--大资源框
local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController")

SBFBigResourceTile = class("SBFBigResourceTile", function()
    return NewBaseTileLuaInfo:call("create")
end
)

function SBFBigResourceTile:create( index )
    local tile = SBFBigResourceTile.new(index)
    if tile:initView(index) then
        return tile
    end
end

function SBFBigResourceTile:ctor(index)
    self.cityIndex = index
end

function SBFBigResourceTile:initView( index )
    self:call("setCityIndex", index)
    if self:call("initTile", true) == false then return false  end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then return false end

    self.cityInfo = cityInfo
    self.luaMap = cityInfo:call("getLuaMap")
    -- 可否能援助
    self.canReplenishTroops = true  
    -- dump(self.luaMap)
    self.myCampId = tonumber(skyController.getInstance().myCampId) 
    --如果还没有被占领 那默认为自己阵营
    self.buildCampId =  skyController.getInstance():getBuildCampId(self.luaMap)
    self.dataBack = false
    registerNodeEventHandler(self)
    self:call("addToParent")
    self:refreshView()
    self:createShareBtn()
    return true
end

function SBFBigResourceTile:createShareBtn()
    local point = WorldController:call("getPointByIndex", tonumber(self.cityIndex))
    local menuItem = SBFEController.getInstance():getShareButton(point,0)
    self:call("addNewNodeToRootNode", menuItem)
end

function SBFBigResourceTile:onEnter()
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.cityInfo:getProperty("tileServerId"))
    cmd:send()
end

function SBFBigResourceTile:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

function SBFBigResourceTile:refreshDetail(ref)
    local data = dictToLuaTable(ref)
    if ref == nil then
        return
    end
    
    local isInWorld = WorldController:call("getInstance"):getProperty("isInWorld")
    if not isInWorld then 
        return 
    end
    
    if not skyController.getInstance():checkBuidId(self.luaMap.sky_build_id) then
        return 
    end
    local uidList = string.split(data.ownerList,";")
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local info_uid = playerInfo:getProperty("uid")
    for key, v in pairs(uidList) do
        if v == info_uid  then
            self.canReplenishTroops = false
            break
        end
    end
    self:refreshView()
 end 

function SBFBigResourceTile:refreshView()
    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end
    
    if self.luaMap.sky_can_fight == "0" then 
        self:call("setButtonCount", 1)
        setCallBack(getLang("115331"), 1, self.clickDetail, TileButtonState.ButtonInformation)
        return 
    end 
    -- 是否可集结
    local canAssemble = skyController.getInstance():checkCampAssemble()
    if  self.buildCampId == -1 then 
        local count = canAssemble and 4 or 3
        self:call("setButtonCount", count) 
        setCallBack(getLang("115331"), 2, self.clickDetail, TileButtonState.ButtonInformation)
        setCallBack(getLang("108722"), 1, self.clickDetect, TileButtonState.ButtonScout)--侦查
        setCallBack(getLang("108723"), 3, self.clickAttack, TileButtonState.ButtonMarch)-- 攻击
        if canAssemble then 
            setCallBack(getLang("80000263"), 4, self.clickTeamHelp, TileButtonState.ButtonKingdomRally)--宣战
        end 

    else 
        if   self.myCampId == self.buildCampId then --确定的建筑阵营 then
            -- 自己方
            -- if WorldController:call("isHasMyMarchAtIndex", self.cityIndex) then
            if self.canReplenishTroops then
                local count = canAssemble and 4 or 3
                self:call("setButtonCount", count)  
                setCallBack(getLang("115331"), 2, self.clickDetail, TileButtonState.ButtonInformation)
                setCallBack(getLang("9711735"), 1, self.clickTroopDetail, TileButtonState.ButtonCOSSoldireInfo)--部队详情
                setCallBack(getLang("108728"), 3, self.onClickSurpport, TileButtonState.ButtonSupport) -- 士兵援助
                if canAssemble  then 
                    setCallBack(getLang("80000263"), 4, self.clickTeamHelp, TileButtonState.ButtonKingdomRally)--组队援助
                end 
            else
               
                self:call("setButtonCount", 2)
                setCallBack(getLang("115331"), 2, self.clickDetail, TileButtonState.ButtonInformation)
                setCallBack(getLang("9711735"), 3, self.clickTroopDetail, TileButtonState.ButtonCOSSoldireInfo)--部队详情
                --setCallBack(getLang("80000263"), 3, self.clickTeamHelp, TileButtonState.ButtonKingdomRally)--组队援助
            end         
        else
            local count = canAssemble and 4 or 3
            self:call("setButtonCount", count)
            setCallBack(getLang("115331"), 2, self.clickDetail, TileButtonState.ButtonInformation)
            setCallBack(getLang("108722"), 1, self.clickDetect, TileButtonState.ButtonScout)--侦查
            setCallBack(getLang("108723"), 3, self.clickAttack, TileButtonState.ButtonMarch)-- 攻击
            if canAssemble then 
                setCallBack(getLang("80000263"), 4, self.clickTeamHelp, TileButtonState.ButtonKingdomRally)--宣战
            end
        end  
    end 

   
end


function SBFBigResourceTile:clickDetail()
	-- 详情
    local data = {}
    data.cityInfo = self.cityInfo
    skyController.getInstance():openSkyWarInfoView(1,data)
    self:closeTile()
end

function SBFBigResourceTile:clickTroopDetail( ... )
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
function SBFBigResourceTile:clickTeamHelp( ... )
    local function rally()
        
        local data = {}
        data.type =   WorldCityType.SKYBATTLEFIELD_BIG_RESOURCE
        data.index =  self.cityIndex
        data.config = self.luaMap
     
        
        local view = Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyAssembleView"):create(1,data)
         PopupViewController:addPopupView(view)

        -- AllianceManager:call("openAllianceMassView",self.cityIndex,3)
        self:closeTile()
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" and not CCCommonUtilsForLua:isFunOpenByKey("neutral_attack_protect_palace") then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(rally))
    else
        rally()
    end
end

function SBFBigResourceTile:goHome()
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


function SBFBigResourceTile:clickDetect( ... )
    -- 侦查
    -- 破罩

    local current = WorldController:call("getCurrentMarchCount")
    local max = WorldController:call("getMaxMarchCount")

    if current >= max then
        WorldController:call("showMarchAlert", max)
        self:closeTile()
        return 
    end
    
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

function SBFBigResourceTile:onClickSurpport( ... )
    local function doMarch()
        SoundController:call("playEffects", Music_Sfx_click_button)
        YuanJunTipView:call("openYuanYunView", self.cityIndex, self.cityInfo:getProperty("luaType"), 0)
        self:closeTile()
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    local cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
  
    if warningTips ~= "" then
         YesNoDialog:call("show", warningTips, cc.CallFunc:create(doMarch))
    else
        doMarch()
    end
end

function SBFBigResourceTile:clickDeclareWar( ... )
    self:clickTeamHelp()
end

function SBFBigResourceTile:clickAttack()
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
function SBFBigResourceTile:Occupy()
    -- 占领
    WorldController:call("openMarchDeploy", self.cityIndex, 1, 0, MarchMethodType.WORLD_TERRITORY_RESOURCE)
    self:closeTile()
end


function SBFBigResourceTile:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    
    self:call("closeThis")
end
