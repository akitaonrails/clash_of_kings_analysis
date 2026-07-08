-- 周年庆礼包滚动切换栏
local FestivalLiBaoScrollView = class("FestivalLiBaoScrollView", cc.Layer)
local FestivalLiBaoTabItemCell = class("FestivalLiBaoTabItemCell", function()
    return CCTableViewCell:new() 
end)
function FestivalLiBaoScrollView:create(viewSize,data,callBack)
    local view = FestivalLiBaoScrollView.new(viewSize,data,callBack)
     if view:initView() then return view end
end
local SPEED = 60

function FestivalLiBaoScrollView:ctor(viewSize,data,callBack)
    self.data = data
    self.callBack = callBack
    self.viewSize = viewSize
    --半径
    self.r = viewSize.height *3
    --两个物品间的夹角
    self.intervalAngle = 15

    local len =  #data%2 ==0 and #data - 1 or  #data
    self.maxNum = len

    local allAngle = ( self.maxNum - 1)* self.intervalAngle
    self.startAngle = - 90 + -allAngle/2
    self.endAngle =  - 90 + allAngle/2
    self.startDataIdx = 1
    self.endDataIdx = 1
end

function FestivalLiBaoScrollView:initView()
    self:setAnchorPoint(0,0)
    self:setContentSize(self.viewSize)
    self:registerTouch()
    self:createCircle()
    return true
end

function FestivalLiBaoScrollView:createCircle()
   local len = #self.data
   if len == 0 then return end
   self.realShowNum =  self.maxNum > 1 and (self.maxNum + 1) or self.maxNum 
   local noticeCellList = {}
   local node = cc.Node:create()
   local midIndex= (self.maxNum + 1)/2
    for i = 1, self.realShowNum do
        local cell =  FestivalLiBaoTabItemCell:create()
        node:addChild(cell)
        local angle = self.startAngle + self.intervalAngle*(i-1)
        self:setPositionByAngle( angle,cell)
        cell.angle = angle
        cell.cellIdx = i
        cell:refreshCell(self.data[i] or self.data[1])
        noticeCellList[i] = cell
        if midIndex == i and self.callBack then
            self.callBack(self.data[i])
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
end

function FestivalLiBaoScrollView:registerTouch( ... )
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

function FestivalLiBaoScrollView:runScrollAction(offestAngle)
    if offestAngle == 0 then return end
    local time = math.abs(offestAngle)/SPEED
    for i,v in ipairs(self.noticeCellList) do
        local startAngle = v.angle
        local endAngle = v.angle + offestAngle
        local lastAngle = startAngle
        local action =   cc.ActionFloat:create(time,startAngle,endAngle,function ( angle )
            self:updateCellPosition(angle - lastAngle,v)
            lastAngle = angle
        end)
        self:runAction(action)
    end
end

function FestivalLiBaoScrollView:onTouchBegan( x,y )
    if #self.data <= 1 then return false end
    if self:isVisible() and  touchInside(self, x, y) then
        local startpos =  self.node:convertToNodeSpace(ccp(x,y)) 
        self.lastAngle = math.atan2(startpos.y, startpos.x)*180/math.pi

        return true
    end
    return false
end
function FestivalLiBaoScrollView:onTouchMoved( x,y )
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
  
function FestivalLiBaoScrollView:onTouchEnded( x,y ) 
    local pos = self.node:convertToNodeSpace(ccp(x,y)) 
    local endAngle = math.atan2(pos.y,pos.x)
    -- 确定该滚动到哪里
    local offestAngle = 0 
    local index = 0
    for i,v in ipairs(self.noticeCellList) do
        if math.abs((-90) - v.angle ) <=   self.intervalAngle/2 then
            offestAngle = -90 - v.angle
            index = i
            break
        end
    end
    self:runScrollAction(offestAngle)
    --确定滚动到第几个数据
    if  self.callBack then
        local cell = self.noticeCellList[index]
        if cell then
            self.callBack(cell:getItemId())
        end
    end
end

function FestivalLiBaoScrollView:updateCellPosition( offestAngle ,v)
    local angle =  v.angle + offestAngle
    if angle <  self.startAngle -  self.intervalAngle then
        local forntCellIndex = v.cellIdx == 1 and self.realShowNum or  v.cellIdx - 1
        local forntCell = self.noticeCellList[forntCellIndex]
        local fix =  v.cellIdx == 1 and offestAngle or 0
        self:setPositionByAngle(forntCell.angle  + fix +self.intervalAngle,v)
        self.startDataIdx = (self.startDataIdx + 1 - 1) % #self.data + 1
        self.endDataIdx = ( self.endDataIdx + 1 -1 ) % #self.data + 1
      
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
            local backUpIdx = self.startDataIdx -1 == 0 and #self.data or self.startDataIdx -1
            if v.refreshCell then
                v:refreshCell(self.data[self.startDataIdx])
            end
    else
        self:setPositionByAngle( angle,v)
    end
end

function FestivalLiBaoScrollView:setPositionByAngle( angle ,cell)
    --转成弧度
    local pi = math.pi
	local value = angle*pi/180
    local x =  self.r*math.cos(value)
    local y =  self.r*math.sin(value)
    cell:setPosition(ccp(x,y))
    cell.angle = angle
    cell:refreshMid()
end

-----------------FestivalLiBaoTabItemCell---------------------
function FestivalLiBaoTabItemCell:create()
    local view = FestivalLiBaoTabItemCell.new()
    view:initCell()
    return view
end
function FestivalLiBaoTabItemCell:initCell()
    self.m_iconSize = cc.size(120,120)

    local node = cc.Node:create()
    local bg = CCLoadSprite:createSprite("anniNA_specialpack_selected.png")
	bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    bg:setScaleY(-1)
    node:addChild(bg)
    self.m_sprBg = bg

    local icon = CCLoadSprite:createSprite("anniNA_specialpack_box.png")
	icon:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    icon:setScaleY(-1)
    node:addChild(icon)
    self.m_item = icon

    local label = cc.Marquee:create()
	-- label:setAnchorPoint(cc.p(0.5, 0.5))
    label:setFontSize(18)
	label:setContentSize(cc.size(120, 24))
    label:setScaleY(-1)
    label:setPosition(ccp(0, 110))
	self.nameLabel = label
	node:addChild(label)
    self.node = node
    self:addChild(node)
    
    self:setContentSize(self.m_iconSize)
    self:setAnchorPoint(ccp(0.5,0.5))
end

function FestivalLiBaoTabItemCell:refreshCell( id, idx )
    self.itemId = id
    -- self.nameLabel:setString(self.cellIdx.."_"..id)
end

--cell位置在弧形中间时 显示
function FestivalLiBaoTabItemCell:refreshMid()
    if not self.angle then return end
    local tap = 10
    local isMid = self.angle >= (-90-tap) and self.angle <= (-90+tap)

    local scale = isMid == true and 1 or 0.8
    self.node:setScale(scale)
end

function FestivalLiBaoTabItemCell:getItemId()
    return self.itemId
end

function FestivalLiBaoTabItemCell:onEnter()
end

function FestivalLiBaoTabItemCell:onExit()
end

return FestivalLiBaoScrollView
