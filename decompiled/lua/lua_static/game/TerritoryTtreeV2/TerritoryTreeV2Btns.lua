
TerritoryTreeV2Btns = class("TerritoryTreeV2Btns",function()
    return NewBaseTileLuaInfo:call("create")
end)

local treeCtr = require("game.TerritoryTtreeV2.TerritoryTreeV2Ctl").getInstance()
 
function TerritoryTreeV2Btns:create( index )
    local ret = TerritoryTreeV2Btns.new()
    if ret:initView(index) == false then
        ret = nil
    end
    return ret
end


function TerritoryTreeV2Btns:initView( index )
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

    local allianceId = self.m_cityInfo:getProperty("m_aArea_id")
    
    local selfTerritoryId = utils.getTerritoryId()
    
    if  allianceId ~=  selfTerritoryId then 
        return false
    end 
    self.treeLv =  AllianceManager:call("getInstance"):call("getAllianceTreeLevel")
    self.treeSt =  AllianceManager:call("getInstance"):call("getAllianceTreeState")
     
    self.treeLvMax = treeCtr:getCreatBuildConfig().maxLevel

    self:initNodeEvent()
    self:call("addToParent")
    self:refreshView()
    return true
end

 --[[********************************************************************************************
 * initNodeEvent -- 注册enter 和 exit 生命周期事件                                                 *
 *                                                                                             *
 *=============================================================================================]]
function TerritoryTreeV2Btns:initNodeEvent()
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
function TerritoryTreeV2Btns:onEnter()
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.m_cityInfo:getProperty("tileServerId"))
    cmd:send()
end

 --[[********************************************************************************************
 * onExit -- onExit生命周期                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function TerritoryTreeV2Btns:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

 --[[********************************************************************************************
 * refreshDetail -- 获取点信息回调                                                                *
 *                                                                                             *
 *=============================================================================================]]
function TerritoryTreeV2Btns:refreshDetail(ref)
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

  --  self:refreshView()
end

 --[[********************************************************************************************
 * refreshView -- 获取点信息后，刷新菜单                                                           *
 *                                                                                             *
 *=============================================================================================]]
function TerritoryTreeV2Btns:refreshView()
    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end
    -- self.treeLv =  AllianceManager:call("getInstance"):call("getAllianceTreeLevel")
    -- self.treeSt =  AllianceManager:call("getInstance"):call("getAllianceTreeState")
    -- ButtonTreeMove = 2020,--联盟树移动
    -- ButtonTreeWater = 2021,--联盟树浇灌
    -- ButtonTreeUp = 2022,--联盟树升级（占位，可以老的资源）
    if self.treeLv >=   self.treeLvMax  then  --不显示升级按钮
        self:call("setButtonCount",    2 )
        setCallBack(getLang("150303"), 2, self.onStats, TileButtonState.ButtonTreeWater) --状态
        setCallBack(getLang("139082"), 3, self.onMove, TileButtonState.ButtonTreeMove) --移动
    else 
        self:call("setButtonCount",    3 )
      --  setCallBack(getLang("102104"), 4, self.donate, TileButtonState.ButtonUpgrade)
        setCallBack(getLang("150303"), 2, self.onStats, TileButtonState.ButtonTreeWater) --108724=部队详情
        setCallBack(getLang("102104"), 1, self.onUpdate, TileButtonState.ButtonTreeUp) --683861=集结
        setCallBack(getLang("139082"), 3, self.onMove, TileButtonState.ButtonTreeMove) --102530=援助
    end 
   

end

 --[[********************************************************************************************
 * onUpdate -- 升级                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function TerritoryTreeV2Btns:onUpdate()

    CCLoadSprite:call("loadDynamicResourceByName", "LordsTerritory_face")

    GlobalData:call("shared"):setProperty("alliance_territory_index", 13)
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
    self:closeTile()
end

 --[[********************************************************************************************
 * onMove移动                                                           
 *
 *                                                                                             *
 *=============================================================================================]]
function TerritoryTreeV2Btns:onMove( ... )
    
    WorldController:call("getInstance"):setProperty("buildAllianceTerritory",1)
    WorldController:call("getInstance"):setProperty("allianceTerritoryIndex",tonumber(self.cityIndex))
    WorldController:call("getInstance"):setProperty("openTargetIndex", tonumber(self.cityIndex))
    WorldController:call("getInstance"):setProperty("allianceTerritoryType", WorldCityType.TERRITORY_TREE_V2)
    WorldController:call("getInstance"):setProperty("allianceTerritoryId",0)
   
    local point = WorldController:call("getPointByIndex", tonumber(self.cityIndex))
    if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
        WorldMapView:call("instance"):call("gotoTilePoint", point)
    else
        SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, tonumber(self.cityIndex))
    end

    self:closeTile()
    PopupViewController:call("forceClearAll", true)
   
end

 --[[********************************************************************************************
 * onStats 灌溉                                                           
 *
 *                                                                                             *
 *=============================================================================================]]
 function TerritoryTreeV2Btns:onStats( ... )
    
    local view = Drequire('game.TerritoryTtreeV2.TerritoryTreeV2View'):create(vm)
	PopupViewController:addPopupView(view)
    self:closeTile()
end

--[[********************************************************************************************
* closeTile -- 关闭菜单                                                                         *
*                                                                                             *
*=============================================================================================]]
function TerritoryTreeV2Btns:closeTile()
   self = tolua.cast(self, "NewBaseTileLuaInfo")
   self:call("closeThis")
end

function TerritoryTreeV2Btns:closeImmediately()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeImmediately")
end