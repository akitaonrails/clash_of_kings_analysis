DisplayNewTroops = class("DisplayNewTroops", function()
        return PopupBaseView:create()
    end
)
DisplayNewTroops.__index = DisplayNewTroops

local DisplayNewTroopsCell = class("DisplayNewTroopsCell", cc.Layer)
------------------------------------------ ToolNumSelectView Start --------------------------------------------
function DisplayNewTroops:create(itemIds)
	local view = DisplayNewTroops.new()
	Drequire("game.productionSoldier.DisplayNewTroops_ui"):create(view,3)
	if view:initView(itemIds) == false then
		return nil
	end
  	return view
end

function DisplayNewTroops:initView(itemIds)
	self:initTouchLayer()
	self:setCells(120,150,itemIds,self.ui.m_pNodeItems)

	self.ui.m_pLabelTittle:setString(getLang("53129801"))
	self.ui.m_pLabelClose:setString(getLang("53129802"))

    self:createTittleAni()
    self:playScaleAni(self.ui.m_pNodeTittleRoot,0.05,0.3,0,1)
    return true
end

function DisplayNewTroops:createTittleAni()     
    --1.状态
    --2.位置
    local state = 1 --0:dj / 1:gj
    --王座后侧:E  /王座上方:S   
   
    local utils = cc.FileUtils:getInstance()
    local wpath = utils:getWritablePath()
    local dpath = wpath .. "dresource/"
    local json = dpath .. "newArmyTittle.json"
    local atlas = dpath .. "sk_newArmyTittle.atlas"
     
    local isFinish = false
    if cc.FileUtils:getInstance():isFileExist(json) == true and cc.FileUtils:getInstance():isFileExist(atlas) == true then 
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then 
            animationObj:setToSetupPose()
			animationObj:setAnimation(0,animation , true) --初始状态都是待机
            -- animationObj:setPosition(cc.p(0,-100))
          
            self.ui.m_pNodeTittle:addChild(animationObj)  
            isFinish = true           
        end
    end
    
    self.ui.m_pSpriteTittle:setVisible(not isFinish)
end

function DisplayNewTroops:onEnter()
	
end

function DisplayNewTroops:onExit()
   
end

function DisplayNewTroops:initTouchLayer()
    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

    local function touchHandle( eventType, x, y )
        MyPrint("touchHandle", eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
end


function DisplayNewTroops:setCells(cellWidth, cellHeight, itemIds,pNode)
    -- 计算整行的总宽度（包含间距）

	local cellsPerRow = 4
    local totalRowWidth = cellWidth * cellsPerRow
    
	local  totalCells = #itemIds
    -- 计算需要的总行数
    local totalRows = math.ceil(totalCells / cellsPerRow)
    
        
	local startX  , startY =  pNode:getPosition()
    -- 计算居中偏移量（使整行在 X 轴上居中）
    local centerOffset = 0
    
    -- 生成每个 cell 的位置数据
    local cells = {}
    for i = 1, totalCells do
        local row = math.floor((i - 1) / cellsPerRow) 
        local col = ((i - 1) % cellsPerRow) + 1
        
        -- 计算 cell 的左上角坐标（考虑居中偏移）
        local x = startX + centerOffset + (col - 1) * cellWidth - cellWidth * cellsPerRow /2  +  45
        local y = startY - (row - 1) * cellHeight 
        
		local head = DisplayNewTroopsCell:create(itemIds[i],i)
		pNode:addChild(head)
		head:setPosition(ccp(x,y))
    end
end






function DisplayNewTroops:playScaleAni(node,dtime,scaleTime,startScale,endScale)
  node:setScale(startScale)
  local action = cc.Sequence:create(cc.DelayTime:create(dtime), cc.ScaleTo:create(scaleTime, endScale))
  node:runAction(action)
end 
function DisplayNewTroops:onTouchBegan(x, y)
	return true
end

function DisplayNewTroops:onTouchMoved(x, y)
end

function DisplayNewTroops:onTouchEnded(x, y)
	if touchInside(self.m_touchNode, x, y) == false then
        self:call("closeSelf")						
	end
end

------------------------------------------------

function DisplayNewTroopsCell:create(armyId,index)
    local view = DisplayNewTroopsCell:new()
    utils.getExtendClass("Template_ui"):create(view, "DisplayNewTroopsCell.ccbi", 0, nil, true,  {"onControlClean"})
    if view:initView(armyId,index) then
        return view
    end

    return nil
end


function DisplayNewTroopsCell:playScaleAni(node,dtime,scaleTime,startScale,endScale)
  node:setScale(startScale)
  local action = cc.Sequence:create(cc.DelayTime:create(dtime), cc.ScaleTo:create(scaleTime, endScale))
  node:runAction(action)
end 

function DisplayNewTroopsCell:initView(armyId,index)
    
	--   for i = 0, 2 do
	-- 	local resName = string.format("QueueGlow_%d", i)
	-- 	local particle = ParticleController:call("createParticle", resName)
	-- 	if particle then
	-- 	--	particle:setPosition(ccp(nodeSize.width * 0.5, nodeSize.height * 0.5)) 
	-- 		self.ui.m_pNodeIcon:addChild(particle)
	-- 	end
	-- end
    
    
	local  num = CCCommonUtilsForLua:getPropByIdGroup("arms",armyId, "level")
    local pic1 = CCCommonUtilsForLua:call("getRomanSprite", tonumber(num))

	if  pic1 then
         self.ui.m_pNodeLevel:addChild(pic1)
	end 
  
    
	local race = CCCommonUtilsForLua:call("RACETYPE")
    local picName = ArmyController:call("getArmyIconById", armyId,race )
	 local headIcon = CCLoadSprite:call("createSprite", picName)
    if  headIcon then 
		self.ui.m_pNodeIcon:addChild(headIcon)
	end 
    
	local name = CCCommonUtilsForLua:call("getNameById", armyId)
	self.ui.m_pMarqueeName:setString(name)
    
    self:createEffectAni()
    self:playScaleAni(self.ui.m_pNodeRoot,0.1 * index,0.2,0,1)
    return true
end 

function DisplayNewTroopsCell:createEffectAni()     
    --1.状态
    --2.位置
    local state = 1 --0:dj / 1:gj
    --王座后侧:E  /王座上方:S   
   
    local utils = cc.FileUtils:getInstance()
    local wpath = utils:getWritablePath()
    local dpath = wpath .. "dresource/"
    local json = dpath .. "head_effect.json"
    local atlas = dpath .. "sk_head_effect.atlas"
     
    if cc.FileUtils:getInstance():isFileExist(json) == true and cc.FileUtils:getInstance():isFileExist(atlas) == true then 
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then 
            animationObj:setToSetupPose()
			animationObj:setAnimation(0,animation , true) --初始状态都是待机
            -- animationObj:setPosition(cc.p(0,-100))
          
            self.ui.m_pNodeEffect:addChild(animationObj)  
                 
        end
    end
    
   
end
return DisplayNewTroops