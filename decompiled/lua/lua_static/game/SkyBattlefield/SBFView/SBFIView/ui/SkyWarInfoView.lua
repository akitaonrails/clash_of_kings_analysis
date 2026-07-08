
local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()

local SkyWarInfoView = class("SkyWarInfoView", function()
    return PopupBaseView:create()
end)

-- 展示类型及描述
local E_INFO_TYPE = {
    resource = 1,--资源存量及采集量
    camp = 2,--阵营
    army = 3,--军队数量
    def = 4,--城防 
   -- points = 6,
    player = 5, --玩家
    points = 6,
    car = 7,--矿车
}
local SkyWarInfoCell = class("SkyWarInfoCell",cc.Layer)

local ccud = cc.UserDefault:getInstance()

--这里需要知道是马车还是城堡
function SkyWarInfoView:create(type,data)
    local view = SkyWarInfoView.new()
    Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyWarInfoView_ui"):create(view, 0)
    if view:initView(type,data) == false then
        return nil
    end
    return view
end

function SkyWarInfoView:initView(type,data)
     
    self:touchLayerRegister()

    self.m_type = type
    self.data = data
    self.m_listData = {}
   
    if type == 1 then  --建筑
        self:updateBuidInfo()
    elseif type == 2 then --行军
        self:updateMarchInfo()
    end 
    self.ui.m_pLabelTTF4:setVisible(false)
 
    self.ui.m_timeTitle:setString(getLang("165176"))
    self.ui.m_pLabelTTF4:setString(getLang("140125"))


    local  scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_nodeScroll:getContentSize()
	self.viewSize = viewSize
	scrollView:setViewSize(viewSize)
	scrollView:setPosition(CCPoint(0,0))
	scrollView:setScale(1.0)
	scrollView:ignoreAnchorPointForPosition(true)
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	scrollView:setClippingToBounds(true)
    scrollView:setBounceable(false)
    scrollView:setTouchEnabled(true)
    self.scrollView = scrollView
    self.ui.m_nodeScroll:addChild(scrollView)

    self:initWarTableView()
    return true
end

-- 52661310=大资源矿描述
-- 52661311=小资源矿描述
-- 52661312=矿车描述
-- 52661313=税收站描述
-- 52661314=外城门描述
-- 52661315=内城门描述
-- 52661316=据点描述
-- 52661317=关口描述
-- 52661318=女神描述


function SkyWarInfoView:initWarTableView()

    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_infoNode:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_infoNode:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 


function SkyWarInfoView:tableCellAtIndex(tabView, idx)
	if (idx >= #self.m_listData) then return end
    
    local luaIndex  = idx +1 
	local warInfo  =  self.m_listData[luaIndex]
	local cell = tabView:dequeueCell()
	if not cell then
		cell =SkyWarInfoCell:create() --默认为0
	end
	cell:updateView(warInfo)
	return cell
end

function SkyWarInfoView:numberOfCellsInTableView(tabView)
   
	return #self.m_listData
end

function SkyWarInfoView:cellSizeForTable(tabView, idx)
    
	return 480,100
end

function SkyWarInfoView:getCarDescribe(type)
    if tostring(type)  == "3" then 
       return  getLang("52661318")
    else 
        return  getLang("52661312")
    end 
end

function SkyWarInfoView:getCarName(type)
    if tostring(type) == "3" then 
       return  getLang("52661109")
    else 
        return  getLang("52661123")
    end 
end

function SkyWarInfoView:getDescribe(m_targetType,sky_option_build_id)
    local  bildName = ""

    if m_targetType == WorldCityType.SKYBATTLEFIELD_GODDESS then 
        bildName =  "52661318"
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_INNER_GATE then 
        bildName =  "52661315"
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_OUTER_GATE then 
        bildName = "52661314" 
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_GATE_WAY then 
        bildName = "52661317"
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_STRONGPOINT then 
        bildName = "52661316"
    elseif m_targetType == WorldCityType.SKY_STRONGPOINT2 then 
        bildName = "52661316"
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_TAX_STATION then 
        bildName = "52661313"
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_BIG_RESOURCE then 
        bildName = "52661310"
    elseif m_targetType == WorldCityType.SKY_RESOURCE then 
        bildName = "52661311"
     elseif m_targetType == WorldCityType.SKY_MECHANICAL_CAMP  or
        m_targetType == WorldCityType.SKY_ASSEMBLY_HALL  or
         m_targetType == WorldCityType.SKY_BUILDING_LOCATION then 
       
            if sky_option_build_id == "" then 
                 bildName = "360425"
                 if m_targetType == WorldCityType.SKY_MECHANICAL_CAMP then 
                     bildName = "360474"
                 elseif m_targetType == WorldCityType.SKY_ASSEMBLY_HALL then 
                     bildName = "360475"
                 end 
            else 
                 local  config = SkyBattlefieldController:getSkySelecttableBuildData(sky_option_build_id)
                 bildName = config.des
            end 
    end 
    
    return getLang(bildName)
end 
function SkyWarInfoView:updateBuidInfo()
    local luaMap = self.data.cityInfo:call("getLuaMap")
    local  targetType =  self.data.cityInfo:getProperty("luaType")
    local name =   SkyBattlefieldController:getbuildName(tonumber(targetType),self.data.sky_option_build_id)
    self.ui.m_titleText:setString(name)
    
    local describe = self:getDescribe(tonumber(targetType),luaMap.sky_option_build_id)
   -- self.ui.m_infoText:setString(describe)
    self:updateDescInfo(describe)
    
    self.ui.m_timeTitle:setVisible(false)
    self.ui.m_timeText:setVisible(false)

  if tonumber(luaMap.sky_build_state)  == SkyBattlefieldController.BuildState.Occupying then 
        local curTime =  getTimeStamp()
        self.endTime = tonumber(luaMap.skyoet) - curTime

        if not self.v_scheduleId and self.endTime > 0 then
            self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
            self:updateTime()
            self.ui.m_timeTitle:setVisible(true)
            self.ui.m_timeText:setVisible(true)
        end
  end  
   
   if targetType ==   WorldCityType.SKY_RESOURCE then
    self.campId = tonumber(luaMap.sky_camp_id)
   else
    self.campId = self:isViewBuildInfo(luaMap)
   end 
   
end 

   

function SkyWarInfoView:isViewBuildInfo(luaMap)
    
    if tonumber(luaMap.sky_build_state)  == SkyBattlefieldController.BuildState.Occupying then 
        local curTime =  getTimeStamp()
        local  mTime = tonumber(luaMap.skyoet) - curTime

        if   mTime > 0  then 
            return  tonumber(luaMap.sky_temporary_camp_id)
        end 
         
    end 

    if tonumber(luaMap.sky_occupy_camp_id) >=0 then 
        return tonumber(luaMap.sky_occupy_camp_id)
    end 

    return  -1 
end 

function SkyWarInfoView:updateTime()
     
    self.endTime = self.endTime  - 1
    
    if self.endTime > 0 then 
        self.ui.m_timeText:setString(CC_SECTOA(self.endTime))
    else 
        self.ui.m_timeTitle:setVisible(false)
        self.ui.m_timeText:setVisible(false)
        self:closeSchedule()
    end 
    
   
end 

function SkyWarInfoView:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end



function SkyWarInfoView:setEffectNode()
    
 
    local  name = SkyBattlefieldController:getSkySelecttableBuildData(self.data.sky_option_build_id).effect_pic

    local  tn =   cc.Node:create()
    local bg = CCLoadSprite:createSprite("Common666_butten_dibu.png")
    tn:addChild(bg)

    local effectIcon = CCLoadSprite:createSprite(name..".png")
   -- effectIcon:setPosition(ccp(0,10))
    effectIcon:setScale(0.7)
    tn:addChild(effectIcon)
   
    return tn,bg:getContentSize().height
end 

function SkyWarInfoView:updateDescInfo(describe)

    --self.ui.m_nodeScroll:removeAllChildren()
    local itemNumLabel = cc.Label:createWithSystemFont(describe, "Helvetica", 22, cc.size(400,0))
    itemNumLabel:setAnchorPoint(0, 1)
    itemNumLabel:setColor(cc.c3b(242,195,84))

   -- itemNumLabel:setPosition(cc.p(-viewSize.width/2 +10,20)) 

    if  self.m_type == 1   then 
       if self.data.sky_option_build_id and self.data.sky_option_build_id ~= "" then 
           local tn,height = self:setEffectNode()
           tn:setPosition(200,340 - height/2)
           
           itemNumLabel:setPosition(ccp(0,340  -  height - 20))
           self.ui.m_nodeScroll:addChild(tn)
           self.ui.m_nodeScroll:addChild(itemNumLabel)
       else 
          
             itemNumLabel:setPosition(ccp(0,250))
            self.ui.m_nodeScroll:addChild(itemNumLabel)
       
       end 

    else 
        self.ui.m_nodeScroll:addChild(itemNumLabel)
        self.ui.m_nodeScroll:setPosition(0,175)
    end 
end 

function SkyWarInfoView:updateMarchInfo()
   
    local name = self:getCarName(self.data.type)
    self.ui.m_titleText:setString(name)

    local describe = self:getCarDescribe(self.data.type)

  --  self.ui.m_infoText:setString(describe)
    self:updateDescInfo(describe)

    self.campId = self:isViewMarchInfo(self.data)
    
    self.ui.m_nodeScroll:setVisible(self.campId < 0)
    self.ui.m_infoNodeRoot:setVisible(self.campId >= 0)

    self.ui.m_timeTitle:setVisible(false)
    self.ui.m_timeText:setVisible(false)

  if  self.data.m_state == 2  then

        self.endTime =  (self.data.obtainEndTime -   WorldController:call("getTime")) /1000
        if not self.v_scheduleId and self.endTime > 0 then
          
            self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
            self:updateTime()
            self.ui.m_timeTitle:setVisible(true)
            self.ui.m_timeText:setVisible(true)
        end
  end  
  

end 

function SkyWarInfoView:isViewMarchInfo(marchInfo)
    local skyoet =  tonumber(marchInfo.obtainEndTime or 0) /1000--占领倒计时 
    local sky_camp_id =  SkyBattlefieldController:getCampId(marchInfo.campId) --初始阵营
    local sky_occupy_camp_id =  SkyBattlefieldController:getCampId(marchInfo.obtainCampId) --占领占领阵营
    local sky_temporary_camp_id =   SkyBattlefieldController:getCampId(marchInfo.sky_temporary_camp_id) -- 临时阵营 

    if SkyBattlefieldController:isTimeOver(skyoet) and  sky_temporary_camp_id >= 0  then  --阵营从0开始
        return sky_temporary_camp_id
    end 
     
    if   sky_occupy_camp_id >= 0  then  --阵营从0开始
        return sky_occupy_camp_id
    end 

    return -1 
end 
function SkyWarInfoView:touchLayerRegister()
    -- body
    local function touchHandle(eventType, x, y )
		if isTouchInside(self.ui.m_pLayerbg, x, y) then
			return 
		end 
		if isTouchInside(self.ui.m_pTouchLayer, x, y)  then
			Dprint("touchHandle")
			if eventType == "began" then
				return true
			elseif eventType == "moved" then
			
			else
				
				PopupViewController:call("removePopupView", self)
			end
		end 
	end
	self.ui.m_pTouchLayer:registerScriptTouchHandler(touchHandle)
	self.ui.m_pTouchLayer:setTouchEnabled(true)
	self.ui.m_pTouchLayer:setSwallowsTouches(false)
end

function SkyWarInfoView:updateCarDataList(data)

    marchInfo = self.data
    local  info1 = {}
    info1.type = E_INFO_TYPE.camp
    info1.campId =  SkyBattlefieldController:getCampId(marchInfo.campId) 
    table.insert(self.m_listData,info1)
    
    if marchInfo.type ~= 3 then 
        local  info2 = {}
        info2.type = E_INFO_TYPE.car 
        info2.curNum =  tonumber(marchInfo.curResource or 0) 
        info2.maxNum =  tonumber(marchInfo.maxResource or 0) 
        table.insert(self.m_listData,info2)
    end 
   
    if data.cur and data.max then
        local  info3 = {}
        info3.type = E_INFO_TYPE.army 
        info3.curNum =  tonumber(data.cur or 0) 
        info3.maxNum =  tonumber(data.max or 0) 
        table.insert(self.m_listData,info3)
    end 
    
end 
function SkyWarInfoView:updateDataList(tbl)
    -- 展示类型及描述
-- local E_INFO_TYPE = {
--     resource = 1,--资源存量及采集量
--     camp = 2,--阵营
--     army = 3,--军队数量
--     def = 4,--城防 
--     player = 5, --玩家
-- }
    local luaMap = self.data.cityInfo:call("getLuaMap")
    local  targetType =  self.data.cityInfo:getProperty("luaType")

    if targetType ==  WorldCityType.SKY_RESOURCE then --只显示总量
          
        local  info1 = {}
        info1.type = E_INFO_TYPE.camp
        info1.campId =  tonumber(luaMap.sky_camp_id) 
        table.insert(self.m_listData,info1)
        
        local  info2 = {}
        info2.type = E_INFO_TYPE.resource
        info2.curNum =  tonumber(self.data.detailData.hasCollect or 0) 
        info2.maxNum =  tonumber(self.data.detailData.remain or 0) + tonumber(self.data.detailData.hasCollect or 0) 
        table.insert(self.m_listData,info2)

    elseif   targetType ==  WorldCityType.SKYBATTLEFIELD_INNER_GATE or  targetType ==  WorldCityType.SKYBATTLEFIELD_OUTER_GATE  then --只显示总量

        local  info1 = {}
        info1.type = E_INFO_TYPE.camp
        info1.campId =  tonumber(luaMap.sky_camp_id) 
        table.insert(self.m_listData,info1)
        
        local  info2 = {}
        info2.type = E_INFO_TYPE.def
        info2.curNum =  tonumber(self.data.detailData.cityDef or 0) 
        info2.maxNum =  tonumber(self.data.detailData.cityDefMax or 0) 
        table.insert(self.m_listData,info2)

    --      ,SKY_MECHANICAL_CAMP = 449 --449 天空战场 机械营
    -- ,SKY_MECHANICAL_CAMP_RANGE = 450 --450 天空战场 机械营周边
    -- ,SKY_ASSEMBLY_HALL = 451 -- 451 天空战场 集会大厅
    -- ,SKY_ASSEMBLY_HALL_RANGE = 452 --452 天空战场 集会大厅周边
    -- ,SKY_BUILDING_LOCATION = 453 --453 天空战场 -建筑位
    -- ,SKY_BUILDING_LOCATION_RANGE = 454 --454 天空战场 -建筑位周边

    elseif   targetType ==  WorldCityType.SKYBATTLEFIELD_STRONGPOINT or  
             targetType ==  WorldCityType.SKY_STRONGPOINT2  or 
             targetType ==  WorldCityType.SKY_MECHANICAL_CAMP  or
             targetType ==  WorldCityType.SKY_ASSEMBLY_HALL  or
             targetType ==  WorldCityType.SKY_BUILDING_LOCATION 
          then --带血条 有主兵的
        local  info1 = {}
        info1.type = E_INFO_TYPE.camp
        info1.campId = self.campId >= 0 and self.campId or tonumber(luaMap.sky_camp_id) 
        table.insert(self.m_listData,info1)

        local  info2 = {}
        info2.type = E_INFO_TYPE.def
        info2.curNum =  tonumber(self.data.detailData.cityDef or 0) 
        info2.maxNum =  tonumber(self.data.detailData.cityDefMax or 0) 
        table.insert(self.m_listData,info2)

        local  info3 = {}
        info3.type = E_INFO_TYPE.army 
        info3.curNum =  tonumber(tbl.cur or 0) 
        info3.maxNum =  tonumber(tbl.max or 0) 
        table.insert(self.m_listData,info3)
        
    elseif   targetType ==  WorldCityType.SKYBATTLEFIELD_TAX_STATION or  targetType ==  WorldCityType.SKYBATTLEFIELD_BIG_RESOURCE  then --只显示总量

        if  self.campId >= 0 then 
            local  info1 = {}
            info1.type = E_INFO_TYPE.camp
            info1.campId = self.campId 
            table.insert(self.m_listData,info1)
        else 
            self.ui.m_nodeScroll:setVisible(true)
            self.m_tableView:setTouchEnabled(false)
        end 
       
      
        local  info3 = {}
        info3.type = E_INFO_TYPE.army 
        info3.curNum =  tonumber(tbl.cur or 0) 
        info3.maxNum =  tonumber(tbl.max or 0) 
        table.insert(self.m_listData,info3)
    else 
       
        local  info1 = {}
        info1.type = E_INFO_TYPE.camp
        info1.campId = self.campId >= 0 and self.campId or tonumber(luaMap.sky_camp_id) 
        table.insert(self.m_listData,info1)
      
        
        local  info3 = {}
        info3.type = E_INFO_TYPE.army 
        info3.curNum =  tonumber(tbl.cur or 0) 
        info3.maxNum =  tonumber(tbl.max or 0) 
        table.insert(self.m_listData,info3)

    end 
end 
function SkyWarInfoView:updateCarInfo(param)
    local data = dictToLuaTable(param)
    self.ui.m_nodeScroll:setVisible(false)
    self.ui.m_infoNodeRoot:setVisible(true)
    self:updateCarDataList(data)
    self:initWarTableView()
end 
function SkyWarInfoView:updateBuildInfo(tbl)

  self.ui.m_nodeScroll:setVisible(false)
  self.ui.m_infoNodeRoot:setVisible(true)
  self.ui.m_pLabelTTF4:setVisible(self.campId>=0)
  
  self:updateDataList(tbl)
  self:initWarTableView()

end 

function SkyWarInfoView:onEnter()
   
    registerScriptObserver(self, self.updateCarInfo,"SBFM_COMMERCIAL_ASSISTVIEW")
    gNotifierCenter:listen("sky_war_info_update", self.updateBuildInfo, self) 
    if self.m_type == 1 then 
        local luaMap = self.data.cityInfo:call("getLuaMap")
        local  targetType =  self.data.cityInfo:getProperty("luaType")

        if targetType ==  WorldCityType.SKY_RESOURCE then  --小资源框只在有人采集的时候，下次甚于资源

            if luaMap.uid and luaMap.uid~="" then 
                self:updateBuildInfo()
            end 
        elseif  targetType ==  WorldCityType.SKYBATTLEFIELD_INNER_GATE or  targetType ==  WorldCityType.SKYBATTLEFIELD_OUTER_GATE then 
            self:updateBuildInfo()
        else 
            if SkyBattlefieldController.currentStage ==  SkyStageType.SKY_WAR then --大战没有
                SkyBattlefieldController:requestBuildInfo(tonumber(self.data.cityInfo:getProperty("cityIndex")))
            end 
           
        end 
    elseif self.m_type == 2 then 

       if self.campId >= 0 then 
         SBFMController.getInstance():reinforce(self.data.uuid)
       end 
    end 
end

function SkyWarInfoView:onExit()
    gNotifierCenter:ignore("sky_war_info_update", self.updateBuildInfo, self) 
    unregisterScriptObserver(self, "SBFM_COMMERCIAL_ASSISTVIEW")
    self:closeSchedule()
	self:stopAllActions()
end

function SkyWarInfoView:onInfoClick()
     
    local describe = ""
    if self.m_type == 1 then 
        local luaMap = self.data.cityInfo:call("getLuaMap")
        local  targetType =  self.data.cityInfo:getProperty("luaType")
         describe = self:getDescribe(tonumber(targetType),luaMap.sky_option_build_id)

    else 
         describe = self:getCarDescribe(self.data.type)

    end  
 
   
    local tbl = {}
    tbl["content"] = describe
    tbl["title"] = getLang("108730")
    local view = Drequire("game.CommonPopup.CommonPopView"):create(tbl)
    PopupViewController:addPopupView(view)
end 

function SkyWarInfoCell:create(params)
    local view = SkyWarInfoCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"SkyWarInfoCell.ccbi",0,nil,true, nil)
    if  view:initView() then  return view end 
end 

function SkyWarInfoCell:initView() 
    
    return true
end 

function SkyWarInfoCell:updateView(config) 

    self.ui.m_pNodeIcon:removeAllChildren()
    local icon = self:getSpriteByType(config)
    self.ui.m_pNodeIcon:addChild(icon)
    
    local info = self:getInfoByType(config)
    self.ui.m_infoText:setString(info)
end 


function SkyWarInfoCell:getInfoByType(config) 
    

    local info = ""
    if config.type == E_INFO_TYPE.resource then 
        info = getLang("102173",config.curNum,config.maxNum)
    elseif config.type == E_INFO_TYPE.camp then 

      local camp  = SkyBattlefieldController :getCampById(config.campId)
      if camp then
		local campName = SBFCampCtrl.getInstance():getCampName(camp,camp.angleType)
        info = campName
	 end
      
    elseif config.type == E_INFO_TYPE.army then 
        info = getLang("102173",config.curNum,config.maxNum)
    elseif config.type == E_INFO_TYPE.def then 
        info = getLang("102173",config.curNum,config.maxNum)
    elseif config.type == E_INFO_TYPE.point then 
        info = getLang("102173",config.curNum,config.maxNum)
    elseif config.type == E_INFO_TYPE.player then 
        info = config.name or ""
    elseif config.type == E_INFO_TYPE.car then 
        info = getLang("102173",config.curNum,config.maxNum)
    end 

   return info
end 

function SkyWarInfoCell:getSpriteByType(config) 

    if config.type == E_INFO_TYPE.resource then 
        
      
        local icon = CCLoadSprite:createSprite("UI_Sky_Res1.png")
        CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 64, true)
        return icon

    elseif config.type == E_INFO_TYPE.camp then 

        local  faceId = SkyBattlefieldController :getFaceId(config.campId)
        
        local icon = CCLoadSprite:createSprite("sky_face_"..faceId..".png")
        CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 64, true)
        return icon

    elseif config.type == E_INFO_TYPE.army then 

        local icon = CCLoadSprite:createSprite("go_marching.png")
        CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 64, true)
        return icon
    elseif config.type == E_INFO_TYPE.point then 

        local icon = CCLoadSprite:createSprite("icon_alBDPoint.png")
        CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 64, true)
        return icon
     
    elseif config.type == E_INFO_TYPE.def then 

        local icon = CCLoadSprite:call("createSprite","cityDef_icon.png")
        CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 64, true)
        return icon

    elseif config.type == E_INFO_TYPE.player then 

        local icon = CCCommonUtilsForLua:call("makeUserHeadIcon", config.uid, config.pic, config.picfraId or 0, config.picVer or "", 64)
        return icon
    elseif config.type == E_INFO_TYPE.car then 

        local icon = CCLoadSprite:createSprite("UI_Sky_Res2.png")
        CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 64, true)
        return icon

    end 

   
end 
return SkyWarInfoView