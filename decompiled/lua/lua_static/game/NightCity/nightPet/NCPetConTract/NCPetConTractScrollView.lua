--宠物契约合成弧形滚动界面
local NCPetConTractScrollView = class("NCPetConTractScrollView", cc.Layer)
local NCPetConTractItemCell = class("NCPetConTractItemCell", function()
    return CCTableViewCell:new() 
end)
function NCPetConTractScrollView:create(viewSize,data,callBack)
    local view = NCPetConTractScrollView.new(viewSize,data,callBack)
     if view:initView() then return view end
end
local MAXSHOWNUM = 3
local SPEED = 60

function NCPetConTractScrollView:ctor(viewSize,data,callBack)
    self.data = data
    self.callBack = callBack
    self.viewSize = viewSize
    --半径
    self.r = viewSize.height *1.05
    --两个物品间的夹角
    self.intervalAngle = 40
    local len = #data
    -- 大于 3 个时才收敛成奇数布局，避免 2 个石头场景被压成 1 个主显示位。
    if len > MAXSHOWNUM and len%2 == 0 then
        len = len - 1
    end
    self.maxNum = len > MAXSHOWNUM and MAXSHOWNUM or len
    -- 只有存在“未显示的数据”时才允许循环复用 cell；2/3 个石头仅做位置拖动，不换数据。
    self.enableLoopScroll = #data > self.maxNum

    local allAngle = ( self.maxNum - 1)* self.intervalAngle
    self.startAngle =  - 90 + -allAngle/2
    self.endAngle =  -90 + allAngle/2
    self.startDataIdx = 1
    self.endDataIdx = 1
end

function NCPetConTractScrollView:initView()
    self:setAnchorPoint(0,0)
    self:setContentSize(self.viewSize)
    self:registerTouch()
    self:createCircle()
    return true
end
function NCPetConTractScrollView:createCircle()
   local len = #self.data
   if len == 0 then return end
   -- 只有数据量大于当前可见数量时，才补一个额外 cell 给循环滚动复用。
   self.realShowNum = len > self.maxNum and (self.maxNum + 1) or self.maxNum
   local noticeCellList = {}
   local node = cc.Node:create()
   local midIndex = math.ceil(self.realShowNum/2)
    for i = 1, self.realShowNum do
        local cell =  NCPetConTractItemCell:create()
        cell.scrollView = self
        node:addChild(cell)
        local angle = self.startAngle + self.intervalAngle*(i-1)
        self:setPositionByAngle( angle,cell)
        cell.angle = angle
        cell.cellIdx = i
        cell:refreshCell(self.data[i] or self.data[1])
        noticeCellList[i] =  cell
    end
    local selectCell = noticeCellList[midIndex]
    if selectCell then
        -- 初始化时直接把默认选中的 cell 吸附到中间，避免第一次进入界面位置是歪的。
        local offsetAngle = -90 - selectCell.angle
        if offsetAngle ~= 0 then
            for _, cell in ipairs(noticeCellList) do
                self:setPositionByAngle(cell.angle + offsetAngle, cell)
            end
        end
    end
    local clipNode = CCClipNode:call("create", self.viewSize.width, self.viewSize.height)
    clipNode  = tolua.cast(clipNode , "cc.Node")
    clipNode:addChild(node)
    node:setPosition(self.viewSize.width/2 ,self.r+100)
   
    self:addChild(clipNode)
  
    self.node = node
    self.noticeCellList = noticeCellList
    self.endDataIdx = self.maxNum
    self.startDataIdx = 1
    if selectCell and self.callBack then
        self.callBack(selectCell:getItemId())
    end
   -- Dprint("startDataIdx--first--",self.startDataIdx,self.endDataIdx)
    -- local layer = cc.LayerColor:create(cc.c4b(0, 0, 0, 255))
    -- layer:setContentSize(cc.size(10,10))
    
    -- layer:setAnchorPoint(0,0)
    -- self.node:addChild(layer)
end

function NCPetConTractScrollView:registerTouch( ... )
    -- body
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
           self:onTouchMoved(x, y)
        elseif eventType == "ended" then
           self:onTouchEnded(x, y)
        end
    end
    
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
  
end

function NCPetConTractScrollView:runScrollAction(offestAngle)
  if offestAngle == 0 then return end
  local time = math.abs(offestAngle)/SPEED
    for i,v in ipairs(self.noticeCellList) do
        local startAngle = v.angle
        local endAngle = v.angle + offestAngle
        local lastAngle = startAngle
        local action =   cc.ActionFloat:create(time,startAngle,endAngle,function ( angle )
             --self:setPositionByAngle(angle,v)
             self:updateCellPosition(angle - lastAngle,v)
             lastAngle = angle
         end)
         self:runAction(action)
        
    end
end

function NCPetConTractScrollView:onTouchBegan( x,y )
    -- 单个石头没有拖动意义；2/3 个石头仍允许拖动，只是不进入循环换数据。
    if #self.data <= 1 then return false end
    if self:isVisible() and  touchInside(self, x, y) then
        local startpos =  self.node:convertToNodeSpace(ccp(x,y)) 
        self.lastAngle = math.atan2(startpos.y, startpos.x)*180/math.pi

        return true
    end
    return false
end
function NCPetConTractScrollView:onTouchMoved( x,y )
    local endpos =  self.node:convertToNodeSpace(ccp(x,y)) 
    local endangle = math.atan2(endpos.y, endpos.x)*180/math.pi
    local value = endangle - self.lastAngle
    local maxMove = self.intervalAngle/2
    if math.abs(value) > maxMove then
        value = value > 0 and maxMove or -maxMove
    else
        value = math.floor(value)
    end
    for i,v in ipairs(self.noticeCellList) do
        self:updateCellPosition(value,v)
    end
    self.lastAngle =  self.lastAngle + value
end
  
function NCPetConTractScrollView:onTouchEnded( x,y ) 
    local pos = self.node:convertToNodeSpace(ccp(x,y)) 
    local endAngle = math.atan2(pos.y,pos.x)
    -- 确定该滚动到哪里
    local offestAngle = 0 
    local index = 0
    local nearestDelta = nil
    for i,v in ipairs(self.noticeCellList) do
        -- 少量石头时可能没有 cell 恰好落在中心区间，改成取离中心最近的那个。
        local delta = math.abs((-90) - v.angle)
        if nearestDelta == nil or delta < nearestDelta then
            nearestDelta = delta
            offestAngle = -90 - v.angle
            index = i
        end
    end
     self:runScrollAction(offestAngle)
     --确定滚动到第几个数据
     if  self.callBack and index > 0 then
        local cell = self.noticeCellList[index]
        if cell then
            self.callBack(cell:getItemId())
        end
     end
    
end

function NCPetConTractScrollView:updateCellPosition( offestAngle ,v)
  -- body
    local angle =  v.angle + offestAngle
    if not self.enableLoopScroll then
        -- 2/3 个石头场景只更新位置，不复用 cell，避免拖动时出现重复图标。
        self:setPositionByAngle(angle, v)
        return
    end
    if angle <  self.startAngle -  self.intervalAngle then
        local forntCellIndex = v.cellIdx == 1 and self.realShowNum or  v.cellIdx - 1
        local forntCell = self.noticeCellList[forntCellIndex]
        local fix =  v.cellIdx == 1 and offestAngle or 0
        self:setPositionByAngle(forntCell.angle  + fix +self.intervalAngle,v)
        self.startDataIdx = (self.startDataIdx + 1 - 1) % #self.data + 1
        self.endDataIdx = ( self.endDataIdx + 1 -1 ) % #self.data + 1
       -- Dprint("startDataIdx--left--",self.startDataIdx,self.endDataIdx)
      
        local backUpIdx = ( self.endDataIdx + 1 -1 ) % #self.data + 1
        if v.refreshCell then
            v:refreshCell(self.data[backUpIdx])
        end
    elseif  angle >  self.endAngle +  self.intervalAngle then
        local fix = v.cellIdx == self.realShowNum  and 0 or offestAngle
        local backCellIndex = v.cellIdx == self.realShowNum and  1 or  v.cellIdx + 1
        local backCell = self.noticeCellList[backCellIndex]
            self:setPositionByAngle(backCell.angle + fix - self.intervalAngle,v)
            self.startDataIdx = self.startDataIdx -1 == 0 and  #self.data or self.startDataIdx -1
            self.endDataIdx =   self.endDataIdx - 1 == 0 and   #self.data or self.endDataIdx -1
            --Dprint("startDataIdx--right--",self.startDataIdx,self.endDataIdx)
            local backUpIdx = self.startDataIdx -1 == 0 and #self.data or self.startDataIdx -1
            if v.refreshCell then
                v:refreshCell(self.data[self.startDataIdx])
            end
    else
        self:setPositionByAngle( angle,v)
    end
end


function NCPetConTractScrollView:setPositionByAngle( angle ,cell)
  -- body
    --转成弧度
    local pi = math.pi
	local value = angle*pi/180
    local x =  self.r*math.cos(value)
    local y =  self.r*math.sin(value)
    cell:setPosition(ccp(x,y))
    cell.angle = angle
    cell:refreshMid()
end

function NCPetConTractScrollView:showUnlockEffectByItemIds(itemIds)
    if table.isNilOrEmpty(itemIds) or table.isNilOrEmpty(self.noticeCellList) then
        return
    end
    -- 记录本次需要显示解锁特效的石头，cell 复用时按 itemId 自行决定显示/隐藏。
    local lookup = {}
    for _, itemId in ipairs(itemIds) do
        lookup[tostring(itemId)] = true
    end
    self.unlockEffectLookup = lookup
    for _, cell in ipairs(self.noticeCellList) do
        cell:updateUnlockEffect()
    end
end

-----------------NCPetConTractItemCell---------------------
function NCPetConTractItemCell:create()
    local view = NCPetConTractItemCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NCPetConTractItemCell.ccbi",0,nil,true, {})
    view:initCell()
    return view
end
function NCPetConTractItemCell:initCell()
     self:setAnchorPoint(ccp(0.5,0.5))
end
function NCPetConTractItemCell:refreshCell( itemId, idx )
    self.itemId = itemId
    local name =  CCCommonUtilsForLua:call("getPropByIdGroup","goods",itemId,"name")
    self.ui.m_lbName:setString(getLang(name))

    local icon =  CCCommonUtilsForLua:call("getPropByIdGroup","goods",itemId,"icon")
    local pic = icon..".png"
    --local pics = {["36008824"] = "qiyue_fuwen1.png",["36008823"] = "qiyue_fuwen2.png",["36008825"] = "qiyue_fuwen3.png"}
    --pic = pics[itemId]
    local sf = CCLoadSprite:call("getSF",  pic)
    self.ui.m_sprItem:setSpriteFrame(sf)
    self:updateUnlockEffect()
end

function NCPetConTractItemCell:showUnlockEffect()
    if self.unlockEffect then
        self.unlockEffect:setVisible(true)
        self.unlockEffect:setAnimation(0, "animation", false)
        return
    end
    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local _spineJson = _rootPath .. "skinparticle/guideCircle.json"
    local _spineAtlas = _rootPath .. "sk_guideCircle.atlas"
    if cc.FileUtils:getInstance():isFileExist(_spineAtlas) and cc.FileUtils:getInstance():isFileExist(_spineJson) then
        local animationObj = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
        if animationObj then
            animationObj:setToSetupPose()
            animationObj:setAnimation(0, "animation", false)
            animationObj:setScale(0.8)
            self.unlockEffect = animationObj
            local parentNode = self.ui.m_nodePar or self
            parentNode:addChild(self.unlockEffect)
            if self.ui.m_sprItem then
                local size = self.ui.m_sprItem:getContentSize()
                local centerInWorld = self.ui.m_sprItem:convertToWorldSpace(cc.p(size.width * 0.5, size.height * 0.5))
                local centerInParent = parentNode:convertToNodeSpace(centerInWorld)
                self.unlockEffect:setPosition(centerInParent)
            end
        end
    end
end

function NCPetConTractItemCell:updateUnlockEffect()
    -- 弧形列表滚动时 cell 会复用，这里按当前 itemId 同步解锁特效状态。
    local lookup = self.scrollView and self.scrollView.unlockEffectLookup
    local shouldShow = lookup and lookup[tostring(self.itemId)] == true
    if shouldShow then
        self:showUnlockEffect()
    elseif self.unlockEffect then
        self.unlockEffect:setVisible(false)
    end
end

--cell位置在弧形中间时 显示
function NCPetConTractItemCell:refreshMid()
    if not self.angle then return end
    local tap = 10
    local isMid = self.angle >= (-90-tap) and self.angle <= (-90+tap)
   
    self.ui.m_sprBg:setVisible(not isMid)
    self.ui.m_lbName:setVisible(not isMid)
    local scale = isMid == true and 1 or 0.8
    self.ui.m_sprItem:setScale(scale)
end
function NCPetConTractItemCell:getItemId()
    return self.itemId
end
function  NCPetConTractItemCell:onEnter()
    
end
function NCPetConTractItemCell:onExit()
  
end

return NCPetConTractScrollView
