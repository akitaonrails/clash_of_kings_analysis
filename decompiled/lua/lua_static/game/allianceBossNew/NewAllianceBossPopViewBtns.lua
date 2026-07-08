

NewAllianceBossPopViewBtns = class("NewAllianceBossPopViewBtns",function()
    return NewBaseTileLuaInfo:call("create")
end)
local TerritoryBuildController = require('game.AlliancePlayMethod.buildingCtl.TerritoryBuildController')
 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function NewAllianceBossPopViewBtns:create( index )
    local ret = NewAllianceBossPopViewBtns.new()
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
function NewAllianceBossPopViewBtns:initView( index )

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

    self.m_newAllianceBossInfo  = self.m_cityInfo:getProperty("m_newAllianceBossInfo")  
    self.playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    self.cityUid =  self.m_newAllianceBossInfo:getProperty("uid")

    self:refreshView()
    return true
end

 --[[********************************************************************************************
 * initNodeEvent -- 注册enter 和 exit 生命周期事件                                                 *
 *                                                                                             *
 *=============================================================================================]]
function NewAllianceBossPopViewBtns:initNodeEvent()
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
function NewAllianceBossPopViewBtns:onEnter()
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.m_cityInfo:getProperty("tileServerId"))
    cmd:send()
end

 --[[********************************************************************************************
 * onExit -- onExit生命周期                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function NewAllianceBossPopViewBtns:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

 --[[********************************************************************************************
 * refreshDetail -- 获取点信息回调                                                                *
 *                                                                                             *
 *=============================================================================================]]
function NewAllianceBossPopViewBtns:refreshDetail(ref)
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

function NewAllianceBossPopViewBtns:isOnwerAlliance()
    local allianceId = self.m_cityInfo:getProperty("m_aArea_id")
    local selfTerritoryId = utils.getTerritoryId()
    return selfTerritoryId == allianceId
end 
 --[[********************************************************************************************
 * refreshView -- 获取点信息后，刷新菜单                                                           *
 *                                                                                             *
 *=============================================================================================]]
function NewAllianceBossPopViewBtns:refreshView()
    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end

  

    local state =  self.m_newAllianceBossInfo:getProperty("state")
    local ownerId =  self.m_newAllianceBossInfo:getProperty("ownerId")
    local allianceId = self.m_cityInfo:getProperty("m_aArea_id")
    

    local nowAllianceId = self.m_newAllianceBossInfo:getProperty("allianceId")
	local endTime = self.m_newAllianceBossInfo:getProperty("endTime")

    local selfTerritoryId = utils.getTerritoryId()
    local selfUid = utils.getSelfUid()
    
    if allianceId  == selfTerritoryId then  --自己的联盟
        if  tonumber(state) == AAreaState.Astate_Building  --这里需要弹修建
            or tonumber(state) == AAreaState.Astate_Damaged 
            or tonumber(state) == AAreaState.Astate_FixIng  
         --   or tonumber(state) == AAreaState.Astate_Destroy 
            or tonumber(state) == AAreaState.Astate_BeforeBuild  
        then 
            if WorldController:call("isHasMyMarchAtIndex", self.cityIndex) then --判断是否有自己的行军 有返回
                self:call("setButtonCount", 3)
                setCallBack(getLang("108725"), 3, self.goHome, TileButtonState.ButtonGoHome)
                setCallBack(getLang("102271"), 2, self.clickInfo, TileButtonState.ButtonInformation) --详情
                --setCallBack(getLang("108730"), 1, self.onClickInfo, TileButtonState.ButtonInformation)
                setCallBack(getLang("250014"), 1, self.buttonBuilding, TileButtonState.ButtonBuilding)
    
            else
                self:call("setButtonCount", 2)
                setCallBack(getLang("102271"), 2, self.clickInfo, TileButtonState.ButtonInformation) --详情
                setCallBack(getLang("250014"), 3, self.buttonBuilding, TileButtonState.ButtonBuilding)
                --setCallBack(getLang("108730"), 1, self.onClickInfo, TileButtonState.ButtonInformation)
            end 
        elseif   tonumber(state) == AAreaState.Astate_Destroy then
            -- body
            -- self:call("setButtonCount", 4)
            -- setCallBack(getLang("102271"), 2, self.clickInfo, TileButtonState.ButtonInformation) --详情
            -- setCallBack(getLang("108722"), 3, self.Scout, TileButtonState.ButtonScout) -- 108722=侦查
            -- setCallBack(getLang("108723"), 4, self.March, TileButtonState.ButtonMarch) -- 108723=攻击
            -- setCallBack(getLang("108726"), 5, self.Rally, TileButtonState.ButtonRally) ----宣战--宣战
           -- setCallBack(getLang("108730"), 1, self.onClickInfo, TileButtonState.ButtonInformation)
          
        elseif(tonumber(state) == AAreaState.Astate_Garrison)
               or (tonumber(state) == AAreaState.Astate_UnGarrison) 
            
        then 
            if endTime > 0 then
                self:call("setButtonCount", 2)
                setCallBack(getLang("108582"), 3, self.Rally, TileButtonState.ButtonRally)--集结
                setCallBack(getLang("167549"), 2, self.onClickReward, TileButtonState.ButtonBarracks_Reward) --奖励
            else
                if WorldController:call("isHasMyMarchAtIndex", self.cityIndex) then --判断是否有自己的行军 有返回
                    self:call("setButtonCount", 4)
                    --setCallBack(getLang("108730"), 3, self.onClickInfo, TileButtonState.ButtonInformation)--说明
                    setCallBack(getLang("108725"), 2, self.goHome, TileButtonState.ButtonGoHome)
                    setCallBack(getLang("102271"), 3, self.clickInfo, TileButtonState.ButtonInformation) --详情
                    setCallBack(getLang("624801"), 4, self.storebuttonBuilding, TileButtonState.ButtonAllianceBuildStore) --收起建筑
                    setCallBack(getLang("52793240"), 5, self.clickSummon, TileButtonState.ButtonNewBossSummon)--召唤
                --  setCallBack(getLang("102104"), 4, self.donate, TileButtonState.ButtonUpgrade)
                else
                    self:call("setButtonCount", 4)
                    --setCallBack(getLang("108730"), 4, self.onClickInfo, TileButtonState.ButtonInformation)--说明
                    setCallBack(getLang("624801"), 5, self.storebuttonBuilding, TileButtonState.ButtonAllianceBuildStore) --收起建筑
                    --setCallBack(getLang("102271"), 3, self.clickInfo, TileButtonState.ButtonInformation) --详情
                    setCallBack(getLang("52793240"), 4, self.clickSummon, TileButtonState.ButtonNewBossSummon)--召唤
                    setCallBack(getLang("167549"), 3, self.onClickReward, TileButtonState.ButtonBarracks_Reward) --奖励
                    setCallBack(getLang("52793241"), 2, self.onClickTrap, TileButtonState.ButtonNewBossTrap)--猎龙陷阱

                end 
            end
            
        end 
       
        
    else 
        if nowAllianceId ~= selfTerritoryId  then  --并不是自己联盟
            self:call("setButtonCount", 0)
            --setCallBack(getLang("108730"), 1, self.onClickInfo, TileButtonState.ButtonInformation)--说明
        end 
    end

end

function NewAllianceBossPopViewBtns:onClickInfo()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local Introduce =  Drequire("game.FestivalActivities.TreasureMap.TreasureMapActIntroduce")
    local view = Introduce:create( "alliancevillagerubric",{"APlayingMethod_face"})
    PopupViewController:addPopupView(view)
    self:closeTile()
end 

function NewAllianceBossPopViewBtns:onClickReward()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local index = self.m_newAllianceBossInfo:getProperty("index")
     local data = {
        id = self.cityUid ,
        index = index
    }
    local view = Drequire("game.allianceBossNew.NewAllianceBossRank"):create(data)
    PopupViewController:addPopupView(view)
end


function NewAllianceBossPopViewBtns:donate()
            SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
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

function NewAllianceBossPopViewBtns:Scout()
    -- 侦查
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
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



 --[[********************************************************************************************
 * clickInfo -- 详情                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function NewAllianceBossPopViewBtns:clickInfo()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("TerritoryInfoDetailView"), "name")
    dict:setObject(CCString:create(tostring(self.cityIndex)), "index")
    LuaController:call("openPopViewInLua", dict)

    -- TerritorialWarController.getInstance():openWellInfoPanel(self.viewData)
     self:closeTile()
end

function NewAllianceBossPopViewBtns:clickSummon()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local uuid =   self.m_newAllianceBossInfo:getProperty("uid")
    local index = self.m_newAllianceBossInfo:getProperty("index")
    local data = {
        id = uuid,
        pointId = tostring(self.cityIndex),
        index = index
    }
    local view = Drequire("game.allianceBossNew.NewAllianceBossSummon"):create(data)
    PopupViewController:addPopupView(view)
    self:closeTile()
end 

function NewAllianceBossPopViewBtns:goHome()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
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


function NewAllianceBossPopViewBtns:storebuttonBuilding()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local uuid =   self.m_newAllianceBossInfo:getProperty("uid")
    local cityType = self.m_cityInfo:getProperty("luaType")
    AllianceManager:call("getInstance"):call("storeAllianceBuilding", tostring(uuid), cityType)
    self:closeTile()

end

function NewAllianceBossPopViewBtns:onClickTrap()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local uuid =   self.m_newAllianceBossInfo:getProperty("uid")
    local index = self.m_newAllianceBossInfo:getProperty("index")
    local data = {
        id = uuid,
        index = index
    }
    local view = Drequire("game.allianceBossNew.NewAllianceBossTrapView"):create(data)
    PopupViewController:addPopupView(view)
end

function NewAllianceBossPopViewBtns:buttonBuilding()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local cityType = self.m_cityInfo:getProperty("luaType")
    YuanJunTipView:call("openYuanYunView", self.cityIndex, cityType, 1)
    self:closeTile()
end
 --[[********************************************************************************************
 * clickSurpport -- 援助                                                                         *
 *                                                                                             *
 *=============================================================================================]]
function NewAllianceBossPopViewBtns:clickSurpport()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    YuanJunTipView:call("openYuanYunView", self.cityIndex, WorldCityType.TERRITORIAL_WAR_WELL, 0)
    self:closeTile()
end

 --[[********************************************************************************************
 * Rally -- 集结，宣战                                                                           *
 *                                                                                             *
 *=============================================================================================]]
function NewAllianceBossPopViewBtns:Rally()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	if self.playerInfo == nil then
        return
    end

    if not self.playerInfo:call("isInAlliance") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("115218"))
        self:closeTile()
        return
    end

    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then
        return
    end

    local view = Drequire("game.CivFortress.CivFortressSuperRallyView"):create(self.cityIndex)
    if view then
        PopupViewController:addPopupView(view)
    end

    self:closeTile()

end

 --[[********************************************************************************************
 * March -- 攻击                                                                                *
 *                                                                                             *
 *=============================================================================================]]
function NewAllianceBossPopViewBtns:March()
    -- 攻击
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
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
function NewAllianceBossPopViewBtns:clickScout()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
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

 --[[********************************************************************************************
 * onClickTroop -- 部队详情                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function NewAllianceBossPopViewBtns:onClickTroop( ... )
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    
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
function NewAllianceBossPopViewBtns:closeTile()
   self = tolua.cast(self, "NewBaseTileLuaInfo")
   self:call("closeThis")
end

function NewAllianceBossPopViewBtns:closeImmediately()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeImmediately")
end