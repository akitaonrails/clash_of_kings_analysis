TreasureMapActDigTile = class("TreasureMapActDigTile", function()
    return NewBaseTileLuaInfo:call("create")
end
)

local treasureState = {
    not_dig = 0,---没有挖掘
    digging = 1 -- 挖掘中
}

function TreasureMapActDigTile:create( index )
     
    if CCCommonUtilsForLua:isFunOpenByKey("night_market") then
        if isCrossServerNow() then
             CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
             return nil
        end
        local tile = TreasureMapActDigTile.new(index)
        
        if tile:initView(index) then
            
            return tile
        end
    else
       
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("152622"))

    end
    return nil
end

function TreasureMapActDigTile:ctor(index)
    self.cityIndex = index
    self.controller =  require("game.FestivalActivities.TreasureMap.TreasureMapActCtr").getInstance()
   
end

function TreasureMapActDigTile:initView( index )
    self.m_rewards = {}--奖励
    self:call("setCityIndex", index)
    if self:call("initTile", true) == false then return false  end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then return false end



    local dataMap = cityInfo:call("getLuaMap")
    if dataMap == nil then
              --dump("dataMap----- nil-----")
          return false
    end
    --dump(dataMap,"dataMap---------")
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo ==nil then
        --dump("playerInfo----- nil-----")
       return false
    end
            
     self.pointType = cityInfo:getProperty("luaType")
 
   if self.pointType == WorldCityType.treasureMap and dataMap.uid ~= playerInfo:getProperty("uid")   then
       CCCommonUtilsForLua:call("flyHint", "", "", getLang("670512"))
       return
   end
   self.state = tonumber(dataMap.state)
    self.cityInfo = cityInfo
    self.dataBack = false
    registerNodeEventHandler(self)
    self:call("addToParent")
    self:refreshView()

    return true
end

function TreasureMapActDigTile:refreshView()
    if self.cityInfo == nil then
        return
    end

    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback)) 
    end    

  
    if self.state ==  treasureState.not_dig or self.pointType == WorldCityType.treasureMap_special then
          self:call("setButtonCount", 2)
           setCallBack(getLang("134019"), 2, self.clickExplore, TileButtonState.ButtonOccupy)
           setCallBack(getLang("102139"), 3, self.clickInfo, TileButtonState.ButtonInformation)

    elseif self.state ==  treasureState.digging then
         self:call("setButtonCount", 3)
         setCallBack(getLang("108724"), 2, self.clickTroopView, TileButtonState.ButtonViewTroop) -- 108724=部队详情
         setCallBack(getLang("108572"), 3, self.clickGoHome, TileButtonState.ButtonGoHome) -- 108572=返回
         setCallBack(getLang("102139"), 1, self.clickInfo, TileButtonState.ButtonInformation)
    end

    
end








function TreasureMapActDigTile:onEnter()
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
       
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.cityInfo:getProperty("tileServerId"))
    cmd:send()

end
function TreasureMapActDigTile:refreshDetail(dict)
     if dict == nil then
            return
      end
             dict = tolua.cast(dict, "CCDictionary")
            local data = dictToLuaTable(dict)
            -- dump(data,"dict-----")
            self.canMarch = data.canMarch == "1"
             -- dump(self.canMarch,"self.canMarch-----")
             self.m_rewards.random = data.random
             self.m_rewards.fixed = data.fixed
end
function TreasureMapActDigTile:onExit( ... )
   
     unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK") 
    
end
function TreasureMapActDigTile:clickExplore( ... )
    if self.pointType == WorldCityType.treasureMap  or (self.pointType == WorldCityType.treasureMap_special and self.canMarch ) then
         WorldController:call("openMarchDeploy", self.cityIndex, 1, 0, 43)
    end

    self:closeTile()  
end

function TreasureMapActDigTile:clickTroopView( ... )
       

     WorldController:call("openViewTroopInfo",self.cityIndex)
      self:closeTile()   
  
  
end
function TreasureMapActDigTile:clickGoHome( ... )
    local function confirmFunc()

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
 
    YesNoDialog:show(getLang("111503"), confirmFunc)  
  
end

function TreasureMapActDigTile:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")  
    self:call("closeThis")
end

function TreasureMapActDigTile:clickInfo( ... )
    local reward = self.m_rewards
    local view = Drequire("commonView.RewardListShowViewAll"):create({
                fixedId = reward.fixed,
                randomId = reward.random,
                fixed = arrayToLuaTable(GlobalData:call("getCachedRewardData", reward.fixed)),
                random = arrayToLuaTable(GlobalData:call("getCachedRewardData", reward.random))
            })
    PopupViewController:addPopupView(view)
    GlobalData:call("checkAndRequestRewardData", reward.fixed)
    GlobalData:call("checkAndRequestRewardData", reward.random)
end


return TreasureMapActDigTile
