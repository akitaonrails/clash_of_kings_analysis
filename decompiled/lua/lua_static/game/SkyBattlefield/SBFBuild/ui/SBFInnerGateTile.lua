--内城城门
local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController")
SBFInnerGateTile = class("SBFInnerGateTile", function()
    return NewBaseTileLuaInfo:call("create")
end
)

function SBFInnerGateTile:create( index )
    local tile = SBFInnerGateTile.new(index)
    if tile:initView(index) then
        return tile
    end
end

function SBFInnerGateTile:ctor(index)
    self.cityIndex = index
end

function SBFInnerGateTile:initView( index )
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

    self.myCampId = tonumber(skyController.getInstance().myCampId) 
    self.initialCampId = tonumber(self.luaMap.sky_camp_id) 
    self.occupyCampId = tonumber(self.luaMap.sky_occupy_camp_id) 

    --tonumber(self.cityInfo.sky_camp_id or 0) 
    self.dataBack = false
    registerNodeEventHandler(self)
    self:call("addToParent")
    self:refreshView()
    self:createShareBtn()
    return true
end

function SBFInnerGateTile:createShareBtn()
    local point = WorldController:call("getPointByIndex", tonumber(self.cityIndex))
    local menuItem = SBFEController.getInstance():getShareButton(point,0)
    self:call("addNewNodeToRootNode", menuItem)
end

function SBFInnerGateTile:onEnter()
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.cityInfo:getProperty("tileServerId"))
    cmd:send()
end

function SBFInnerGateTile:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

function SBFInnerGateTile:refreshView()
    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end

    if self.luaMap.sky_can_fight == "0" or  tonumber(self.luaMap.sky_build_state)  == skyController.BuildState.destroy then 
        self:call("setButtonCount", 1)
        setCallBack(getLang("115331"), 1, self.clickDetail, TileButtonState.ButtonInformation)
        return 
    end 
     
    if  self.myCampId ~= self.initialCampId  then --确定的建筑阵营
        self:call("setButtonCount", 2)
        setCallBack(getLang("115331"), 2, self.clickDetail, TileButtonState.ButtonInformation)
        setCallBack(getLang("108607"), 3, self.clickAttack, TileButtonState.ButtonMarch)	
		--108607=攻击
    elseif  self.myCampId == self.initialCampId then 
         self:call("setButtonCount", 1)
         setCallBack(getLang("115331"), 1, self.clickDetail, TileButtonState.ButtonInformation)
    end 
   
end

function SBFInnerGateTile:clickDetail()
	-- 详情
    local data = {}
    data.cityInfo = self.cityInfo
    data.detailData = self.dataDetail
    skyController.getInstance():openSkyWarInfoView(1,data)
    self:closeTile()
end

function SBFInnerGateTile:refreshDetail(ref)
    local data = dictToLuaTable(ref)
    if ref == nil then
        return
    end
    
    local isInWorld = WorldController:call("getInstance"):getProperty("isInWorld")
    if not isInWorld then 
        return 
    end
    self.dataDetail = data
 end 

function SBFInnerGateTile:clickAttack()
    
    if  self.myCampId ~= self.occupyCampId   then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52661107"))
        self:closeTile()
        return 
    end 
      

      WorldController:call("openMarchDeploy", self.cityIndex, 1, 0, MarchMethodType.MethodBattle)
    --   local warningTips = ToolController:call("getBeforeBattleWarning")
    --   if warningTips ~= ""  then
    --       YesNoDialog:call("show", warningTips, cc.CallFunc:create(doMarch))
    --   else
    --       doMarch()
    --   end
    self:closeTile()
end

function SBFInnerGateTile:onInfoClick()
   
   self:closeTile()
end

function SBFInnerGateTile:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    
    self:call("closeThis")
end
