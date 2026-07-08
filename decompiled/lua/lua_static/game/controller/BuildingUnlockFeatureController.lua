---- 建筑及相关功能解锁
BuildingUnlockFeatureController = class("BuildingUnlockFeatureController")
local _instance = nil

function BuildingUnlockFeatureController:getInstance()
    if not _instance then
        _instance = BuildingUnlockFeatureController.new()
        _instance:init()
    end

    return _instance
end

function BuildingUnlockFeatureController:ctor()
 
    --监听消息
   
end
function BuildingUnlockFeatureController.purge()
	_instance = nil
end

function BuildingUnlockFeatureController:init()

    
    self.buildingUnlockList = {} --解锁等级数据  [建筑id][等级] = 参数
    self.buildingGuideList = {} --引导数据 [建筑id][等级] = guideId
    self.buildingGuideNoConfig = {} --无引导配置标记 [建筑id] = true
    -- local data = {}
    -- data.pointId = "1008"
    -- table.insert(self.unlcokList,data)
end 



function BuildingUnlockFeatureController:getUnlcokData(buildingId)
  
     
    if self.buildingUnlockList[buildingId] == nil then
        self:setUnlcokData(buildingId)
    end
    
    return self.buildingUnlockList[buildingId]
    
end 

function BuildingUnlockFeatureController:getBuildingTableId(buildingId)
    local tmpId = atoi(buildingId)
    if tmpId >= 1000000 then
        return math.floor(tmpId / 1000)
    end
    return tmpId
end

function BuildingUnlockFeatureController:setGuideData(buildingId)
    buildingId = tostring(buildingId)
    if self.buildingGuideNoConfig[buildingId] then
        return
    end

    local data = CCCommonUtilsForLua:call("getPropById", CC_ITOA(buildingId), "guide")
    if data == nil or data == "" then
        self.buildingGuideNoConfig[buildingId] = true
        return
    end

    self.buildingGuideList[buildingId] = self.buildingGuideList[buildingId] or {}
    local arr = string.split(data, "|")
    for _, v in pairs(arr) do
        local levelData = string.split(v, ":")
        if #levelData >= 2 then
            self.buildingGuideList[buildingId][levelData[1]] = levelData[2]
        end
    end
end

function BuildingUnlockFeatureController:getGuideData(buildingId)
    buildingId = tostring(buildingId)
    if self.buildingGuideNoConfig[buildingId] then
        return nil
    end
    if self.buildingGuideList[buildingId] == nil then
        self:setGuideData(buildingId)
    end
    return self.buildingGuideList[buildingId]
end

function BuildingUnlockFeatureController:getGuideIdByLevel(buildingId, level)
    local data = self:getGuideData(tostring(buildingId))
    if data == nil or next(data) == nil then
        return nil
    end
    return data[tostring(level)]
end

function BuildingUnlockFeatureController:getBuildingGuideId(buildingId)
    local tableId = self:getBuildingTableId(buildingId)
    local guideData = self:getGuideData(tableId)
    if guideData == nil or next(guideData) == nil then
        return nil
    end

    local tmpId = atoi(buildingId)
    local bInfo = FunBuildController:call("getFunbuildForLua", tmpId)
    if bInfo == nil then
        return nil
    end

    local starNum = bInfo:getProperty("starNum") or 0
    local level = tonumber(bInfo:getProperty("level")) + starNum
    return guideData[tostring(level)]
end

function BuildingUnlockFeatureController:getUnlcokDataByLevel(buildingId, level)
    local data = self:getUnlcokData(tostring(buildingId))
    if next(data) == nil then
        return nil
    end
    
    local readData = data[tostring(level)]
    if readData == nil then
        return nil
    end

    return readData
end

function BuildingUnlockFeatureController:getUnlockByBuildingId(buildingId)
     local tmpId =  atoi(buildingId)
    local bInfo = FunBuildController:call("getFunbuildForLua" ,tmpId);
    
    if bInfo == nil then --这里应该是都能好找到 
        return nil
    end
     
     local  tmpBuildId = math.floor(tmpId/1000)
    


   
    local starNum = bInfo:getProperty("starNum") or 0
    local starRate = math.floor(bInfo:getProperty("starRate")) 
    local level = tonumber(bInfo:getProperty("level")) + starNum
    
    
    local data = self:getUnlcokDataByLevel(tmpBuildId,level)
     
    if level >= 30 and starRate > 0   then -- 当等级达到荣耀等级 且有进度的时候这里默认他不出处理
        data = nil 
    end 
    if data == nil then
        return nil
    end
    local reData = {}

    reData.upBuildingId = tmpBuildId
    reData.unlockItems = data
    return reData
end 

function BuildingUnlockFeatureController:addAndRemoveTouchLayer(isAdd)
    
     
    if isAdd then
      if self.touchLayer == nil or tolua.isnull(self.touchLayer) then 
            local winSize = cc.Director:sharedDirector():getIFWinSize()
            self.touchLayer = cc.LayerColor:create(cc.c4b(0xff, 0x00, 0x00, 0x00), winSize.width, winSize.height)
            local function touchHandle( eventType, x, y )
                if eventType == "began" then
                    return true
                end
            end
            self.touchLayer:registerScriptTouchHandler(touchHandle)
            self.touchLayer:setTouchEnabled(true)
            self.touchLayer:setSwallowsTouches(true)
     end

     local uiLayer = SceneController:call("getCurrentLayerByLevel", LEVEL_MAX-1)
     if uiLayer then 
        uiLayer:addChild(self.touchLayer)
     end

    else 
         if self.touchLayer ~= nil and not tolua.isnull(self.touchLayer) then 
            if self.touchLayer:getParent() then 
                self.touchLayer:removeFromParent()
            end
        end
        self.touchLayer = nil
    end 


end
--funArr 针对于主堡 还有其他功能需要展示,传入
function BuildingUnlockFeatureController:isOpenUnlockView(buildingId,funArr)
    
     
        local funData = nil 
        local guidId = nil 
        local builldingUnLcok = nil
        local specialBuildingUnlock =  nil 

        if FUN_BUILD_MAIN_CITY_ID == tonumber(buildingId) then
          funData = UiCompoentControoller.checkOpenByLevel()
          specialBuildingUnlock = UiCompoentControoller.checkSpecialBuildingUnlock()
        end

        if CCCommonUtilsForLua:isFunOpenByKey("new_player_guide_2026") then
            guidId = self:getBuildingGuideId(buildingId)
        end
        builldingUnLcok = self:getUnlockByBuildingId(buildingId)
      
        if  builldingUnLcok == nil and funData == nil and specialBuildingUnlock == nil then
           
             if guidId  then
                PopupViewController:call('removeAllPopupView')
                LuaScriptGuideController:getInstance():push(guidId)
            end
            return false
        end

    --    if  builldingUnLcok == nil and specialBuildingUnlock == nil and funData  then  
    --         --值飞功能解锁
    --         PopupViewController:call('removeAllPopupView')
    --         UiCompoentControoller.openLockAction(funData)
    --         if guidId  then
    --             LuaScriptGuideController:getInstance():push(guidId)
    --         end
    --         return false 
    --     end 
    
    self:addAndRemoveTouchLayer(true)
    local function openView( dt )

        if   self.chedulerID  then 
            cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.chedulerID)
        end 
        PopupViewController:call('removeAllPopupView')
        --又有建筑解锁 弹板子
        local view = Drequire("game.CommonPopup.BuildingUnlockFeatureView"):create(builldingUnLcok,specialBuildingUnlock,funData,guidId)
        if view ~= nil then
            PopupViewController:call("addPopupView", view)
        end
        self:addAndRemoveTouchLayer(false)
	end
    


	self.chedulerID = cc.Director:getInstance():getScheduler():scheduleScriptFunc(openView, 0.05, false)

   -- self:openView()
   
    --这里要需要弹框
    
end 
--读取表格 并存入数组
function BuildingUnlockFeatureController:setUnlcokData(buildingId)
 
     local data = CCCommonUtilsForLua:call("getPropById", CC_ITOA(buildingId), "unlock_feature") --这里记得改
     
    --  if data == nil or data == "" then
    --     data = CCCommonUtilsForLua:call("getPropById", CC_ITOA(buildingId), "unlock_item") --这里记得改urn
    --  end

     if FUN_BUILD_ARTILLERY == CC_ITOA(buildingId) then 
        data = require("game.artillery.ArtilleryManager").getUnlockItem()
     end 
      
     
     self.buildingUnlockList[buildingId] = self.buildingUnlockList[buildingId] or {}

     if data == nil or data == "" then
        return
     end

     local arr =  string.split(data, "|")
     for k,v in pairs(arr) do
        local levelData = string.split(v, ",")
        
        if #levelData > 1 then 
            self.buildingUnlockList[buildingId][levelData[1]] = {}
            for i = 2, #levelData do
               table.insert(self.buildingUnlockList[buildingId][levelData[1]], levelData[i])
            end
        end 
     end
     
end 
return BuildingUnlockFeatureController
