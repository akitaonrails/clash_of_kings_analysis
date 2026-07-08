--联盟新资源点btn word.get 获得基本信息，  world.get.detail 获得其他信息

-- SAND_STONE   = 12-- 砂岩 12
-- ,DIAMOND_STONE = 13 -- 金刚石 13
-- ,MARBLE = 14--大理石 14
-- ,GRANITE = 15-- 花岗岩 15

local iconData  = {
    ["12"] = {name = "105003",pic = "ui_sandstone.png",scale = 0.6}, 
    ["13"] = {name = "115810",pic = "ui_carbite.png",scale = 0.6}, 
    ["14"] = {name = "105003",pic = "ui_marble.png",scale = 0.6}, 
    ["15"] = {name = "115810",pic = "ui_granite.png",scale = 0.6},
    ["18"] = {name = "672245",pic = "newAStore_icon_chuanqi_94.png",scale = 0.4}, 
    ["19"] = {name = "672246",pic = "newAStore_icon_wuzhuang94.png",scale = 0.4},            
    ["20"] = {name = "672247",pic = "newAStore_icon_kongyudianshu.png",scale = 0.4},            
    ["21"] = {name = "672248",pic = "newAStore_icon_chuancheng02.png",scale = 0.4},              
    ["22"] = {name = "672249",pic = "newAStore_icon_xinnian_94.png",scale = 0.4},     
    ["23"] = {name = "672250",pic = "newAStore_icon_yunlv02_94.png",scale = 0.4},                 
    ["24"] = {name = "672251",pic = "newAStore_icon_zhihuidianshu.png",scale = 0.4},     
}

territoryWorldResBtn = class("territoryWorldResBtn",function()
    return NewBaseTileLuaInfo:call("create")
end)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function territoryWorldResBtn:create( index )
    local ret = territoryWorldResBtn.new()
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
function territoryWorldResBtn:initView( index )

    CCLoadSprite:call("loadDynamicResourceByName", "NewAStore_face")
    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    CCLoadSprite:call("loadDynamicResourceByName", "APlayingMethod_face")
    loadCommonResource(6, true)
    
    self.cityIndex = index
    self:call("setCityIndex", index)
    if self:call("initTile", true) == false then
        return false
    end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then
        return false
    end

    self.m_cityInfo = cityInfo
    self.dataBack   = false

    self:initNodeEvent()
    self:call("addToParent")
    self:refreshView()
    return true
end

 --[[********************************************************************************************
 * initNodeEvent -- 注册enter 和 exit 生命周期事件                                                 *
 *                                                                                             *
 *=============================================================================================]]
function territoryWorldResBtn:initNodeEvent()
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
function territoryWorldResBtn:onEnter()
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.m_cityInfo:getProperty("tileServerId"))
    cmd:send()

   
end

 --[[********************************************************************************************
 * onExit -- onExit生命周期                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function territoryWorldResBtn:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
    self:closeSchedule()
end

function territoryWorldResBtn:updateTime(dt)
    
    self.production =  self.production - self.spd/20
    if  self.production > 0 then 
        local pd = math.floor(self.production)
        self:call("setTitleString", tostring(pd))
    else 
        self:closeSchedule()
    end 
end 
function territoryWorldResBtn:openSchedule()

    if not self.v_scheduleId then
       
     --   self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 0.05 , false)
    end

end 

function territoryWorldResBtn:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end

 --[[********************************************************************************************
 * refreshDetail -- 获取点信息回调        
 *1 本联盟未拥有控制权  无驻守部队 占领，说明 摧毁（暂无）
 *2 本联盟未拥有控制权  有驻守部队  领主信息 侦查，说明，摧毁（暂无） 占领
 *3 本联盟拥有控制权 自己有驻守部队  运输按钮取决于自己的联盟权限   说明 运输 返回
 *4 本联盟拥有控制权  盟友有驻守部队  运输按钮取决于自己的联盟权限  说明 运输
 *=============================================================================================]]
function territoryWorldResBtn:refreshDetail(ref)
    local data = dictToLuaTable(ref)
    if ref == nil then
        return
    end
    
    local isInWorld = WorldController:call("getInstance"):getProperty("isInWorld")
    if not isInWorld then 
        return 
    end

    --解析传递过来的数据
    self.detailData  = data  --这里主要是 采集数据，其他数据 从world.get  处理
   
    local m_allianceResInfo  = self.m_cityInfo:getProperty("m_allianceResourceTileInfo")  
     
    local   worldGet_production =  m_allianceResInfo:getProperty("surplusProduction") 
    local  maxProduct =  m_allianceResInfo:getProperty("maxProduction") 
    local  type =  m_allianceResInfo:getProperty("type") 
     
   
     -- collectStartTime
     if  self.detailData.collected then 
        self.production  =  tonumber(maxProduct) - tonumber(self.detailData.collected) 

        if    self.detailData.collectStartTime and  self.detailData.spd then
            local  nowTime =   getWorldTime()
            local ds = nowTime -  tonumber(self.detailData.collectStartTime)/1000 
            self.production = self.production -  tonumber(self.detailData.spd) * ds
        end 
     else  

         if   self.detailData.collectStartTime and  self.detailData.spd then

            local  nowTime =   getWorldTime()
            local ds = nowTime -  tonumber(self.detailData.collectStartTime)/1000 
            self.production  =  tonumber(worldGet_production) -  tonumber(self.detailData.spd) * ds
         else 
            self.production  = tonumber(worldGet_production) 
         end 
     
     end 
    
     self.spd =  tonumber(self.detailData.spd) 
     self:call("setTitleString", tostring(self.production))
   --  self = tolua.cast(self, "NewBaseTileLuaInfo")
     local  pic = iconData[tostring(type)].pic
     self:call("setTitleIcon", pic)
     
     if  self.detailData.collectStartTime and  self.detailData.spd then 
        self:openSchedule()
     end 
end  

 --[[********************************************************************************************
 * refreshView -- 获取点信息后，刷新菜单                                                           *
 * m_allianceResourceTileInfo                                                                                  *
 *=============================================================================================]]

--  struct AllianceResourceTileInfo {
--     WorldResourceType type; //资源类型
--     unsigned int lv; //资源点等级
--     unsigned int maxProduction; // 最大产量
--     unsigned int surplusProduction; // 剩余产量
--     double refreshStamp; //资源点刷新时间
        
--     string ownerId; // 玩家id
--     string ownerName; //玩家名称
--     string referredAllianceName; //联盟简称
--     string  allianceIcon; //联盟icon
--     string allianceName; //联盟全称
    
--     string allianceId; //联盟id
    
--     LUA_PROPERTY_EXPORT_DEF()
-- };  

function territoryWorldResBtn:refreshView()
    local function setCallBack(name, index, func, state, guideUIName)
        if guideUIName == nil then
            guideUIName = ""
        end
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state, guideUIName)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end
   

    local m_allianceResInfo  = self.m_cityInfo:getProperty("m_allianceResourceTileInfo")  
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")

    local  selfTerritoryId  = nil 
    if playerInfo and playerInfo:call("isInAlliance") then
        selfTerritoryId = playerInfo:call("getAllianceId")
    end

    local  territoryId =  m_allianceResInfo:getProperty("allianceId")  or ""
    local  onwerID =  m_allianceResInfo:getProperty("ownerId")  or ""
    local  selfUid = utils.getSelfUid()

    self.m_playerUid = onwerID

    if BeginnerStoryMgr:isInBeginnerStory() then 
        self:call("setButtonCount", 1)
        if onwerID == "1" then 
            setCallBack(getLang("108720"), 1, self.onOccupyByAtk, TileButtonState.ButtonOccupy, "MineralOccupy_PUW_1") -- 占领 
        else
            setCallBack(getLang("672239"), 1, self.onTransport, TileButtonState.ButtonResTransport, "MineralTransport_PUW_1")
        end
        return
    end

    if  territoryId ~= selfTerritoryId and  onwerID == "" then  --本联盟未拥有控制权 无驻守部队
        self:call("setButtonCount",    2 )

        if territoryId == "" then  --没有人占领的时候不弹框
            setCallBack(getLang("108720"), 3, self.onOccupy, TileButtonState.ButtonOccupy) -- 占领 
        else 
            setCallBack(getLang("108720"), 3, self.onOccupyByAtk, TileButtonState.ButtonOccupy) -- 占领 
        end 
      --  setCallBack(getLang("108720"), 3, self.onOccupyByAtk, TileButtonState.ButtonOccupy) -- 占领 
        setCallBack(getLang("108730"), 2, self.onClickInfo, TileButtonState.ButtonInformation) --详情

    
    elseif  territoryId  ~= selfTerritoryId and onwerID ~= "" and  onwerID ~= selfUid  then   --本联盟未拥有控制权 有无驻守部队 

        self:call("setButtonCount",    4 )
        setCallBack(getLang("108721"), 2, self.onProfile, TileButtonState.ButtonProfile) -- 108721=领主详情
        setCallBack(getLang("108720"), 3, self.onOccupyByAtk, TileButtonState.ButtonOccupy) -- 占领 
        setCallBack(getLang("108730"), 4, self.onClickInfo, TileButtonState.ButtonInformation) --说明
        setCallBack(getLang("108722"), 5, self.onScout, TileButtonState.ButtonScout) -- 108722=侦查

    elseif territoryId == selfTerritoryId  and onwerID == selfUid  then  --自己驻防的 

        self:call("setButtonCount",    3 )
        setCallBack(getLang("108572"), 3, self.onGoHome, TileButtonState.ButtonGoHome) -- 108572=返回
        setCallBack(getLang("108730"), 2, self.onClickInfo, TileButtonState.ButtonInformation) --说明
        setCallBack(getLang("672239"), 1, self.onTransport, TileButtonState.ButtonResTransport) -- 运输

    elseif territoryId ~= selfTerritoryId  and onwerID == selfUid  then  --自己驻防的 
        self:call("setButtonCount",    2 )
        setCallBack(getLang("108572"), 3, self.onGoHome, TileButtonState.ButtonGoHome) -- 108572=返回
        setCallBack(getLang("108730"), 2, self.onClickInfo, TileButtonState.ButtonInformation) --说明
     
    elseif territoryId == selfTerritoryId  and onwerID == ""  then  --无驻防
        self:call("setButtonCount",    3 )
        setCallBack(getLang("115333"), 1, self.onGarrison, TileButtonState.ButtonStation)	 -- 助手
        setCallBack(getLang("108730"), 2, self.onClickInfo, TileButtonState.ButtonInformation) --说明
        setCallBack(getLang("672239"), 3, self.onTransport, TileButtonState.ButtonResTransport) -- 运输
    elseif territoryId == selfTerritoryId  and onwerID ~= "" and onwerID ~= selfUid   then  --无驻防
        self:call("setButtonCount",    2)
        setCallBack(getLang("108730"), 2, self.onClickInfo, TileButtonState.ButtonInformation) --说明
        setCallBack(getLang("672239"), 3, self.onTransport, TileButtonState.ButtonResTransport) -- 运输
    elseif territoryId == "" and  onwerID ~= "" and onwerID == selfUid   then 

        self:call("setButtonCount",    2 )
        setCallBack(getLang("108572"), 3, self.onGoHome, TileButtonState.ButtonGoHome) -- 108572=返回
        setCallBack(getLang("108730"), 2, self.onClickInfo, TileButtonState.ButtonInformation) --说明
    elseif territoryId == "" and  onwerID ~= "" and onwerID ~= selfUid   then 
        self:call("setButtonCount",    4 )
        setCallBack(getLang("108721"), 2, self.onProfile, TileButtonState.ButtonProfile) -- 108721=领主详情
        setCallBack(getLang("108720"), 3, self.onOccupyByAtk, TileButtonState.ButtonOccupy) -- 占领 
        setCallBack(getLang("108730"), 4, self.onClickInfo, TileButtonState.ButtonInformation) --说明
        setCallBack(getLang("108722"), 5, self.onScout, TileButtonState.ButtonScout) -- 108722=侦查
    end 
    
    
 
end


function territoryWorldResBtn:onGoHome() --返回
    local uuid = WorldController:call("getMyMarchUuidAtIndex", self.cityIndex)
    if uuid == "" then
        dump("occur error")
        return 
    end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(uuid)), "marchId")
    WorldMapView:call("afterMarchCancel", dict)
end 

function territoryWorldResBtn:onGarrison() --驻守

    self:onOccupy()
end 

function territoryWorldResBtn:onTransport() --运输
    if BeginnerStoryMgr:isInBeginnerStory() then 
        BeginnerStoryMgr:open_BeginnerStoryTransport(self.cityIndex,self.m_cityInfo)
        self:closeTile()
        return
    end
    local  ATCtl = require("game.AlliancePlayMethod.territoryView.AllianceTransportCtl").getInstance()
    ATCtl:openTransporView(self.cityIndex,self.m_cityInfo)
    self:closeTile()
end 
function territoryWorldResBtn:onProfile() --领主信息

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("RoleInfoView"), "name")
    dict:setObject(CCString:create(self.m_playerUid), "uid")
    LuaController:call("openPopViewInLua", dict)

    self:closeTile()
end 
function territoryWorldResBtn:onScout() --侦查

    local current = WorldController:call("getCurrentMarchCount")
    local max = WorldController:call("getMaxMarchCount")

    if current >= max then
        WorldController:call("showMarchAlert", max)
    end

    local function doScout(  )
        WorldController:call("openScoutView", self.cityIndex)
    end
    
    local warningTips = ToolController:call("getBeforeBattleWarning")
    -- warningTips = self:checkWarnTips(warningTips)
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doScout))
    else
        doScout()
    end
    -- WorldController:call("openScoutView", self.cityIndex)
    self:closeTile()
end 
function territoryWorldResBtn:onOccupy() --占领
    WorldController:call("openMarchDeploy", self.cityIndex, 1, 0, MarchMethodType.WORLD_TERRITORY_RESOURCE)
    self:closeTile()
end 

function territoryWorldResBtn:onOccupyByAtk() --占领
    local warningTips = ToolController:call("getBeforeBattleWarning")
    -- warningTips = self:checkWarnTips(warningTips)
    
    local function doMarch()
        WorldController:call("openMarchDeploy", self.cityIndex, 1, 0, MarchMethodType.WORLD_TERRITORY_RESOURCE)
        self:closeTile()
    end
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doMarch))
    else
        doMarch()
    end

end 
function territoryWorldResBtn:onClickInfo() -- 详情  
    
    -- 有驻军时显示详情
    
    local m_allianceResInfo  = self.m_cityInfo:getProperty("m_allianceResourceTileInfo")  
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")

    local  selfTerritoryId  = nil 
    if playerInfo and playerInfo:call("isInAlliance") then
        selfTerritoryId = playerInfo:call("getAllianceId")
    end

    local  territoryId =  m_allianceResInfo:getProperty("allianceId")  or ""
    local  onwerID =  m_allianceResInfo:getProperty("ownerId")  or ""
    local  selfUid = utils.getSelfUid()

    local  type = m_allianceResInfo:getProperty("type")
      
      if onwerID == selfUid then  --自己驻军
        local params = {}
        params.detailData= self.detailData
        params.cityIndex =  self.cityIndex
        params.m_cityInfo = self.m_cityInfo
        local view = Drequire("game.AlliancePlayMethod.territoryView.AllianceTipsWithPicView"):create(params)
         PopupViewController:addPopupView(view)
      else 
        local Introduce =  Drequire("game.FestivalActivities.TreasureMap.TreasureMapActIntroduce")
        local view = Introduce:create( "allianceresrubric_"..type,{"APlayingMethod_face"})
        PopupViewController:addPopupView(view)
      end 

    self:closeTile()
end







 --[[********************************************************************************************
 * onClickTroop -- 部队详情                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function territoryWorldResBtn:onClickTroop( ... )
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
function territoryWorldResBtn:closeTile()
   self = tolua.cast(self, "NewBaseTileLuaInfo")
   self:call("closeThis")
end

function territoryWorldResBtn:closeImmediately()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeImmediately")
end

function territoryWorldResBtn:checkWarnTips(warningTips)
    -- 聚落之战战斗不破罩
    local ClashSettlementController = require("game.WelfareIntegrate.ClashSettlement.ClashSettlementController").getInstance()
    local protectCoverEft = ClashSettlementController:checkProtectCover()
    if protectCoverEft then
        local m_allianceResInfo  = self.m_cityInfo:getProperty("m_allianceResourceTileInfo")  
        local _type =  m_allianceResInfo:getProperty("type")
        if _type >= 18 and _type <= 24 then
            warningTips = ""
        end
    end
    return warningTips
end