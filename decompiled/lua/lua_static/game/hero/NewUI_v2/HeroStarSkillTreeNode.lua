--英雄官职技能树状UI

local cellWidth = 80
local cellHeight = 244
local cellContentWidth = 164
local cellContentHeight = 233
local addCellNum = 0
local HeroStarSkillTreeCtl = require("game.hero.NewUI_v2.HeroStarSkillTreeCtl").getInstance()

local HeroStarSkillTreeNode = class("HeroStarSkillTreeNode", cc.Node)
local HeroStarSkillCell = class("HeroStarSkillTreeNode", cc.Node)
function HeroStarSkillTreeNode:create(viewSize,heroId)
	local view = HeroStarSkillTreeNode.new(viewSize,heroId)
    if view:initNode() then return view end
end
function  HeroStarSkillTreeNode:ctor(viewSize,heroId)
	self:setContentSize(viewSize)
	self.viewSize = viewSize
	self.heroId = heroId
	self.maxraw = 0
	self.skillBall = {}
    self:getTreeConfig()
	registerNodeEventHandler(self)
end
function HeroStarSkillTreeNode:getTreeConfig()
	local id  = CCCommonUtilsForLua:call("getPropByIdGroup","general_base",self.heroId,"skill_show_UI")
    local xmlData = CCCommonUtilsForLua:getGroupByKey("general_base_skill_tree")
	local data = xmlData[id]
	self.skillIds = string.split(data.skill_id,"|")
	self.relationIds = string.splitNSep(data.relation_id,"|;")
	self.positions = string.splitNSep(data.position,"|;")
	self.skillPos = {}
    for i,id in ipairs(self.skillIds) do
		local pos = self.positions[i]
    	self.skillPos[id] = {raw = tonumber(pos[1]), col = tonumber(pos[2])}
	end
end

function HeroStarSkillTreeNode:initNode( ) 
    local scrollView = cc.ScrollView:create()
	local viewSize = self:getContentSize()
	viewSize = CCSize(viewSize.width, viewSize.height)
	scrollView:setViewSize(viewSize)
	scrollView:setPosition(CCPoint(0,0))
	scrollView:setScale(1.0)
	scrollView:ignoreAnchorPointForPosition(true)
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
	scrollView:setBounceable(false)
	self:addChild(scrollView)
	self.node = cc.Node:create()
	scrollView:addChild(self.node)
    self.scrollView = scrollView
	self:refreshTree()
    return true
end

function HeroStarSkillTreeNode:refreshTree(ref)
    
	for i,id in ipairs(self.skillIds) do
		if not self.skillBall[i] then
			local  ball = HeroStarSkillCell:create()
			self.node:addChild(ball,2)
			local pos = self.skillPos[id]
			local y = -(pos.raw-1) * cellHeight - cellHeight/2
			local x = pos.col * cellWidth
			ball:setAnchorPoint(0.5,0.5)
            ball:setPosition(ccp(x,y))
			self.skillBall[i] = ball
			if pos.raw > self.maxraw then
				self.maxraw = pos.raw
			end
		end
		
		local data = {heroId = self.heroId,skillId = id, skillCanUnlock = HeroStarSkillTreeCtl:isSkillCanUnlock(self.heroId,id)}
		self.skillBall[i]:refreshCell(data)
		
		self:refreshLineDot(i)
	end
	local tap = 150
	local height = self.maxraw * cellHeight 
	local viewSize = self:getContentSize()
	self.node:setPosition(ccp(0,height))
	self.scrollView:setContentSize(cc.size(640,height))
	local offestY = self.scrollView:getContentOffset().y
	offestY = offestY == 0 and not ref and  viewSize.height - height or offestY
	self.scrollView:setContentOffset(cc.p(0, offestY))
    self.scrollView:setTouchEnabled(height > viewSize.height)
end
function HeroStarSkillTreeNode:jumpToSkillIdNode(jumpSkillId)
	local pos = self.skillPos[jumpSkillId]
	local y = -(pos.raw-1) * cellHeight - cellHeight/2
	local x = pos.col * cellWidth
	local viewSize = self:getContentSize()
    local offestY =  viewSize.height/2 - self.scrollView:getContentSize().height - y 
	offestY = offestY > 0 and 0 or offestY
	self.scrollView:setContentOffset(cc.p(0, offestY))
    --小手
	self:playHandGuide(ccp(x,y))
end
function HeroStarSkillTreeNode:playHandGuide(pos)
	if not self.hand then
		self.hand = CCLoadSprite:call("createSprite", "UI_hand.png")
		self.hand:setScale(0.8)
		self.hand:setRotation(90)
		self.node:addChild(self.hand,3)
	end
	self.hand:setVisible(true)
	self.hand:setPosition(ccp(pos.x+50,pos.y-30))
	--动作
	local moveBy = cc.MoveBy:create(0.5, ccp(-20, 30))
	local moveRBy = cc.MoveBy:create(0.5,ccp(20, -30) )
	local fadeAction = cc.Sequence:create(moveBy, moveRBy)
	local repeatAction = cc.Repeat:create(fadeAction,3)
	local callFunc = cc.CallFunc:create(function ()
		 self.hand:setVisible(false)
		 self.hand:stopAllActions()
	end)
	self.hand:stopAllActions()
	self.hand:runAction(cc.Sequence:create(repeatAction, callFunc))
end
function HeroStarSkillTreeNode:refreshLineDot(index)
    local rootId = self.skillIds[index]
	local relationIds = self.relationIds[index]
	if not relationIds then return end
	local curLv = HeroStarSkillTreeCtl:getSkillLv(rootId)
	local num = #relationIds
	for i,id in ipairs(relationIds) do
		local isLiang = HeroStarSkillTreeCtl:getIsLiang(self.heroId,rootId,id)
	    local sp = self.skillPos[rootId]
		local ep = self.skillPos[id]
		if sp.raw == ep.raw then
			return
		end
		local dot = {sp}
		if sp.col == ep.col then
			if num ~= 1 then
				local p1 =  {raw = sp.raw + 0.5,col = sp.col}
				table.insert(dot,p1)
			    if ep.raw - sp.raw > 1 then
					local p2 =  {raw = ep.raw - 0.5,col = sp.col}
					table.insert(dot,p2)
				end
			end
        else
			local raw = ( sp.raw + ep.raw )/2
			local p1 = {raw = raw,col = sp.col}
			local p2 = {raw = p1.raw,col = ep.col}
		    table.insert(dot,p1)
		    table.insert(dot,p2)
		end
		table.insert(dot,ep)
		for i=1,#dot - 1 do
			self:refreshLine(dot[i],dot[i+1],isLiang)
            if i ~= 1 then
            	self:refreshDot(dot[i],isLiang)
            end
		end
		
    end
end


function HeroStarSkillTreeNode:refreshLine(sp,ep,isLiang)
	if not self.skillLine then
		self.skillLine = {}
	end
	local key = table.concat({sp.raw,",",sp.col,"-",ep.raw,",",ep.col})
	local picName = {"DEC_jinengshu04","DEC_jinengshu03"}
	--创建的线必须是水平 或竖直方向的，所以dRaw,dCol必有一个是0
	local dRaw = sp.raw - ep.raw
	local dCol = sp.col - ep.col
	local angle = dRaw == 0 and 0 or 90
	local temp = dRaw == 0 and cellWidth or cellHeight
	local length = math.max(math.abs(dRaw),math.abs(dCol)) * temp
	if not self.skillLine[key] then
		for i=1,2 do
			local spr = CCLoadSprite:call("createScale9Sprite", picName[i]..".png")
			spr:setPreferredSize(cc.size(length, 6))
			local x = (sp.col + ep.col)/2* cellWidth
			local y = -(sp.raw-1  + ep.raw-1)/2 * cellHeight - cellHeight/2
			spr:setPosition(ccp(x,y))
			spr:setRotation(angle)
			if i == 2 then
				spr:setVisible(false)
				self.skillLine[key] = spr
			end
			self.node:addChild(spr,0)
		end
	end
	local isVisible = self.skillLine[key]:isVisible()
    self.skillLine[key] :setVisible( isVisible or isLiang)
	
end
function HeroStarSkillTreeNode:refreshDot(pos,isLiang)
	if not self.skillDot then
		self.skillDot = {}
	end
	local key = pos.raw..","..pos.col
	if not self.skillDot[key] then
		local picName = {"DEC_jinengshu01","DEC_jinengshu02"}
		for i=1,2 do
			local spr = CCLoadSprite:call("createSprite", picName[i]..".png")
			local x = pos.col * cellWidth
			local y = -(pos.raw -1) * cellHeight - cellHeight/2
			spr:setPosition(ccp(x,y))
			if i == 2 then
				self.skillDot[key] = spr
				spr:setVisible(false)
			end
			self.node:addChild(spr,1)
		end
	end
	local isVisible = self.skillDot[key]:isVisible()
	self.skillDot[key]:setVisible(isVisible or isLiang)
end



function HeroStarSkillTreeNode:onEnter( )
	registerScriptObserver(self, self.refreshTree, "hero_info_back_upskill")
	registerScriptObserver(self, self.refreshTree, "hero_info_back_upstar")
end
function HeroStarSkillTreeNode:onExit( )
	unregisterScriptObserver(self, "hero_info_back_upskill")
	unregisterScriptObserver(self, "hero_info_back_upstar")
end
--HeroStarSkillCell-----------------------
function HeroStarSkillCell:create()
	local cell = HeroStarSkillCell.new()
	utils.getExtendClass( "Template_ui" ):create(cell,"HeroStarSkillCell.ccbi",0,nil,true,
    {})
	if cell:initNode() then return cell end
end
function HeroStarSkillCell:initNode()
	self:registerTouch()
	return true
end
function HeroStarSkillCell:refreshCell(info)
	local skillId = info.skillId
	self.heroId = info.heroId 
	self.skillCanUnlock = info.skillCanUnlock
	local isStartSkill,star = HeroStarSkillTreeCtl:isStarSkill(self.heroId,skillId)
	self.isStartSkill = isStartSkill
	self.curLv = HeroStarSkillTreeCtl:getSkillLv(self.heroId,skillId)
	self.ui.m_nodeStar:setVisible(self.isStartSkill ==  true)
	local skillInfo = NewHeroBaseSkillInfo.new(skillId)
	self.skillInfo = skillInfo
	self.ui.m_picNode:removeAllChildren()
	local picstr = skillInfo:getIconStr()
	local spr = CCLoadSprite:call("createSprite", picstr)
	local width = spr:getContentSize().width
    local frameName = CCCommonUtilsForLua:getPropById(skillId,"frame")
	-- skillInfo:getFrame()
	 if not string.isNilOrEmpty(frameName) then
        local frame = frameName ..".png"
        local frameSpr = CCLoadSprite:createSprite(frame)
        self.ui.m_picNode:addChild(frameSpr)
    end
	self.ui.m_picNode:addChild(spr)

	--是否能解锁
	local isGray = not self.skillCanUnlock 
	CCCommonUtilsForLua:call("setSpriteGray", spr,  isGray )
	--等级
	self.ui.m_lvLabel:setString(self.curLv .."/".. skillInfo:getMaxLevel())
	CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 100, true)
	--是否升星
	local heroInfo = HeroManager.getHeroInfoById(self.heroId)
	local nowStar = heroInfo and  heroInfo:getCurStar() or 0
	CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_star,  self.isStartSkill and nowStar < star )
	
end

function HeroStarSkillCell:registerTouch(  )
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
     end
     self.ui.m_touchLayer:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
     self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
     self.ui.m_touchLayer:setTouchEnabled(true)
     self.ui.m_touchLayer:setSwallowsTouches(false)
end
function HeroStarSkillCell:onTouchBegan( x,y )
    if  self.ui.m_touchLayer:isVisible(true) and touchInside( self.ui.m_touchLayer, x, y) then
      
       self.startP = ccp(x,y)
		return true
    end
    return false

end
function HeroStarSkillCell:onTouchEnded(x,y )

	if  self.ui.m_touchLayer:isVisible(true) and touchInside( self.ui.m_touchLayer, x, y)  and  cc.pGetDistance(ccp(x,y),self.startP) < 20 then
        self:touchIcon()
    end
end
function HeroStarSkillCell:touchIcon()
	local isCanUp = self.curLv > 0 
	local id = self.skillInfo.id
	
	if  self.isStartSkill then
		if not isCanUp  then
		   local view = Drequire("game.hero.NewUI_v2.HeroStarUpViewNew"):create(self.heroId,self.skillInfo)
	       PopupViewController:call("addPopupView", view)
		   return
		end
		
	end
	local view = Drequire("game.hero.NewUI_v2.HeroStarSkillTreeUp"):create(self.skillInfo,self.heroId)
	PopupViewController:call("addPopupView", view)
end
return HeroStarSkillTreeNode
