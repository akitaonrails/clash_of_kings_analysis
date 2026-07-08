local AbyssWarAreaMap = class("AbyssWarAreaMap", function( )
	return PopupBaseView:create()
end)

local Utils = Drequire('game.formationTrain.utils.Utils')
local ACTION_TYPE = {
    NONE = 0,
    FIGHT = 1,
    SWEEP = 2,
}

local TAG_WIDTH = 640 
local TAG_HEIGHT = 1337
local Layer_BUILD_ZORDER = 1001
local HEAD_L_TAG = 10000

local GROUP_NUM = 10
local AbyssWarAreaIcon = class("AbyssWarAreaIcon",cc.Layer)
local AbyssWarPointRewardView = class("AbyssWarPointRewardView",cc.Layer)

function AbyssWarAreaMap:create(index,areaConfig,callBack,currIndex)

    local view = AbyssWarAreaMap.new()
	--local ccbiName = ccbname..".ccbi"
	
    
    self.areaId =  AbyssWarController:getInstance().currAreadId --当前区域id
    
    self.m_index =  (math.floor(tonumber(index)/10) + 1)%2  + 1
    
     local ccbiName  = "AbyssWarArea_"..self.areaId.."_"..self.m_index..".ccbi"

  
	utils.getExtendClass( "Template_ui" ):create(view,ccbiName,0,nil,true,nil)
   
	if view:initView(index,areaConfig,callBack,currIndex) == false then
		return nil
	end
  	return view
 --   if view:initView() then return view end
end


function AbyssWarAreaMap:ctor()
  
end
--刷新UI
-- function AbyssWarAreaMap:refreshUI()
  
-- end
--miniMap
function AbyssWarAreaMap:initView(index,areaConfig,callBack,currIndex)
     

   

    
    local min,max =  AbyssWarController:getInstance():getInterval(index)
    self.currAreaPoint = {}
    for i = min,max do
        local data  = areaConfig[tostring(i)]
        self.currAreaPoint[#self.currAreaPoint+1] = data
    end

	 self.currAreas = self.currAreaPoint
	 self.callBack = callBack
     self.currIndex = currIndex

	 self:call("setModelLayerDisplay", false)
     self:call("setSwallowsTouches", true)
	 self:call("setNeedCheckUpperAllAtOneceListenner", true)
     self:call("setViewSwallowTouch", false)
     registerTouchHandler(self)

     self.winSize = cc.Director:getInstance():getIFWinSize()
     self:setContentSize(self.winSize)

    self.m_container = self.ui.m_pNodeMap

    self.m_mapBgNode = cc.Node:create()
    self.m_mapBgNode:setZOrder(1)
    self.m_container:addChild(self.m_mapBgNode)

    self.m_mapBatchNode = cc.Node:create()
    self.m_mapBatchNode:setZOrder(2)
    self.m_container:addChild(self.m_mapBatchNode)

    self.m_viewPort = HFViewport:call("create")
	self.m_viewPort:call("setViewPortTarget", self.m_container)


--	local  mapScaleData = OL_Controller:getOutlandLegendModle():getSetings_mapScale()
    self.mapScaleData = mapScaleData
    self.m_viewPort:call("setAllowZoom", false)
    self.m_viewPort:call("setZoomLimitationMin",1)
    self.m_viewPort:call("setZoomLimitationMax",1)
    self.m_viewPort:call("applyZoom",0.8)
    

	self.currScale = self.m_viewPort:call("getCurZoomScale")
    self.m_viewPort:call("setWorldBound", cc.rect(0, 0,TAG_WIDTH, TAG_HEIGHT))

    self.viewCenterPoint = ccp(TAG_WIDTH / 2,TAG_HEIGHT / 2)
    local centerX = self.winSize.width / 2 - self.viewCenterPoint.x * self.m_container:getScale()
    local centerY = self.winSize.height / 2 - self.viewCenterPoint.y * self.m_container:getScale()
    self.m_container:setPosition(ccp(centerX,centerY))

    self:addChild(self.m_viewPort)
    

    self:addMap()

	
	

	self.currIndex = currIndex



	self:setMapZorder()
   
    self:setMapPoint()

    self:appHeroHeadInMap(self.currIndex)
	self.isTouch = false
    return true
end

function AbyssWarAreaMap:addMap()
    
    local pngName = "bg_abysswar_area_"..self.areaId.."_"..self.m_index..".png"
  
    local bg1 = CCLoadSprite:call("createSprite", pngName)
    bg1:setAnchorPoint(ccp(0.5,0.5))
    bg1:setPosition(self.viewCenterPoint)
    bg1:setScale(1.25)
    self.m_mapBatchNode:addChild(bg1)

end 

function AbyssWarAreaMap:setMapZorder()
    self.ui.m_pNodeBuild:setZOrder(Layer_BUILD_ZORDER)
	
end 

function AbyssWarAreaMap:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)
    
	
	
    return true 
end

function AbyssWarAreaMap:onTouchMoved(x, y)
     if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then
        
    end
end


function AbyssWarAreaMap:getPanelPosition(anchorX, anchorY, panelW, panelH)
    -- 1. 获取屏幕参数
   
    local visibleSize = self.ui.m_pNodeVIew:getContentSize()
    local px , py = self.ui.m_pNodeVIew:getPosition()
    local screenLeft = px
    local screenRight = px + visibleSize.width * 0.8
    local screenBottom = py - visibleSize.height
    local screenTop = py

   local candidates = {
        -- 候选1：上右（面板在锚点上方和右侧）
        function()
            -- 中心点在锚点右上方：x 比锚点右移 panelW/2（避免面板左半部分覆盖锚点左方）
            -- y 比锚点上移 panelH/2（避免面板下半部分覆盖锚点下方）
            local centerX = anchorX + panelW/2  
            local centerY = anchorY + panelH/2  
            -- 计算边界
            local left = centerX - panelW/2
            local right = centerX + panelW/2
            local bottom = centerY - panelH/2
            local top = centerY + panelH/2
            return centerX, centerY, left, right, bottom, top
        end,
        -- 候选2：上左（面板在锚点上方和左侧）
        function()
            local centerX = anchorX - panelW/2  -- 中心点在锚点左方
            local centerY = anchorY + panelH/2  -- 中心点在锚点上方
            local left = centerX - panelW/2
            local right = centerX + panelW/2
            local bottom = centerY - panelH/2
            local top = centerY + panelH/2
            return centerX, centerY, left, right, bottom, top
        end,
        -- 候选3：下右（面板在锚点下方和右侧）
        function()
            local centerX = anchorX + panelW/2  -- 中心点在锚点右方
            local centerY = anchorY - panelH/2  -- 中心点在锚点下方
            local left = centerX - panelW/2
            local right = centerX + panelW/2
            local bottom = centerY - panelH/2
            local top = centerY + panelH/2
            return centerX, centerY, left, right, bottom, top
        end,
        -- 候选4：下左（面板在锚点下方和左侧）
        function()
            local centerX = anchorX - panelW/2  -- 中心点在锚点左方
            local centerY = anchorY - panelH/2  -- 中心点在锚点下方
            local left = centerX - panelW/2
            local right = centerX + panelW/2
            local bottom = centerY - panelH/2
            local top = centerY + panelH/2
            return centerX, centerY, left, right, bottom, top
        end
    }

    -- 3. 按优先级检查候选位置，返回第一个不溢出的中心点
    for _, candidate in ipairs(candidates) do
        local centerX, centerY, left, right, bottom, top = candidate()
        if left >= screenLeft and right <= screenRight 
            and bottom >= screenBottom and top <= screenTop then
            return centerX, centerY  -- 找到合适位置
        end
    end

    -- 4. 若所有候选溢出，返回屏幕内最大可能位置（贴合屏幕中心附近）
    local safeX = math.max(screenLeft + panelW/2, math.min(screenRight - panelW/2, anchorX))
    local safeY = math.max(screenBottom + panelH/2, math.min(screenTop - panelH/2, anchorY))
    return safeX, safeY
end
--这里要发消息给控制器
function AbyssWarAreaMap:onTouchEnded(x, y)
   if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    
    local isTouch = false
    for k,v in pairs(self.mapPointNodeList) do
  
        if touchInside(v:getTouchSprite(), x, y)  then
            isTouch = true
			if self.pointRewardView then
				self.pointRewardView:removeFromParent()
				self.pointRewardView = nil
			end
           
			 self.pointRewardView = AbyssWarPointRewardView:create(v:getConfigData())
            -- self.pointRewardView:setScale(0.8)
			 self.ui.m_pNodeBuild:addChild(self.pointRewardView)
             
			 local  px,py = v:getParent():getPosition()
			 local  width,height = self.pointRewardView:getLayerSize()
			 local  nx ,ny = self:getPanelPosition(px,py,width,height)
			 self.pointRewardView:setPosition(ccp(nx -width/2,ny + height))
        end
    end

	if isTouch == false then

		if self.pointRewardView then
				self.pointRewardView:removeFromParent()
				self.pointRewardView = nil
		end

	end
    
end 


function AbyssWarAreaMap:setMapPoint()
 
   self.mapPointNodeList = {}
   for index = 1,#self.currAreas do
       local data = self.currAreas[index]
       local icon = AbyssWarAreaIcon:create(data, self.currIndex)

	   icon:setTag(data.index)
	   local point =  data.index % 10  -- 余数（符号与 m 一致）
	   
	   if self.ui["m_pNode"..point] then
		   self.ui["m_pNode"..point]:addChild(icon)
	   end
       local tIndex = tonumber(data.index) % 10
       tIndex = (tIndex == 0) and 10 or tIndex
	   self.mapPointNodeList[tostring(tIndex)] = icon
	    
   end
   
end 



function AbyssWarAreaMap:updateMapPoint(index)
    if self.mapPointNodeList[tostring(index)] then 
         self.mapPointNodeList[tostring(index)]:updateStateByIndex()
    end 
end

function AbyssWarAreaMap:jumpMapPoint(startIndex,endIndex,onPerJumpCallback,onAllComplete,actionType)
    
   local  onJump = function(index)
       
       if self.mapPointNodeList[tostring(index)] then 
        
       
         local posIndex =  (index == 10) and 0 or index

         local next = index +1


         if self.mapPointNodeList[tostring(next)] then 
            self.mapPointNodeList[tostring(next)]:updateNameNode()
         end

          self:moveCenter(posIndex,false)
       else 
         Dprint("index 不存在")
       end 
      
       onPerJumpCallback(index)
       
   end 
    
   local  complete = function()
       onAllComplete()
       self.m_tw:setVisible(false)
     --  self.playerHead:getChildByTag(HEAD_L_TAG):setVisible(false)
   end
   -- self.playerHead:getChildByTag(HEAD_L_TAG):setVisible(true)
    self.m_tw:setVisible(true)
    local dy = (actionType == ACTION_TYPE.FIGHT) and 110 or 50
    self:jumpSpriteThroughPointsEx(self.playerHead,{startIndex = startIndex,endIndex = endIndex },0.15,0,onJump,onAllComplete,actionType,dy)
end

function AbyssWarAreaMap:jumpSpriteThroughPointsEx(
    sprite, 
    points, 
    jumpTime, 
    jumpHeight, 
    perJumpCallback, 
    onAllComplete,
    actionType,
    dy
)
    
    jumpHeight = jumpHeight or 80
    perJumpCallback = perJumpCallback or function() end
    onAllComplete = onAllComplete or function() end

    -- 初始化状态
    sprite:stopAllActions()
     local point = points.endIndex%10
     local pointCount = point == 0 and  10 or point
	 local offsetY = dy 
     local currentIndex = points.startIndex%10

     if currentIndex == 0 then --已经是最大了,需要换图
          onAllComplete()
          return
     end
	-- local node = self.ui["m_pNode"..currentIndex]
    -- sprite:setPosition(ccp(node:getPositionX(),node:getPositionY() + offsetY))

    -- 单次跳跃逻辑（从 currentIndex 跳到 currentIndex+1）
    local function singleJump()

        -- if (not AbyssWarController:getInstance().isSweep) and actionType == ACTION_TYPE.FIGHT then
        --     return
        -- end
           self.mapPointNodeList[tostring(currentIndex)]:updateState()
        local startPos = ccp(self.ui["m_pNode"..currentIndex]:getPositionX() ,self.ui["m_pNode"..currentIndex]:getPositionY() + offsetY) 
        local targetIndex = currentIndex + 1

		 local endPos = {}
		if targetIndex == 10 then
			endPos = ccp(self.ui["m_pNode0"]:getPositionX() ,self.ui["m_pNode0"]:getPositionY() + offsetY) 
		else 
			endPos = ccp(self.ui["m_pNode"..targetIndex]:getPositionX() ,self.ui["m_pNode"..targetIndex]:getPositionY() + offsetY) 
		end
       
        local jumpCount = targetIndex - 1  -- 已完成的跳跃次数（从1开始）

        local startTime = os.clock()
        local dx = endPos.x - startPos.x
        local dy = endPos.y - startPos.y
        
        
        -- 每帧更新位置
        
        self.updateHandler = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function()
            local elapsed = os.clock() - startTime
            if elapsed >= jumpTime then
                -- 单次跳跃结束：固定到目标点，停止调度
               -- sprite:setPosition(endPos.x, endPos.y)
                if self.updateHandler then 
                     cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.updateHandler)
                     self.updateHandler = nil
                end 
                
                -- 触发分段回调（传递当前到达的点索引、跳跃次数、精灵）
                perJumpCallback(currentIndex, jumpCount, sprite)

                -- 更新当前索引，判断是否还有下一个点
                currentIndex = targetIndex
                if currentIndex >= pointCount then
                    -- 所有跳跃完成，触发整体回调
                    onAllComplete()
                else
                    -- 继续下一次跳跃
                    singleJump()
                end
                return
            end

            -- 水平匀速运动
            local x = startPos.x + dx * (elapsed / jumpTime)

            -- 竖直抛物线运动（保持自然效果）
            local t = elapsed / jumpTime
            local gravity = 2 * jumpHeight / (jumpTime * jumpTime)
            local v0y = jumpHeight / (jumpTime / 2)
            local y = startPos.y + dy * t + v0y * t - 0.5 * gravity * t * t * jumpTime

            sprite:setPosition(x, y)
            self.m_tw:setPosition(x,y )
        end, 0, false)
    end

    -- 启动第一次跳跃
    singleJump()
end



function AbyssWarAreaMap:stopJump()
    if self.updateHandler then 
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.updateHandler)
    end 
   
end 

function AbyssWarAreaMap:getPlayerHead()

    local node  = cc.Node:create()
    

    local bg1 =  CCLoadSprite:createSprite("AbyssWar_touxxiangdi.png")
    node:addChild(bg1)

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local info_pic      = playerInfo:getProperty("pic")
	local info_picVer   = playerInfo:getProperty("picVer")
	local info_uid      = playerInfo:getProperty("uid")
    local info_picfraId = playerInfo:getProperty("picfraId")
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 95)
    
   -- self.effectPath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/skinparticle/"
    -- local tw =Utils.createParticle('petupgrade_lizituowei1')
    -- -- ParticleController:call("createParticleForLua", self.effectPath .. "shenyuan_tuowei")
    -- tw:setTag(HEAD_L_TAG)
    -- tw:setVisible(false)
    -- node:addChild(tw)

    node:addChild(headIcon)

    node:setScale(0.5)
    return node
end 
 

function AbyssWarAreaMap:appHeroHeadInMap(currIndex)

	local point = currIndex % 10  -- 余数（符号与 m
	if not self.playerHead then 
        
		self.playerHead = self:getPlayerHead()
        -- AbyssWarController:getInstance():getPlayerHead()
         self.m_tw  =Utils.createParticle('shenyuan_tuowei')
         self.ui.m_pNodeBuild:addChild(self.m_tw)
      --   self.m_tw:setScale(0.7)
	    self.ui.m_pNodeBuild:addChild(self.playerHead)
       
	end 
	local x,y  = self.ui["m_pNode"..point]:getPosition()

	self.playerHead:setPosition(x,y + 110)
   
    self:moveCenter(point,false)

    self.m_tw:setPosition(x,y + 110)
    self.m_tw:setVisible(false)
end 


function AbyssWarAreaMap:moveCenter(point,isAction)
    local x,y  = self.ui["m_pNode"..point]:getPosition()
    local moveY = -y + self.winSize.height / 2
    moveY = math.min(moveY,0)

    local y = self.m_viewPort:getPositionY()
    self.m_viewPort:call("scrollTo", ccp(0,moveY), nil, false)
end 

function AbyssWarAreaMap:getOffestY()
    return self.m_viewPort:getPositionY()
end 
function AbyssWarAreaMap:onEnter()
  

end 

function AbyssWarAreaMap:onExit()
    self:stopAllActions()
	
end 




---------------------------AbyssWarAreaIcon--------------------------------------

local  boss_bg =
{
   [1] = "AbyssWar_icon_qi2_tongguo.png",
   [2] = "AbyssWar_icon_qi2_dangqian.png",
   [3] = "AbyssWar_icon_qi2_zhengchang.png",
}

local  enemy_bg =
{
   [1] = "AbyssWar_icon_qi_tongguo.png",
   [2] = "AbyssWar_icon_qi_dangqian.png",
   [3] = "AbyssWar_icon_qi_zhengchang.png",
}
function AbyssWarAreaIcon:create(configData,currIndex)
	  
    local view = AbyssWarAreaIcon:new()
	utils.getExtendClass( "Template_ui" ):create(view,"AbyssWarAreaIcon.ccbi",0,nil,true,nil)
	if view:initView(configData,currIndex) then
		return  view
	end 
	
	return nil 
end  

function AbyssWarAreaIcon:initView(configData,currIndex)

	--self:initTouchHandle()
	self:updateView(configData,currIndex)
    
    
     
	return true     
end 

function AbyssWarAreaIcon:updateNameNode()
    self.ui.m_pNodeName:setVisible(true)
end 


function AbyssWarAreaIcon:setChangeSpine(node,flag)
     node:stopAllActions()
    node:removeAllChildren()
    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"

    local name  =  "sk_AbyssWar_point" 
    local _spineJson = _rootPath .. name..".json"
    local _spineAtlas = _rootPath .. name..".atlas"

    if cc.FileUtils:getInstance():isFileExist(_spineAtlas) and cc.FileUtils:getInstance():isFileExist(_spineJson) then
        local animationObj = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
        if animationObj then
           animationObj:setToSetupPose()
           animationObj:setAnimation(0, "animation", false)
           --animationObj:setTimeScale(1)
           --animationObj:setScale(0.7)
           node:addChild(animationObj)
           return animationObj
        end
    end

   return nil
end 

function AbyssWarAreaIcon:updateState()
    local bgArr  =   (self.configData.is_boss == 0) and  enemy_bg or boss_bg
    local  sfName = bgArr[1]
    local sf = CCLoadSprite:call("getSF",sfName)
	if sf then 
		self.ui.m_pSpriteIcon:setSpriteFrame(sf)
	end
    self:setChangeSpine(self.ui.m_pNodeChange,false)
    self.ui.m_pNodeName:setVisible(false)
end 

function AbyssWarAreaIcon:updateStateByIndex()
    local state = AbyssWarController:getInstance():getPointState(self.configData.index,self.currIndex)
    local bgArr  =   (self.configData.is_boss == 0) and  enemy_bg or boss_bg
     local sfName = bgArr[state]
	  local sf = CCLoadSprite:call("getSF",sfName)
	  if sf then 
		  self.ui.m_pSpriteIcon:setSpriteFrame(sf)
	  end
   --  self.ui.m_pNodeName:setVisible(self.configData.index == self.currIndex)
end 

function AbyssWarAreaIcon:updateView(configData, currIndex)

	 self.configData = configData
	 self.currIndex = tonumber(currIndex)
     
	 local bgArr  =   (self.configData.is_boss == 0) and  enemy_bg or boss_bg
	 
	
     local state = AbyssWarController:getInstance():getPointState(self.configData.index,self.currIndex)
     local sfName = bgArr[state]
	--  if self.configData.index > self.currIndex  then
	-- 	 sfName = bgArr[3]
	--  elseif self.configData.index < self.currIndex  then
	-- 	 sfName = bgArr[1]
	--  else 
	-- 	 sfName = bgArr[2]
	--  end
	  local sf = CCLoadSprite:call("getSF",sfName)
	  if sf then 
		  self.ui.m_pSpriteIcon:setSpriteFrame(sf)
	  end
      self.ui.m_pNodeName:setVisible(self.configData.index == self.currIndex)
	  self.ui.m_pLabelName:setString( AbyssWarController:getInstance():getPointName(self.configData.index))
end 
function AbyssWarAreaIcon:getTouchSprite()
    return self.ui.m_pSpriteIcon
end 
function  AbyssWarAreaIcon:getConfigData()
	 return self.configData
end 
  
function AbyssWarAreaIcon:isOpne()
   --判断index 
end 

function AbyssWarAreaIcon:updateMapIcon(serverData)
    self.serverData = serverData
    
end 





function AbyssWarAreaIcon:onEnter()
  
end 

function AbyssWarAreaIcon:onExit()
   
end 



function AbyssWarPointRewardView:create(configData)
	  
    local view = AbyssWarPointRewardView:new()
	utils.getExtendClass( "Template_ui" ):create(view,"AbyssWarPointRewardView.ccbi",0,nil,true,nil)
	if view:initView(configData) then
		return  view
	end 
	
	return nil 
end  

function AbyssWarPointRewardView:initView(configData)
	
	self.itemArray = {}
	self.firstItemArray = {}
    self:initRewardTable()
	self:initFirstRewardTable()

	self.configData = configData
	self.ui.m_pLabelName:setString(AbyssWarController:getInstance():getPointName(configData.index))
	self:getRewardInfo()

    self.ui.m_pLabelFirstName:setString(getLang("52793113"))--52793113=普通奖励
    self.ui.m_pLabelRewardName:setString(getLang("52793114"))--52793113=普通奖励
	return true     
end 

function AbyssWarPointRewardView:initRewardTable()

    if not self.m_tableRewardView then 
        self.m_tableRewardView = cc.TableView:create(self.ui.m_pNodeReward:getContentSize())
        self.m_tableRewardView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
        self.m_tableRewardView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableRewardView:setDelegate()
        self.m_tableRewardView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableRewardView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableRewardView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_pNodeReward:addChild(self.m_tableRewardView)
    end 
	
end 


function AbyssWarPointRewardView:cellSizeForTable(tab, idx)

	return 90,80
end 

function AbyssWarPointRewardView:tableCellAtIndex(tab, idx)

	if idx >= #self.itemArray then return end
    
    local luaIndex  = idx +1 

	local itemData =  self.itemArray[luaIndex]

	local cell = tab:dequeueCell()

	if not cell then
		cell = Drequire("game.AbyssWar.AbyssWarRewardItemCell"):create() --默认为0
      --  cell:setScale(0.6)
	end

	cell:refreshCell(itemData)

	return cell

end 

function AbyssWarPointRewardView:numberOfCellsInTableView()
    return #self.itemArray
end 


function AbyssWarPointRewardView:initFirstRewardTable()

    if not self.m_tableFirstReward then 
        self.m_tableFirstReward = cc.TableView:create(self.ui.m_pNodeFirst:getContentSize())
        self.m_tableFirstReward:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
        self.m_tableFirstReward:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableFirstReward:setDelegate()
        self.m_tableFirstReward:registerScriptHandler(function(tab, idx) return self:first_cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableFirstReward:registerScriptHandler(function(tab, idx) return self:first_tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableFirstReward:registerScriptHandler(function(tab) return self:first_numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_pNodeFirst:addChild(self.m_tableFirstReward)
    end 
	
end 

function AbyssWarPointRewardView:updateReward()
	self.itemArray = {}
	self.firstItemArray = {}

	local rwd = GlobalData:call("getCachedRewardData", self.configData.first_loot)
    local rwdData = arrayToLuaTable(rwd)
	if   #rwdData > 0 then
		self.firstItemArray = rwdData
		self.m_tableFirstReward:reloadData()
	end

	local rwd1 = GlobalData:call("getCachedRewardData", self.configData.loot)
    local rwdData1 = arrayToLuaTable(rwd1)
	if   #rwdData1 > 0 then
		self.itemArray = rwdData1
		self.m_tableRewardView:reloadData()
	end
end 
function AbyssWarPointRewardView:getRewardInfo()
    local rewardIds = {self.configData.first_loot,self.configData.loot}
    local rewardArr = {}
	
    
    if #rewardIds > 0 then
        for k, v in ipairs(rewardIds) do
            local reward = v.reward
            local rwd = GlobalData:call("getCachedRewardData", v)
            local rwdData = arrayToLuaTable(rwd)
            if #rwdData == 0 then
                table.insert(rewardArr,v)
            end
        end
    end
    if #rewardArr > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", rewardArr)
	else 
		self:updateReward()
    end
end 

function AbyssWarPointRewardView:refreshData()
    self:updateReward()
end 

function AbyssWarPointRewardView:first_cellSizeForTable(tab, idx)

	return 90,80
end 

function AbyssWarPointRewardView:first_tableCellAtIndex(tab, idx)

	if idx >= #self.firstItemArray then return end
    
    local luaIndex  = idx +1 

	local itemData =  self.firstItemArray[luaIndex]

	local cell = tab:dequeueCell()

	if not cell then
		cell = Drequire("game.AbyssWar.AbyssWarRewardItemCell"):create() --默认为0
       -- cell:setScale(0.6)
	end

	cell:refreshCell(itemData)

	return cell

end 

function AbyssWarPointRewardView:first_numberOfCellsInTableView()
    return #self.firstItemArray
end 

function AbyssWarPointRewardView:getLayerSize()
    return self.ui.m_pNodeFirst:getContentSize().width,self.ui.m_pNodeFirst:getContentSize().height
end 


function AbyssWarPointRewardView:onEnter()
     registerScriptObserver(self, self.refreshData, MSG_GET_REWARD_DETAIL_BACK)
	--registerScriptObserver(self, self.updateReward, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
	
end 

function AbyssWarPointRewardView:onExit()
      unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
	--unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end 

return AbyssWarAreaMap