--点信息
local NewPaymentButton = class("NewPaymentButton",cc.Node)


--通用的支付button
--parmas:可设置回掉，刷新样式等

-- rootNode  按钮节点
-- hideNodeName 需要隐藏的节点名

function NewPaymentButton:create(parmas)

	if not GlobalDataCtr.isOpenCokPayment() then 
		return nil 
    end 
    local view = NewPaymentButton.new()
	if view:initView(parmas) == false then
		return nil
	end
  	return view
end

function NewPaymentButton:ctor()
  
end
function NewPaymentButton:initView(parmas)
    
	CCLoadSprite:call("doResourceByCommonIndex", 6, true)
	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
			self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	self.rootNode = parmas.rootNode
	self.hideNodeName = parmas.hideNodeName
	self.touchFunc = parmas.touchFunc  --点击逻辑
    self.parent = parmas.parent
    self.textName = parmas.textName or "" 
	self.fontSize = parmas.fontSize or 18

	self.m_rootVisible = true
	if self.rootNode:getParent() then 
		local  parent =  self.rootNode:getParent()
		self.rootNode:removeFromParent()
		parent:addChild(self)
	end 
     
	self.mNotChange =  false
	self:addChild(self.rootNode)
    self:initBullionText()
	self:refreshButton()
	return true
end 

function NewPaymentButton:setNotChange(isChange)
	self.mNotChange = isChange

	self:refreshButton()
end 
function NewPaymentButton:setRootView(isVisible)
	self.m_rootVisible = isVisible
	self.bullionNode:setVisible(isVisible)
end 


-- function is_number(str)
--     return str:match("^%d+$") ~= nil
-- end

function NewPaymentButton:setString(str, isVisibleIcon )
	isVisibleIcon = (isVisibleIcon == nil) and true or isVisibleIcon
	self.m_text:setString(str)
	self.m_icon:setVisible(isVisibleIcon)
    
	if isVisibleIcon then
		local setSprLabel1 =  (type(str) == "number") 
		local setSprLabel2 =  (type(str) == "string") and str:match("^%d+$") ~= nil
		if setSprLabel2 or setSprLabel1 then
			self.sprLabel:setString(tostring(str))
			self.sprLabel:setVisible(true)
			self.m_text:setVisible(false)
		else 
			self.sprLabel:setVisible(false)
			self.m_text:setVisible(true)
		end 
	else
		self.sprLabel:setVisible(false)
		self.m_text:setVisible(true)
	end 
end 
function NewPaymentButton:initBullionText()
   self.bullionNode = cc.Node:create()

   local  spr = CCLoadSprite:call("createSprite", "icon_bullion_gold.png")
   spr:setAnchorPoint(ccp(1, 0.5))
   spr:setPositionX(-10)
   self.bullionNode:addChild(spr)

   
   local scale = 0.35
   local label = cc.LabelTTF:create("", "Arial", self.fontSize)
   label:setAnchorPoint(ccp(0.5, 0.5))
   if self.fontSize > 18 then 
	 local offest =  ((self.fontSize - 18 )  * 3 )	/ 2
	 label:setPositionX(offest)
	 scale = 0.35 * (self.fontSize / 18)
   end 
   self.bullionNode:addChild(label)

   local sprLabel = Drequire("game.components.SimpleBitmapLabel").new()
   sprLabel:setFontPrefix("bullionNum_")
   sprLabel:setSpace(0)
   sprLabel:setAnchorPoint(ccp(0, 0.5))
   sprLabel:setPositionY(-36 * scale)
   sprLabel:setScale(scale)
   self.bullionNode:addChild(sprLabel)
   
  
   local hideNode = self.parent[self.hideNodeName]
   local x, y = 0,0
   if hideNode then
		x, y = hideNode:getPosition()
        local  pa =  hideNode:getParent()
		if pa then 
			pa:addChild(self.bullionNode)
		else
			self:addChild(self.bullionNode)
	    end 
	else
		self:addChild(self.bullionNode)
	end 
	self.bullionNode:setPosition(ccp(x,y))
	
	self.m_text = label
	self.m_icon = spr
	self.sprLabel = sprLabel
	self.IconWidth = self.m_icon:getContentSize().width
end 
function NewPaymentButton:setVisible()
end 
function NewPaymentButton:refreshButton()
	local isBullionPayment = GlobalData:call("shared"):getProperty("isBullionPayment")

	local hideNode = self.parent[self.hideNodeName]
	if hideNode then
		hideNode:setVisible(not isBullionPayment)
	end 
	
	if not self.m_rootVisible then
		self.bullionNode:setVisible(false)
		return 
	end 

	if self.mNotChange then
		self.bullionNode:setVisible(false)
		hideNode:setVisible(true)
		return 
	end 
	self.bullionNode:setVisible(isBullionPayment)
end 
function NewPaymentButton:onEnter()
	Dprint("NewPaymentButton:onEnter")	
	gNotifierCenter:listen("BullionPaymentTitle_Change", self.refreshButton, self)
	self:refreshButton()
end 

function NewPaymentButton:onExit()
	Dprint("NewPaymentButton:onExit")	
	gNotifierCenter:ignore("BullionPaymentTitle_Change", self.refreshButton, self)
end 
return NewPaymentButton