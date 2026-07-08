-- 新内城前期 云 毒 时间管理

local ImperialSceneStageManager = class("ImperialSceneStageManager")
local ImperialSceneStageNet = require("game.ImperialScene.ImperialSceneStageNet")
local utilsLib = utils or require("utils.utils")

local PosHandler = {}
local OFFEST_X = 111
local OFFEST_Y = -5
local SpriteType = {
    DIRECT = 0,   -- 直接创建精灵
    TILE = 1,     -- 按size平铺精灵
    SCALE = 2     -- 按size缩放精灵
}

local _instance = nil
function ImperialSceneStageManager.getInstance()
    if _instance == nil then
        _instance = ImperialSceneStageManager.new()
        _instance:initData()
    end
    return _instance
end

function ImperialSceneStageManager:ctor()
    -- 云是否已消散（与服务器 clouds_cleared 对齐）
    self.cloudCleared = {}
    -- 事件是否已完成（与服务器 events_done 对齐）
    self.eventDone = {}
    -- eventPos -> { cloudPos, ... } 该事件需对应云全部消散后才显示、可点
    self.eventBlockedByClouds = {}
    self.m_eventActor = nil
    self.m_eventActorMoving = false
end

function ImperialSceneStageManager:reset(  )
	
end

function ImperialSceneStageManager:purge()
   
end


function ImperialSceneStageManager:updateToxicBlockPost()
	self.postToxicBlockPos = {}
	 local node = self.m_ImperialScene:call("getToxicBlockNode")

	 local childs = node:getChildren()
		for _,v in ipairs(childs) do
			local tag = v:getTag()
			v:removeAllChildren()
			local pos = cc.p(v:getPositionX() - OFFEST_X, v:getPositionY() - OFFEST_Y)
			self.postToxicBlockPos[tostring(tag)] = pos
        end
end 

function ImperialSceneStageManager:updateEventPost()

	-- if self.postEventPos then
	-- 	return
	-- end
	self.postEventPos = {}
	 local node = self.m_ImperialScene:call("getEventNode")

	 local childs = node:getChildren()
		for _,v in ipairs(childs) do
			local tag = v:getTag()
			v:removeAllChildren()
			local pos = cc.p(v:getPositionX(), v:getPositionY())
			self.postEventPos[tostring(tag)] = pos
        end
end 

function ImperialSceneStageManager:updateCloudPost()

	-- if self.postCloudPos then
	-- 	return
	-- end
	self.postCloudPos = {}
	 local node = self.m_ImperialScene:call("getCloudNode")

	 local childs = node:getChildren()
	for _,v in ipairs(childs) do
		local tag = v:getTag()
		v:removeAllChildren()
		local pos =  cc.p(v:getPositionX() - OFFEST_X, v:getPositionY() - OFFEST_Y)
		self.postCloudPos[tostring(tag)] = pos
	end
end 
function ImperialSceneStageManager:initData()
   self.modle = require('game.ImperialScene.ImperialSceneStageModle'):create()
end

--- 根据云配置构建「事件 <- 依赖云」反向表
function ImperialSceneStageManager:rebuildEventCloudDependencyMap()
    self.eventBlockedByClouds = {}
    local cloudCfg = self.modle:getCouldConfig()
    for cloudPos, data in pairs(cloudCfg) do
        local ckey = tostring(cloudPos)
        for _, ev in ipairs(data.linkedEvents or {}) do
            local ek = tostring(ev)
            self.eventBlockedByClouds[ek] = self.eventBlockedByClouds[ek] or {}
            table.insert(self.eventBlockedByClouds[ek], ckey)
        end
    end
end

function ImperialSceneStageManager:isEventPointUnlockedByClouds(eventKey)
    local deps = self.eventBlockedByClouds[tostring(eventKey)]
    if not deps or #deps == 0 then
        return true
    end
    for _, cloudKey in ipairs(deps) do
        if not self.cloudCleared[cloudKey] then
            return false
        end
    end
    return true
end

--- 协议下行 / 本地调试：刷新云、事件显隐
---@param tbl table clouds_cleared = {pos,...}, events_done = {pos,...}
function ImperialSceneStageManager:applyServerSnapshot(tbl)
    tbl = tbl or {}
    self.cloudCleared = {}
    for _, k in pairs(tbl.clouds_cleared or {}) do
        self.cloudCleared[tostring(k)] = true
    end
    self.eventDone = {}
    for _, k in pairs(tbl.events_done or {}) do
        self.eventDone[tostring(k)] = true
    end
    self:refreshStageVisibility()
end

function ImperialSceneStageManager:refreshStageVisibility()
    if self.postCloundNode then
        for k, node in pairs(self.postCloundNode) do
            if node then
                node:setVisible(not self.cloudCleared[tostring(k)])
            end
        end
    end
    if self.postEventNode then
        for k, pic in pairs(self.postEventNode) do
            if pic then
                local ek = tostring(k)
                local visible = self:isEventPointUnlockedByClouds(ek)
                local cfg = self.modle:getEventStageConfig()[ek]
                if visible and cfg and cfg.onceOnly and self.eventDone[ek] then
                    visible = false
                end
                pic:setVisible(visible)
            end
        end
    end
end

--- 云消散（供服务器确认后或本地流程调用）
function ImperialSceneStageManager:clearCloudByPos(cloudPosKey)
    self.cloudCleared[tostring(cloudPosKey)] = true
    self:refreshStageVisibility()
    ImperialSceneStageNet.syncCloudState(self.cloudCleared)
end

function ImperialSceneStageManager:isEventActivatable(eventKey)
    local key = tostring(eventKey)
    if not self:isEventPointUnlockedByClouds(key) then
        return false
    end
    local cfg = self.modle:getEventStageConfig()[key]
    if cfg and cfg.onceOnly and self.eventDone[key] then
        return false
    end
    return true
end

function ImperialSceneStageManager:initEventActorSpine()
    if self.m_eventActor then
        self.m_eventActor:removeFromParent()
        self.m_eventActor = nil
    end
    if not self.m_EventNode then
        return
    end
    local evCfgMap = self.modle:getEventStageConfig()
    local defaultSkin = "Npc_Citizen_face"
    for _, cfg in pairs(evCfgMap) do
        if cfg and cfg.spineSkin then
            defaultSkin = cfg.spineSkin
            break
        end
    end
    local spine = utilsLib.createSpine(defaultSkin, nil, nil)
    if not spine then
        return
    end
    self.m_eventActor = spine
    spine:setLocalZOrder(10000)
    local startPos = cc.p(0, 0)
    if self.postEventPos then
        for _, pos in pairs(self.postEventPos) do
            startPos.x, startPos.y = pos.x, pos.y
            break
        end
    end
    spine:setPosition(startPos)
    self.m_EventNode:addChild(spine)
end

function ImperialSceneStageManager:moveEventActorToEventKey(eventKey, onComplete)
    if self.m_eventActorMoving then
        return false
    end
    local key = tostring(eventKey)
    local target = self.postEventPos and self.postEventPos[key]
    if not target or not self.m_eventActor then
        self.m_eventActorMoving = false
        if onComplete then
            onComplete()
        end
        return true
    end
    local cfg = self.modle:getEventStageConfig()[key] or {}
    local dur = cfg.moveSecs or 0.45
    self.m_eventActorMoving = true
    self.m_eventActor:stopAllActions()
    local act = cc.Sequence:create(
        cc.MoveTo:create(dur, target),
        cc.CallFunc:create(function()
            self.m_eventActorMoving = false
            if onComplete then
                onComplete()
            end
        end)
    )
    self.m_eventActor:runAction(act)
    return true
end

function ImperialSceneStageManager:onEventActorArrivedAt(eventKey)
    local key = tostring(eventKey)
    local cfg = self.modle:getEventStageConfig()[key]
    if cfg and cfg.hideToxic then
        for _, tid in ipairs(cfg.hideToxic) do
            local node = self.postToxicBlockNode and self.postToxicBlockNode[tostring(tid)]
            if node then
                node:setVisible(false)
            end
        end
    end
    if cfg and cfg.onceOnly then
        self.eventDone[key] = true
    end
    ImperialSceneStageNet.reportEventActivated(key, nil)
    if CCSafeNotificationCenter and CCSafeNotificationCenter.postNotification then
        CCSafeNotificationCenter:postNotification("MSG_IMPERIAL_NEW_CITY_STAGE_EVENT", CCString:create(key))
    end
end
function ImperialSceneStageManager:updateBaseData()
	 self.m_ImperialScene =  ImperialScene:call("getInstance")	 
	 self.m_viewNode   = self.m_ImperialScene:call("getTouchLayer"):getChildByName("m_newInnerElementNode")
     self.m_ToxicBlockNode = CCNode:create()
	 self.m_CloudNode = CCNode:create()
	 self.m_EventNode = CCNode:create()

	 self.m_viewNode:addChild(self.m_ToxicBlockNode)
	 self.m_viewNode:addChild(self.m_EventNode)
	 self.m_viewNode:addChild(self.m_CloudNode)
	 
	 self:updateToxicBlockPost()
	 self:updateEventPost()
	 self:updateCloudPost()

      self.m_ToxicBlockNode:setVisible(false)
      self.m_EventNode:setVisible(false)
      self.m_CloudNode:setVisible(false)
end 

function ImperialSceneStageManager:initToxicBlock()
    
	self.postToxicBlockNode = {}
	for  k ,v in pairs(self.postToxicBlockPos) do
        local pic = self:getToxicBlockNode(tostring(k))
		self.postToxicBlockNode[tostring(k)] = pic
		pic:setPosition(v)
		self.m_ToxicBlockNode:addChild(pic)
	end
end 


--这里云毒的绘制方式一样,为了以后修改方便,线放成2个方法
function ImperialSceneStageManager:getToxicBlockNode(pos)
     local arr  =  self.modle:getToxicBlockConfig()
	   local data = arr[pos]
	if not data then 
        local pic = CCLoadSprite:call("createSprite","new_city_poison.png")
		return pic 
	end 
    
	local type = data.viewType

	local root_node = cc.Node:create()
	local size = cc.size(data.w, data.h)



	local spriteName = data.pic ..".png"
    local spriteFrame = cc.SpriteFrameCache:getInstance():getSpriteFrame(spriteName)
    local sprite
    if spriteFrame then
        sprite = cc.Sprite:createWithSpriteFrame(spriteFrame)
    else
        -- 若精灵帧缓存中无该名称，直接加载图片文件
        sprite = cc.Sprite:create(spriteName)
    end
    
	local spriteSize = sprite:getContentSize() -- 获取精灵原始尺寸

      -- 奇数行x轴偏移补偿（核心，解决45度错位）

    if type == SpriteType.DIRECT then
        -- 类型0：直接创建，精灵保持原始尺寸，居中挂载到触摸节点
       -- sprite:setPosition(cc.p(spriteSize.width/2, spriteSize.height/2))
		root_node:addChild(sprite)
    elseif type == SpriteType.TILE then
         
		local maxRow = size.width/spriteSize.width
		local maxCol = size.height/spriteSize.height
         
   
        local halfW =  spriteSize.width  / 2  -- 水平偏移基数
		local halfH =  spriteSize.height  / 2  -- 水平偏移基数
        
		local offX = (maxRow %2)  * spriteSize.width/2
		local offY = - maxCol/2 * spriteSize.height/2 - spriteSize.height
		for row = 1, maxRow  do
            for col = 1, maxCol  do
                local tileSprite
                if spriteFrame then
                    tileSprite = cc.Sprite:createWithSpriteFrame(spriteFrame)
                else
                    tileSprite = cc.Sprite:create(spriteName)
                end
                tileSprite:setScale(1.1)
                -- 4精灵精准坐标计算：保斜角、无重叠、中心对齐（等效放大2倍）
                local posX = offX + (row - col) * halfW
   				local posY = offY + (row + col) * halfH
                -- 锚点补偿：精灵锚点(0.5,0.5)，保证拼接后整体中心与父节点一致
                tileSprite:setPosition(cc.p(posX, posY))
                root_node:addChild(tileSprite)
            end
        end
        -- 移除原始精灵（无需保留）
        sprite:removeFromParent()
    elseif type == SpriteType.SCALE then
        -- 类型2：按touchRootNode的size等比例缩放精灵（填充整个触摸区域，不变形）
        -- 计算x/y方向缩放比例
        local scaleX = size.width / spriteSize.width
        local scaleY = size.height / spriteSize.height
        -- 取最小比例，保证精灵完整显示（无裁剪）
        --local scale = math.min(scaleX, scaleY)
		sprite:setScaleX(scaleX)
		sprite:setScaleY(scaleY)
       -- sprite:setScale(scale)
        -- 缩放后居中挂载到触摸节点
        --sprite:setPosition(cc.p(root_node:getContentSize().width/2, root_node:getContentSize().height/2))
		root_node:addChild(sprite)
    end

    return root_node
end 
function ImperialSceneStageManager:getCloldNode(pos)
	local arr  =  self.modle:getCouldConfig()
    local data = arr[pos]
	if not data then 
        local pic = CCLoadSprite:call("createSprite","new_city_mist.png")
		return pic 
	end 
    
	local type = data.viewType

	local root_node = cc.Node:create()
	local size = cc.size(data.w, data.h)



	local spriteName = data.pic ..".png"
    local spriteFrame = cc.SpriteFrameCache:getInstance():getSpriteFrame(spriteName)
    local sprite
    if spriteFrame then
        sprite = cc.Sprite:createWithSpriteFrame(spriteFrame)
    else
        -- 若精灵帧缓存中无该名称，直接加载图片文件
        sprite = cc.Sprite:create(spriteName)
    end
    
	local spriteSize = sprite:getContentSize() -- 获取精灵原始尺寸

      -- 奇数行x轴偏移补偿（核心，解决45度错位）

    if type == SpriteType.DIRECT then
        -- 类型0：直接创建，精灵保持原始尺寸，居中挂载到触摸节点
       -- sprite:setPosition(cc.p(spriteSize.width/2, spriteSize.height/2))
		root_node:addChild(sprite)
    elseif type == SpriteType.TILE then
         
		local maxRow = size.width/spriteSize.width
		local maxCol = size.height/spriteSize.height
         
   
        local halfW =  spriteSize.width  / 2  -- 水平偏移基数
		local halfH =  spriteSize.height  / 2  -- 水平偏移基数
        
		local offX = (maxRow %2)  * spriteSize.width/2
		local offY = - maxCol/2 * spriteSize.height/2 - spriteSize.height
		for row = 1, maxRow  do
            for col = 1, maxCol  do
                local tileSprite
                if spriteFrame then
                    tileSprite = cc.Sprite:createWithSpriteFrame(spriteFrame)
                else
                    tileSprite = cc.Sprite:create(spriteName)
                end
				tileSprite:setScale(1.1)
              
                -- 4精灵精准坐标计算：保斜角、无重叠、中心对齐（等效放大2倍）
                local posX = offX + (row - col) * halfW
   				local posY = offY + (row + col) * halfH
                -- 锚点补偿：精灵锚点(0.5,0.5)，保证拼接后整体中心与父节点一致
                tileSprite:setPosition(cc.p(posX, posY))
                root_node:addChild(tileSprite)
            end
        end
        -- 移除原始精灵（无需保留）
        sprite:removeFromParent()
    elseif type == SpriteType.SCALE then
        -- 类型2：按touchRootNode的size等比例缩放精灵（填充整个触摸区域，不变形）
        -- 计算x/y方向缩放比例
        local scaleX = size.width / spriteSize.width
        local scaleY = size.height / spriteSize.height
        -- 取最小比例，保证精灵完整显示（无裁剪）
        --local scale = math.min(scaleX, scaleY)
        sprite:setScaleX(scaleX)
		sprite:setScaleY(scaleY)
        -- 缩放后居中挂载到触摸节点
        --sprite:setPosition(cc.p(root_node:getContentSize().width/2, root_node:getContentSize().height/2))
		root_node:addChild(sprite)
    end

    return root_node
end 
function ImperialSceneStageManager:initCloudNode()
    
	self.postCloundNode = {}
	for  k ,v in pairs(self.postCloudPos) do
		local node = self:getCloldNode(tostring(k))
		self.postCloundNode[tostring(k)] = node
		node:setPosition(v)
		self.m_CloudNode:addChild(node)
	end
end 

function ImperialSceneStageManager:initEventNode()
    
	self.postEventNode = {}
	--这里后续要添加很多东西,目前线这样
	for  k ,v in pairs(self.postEventPos) do
		local picName = "Common666_guaishou_BG.png" 
        local pic = CCLoadSprite:call("createSprite",picName)
		self.postEventNode[tostring(k)] = pic
		pic:setPosition(v)
		self.m_EventNode:addChild(pic)
	end
end 

function ImperialSceneStageManager:initViewNode()
    self:updateBaseData()
    self:rebuildEventCloudDependencyMap()
	self:initToxicBlock()
	self:initCloudNode()
	self:initEventNode()
    self:initEventActorSpine()
    self:refreshStageVisibility()
    ImperialSceneStageNet.requestFullState()
end 
function ImperialSceneStageManager:onTouchEnd(dict)
	
	--这里只有事件有触摸,所以线事件
	for k,v in pairs(self.postEventNode or {}) do
        if v and v:isVisible() and touchInside(v, dict.x, dict.y) then
            if self:isEventActivatable(k) then
                self:moveEventActorToEventKey(k, function()
                    self:onEventActorArrivedAt(k)
                end)
            else
                LuaController:flyHint("", "", getLang("610002"))
            end
			return true
		end
	end
	return false
end 
function ImperialSceneStageManager:fireEvent(eventName,dict)
    
	if eventName == "onTouch" then
		 local isTouch = self:onTouchEnd(dictToLuaTable(dict))
		 dict:setObject(CCString:create(tostring(isTouch and "1" or "0")), "isTouch")
	end
	return  dict
end 
return ImperialSceneStageManager