--外城城门
local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController")

SBFOuterGateTile = class("SBFOuterGateTile",function()
    return NewBaseTileLuaInfo:call("create")
end
)
function SBFOuterGateTile:create( index )
    local tile = SBFOuterGateTile.new(index)
    if tile:initView(index) then
        return tile
    end
end

function SBFOuterGateTile:ctor(index)
    self.cityIndex = index
end

function SBFOuterGateTile:initView( index )

    self:call("setCityIndex", index)

    if self:call("initTile", true) == false then return false  end

    local cityInfo = WorldController:call("getCityInfoByIndex", index)

    if nil == cityInfo then return false end

    self.cityInfo = cityInfo
    self.luaMap = cityInfo:call("getLuaMap")
    -- dump(self.luaMap)
    if  tonumber(self.luaMap["sky_build_state"]) ==   skyController .BuildState.destroy then 
        return false 
    end 
    
    local curTime =  getTimeStamp()
    self.sky_shield_t = tonumber(self.luaMap.sky_shield_t) - curTime

    self.dataBack = false
    self.myCampId = tonumber(skyController.getInstance().myCampId) 
    self.buildCampId = skyController.getInstance():getBuildCampId(self.luaMap)

    registerNodeEventHandler(self)
    self:call("addToParent")
    self:refreshView()
    self:createShareBtn()
    return true
end

function SBFOuterGateTile:createShareBtn()
    local point = WorldController:call("getPointByIndex", tonumber(self.cityIndex))
    local menuItem = SBFEController.getInstance():getShareButton(point,0)
    self:call("addNewNodeToRootNode", menuItem)
end

function SBFOuterGateTile:refreshDetail(ref)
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
function SBFOuterGateTile:onEnter()
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.cityInfo:getProperty("tileServerId"))
    cmd:send()

end

function SBFOuterGateTile:onExit()
   unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

function SBFOuterGateTile:refreshView()
    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end
    
    if self.luaMap.sky_can_fight == "0" or self.sky_shield_t > 0 then 
        self:call("setButtonCount", 1)
        setCallBack(getLang("115331"), 1, self.clickDetail, TileButtonState.ButtonInformation)
        return 
    end 

    if  self.myCampId ~= self.buildCampId  and self.buildCampId ~= 0 then --确定的建筑阵营
        self:call("setButtonCount",2)
        setCallBack(getLang("115331"), 2, self.clickDetail, TileButtonState.ButtonInformation)
        setCallBack(getLang("108607"), 3, self.clickAttack, TileButtonState.ButtonMarch)	
      	--108607=攻击
    elseif  self.myCampId == self.buildCampId then 
        self:call("setButtonCount",1)
        setCallBack(getLang("115331"), 1, self.clickDetail, TileButtonState.ButtonInformation)
        -- setCallBack(getLang("108607"), 1, self.clickAttack, TileButtonState.ButtonMarch)	
        -- -- self:call("setButtonCount",1)
        -- -- setCallBack(getLang("110076"), 1, self.onInfoClick, TileButtonState.ButtonInformation)		
    elseif  self.buildCampId == 0 then 
        self:call("setButtonCount",2) --这里暂时 应该没有属性
        setCallBack(getLang("115331"), 2, self.clickDetail, TileButtonState.ButtonInformation)
        setCallBack(getLang("108607"), 3, self.clickAttack, TileButtonState.ButtonMarch)	
     
    end    

   
end


function SBFOuterGateTile:clickDetail()
	-- 详情
    local data = {}
    data.cityInfo = self.cityInfo
    data.detailData = self.dataDetail
    skyController.getInstance():openSkyWarInfoView(1,data)
    self:closeTile()
end

 --根据建阵营计算朝向
--阵营从0开始 方向从1开始
function  SBFOuterGateTile:getDirectionByCampId(campId)
    
    local direct = (tonumber(campId) + 1 )%4
    return 
end 
function SBFOuterGateTile:clickAttack()
   -- LuaController:call("gotoWorldTile", cc.p(0, 0))
  

   if  self.sky_shield_t > 0 then 

    return 
   end 
    local function doMarch()
        --  WorldController:call("openMarchDeploy", self.cityIndex, 1)
          WorldController:call("openMarchDeploy", self.cityIndex, 1, 0, MarchMethodType.MethodBattle)
      end
    --   local warningTips = ToolController:call("getBeforeBattleWarning")
    --   if warningTips ~= "" then
    --       YesNoDialog:call("show", warningTips, cc.CallFunc:create(doMarch))
    --   else
    --       doMarch()
    --   end
      doMarch()
    self:closeTile()
end




function SBFOuterGateTile:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    
    self:call("closeThis")
end
