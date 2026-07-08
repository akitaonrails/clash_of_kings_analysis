

local AbyssWarMapView = class("AbyssWarMapView", function( )
	return PopupBaseView:create()
end)

local ccud = cc.UserDefault:getInstance()

local TAG_WIDTH = 640 
local TAG_HEIGHT = 1336
local Layer_BUILD_ZORDER = 1001

local AbyssWarMapIcon = class("AbyssWarMapIcon",cc.Layer)
function AbyssWarMapView:create()
    local view = AbyssWarMapView.new()
    Drequire("game.AbyssWar.AbyssWarMapView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
 --   if view:initView() then return view end
end


function AbyssWarMapView:ctor()
  
 
end


--miniMap
function AbyssWarMapView:initView()

	 --self:call("setModelLayerDisplay", false)
    -- self:call("setSwallowsTouches", true)
	-- self:call("setNeedCheckUpperAllAtOneceListenner", true)
    -- self:call("setViewSwallowTouch", false)
     registerTouchHandler(self)

    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(self.winSize)



	
	self.mapListView  = nil 

	 self.mapPointNodeList = {}


	self:setMapZorder()
  --  self:setMapPoint()
	self.isTouch = false
   -- self.ui.m_pSpritebg:setScaleY(0.8)
    local winSize = getWinSize()
    self.scale = 1
    if  winSize.height < TAG_HEIGHT then
        self.scale = winSize.height / TAG_HEIGHT
        self.ui.m_pSpritebg:setScaleY(self.scale)
        self.scale = math.max(self.scale, 0.8)
    end

    self:setTitleName(getLang("52793087"))
    --self.ui.m_titleTxt:setString(getLang("52793087"))

    return true
end

function AbyssWarMapView:setMapPoint()


    local  mapConfig = AbyssWarController:getInstance():getAbyssWarModle():getAbyssWarMapConfig()

    local  mapPointList =  AbyssWarController:getInstance().mapList
    
    local index = 0
    for k, v in pairs(mapConfig) do 
       if not  self.mapPointNodeList[v.level_group] then
            local  serverData = mapPointList[v.level_group]
            index = index + 1
            if  serverData then
                local  mapIcon = AbyssWarMapIcon:create(v,serverData,index)
                self.mapPointNodeList[v.level_group] = mapIcon 
                mapIcon:setRootScale(0.9)
                if self.ui["m_pNode"..v.order] then
                    self.ui["m_pNode"..v.order]:addChild(mapIcon)
                    if self.scale ~= 1 then
                        local x,y = self.ui["m_pNode"..v.order]:getPosition()
                        self.ui["m_pNode"..v.order]:setPosition(ccp(x,y*self.scale))
                   
                    end
                
                end

                
            else 

                if v.is_open == 0 then
                      local  mapIcon = AbyssWarMapIcon:create(v,nil,index)
                        self.mapPointNodeList[v.level_group] = mapIcon 
                       mapIcon:setRootScale(0.9)
                        if self.ui["m_pNode"..v.order] then
                            self.ui["m_pNode"..v.order]:addChild(mapIcon)
                            if self.scale ~= 1 then
                                local x,y = self.ui["m_pNode"..v.order]:getPosition()
                                self.ui["m_pNode"..v.order]:setPosition(ccp(x,y*self.scale))
                        
                            end
                        
                        end
                end 
              
            end
           
        else 
            local  serverData = mapPointList[v.level_group]
            if serverData then
                self.mapPointNodeList[v.level_group]:updateMapIcon(serverData)
            end 
           
       end 
       
        
    end 
end 


function AbyssWarMapView:setMapZorder()
    self.ui.m_pNodeBuild:setZOrder(Layer_BUILD_ZORDER)
end 
function AbyssWarMapView:addMap()

    local bg1 = CCLoadSprite:call("createSprite", "AbyssWar_Map.png")
    bg1:setAnchorPoint(ccp(0,0))
    bg1:setPosition(self.viewCenterPoint)
    self.m_mapBatchNode:addChild(bg1)

end 


function AbyssWarMapView:updateAbyssWarMilestone()

    
   if not self.milestoneNode then
     self.milestoneNode =  Drequire("game.AbyssWar.AbyssWarMilestone"):create()
     self.ui.m_pNodeMilestone:addChild(self.milestoneNode)
   else 
      self.milestoneNode:updateView()
   end
  
end 

function AbyssWarMapView:updateMapPoint(tbl)
    
	self:setMapPoint()
    LuaScriptGuideController:getInstance():push("54073583")
end 


function AbyssWarMapView:onEnter()
    gNotifierCenter:listen("AbyssWar_initMapPoint", self.updateMapPoint, self)
    --gNotifierCenter:listen("AbyssWar_reward", self.updateAbyssWarMilestone, self)
    AbyssWarController:getInstance():requestMapData()
    -- LuaScriptGuideController:getInstance():push("54073582")
end 

function AbyssWarMapView:onExit()
	gNotifierCenter:ignore("AbyssWar_initMapPoint", self.updateMapPoint, self)
   -- gNotifierCenter:ignore("AbyssWar_reward", self.updateAbyssWarMilestone, self)
end 

--选中后收起列表 


 
function AbyssWarMapView:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)
    
    if  touchInside(self.ui.m_pNodeMilestoneBg, x, y) then
        return false 
    end
    return true 
end

function AbyssWarMapView:onTouchMoved(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then
        
    end
end

--这里要发消息给控制器
function AbyssWarMapView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    
    for k,v in pairs(self.mapPointNodeList) do
   --     if touchInside(v:getTouchSprite(), x, y) and v:isOpne() then
        if touchInside(v:getTouchSprite(), x, y)  then
            if v:isOpne()  then
                  gNotifierCenter:trigger("AbyssWar_touchAear",v.groupId)
            else 
                	LuaController:flyHint("","",getLang("52793138"))
            end 
           
          return 
        end
    end
    
end 


function AbyssWarMapIcon:create(configData,serverData,index)
	  
    local view = AbyssWarMapIcon:new()
	utils.getExtendClass( "Template_ui" ):create(view,"AbyssWarMapIcon.ccbi",0,nil,true,{"onButtonInfo"})
	if view:initView(configData,serverData,index) then
		return  view
	end 
	
	return nil 
end  

function AbyssWarMapIcon:initView(configData,serverData,index)

	--self:initTouchHandle()
    self.configData = configData
	self.serverData = serverData
    self.groupId = configData.level_group
    self.ui.m_pLabelName:setString(getLang(self.configData.name))

    local name = self:isOpne() and self.configData.icon or self.configData.icon.."_un"
    local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(name..".png")
    if sf then
        self.ui.m_pSpriteIcon:setSpriteFrame(sf)
    end
  --  self.ui.m_pSpriteIcon:setScale(0.8)
     self.m_index = index
    if index == 3 then
  	    LuaScriptGuideController:getInstance():addUI("Abysswar_Rule_Btn", self.ui.m_pControlButton9)
    end
    -- CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_pTimeBg, false)
     --not self:isOpne())
    --self.ui.m_pTimeBg:setVisible(self:isOpne())

	return true     
end 
function AbyssWarMapIcon:getTouchSprite()
    return self.ui.m_pSpriteIcon
end 

function AbyssWarMapIcon:setRootScale(scale)
    self.ui.m_pNodeRoot:setScale(scale)
end 
function AbyssWarMapIcon:isOpne()

    if not self.serverData then return false end

    local startTime = tonumber(self.serverData.startTime)  /1000
    local endTime = tonumber(self.serverData.endTime)  /1000
    return AbyssWarController:getInstance():checkAearOpen(startTime,endTime)
end 

function AbyssWarMapIcon:updateMapIcon(serverData)
    self.serverData = serverData
    self:setTime()
end 
function AbyssWarMapIcon:setTime()
     

    self.ui.m_pNodeTimeRoot:setVisible(self.serverData ~= nil)

    if not self.serverData then return end
       
     
    self.timeStr = "9461753"
    self.tagTime = 0
    self.timeType = 0
    local nowTime = getTimeStamp() 
    local startTime = tonumber(self.serverData.startTime)  /1000
     local endTime = tonumber(self.serverData.endTime)  /1000
    if  nowTime < startTime then --这里有个下一期的运算
        self.tagTime = startTime
        self.timeType = 1
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_pTimeBg, true)
    elseif nowTime > startTime and nowTime <=endTime then 
        self.tagTime = endTime
         self.timeType = 2
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_pTimeBg, false)
    else 
         CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_pTimeBg, true)
    end
   
--     149644={0}后活动开始
-- 149645={0}后开始采集
-- 149646={0}后活动结束
    self:unscheduleTime()
    if  self.tagTime > 0 then
		self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
			self:updateTime(dt)
			 end, 1, false))
		self:updateTime(0)
	end
    
end 

function AbyssWarMapIcon:unscheduleTime()
    if  self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end 

function AbyssWarMapIcon:updateTime()
    if not  self.tagTime then return end
	 local leftTime =  self.tagTime -  getTimeStamp()
	if leftTime > 0 then
        if self.timeType == 1 then
           self.ui.m_pLabelTime:setString(getLang("52793136",CC_SECTOA(leftTime)))
        elseif self.timeType == 2 then
           self.ui.m_pLabelTime:setString(getLang("52793137",CC_SECTOA(leftTime)))
        end
		
	else
        self:setTime()
	end
end 

function AbyssWarMapIcon:onButtonInfo()
   local view = Drequire("game.AbyssWar.AbyssWarRulesView"):create(self.groupId)
	PopupViewController:addPopupView(view)
end 

function AbyssWarMapIcon:onShowSpine()
    if self.m_index ~= 3 then return end
    self:showButtonGuideSpine(self.ui.m_pControlButton9)
end 

function AbyssWarMapIcon:showButtonGuideSpine(node)
    
    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local _spineJson = _rootPath .. "skinparticle/guideCircle.json"
    local _spineAtlas = _rootPath .. "sk_guideCircle.atlas"
    if cc.FileUtils:getInstance():isFileExist(_spineAtlas) and cc.FileUtils:getInstance():isFileExist(_spineJson) then
        local animationObj = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
        if animationObj then
           animationObj:setToSetupPose()
           animationObj:setAnimation(0, "animation", false)
           node:addChild(animationObj)
           animationObj:setPosition(ccp(22,22))
           animationObj:setTag(9999)
           animationObj:setScale(0.5)
            return animationObj
        end
    end

   return nil
end

function AbyssWarMapIcon:onEnter()
    self:setTime()
     UIComponent:call("showPopupView", 1)
     registerScriptObserver(self,self.onShowSpine, 'Msg_Abysswar_Rule_Effect')   
end 

function AbyssWarMapIcon:onExit()
    self:unscheduleTime()
    unregisterScriptObserver(self, 'Msg_Abysswar_Rule_Effect')
end 



return AbyssWarMapView