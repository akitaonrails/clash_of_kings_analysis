--[[********************************************************************************************
 ***                                        COK - 领土战                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                            水井 菜单                                         *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

allianceStonePopViewBtns = class("allianceStonePopViewBtns",function()
    return NewBaseTileLuaInfo:call("create")
end)
local TerritoryBuildController = require('game.AlliancePlayMethod.buildingCtl.TerritoryBuildController')
 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function allianceStonePopViewBtns:create( index )
    local ret = allianceStonePopViewBtns.new()
    if ret:initView(index) == false then
        ret = nil
    end
    return ret
end

 --[[********************************************************************************************
 * initView -- 初始化试图                                                                        *
 *             如无法获取当前地块数据，则返回false                                                  *
 *                                                                                             *
 *=============================================================================================]]
function allianceStonePopViewBtns:initView( index )

    loadCommonResource(6, true) 
    self.cityIndex = index

    self.control = TerritoryBuildController:getInstance()
    self:call("setCityIndex", index)
    if self:call("initTile", true) == false then
        return false
    end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then
        return false
    end

    self.m_cityInfo = cityInfo
    self.m_luaMap =  self.m_cityInfo:call("getLuaMap")
    self.dataBack   = false

    self:initNodeEvent()
    self:call("addToParent")

    self.m_allianceVillageInfo  = self.m_cityInfo:getProperty("m_allianceVillageInfo")  
    self.playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    self:refreshView()
    return true
end

 --[[********************************************************************************************
 * initNodeEvent -- 注册enter 和 exit 生命周期事件                                                 *
 *                                                                                             *
 *=============================================================================================]]
function allianceStonePopViewBtns:initNodeEvent()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end

 --[[********************************************************************************************
 * onEnter -- onEnter生命周期                                                                    *
 *            WorldDetailCommand 发送，获取点信息                                                 *
 *                                                                                             *
 *=============================================================================================]]
function allianceStonePopViewBtns:onEnter()
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.m_cityInfo:getProperty("tileServerId"))
    cmd:send()
end

 --[[********************************************************************************************
 * onExit -- onExit生命周期                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function allianceStonePopViewBtns:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

 --[[********************************************************************************************
 * refreshDetail -- 获取点信息回调                                                                *
 *                                                                                             *
 *=============================================================================================]]
function allianceStonePopViewBtns:refreshDetail(ref)
    local data = dictToLuaTable(ref)
    if ref == nil then
        return
    end
    
    local isInWorld = WorldController:call("getInstance"):getProperty("isInWorld")
    if not isInWorld then 
        return 
    end

    -- --解析传递过来的数据
    -- -- http://10.1.3.209:8181/docs/a/a-1e2agm8oh84nc
    -- self.viewData                  = {}
    -- self.viewData.allianceId       = data.allianceId --占领者联盟id 没有占领不发
    -- self.viewData.campId           = tonumber(data.campId) --占领者阵营id 没有占领不发1 红 2 蓝
    -- self.viewData.occupyRewardNum  = tonumber(data.occupyRewardNum) --定时可获取的晶矿数
    -- self.viewData.occupyRewardTime = tonumber(data.occupyRewardTime) -- 定时获取晶矿的 时间间隔 毫秒
    -- self.viewData.calcScoreTime    = tonumber(data.calcScoreTime) --下次发晶矿的时间 毫秒 无人占领 设置0
    -- self.viewData.buildingId       = data.buildingId
    -- self.viewData.owner            = data.owner
    -- self.viewData.armyNum          = data.armyNum
    -- self.viewData.armyMaxNum       = data.armyMaxNum

   -- self:refreshView()
    
end

 --[[********************************************************************************************
 * refreshView -- 获取点信息后，刷新菜单                                                           *
 *                                                                                             *
 *=============================================================================================]]
function allianceStonePopViewBtns:refreshView()
    local function setCallBack(name, index, func, state, guideUIName)
        if guideUIName == nil then
            guideUIName = ""
        end
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state, guideUIName)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end


    
    local state =  self.m_allianceVillageInfo:getProperty("state")
    local ownerId =  self.m_allianceVillageInfo:getProperty("ownerId")

    local nowAllianceId = self.m_allianceVillageInfo:getProperty("allianceId")

    local allianceId = self.m_cityInfo:getProperty("m_aArea_id")

    local selfTerritoryId = utils.getTerritoryId()
    local selfUid = utils.getSelfUid()
    

    if BeginnerStoryMgr:isInBeginnerStory() then 
        if tonumber(state) == AAreaState.Astate_Damaged then
            self:call("setButtonCount", 1)
            setCallBack(getLang("250014"), 1, self.buttonBuilding, TileButtonState.ButtonBuilding, "MineralRepair_PUW_1")
        else
            self:call("setButtonCount", 0)
        end
        return
    end

     
    if allianceId  == selfTerritoryId then  --自己的联盟
        

        if  tonumber(state) == AAreaState.Astate_Building  --这里需要弹修建
            or tonumber(state) == AAreaState.Astate_Damaged 
            or tonumber(state) == AAreaState.Astate_FixIng  
           -- or tonumber(state) == AAreaState.Astate_Destroy 
            or tonumber(state) == AAreaState.Astate_BeforeBuild  
        then 

            if WorldController:call("isHasMyMarchAtIndex", self.cityIndex) then --判断是否有自己的行军 有返回
                self:call("setButtonCount", 3)
                setCallBack(getLang("108725"), 3, self.goHome, TileButtonState.ButtonGoHome)
                setCallBack(getLang("102271"), 2, self.clickInfo, TileButtonState.ButtonInformation) --详情
                setCallBack(getLang("108730"), 1, self.onClickInfo, TileButtonState.ButtonInformation)
            

                
            else
                self:call("setButtonCount", 3)
                setCallBack(getLang("102271"), 2, self.clickInfo, TileButtonState.ButtonInformation) --详情
                setCallBack(getLang("250014"), 3, self.buttonBuilding, TileButtonState.ButtonBuilding)
                setCallBack(getLang("108730"), 1, self.onClickInfo, TileButtonState.ButtonInformation)
            end 
        elseif   tonumber(state) == AAreaState.Astate_Destroy then
            -- body
            self:call("setButtonCount", 4)
            setCallBack(getLang("102271"), 2, self.clickInfo, TileButtonState.ButtonInformation) --详情
            setCallBack(getLang("108722"), 3, self.Scout, TileButtonState.ButtonScout) -- 108722=侦查
            setCallBack(getLang("108723"), 4, self.March, TileButtonState.ButtonMarch) -- 108723=攻击
            setCallBack(getLang("108726"), 5, self.Rally, TileButtonState.ButtonRally) ----宣战--宣战

        elseif(tonumber(state) == AAreaState.Astate_Garrison)
               or (tonumber(state) == AAreaState.Astate_UnGarrison) 
        then 
            if WorldController:call("isHasMyMarchAtIndex", self.cityIndex) then --判断是否有自己的行军 有返回
                self:call("setButtonCount", 5)
                setCallBack(getLang("108730"), 4, self.onClickInfo, TileButtonState.ButtonInformation)
                setCallBack(getLang("108725"), 3, self.goHome, TileButtonState.ButtonGoHome)
                setCallBack(getLang("102271"), 2, self.clickInfo, TileButtonState.ButtonInformation) --详情
                setCallBack(getLang("672239"), 5, self.buildTransport, TileButtonState.ButtonResTransport)
                setCallBack(getLang("624801"), 6, self.storebuttonBuilding, TileButtonState.ButtonAllianceBuildStore) --收起建筑
               
            else
                self:call("setButtonCount", 5)
                setCallBack(getLang("108730"), 4, self.onClickInfo, TileButtonState.ButtonInformation)
                 setCallBack(getLang("624801"), 6, self.storebuttonBuilding, TileButtonState.ButtonAllianceBuildStore) --收起建筑
                setCallBack(getLang("102271"), 2, self.clickInfo, TileButtonState.ButtonInformation) --详情
                setCallBack(getLang("672239"), 5, self.buildTransport, TileButtonState.ButtonResTransport)
                setCallBack(getLang("115333"), 3, self.buttonBuilding, TileButtonState.ButtonStation)
            end 
        end 

        
    else 


        if nowAllianceId ~= selfTerritoryId then  --并不是自己联盟
            self:call("setButtonCount", 5)
            setCallBack(getLang("102271"), 2, self.clickInfo, TileButtonState.ButtonInformation) --详情
            setCallBack(getLang("108722"), 3, self.Scout, TileButtonState.ButtonScout) -- 108722=侦查
            setCallBack(getLang("108723"), 4, self.March, TileButtonState.ButtonMarch) -- 108723=攻击
            setCallBack(getLang("108726"), 5, self.Rally, TileButtonState.ButtonRally) ----宣战--宣战
            setCallBack(getLang("108730"), 1, self.onClickInfo, TileButtonState.ButtonInformation)
        else 
             
            if WorldController:call("isHasMyMarchAtIndex", self.cityIndex) then
                self:call("setButtonCount", 3)
                setCallBack(getLang("108725"), 3, self.goHome, TileButtonState.ButtonGoHome)
                setCallBack(getLang("102271"), 2, self.clickInfo, TileButtonState.ButtonInformation) --详情
                setCallBack(getLang("108730"), 1, self.onClickInfo, TileButtonState.ButtonInformation)
            else
                self:call("setButtonCount", 2)
                setCallBack(getLang("102271"), 3, self.clickInfo, TileButtonState.ButtonInformation) --详情
                setCallBack(getLang("108730"), 2, self.onClickInfo, TileButtonState.ButtonInformation)
            end 
        end 

    end 

end

function allianceStonePopViewBtns:onClickInfo()
    local Introduce =  Drequire("game.FestivalActivities.TreasureMap.TreasureMapActIntroduce")
    local view = Introduce:create( "alliancestorerubric",{"APlayingMethod_face"})
    PopupViewController:addPopupView(view)
    self:closeTile()
end 

function allianceStonePopViewBtns:donate()
            GlobalData:call("shared"):setProperty("alliance_territory_index", 10)

            local selfPoint = WorldController:call("getInstance"):getProperty("selfPoint")
            local selfIndex = WorldController:call("getIndexByPoint", selfPoint)
            local isInTheWorld = true
            if SceneController:call("getCurrentSceneId") == SCENE_ID_MAIN then
                isInTheWorld = false
            end

            local dict = CCDictionary:create()
            dict:setObject(CCString:create("AllianceTerritoryView"), "name")
            dict:setObject(CCString:create(tostring(selfIndex)), "index")
            dict:setObject(CCString:create(tostring(isInTheWorld)), "isInTheWorld")
            LuaController:call("openPopViewInLua", dict)
end 

function allianceStonePopViewBtns:Scout()
    -- 侦查
    local current = WorldController:call("getCurrentMarchCount")
    local max = WorldController:call("getMaxMarchCount")

    if current >= max then
        WorldController:call("showMarchAlert", max)
    end

    local function doScout(  )
        WorldController:call("openScoutView", self.cityIndex)
    end

    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= ""and (not self:isOnwerAlliance()) then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doScout))
    else
        doScout()
    end
    self:closeTile()
end

 --[[********************************************************************************************
 * clickInfo -- 详情                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function allianceStonePopViewBtns:clickInfo()
    
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("TerritoryInfoDetailView"), "name")
    dict:setObject(CCString:create(tostring(self.cityIndex)), "index")
    LuaController:call("openPopViewInLua", dict)

    -- TerritorialWarController.getInstance():openWellInfoPanel(self.viewData)
     self:closeTile()
end

function allianceStonePopViewBtns:buildTransport()
    local  ATCtl = require("game.AlliancePlayMethod.territoryView.AllianceTransportCtl").getInstance()

    local params = {}
    params.cityIndex = self.cityIndex
    params.type = tostring(WorldCityType.TERRITORY_RESOURECE_STONE)
    ATCtl:openBuildView(params)
    self:closeTile()
end 
function allianceStonePopViewBtns:goHome()
    -- TerritorialWarController.getInstance():openWellInfoPanel(self.viewData)
    -- self:closeTile()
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


function allianceStonePopViewBtns:storebuttonBuilding()
    local uuid =   self.m_allianceVillageInfo:getProperty("tuid")
    local cityType = self.m_cityInfo:getProperty("luaType")
    AllianceManager:call("getInstance"):call("storeAllianceBuilding", tostring(uuid), cityType)
    self:closeTile()
end

function allianceStonePopViewBtns:buttonBuilding()
    if BeginnerStoryMgr:isInBeginnerStory() then 
        local targetInfo = WorldController:call("getCityInfoByIndex", tonumber(self.cityIndex))
        local buildingId = targetInfo:getProperty("guideBuildingId")
        BeginnerStoryMgr:DoActionComplate(buildingId)
        self:closeTile()
        LuaScriptGuideController:getInstance():push("Msg_NewGuide_SetWork")
        -- LuaScriptGuideController:getInstance():push("Msg_Finish_dy_NewGuide_OnMarch")
        return
    end
    local cityType = self.m_cityInfo:getProperty("luaType")
    YuanJunTipView:call("openYuanYunView", self.cityIndex, cityType, 1)
    self:closeTile()
end
 --[[********************************************************************************************
 * clickSurpport -- 援助                                                                         *
 *                                                                                             *
 *=============================================================================================]]
function allianceStonePopViewBtns:clickSurpport()
    YuanJunTipView:call("openYuanYunView", self.cityIndex, WorldCityType.TERRITORIAL_WAR_WELL, 0)
    self:closeTile()
end

 --[[********************************************************************************************
 * Rally -- 集结，宣战                                                                           *
 *                                                                                             *
 *=============================================================================================]]
function allianceStonePopViewBtns:Rally()
	local playerInfo = GlobalData:call("getPlayerInfo")
	if playerInfo == nil then
        return
    end

    if not playerInfo:call("isInAlliance") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("115218"))
        self:closeTile()
        return
    end

    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then
        return
    end

    local function doRally()
        AllianceManager:call("openAllianceMassView",self.cityIndex)
        self:closeTile()
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" and (not self:isOnwerAlliance()) then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doRally))
    else
        doRally()
    end
end

 --[[********************************************************************************************
 * March -- 攻击                                                                                *
 *                                                                                             *
 *=============================================================================================]]
function allianceStonePopViewBtns:March()
    -- 攻击
    local function doMarch()
      --  WorldController:call("openMarchDeploy", self.cityIndex, 1)
        WorldController:call("openMarchDeploy", self.cityIndex, 1, 0, MarchMethodType.MethodBattle)
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" and (not self:isOnwerAlliance()) then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doMarch))
    else
        doMarch()
    end
    self:closeTile()
end

 --[[********************************************************************************************
 * clickScout -- 侦查                                                                           *
 *                                                                                             *
 *=============================================================================================]]
function allianceStonePopViewBtns:clickScout()
	local current = WorldController:call("getCurrentMarchCount")
    local max = WorldController:call("getMaxMarchCount")

    if current >= max then
        WorldController:call("showMarchAlert", max)
    end

    local function doScout(  )
        WorldController:call("openScoutView", self.cityIndex)
    end

    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" and (not self:isOnwerAlliance()) then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doScout))
    else
        doScout()
    end
    self:closeTile()
end

function allianceStonePopViewBtns:isOnwerAlliance()

  
    local allianceId = self.m_cityInfo:getProperty("m_aArea_id")
    local selfTerritoryId =utils.getTerritoryId()

    return selfTerritoryId == allianceId
end 

 --[[********************************************************************************************
 * onClickTroop -- 部队详情                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function allianceStonePopViewBtns:onClickTroop( ... )
    SoundController:call("playEffects", Music_Sfx_click_button)
    
    local uuid      = ""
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
    dict:setObject(CCString:create(uuid), "uuid")
    dict:setObject(CCString:create(tostring(self.cityIndex)), "pointId")
    LuaController:call("openPopViewInLua", dict)

    self:closeTile()
end

--[[********************************************************************************************
* closeTile -- 关闭菜单                                                                         *
*                                                                                             *
*=============================================================================================]]
function allianceStonePopViewBtns:closeTile()
   self = tolua.cast(self, "NewBaseTileLuaInfo")
   self:call("closeThis")
end

function allianceStonePopViewBtns:closeImmediately()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeImmediately")
end