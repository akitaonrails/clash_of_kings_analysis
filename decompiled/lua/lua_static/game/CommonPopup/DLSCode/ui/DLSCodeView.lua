
local KNIGHT_LIST_VIEW_UP = "knight.list.view.up"

local DLSCodeView = class("DLSCodeView",
	function()
		return PopupBaseView:create() 
	end
)
DLSCodeView.__index = DLSCodeView


local DLSCodeCell = class("DLSCodeCell",
	function()
		return cc.Layer:create() 
	end
)
DLSCodeCell.__index = DLSCodeCell


local dLSCodeView
local dLSCodeViewOpen = false


function DLSCodeView:create()
	dLSCodeView = DLSCodeView.new()
	if dLSCodeView:initView() then return dLSCodeView end
end

function DLSCodeView.getView()
	if dLSCodeViewOpen then return dLSCodeView end
end

function DLSCodeView:initView()
	if (self:init(true, 0)) then
		self:setIsHDPanel(true)

		CCLoadSprite:call("loadDynamicResourceByName", "DLSCode_face")
		local ccbUri = "DLSCodeView.ccbi"
		local proxy = cc.CCBProxy:create()
		local node = CCBReaderLoad(ccbUri, proxy, self)
		local function onNodeEvent(event)
			Dprint("@@ DLSCodeView", event)
			if event == "enter" then
				self:onEnter()
			elseif event == "exit" then
				self:onExit()
			elseif event == "cleanup" then
				self:onCleanup()
 			end
		end
		node:registerScriptHandler(onNodeEvent)
		self:addChild(node)

		local nodeSize = node:getContentSize()
		self:setContentSize(nodeSize)

		self.m_control = NCPetController:getInstance()
		self.m_waitInterface = nil
		
		local touchLayer = cc.Layer:create()
		self:addChild(touchLayer)
		local function touchHandle( eventType, x, y )
			print("touchHandle", eventType, x, y)
			if eventType == "began" then
				return self:onTouchBegan(x, y)
			elseif eventType == "moved" then
			
			else
				self:onTouchEnded(x, y)
			end
		end
		touchLayer:registerScriptTouchHandler(touchHandle)
		touchLayer:setTouchEnabled(true)
		touchLayer:setSwallowsTouches(false)

		--初始化ScrollView
		local viewSize = self.m_listNode:getContentSize()
		self.m_scrollView = cc.ScrollView:create()
		self.m_scrollView:setViewSize(viewSize)
		self.m_scrollView:ignoreAnchorPointForPosition(true)
		self.m_scrollView:setPosition(cc.p(0,0))
		self.m_scrollView:setDirection(1)
		self.m_scrollView:setClippingToBounds(true)
		self.m_scrollView:setBounceable(true)
		self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.m_listNode:addChild(self.m_scrollView)
		
		
		self:createParticle()
		return true
	end

	return false
end

function DLSCodeView:onEnter()
	Dprint("@@ DLSCodeView:onEnter")
	UIComponent:call("showPopupView", 1)
	self:setTitleName(getLang("52660802"))
	self.m_titleTxt:setString(getLang("52660802"))
    registerScriptObserver(self, self.refreshData, "MSG_GET_BOOK_DATA")
	local cmd = DLSCodeController:getInstance():getCmdManager()
	cmd:reqBook()
end

function DLSCodeView:onExit()
	Dprint("@@ DLSCodeView:onExit")
	if (self.m_waitInterface) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end
	unregisterScriptObserver(self, "MSG_GET_BOOK_DATA")
	
end

function DLSCodeView:refreshData(ref)
	self.m_scrollView:getContainer():removeAllChildren()
	local model = DLSCodeController:getInstance():getModel()
	self.m_data = model:getBookData()
	table.sort(self.m_data,function(a,b)

		-- if  tonumber(a.per) >= 100  and tonumber(b.per) >= 100 then
		-- 	return tonumber(a.index) < tonumber(b.index)
		-- elseif  tonumber(a.per) >= 100  and tonumber(b.per) < 100 then
		-- 	return false
		-- elseif  tonumber(a.per) < 100  and tonumber(b.per) >= 100 then
		-- 	return true
		-- end
		return tonumber(a.index) < tonumber(b.index)
	end)
	local maxBookNum = model:getBookMaxNum()
	local c_h = 296
	local height = maxBookNum/2 * c_h +c_h/2
	local y = height -200
	local viewSize = self.m_scrollView:getViewSize()
	-- 列表
	local count = math.max(maxBookNum,#self.m_data)
	for i = 1, count, 1 do
		local v = {}
		local state = 0
		if i <= #self.m_data then
			v = self.m_data[i]
		end
		if i == #self.m_data + 1 then
			state = 2
		elseif i <= #self.m_data then
			state = 1
		elseif i > #self.m_data then
			state = 0
		end
		local cell = DLSCodeCell:create()
		if cell then
			cell:setData(v,i,state)
			cell:setAnchorPoint(cc.p(0,0.5))
			local x = (i % 2 == 0) and viewSize.width/4*3 or viewSize.width/4
			if i%2 ~= 0 and i ~= 1 then
				y = y - c_h
			end
			local yy = y
			if i % 2 == 0 then
				yy = y - 70
			end
			cell:setPosition(cc.p(x,yy))
			
			--计算已经解锁的秘典战力
			if state == 1 then
				local arrPageData = model:getOneBookPageInfo(v.uuid)
				local power = DLSCodeController:getInstance():getOneDSLPower(arrPageData)
				cell:updatePowerInfo(power)
			end
			
			self.m_scrollView:addChild(cell)
		end
	end
	self.m_scrollView:setContentSize(cc.size(self.m_scrollView.width, height  ))
    self.m_scrollView:setContentOffset(CCPoint(0,viewSize.height - height))
end

function DLSCodeView:onCleanup()
	--self = nil
end


function DLSCodeView:onTouchBegan(x, y)

	--local touch = isTouchInside(self.m_curKTouchNode, x, y)
	
	return false
end

function DLSCodeView:onTouchEnded(x, y)
	
end

function DLSCodeView:onHelpClick(pSender, event)
    FaqHelper:call("showSingleFAQ", "45340")
end

-- 创建例子特效
function DLSCodeView:createParticle()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"  
    local particle = ParticleController:call("createParticleForLua", rootPath.."longyu_zhu_bglizi.plist")
    if particle then 
        particle:setScale(1)
        self.m_particleNode:addChild(particle)
    end
end


------------------------DLSCodeCell-----------------------------

function DLSCodeCell:create()
	local node = DLSCodeCell.new()
	if (node:initNode()) then
		return node
	end
end

function DLSCodeCell:initNode()
	local ccbUri = "DLSCodeCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	local function onNodeEvent(event)
		Dprint("@@ DLSCodeView", event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		elseif event == "cleanup" then
			--self:onCleanup()
		 end
	end
	node:registerScriptHandler(onNodeEvent)
	self:addChild(node)

	local nodeSize = node:getContentSize()
	self:setContentSize(nodeSize)
	
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		print("touchHandle", eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	local bar = cc.ProgressTimer:create(CCLoadSprite:createSprite("longyu_jindutiao2.png"))
	bar:setMidpoint(cc.p(0.5, 0.5))
    bar:setPercentage(100)
    bar:setAnchorPoint(cc.p(0.5, 0.5))
    --self.m_barNode:setRotation(-180)
    self.m_barNode:addChild(bar)
    self.m_bar = bar

	self.m_powerNode:setVisible(false)

	return true
end


function DLSCodeCell:setData(data,idx,state)
	self.m_data = data
	self.m_idx = idx
	self.m_state = state
	
	self.m_progressNode:setVisible(false)
	self.m_nameNode:setVisible(false)
	self.m_attributeBtn:setVisible(false)
	--self.m_lockBtn:setVisible(false)
	local bg = ""
	-- 待解锁
	if state == 2 then
		--self.m_lockBtn:setVisible(true)
		bg = "longyu_shibei2"
	-- 未解锁
	elseif state == 0 then
		bg = "longyu_shibei3"
	-- 已解锁
	else
		bg = "longyu_shibei1"
		self.m_progressNode:setVisible(true)
		self.m_nameNode:setVisible(true)
		self.m_attributeBtn:setVisible(true)
		self:setBookData()
	end
	self.m_bg:setSpriteFrame(CCLoadSprite:call("getSF",bg..".png"))
	if data and state == 1 then
		local progress = math.floor((tonumber(data.curLevel) / tonumber(data.maxLevel))*100)
		if tonumber(data.curLevel) == 0 or tonumber(data.maxLevel) == 0 then
			progress = 0
		end
		--local per = string.format("%.2f",data.per)
		local name = data.name == "" and getLang("52660801")..data.index or data.name
		self.m_nameLab:setString(name)
		self.m_progressLab:setString(progress.."%")
		self.m_bar:setPercentage(progress)
	end
    self.m_pSpriteRed:setVisible( state ~= 0 and DLSCodeController:getInstance():isViewRed())
	self.m_dragonNode:setVisible(false)
	local dragonInfo = DragonController:call("getDragonInfoByUuid", data.putId)
	if data.putId and dragonInfo and data.putId ~= "" then
		dragonInfo:call("getBaseId")
		local head_icon = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base",dragonInfo:call("getBaseId"), "head_icon")       
		local headPic = head_icon .. '.png'
		local spritePic = CCLoadSprite:call("createSprite", headPic)
		if spritePic then
			spritePic:setScale(0.35)
			spritePic:setPosition(self.m_dragonNode:getContentSize().width/2,self.m_dragonNode:getContentSize().height/2)
			self.m_dragonNode:addChild(spritePic)
		end
		self.m_dragonNode:setVisible(true)
	end
end

function DLSCodeCell:updatePowerInfo(power)
	self.m_powerLabel:setString(CC_CMDITOA(power))
    self.m_powerNode:setVisible(power > 0)
    self.m_nodePower:setPositionX(0 - (43+self.m_powerLabel:getContentSize().width)/2)
end

function DLSCodeCell:setBookData()
	if table.isNilOrEmpty(self.m_data) then
		
	end
end

function DLSCodeCell:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)

	if (isTouchInside(self.m_bg, x, y)) then
		return true
	end

	return false
end

function DLSCodeCell:onTouchMoved(x, y)
	
end

function DLSCodeCell:onTouchEnded(x, y)

	local mv = y - self.m_touchPoint.y
	if (math.abs(mv) > 20) then return end
	if (isTouchInside(self.m_attributeBtn, x, y)) then return end
	if (isTouchInside(self.m_bg, x, y)) then
		local data = {
			index = self.m_idx,
			state = self.m_state,
			data = self.m_data
		}
		if self.m_state == 0 then
			
		else
			--DLSCodeController:getInstance():setRedccud()
			local view = Drequire("game.CommonPopup.DLSCode.ui.DLSCodeChapterView"):create(data)
            PopupViewController:addPopupInView(view) 
			SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
		end
	end
end

function DLSCodeCell:upBookName(ref)
	local tbl = dictToLuaTable(ref)
	if tbl.uuid == self.m_data.uuid then
		self.m_data.name = tbl.name
		self.m_nameLab:setString(tbl.name)
	end
	
end

function DLSCodeCell:upDataBook(ref)
	local tbl = dictToLuaTable(ref)

	self:setData(tbl,self.m_idx)
end

function DLSCodeCell:onChangeClick()
	local view = Drequire("game.CommonPopup.DLSCode.ui.DLSCodeChangeName"):create(self.m_data)
    PopupViewController:addPopupView(view) 
end


function DLSCodeCell:onHelpClick()
	local DLSCodeOverViewAttribute = require("game.CommonPopup.DLSCode.ui.DLSCodeOverViewTotalAttribute")
    local view = DLSCodeOverViewAttribute:create(self.m_data)
    PopupViewController:call("addPopupView", view)
end

function DLSCodeCell:onEnter()
	Dprint("@@ DLSCodeCell:onEnter")
	--UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.upBookName, "MSG_CHANGE_NAME")
    registerScriptObserver(self, self.upDataBook, "MSG_UP_BOOK_DATA")
end

function DLSCodeCell:onExit()
	Dprint("@@ DLSCodeCell:onExit")
	unregisterScriptObserver(self, "MSG_CHANGE_NAME")
	unregisterScriptObserver(self, "MSG_UP_BOOK_DATA")
	
end

return DLSCodeView