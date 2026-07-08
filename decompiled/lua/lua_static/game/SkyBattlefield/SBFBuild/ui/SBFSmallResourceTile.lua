--大资源框
local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController")

SBFSmallResourceTile = class("SBFSmallResourceTile", function()
    return NewBaseTileLuaInfo:call("create")
end
)

function SBFSmallResourceTile:create( index )
    local tile = SBFSmallResourceTile.new(index)
    if tile:initView(index) then
        return tile
    end
end

function SBFSmallResourceTile:ctor(index)
    self.cityIndex = index
end

function SBFSmallResourceTile:initView( index )
    self:call("setCityIndex", index)
    if self:call("initTile", true) == false then return false  end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then return false end

    self.cityInfo = cityInfo
    self.luaMap = cityInfo:call("getLuaMap")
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

function SBFSmallResourceTile:createShareBtn()
    local point = WorldController:call("getPointByIndex", tonumber(self.cityIndex))
    local menuItem = SBFEController.getInstance():getShareButton(point,50)
    self:call("addNewNodeToRootNode", menuItem)
end

function SBFSmallResourceTile:onEnter()
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.cityInfo:getProperty("tileServerId"))
    cmd:send()

   
end

function SBFSmallResourceTile:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
    self:closeSchedule()
end


function SBFSmallResourceTile:openSchedule()

    if not self.v_scheduleId then
       
     --   self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 0.05 , false)
    end

end 

function SBFSmallResourceTile:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end

function SBFSmallResourceTile:refreshDetail(ref)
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
     
    self.uid = data.uid

     self:call("setTitleAndIcon", "UI_Sky_Res1.png",tostring(self.detailData.remain or 0))
     self = tolua.cast(self, "NewBaseTileLuaInfo")
      
     --self:call("setTitleIcon", "UI_Sky_Res1.png") --设置图标
      
    
    --  if  self.detailData.collectStartTime and  self.detailData.spd then 
    --     self:openSchedule()
    --  end 
end  

function SBFSmallResourceTile:updateTime(dt)
    
    self.production =  self.production - self.spd/20
    if  self.production > 0 then 
        local pd = math.floor(self.production)
        self:call("setTitleString", tostring(pd))
    else 
        self:closeSchedule()
    end 
end 

function SBFSmallResourceTile:refreshView()
    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end
    

    if  self.buildCampId == -1 then 
        self:call("setButtonCount", 2)
        setCallBack(getLang("115331"), 2, self.clickDetail, TileButtonState.ButtonInformation) -- 状态
        setCallBack(getLang("115386"), 3, self.Occupy, TileButtonState.ButtonGather) -- 108720=占领

      --  ButtonGather
    else 
        if   self.myCampId == self.buildCampId then --确定的建筑阵营 then
            -- 自己方
            if WorldController:call("isHasMyMarchAtIndex", self.cityIndex) then
                self:call("setButtonCount", 3)
                setCallBack(getLang("115331"), 2, self.clickDetail, TileButtonState.ButtonInformation) -- 状态
                setCallBack(getLang("108725"), 3, self.goHome, TileButtonState.ButtonGoHome) -- 返回
                setCallBack(getLang("9711735"), 1, self.clickTroopDetail, TileButtonState.ButtonCOSSoldireInfo)--部队详情
            else 
                self:call("setButtonCount", 2)
                setCallBack(getLang("108721"),3, self.Profile, TileButtonState.ButtonProfile) -- 108721=领主详情
                setCallBack(getLang("115331"), 2, self.clickDetail, TileButtonState.ButtonInformation) -- 状态
            end 
        else
            self:call("setButtonCount", 3)
            setCallBack(getLang("108722"), 2, self.clickDetect, TileButtonState.ButtonScout)--侦查
            setCallBack(getLang("115331"), 1, self.clickDetail, TileButtonState.ButtonInformation)--状态
            setCallBack(getLang("108723"), 3, self.clickAttack, TileButtonState.ButtonMarch)-- 攻击
        end  
    end 

   
end

function SBFSmallResourceTile:clickTroopDetail( ... )

    

    local view =  Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkySmallResTroopView"):create(self.cityIndex)
    PopupViewController:addPopupView(view)
    -- local uuid = ""
    -- local marchInfo = WorldController:call("getInstance"):getProperty("m_marchInfo")
    -- for k, v in pairs(marchInfo) do
    --     if v:getProperty("ownerType") == PlayerType.PlayerSelf and v:getProperty("endPointIndex") == self.cityIndex then
    --         uuid = v:getProperty("uuid")

    --         if v:getProperty("teamUid") ~= "" then
    --             uuid = v:getProperty("teamUid")
    --         end
    --     end
    -- end

    -- local dict = CCDictionary:create()
    -- dict:setObject(CCString:create("TroopBuildingDetailView"), "name")
    -- dict:setObject(CCString:create(uuid), "uuid")--marchId
    -- dict:setObject(CCString:create(tostring(self.cityIndex)), "pointId")
    -- LuaController:call("openPopViewInLua", dict)
    self:closeTile()
end 
function SBFSmallResourceTile:clickDetect( ... )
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

function SBFSmallResourceTile:Profile()
    -- 个人信息
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("RoleInfoView"), "name")
    dict:setObject(CCString:create(self.uid), "uid")
    LuaController:call("openPopViewInLua", dict)

    self:closeTile()
end

function SBFSmallResourceTile:clickDetail()
	-- 详情
    -- local params = {}
    -- params.detailData= self.detailData
    -- params.cityIndex =  self.cityIndex
    -- params.luaMap = self.luaMap
    -- local view = Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyResInfoDetailView"):create(params)
    --  PopupViewController:addPopupView(view)
    local data = {}
    data.cityInfo = self.cityInfo
    data.detailData = self.detailData
    if data.cityInfo == nil or data.detailData == nil then
        return
    end
    skyController.getInstance():openSkyWarInfoView(1,data)
    self:closeTile()
end




function SBFSmallResourceTile:goHome()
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


function SBFSmallResourceTile:clickDetect( ... )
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





function SBFSmallResourceTile:clickAttack()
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
function SBFSmallResourceTile:Occupy()
    -- 占领
    WorldController:call("openMarchDeploy", self.cityIndex, 1, 0, MarchMethodType.MethodBattle)
    self:closeTile()
end


function SBFSmallResourceTile:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    
    self:call("closeThis")
end
