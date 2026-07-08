local FourthAnniversaryBlessView = class("FourthAnniversaryBlessView", function()
	return cc.Layer:create()
end)

Drequire("game.activity.FourthAnniversary.FourthAnniversaryCmd")

FourthAnniversaryBlessView.__index = FourthAnniversaryBlessView
local FourthAnniversaryBlessCell = class("FourthAnniversaryBlessCell",function()
	return cc.Node:create()
end)
local pintuPosition={
	[1] = {x=-132,y=102},
	[2] = {x=18,y=101},
	[3] = {x=149,y=85},
	[4] = {x=-150 ,y=20},
	[5] = {x=0,y=0},
	[6] = {x=149 ,y=-15},
	[7] = {x=-151 ,y=-82},
	[8] = {x= -18,y=-98},
	[9] = {x= 132,y=-98},
}
local lock = false
local beginAt = 65 --'A'
local FourthAnniversaryBlessData = require("game.activity.FourthAnniversary.FourthAnniversaryBlessData").getInstance()
-------------------------FourthAnniversaryBlessView start-------------------
function FourthAnniversaryBlessView:create(parent)
	local view = FourthAnniversaryBlessView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "FourthAnniversary_face")
	Drequire("game.activity.FourthAnniversary.FourthAnniversaryBlessView_ui"):create(view, 0)
	if view:initView(parent) then
		return view
	end
end

function FourthAnniversaryBlessView:initView(parent)
	self.m_parent = parent
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	-- self.ui.m_btnLabel:setString(getLang("110259"))
	self.ui.m_tips:setString(getLang("110219"))
	self.ui.m_TitleGold:setString(getLang("110218"))
	self.ui.m_tips2:setString(getLang("110257"))
	self.ui.m_labelDown:setString(getLang("110221",FourthAnniversaryBlessData.lotteryTimesLimit))
	-- self:updateUI()
	self.ui.m_registerBtn:setVisible(false)
	self.ui.m_LockNode:setVisible(false)
	self.showGoldRain = true
	FourthAnniversaryBlessData:viewOpenCommand() --请求数据
	return true
end

function FourthAnniversaryBlessView:onEnter()
	--onRefreshView
	local function refresh()
		self:onRefreshView()
	end
	local handler = self:registerHandler(refresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "msg.FourthAnniversaryBlessView.refresh")

	local function close()
		self:closeActView()
	end
	local handler2 = self:registerHandler(close)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "msg.FourthAnniversaryBlessView.close")

	-- local function Ancestral( )
	-- 	self:goToAncestral()
	-- end
	-- local handler3 = self:registerHandler(Ancestral)
	-- CCSafeNotificationCenter:registerScriptObserver(self,handler3,"msg.FourthAnniversaryBlessView.goToAncestral")
end

function FourthAnniversaryBlessView:onExit()
	self.m_parent:stopGoldParticle()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg.FourthAnniversaryBlessView.refresh")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg.FourthAnniversaryBlessView.close")
	-- CCSafeNotificationCenter:unregisterScriptObserver(self, "msg.FourthAnniversaryBlessView.goToAncestral")
end

function FourthAnniversaryBlessView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function FourthAnniversaryBlessView:onTouchEnded(x, y)
	
end

function FourthAnniversaryBlessView:closeActView()
	self.m_parent:onClickClose()
end

function FourthAnniversaryBlessView:getGoodsInfo()
	local reslists = ToolController:call("getInstance"):getProperty("m_typeTools")
	if nil ==self.goodsIds then
		self.goodsIds = reslists[63]
	end
	if #self.goodsIds == 0 then
		-- dump("goods info is nil")
	end
	-- dump(self.goodsIds,"hxq type63 goodsinfo :")
end

function FourthAnniversaryBlessView:setGoodsPicPosition()
	beginAt = 65
	local index = 1
	local _y = 1
	local _x = -1
	local wid = 103
	local hei = 150
	self.ui.m_centerNode:removeAllChildren()
	--y固定，x从-1到1
	local function setNumBgPosition()
		for i =1, 3 do
			local pic_node = FourthAnniversaryBlessCell:create(self.goodsIds[index],index)	
			pic_node:setPosition(ccp(pintuPosition[index].x,pintuPosition[index].y))
			self.ui.m_centerNode:addChild(pic_node)

			local numBg = CCLoadSprite:call("createSprite","BG_yingxiongpinzhikuang_bai.png")
			numBg:setScale(0.35)
			local label = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
			local toolInfo = ToolController:call("getToolInfoForLua",self.goodsIds[index])
			if toolInfo then
				local num = toolInfo:call("getCNT")
				label:setString(tostring(num))
				label:setPosition(ccp(hei*_x,wid*_y))
			end
			local label2 = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
			label2:setColor(cc.c3b(239,220,163))
			local numBg2 = CCLoadSprite:call("createSprite","BG_yingxiongpinzhikuang_bai.png")
			numBg2:setScale(0.35)
			label2:setPosition(ccp(hei*_x-110,wid*_y))
			numBg2:setPosition(ccp(hei*_x-110,wid*_y))
			label2:setString(string.char(beginAt))
			numBg:setPosition(ccp(hei*_x,wid*_y))
			self.ui.m_numBg:addChild(numBg)
			-- self.ui.m_numBg:addChild(numBg2)
			self.ui.m_numBg:addChild(label)
			self.ui.m_numBg:addChild(label2)
			_x = _x + 1
			index = index + 1
			beginAt = beginAt + 1
		end
	end

	-- y从1到-1
	for j=1, 3 do
		_x = -1
		setNumBgPosition()
		_y = _y - 1
	end
end

--千分位
function FourthAnniversaryBlessView:number_format(num,deperator)
    local str1 =""
    local str = tostring(num)
    local strLen = string.len(str)
        
    if deperator == nil then
        deperator = ","
    end
    deperator = tostring(deperator)
        
    for i=1,strLen do
        str1 = string.char(string.byte(str,strLen+1 - i)) .. str1
        if math.mod(i,3) == 0 then
            --下一个数 还有
            if strLen - i ~= 0 then
                str1 = ","..str1
            end
        end
    end
    return str1
end

--数据返回后刷新
function FourthAnniversaryBlessView:updateUI()
	self.ui.m_registerBtn:setEnabled(true)
	local times = FourthAnniversaryBlessData.lotteryTimes --已抽奖次数
	-- dump(times,"hxq times is")
	local remainGold = FourthAnniversaryBlessData.m_remainGold
	self.ui.m_goldNum:setString(self:number_format(remainGold))
	self:getGoodsInfo()
	self:setGoodsPicPosition()
	if self:checkCondition() then
		self:showParticle()
		self.ui.m_registerBtn:setVisible(true)
		self.ui.m_buttonSpr:setVisible(false)
	else
		self.ui.m_buttonSpr:removeAllChildren()
		self.ui.m_tips2:setVisible(true)
		self.ui.m_registerBtn:setEnabled(false)
		self.ui.m_registerBtn:setVisible(false)
		local spr = CCLoadSprite:call("createSprite","BTN_4year_wish.png")
		CCCommonUtilsForLua:call("setSpriteGray", spr, true)
		self.ui.m_buttonSpr:addChild(spr)
		self.ui.m_buttonSpr:setVisible(true)
		local label =  cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
		label:setString(getLang("110260"))
		self.ui.m_buttonSpr:addChild(label)
	end
	-- self:showParticle() --test
	
end

--满足抽奖条件后展示特效
function FourthAnniversaryBlessView:showParticle()
	if self.showGoldRain then
		self.m_parent:showGoldParticle() --金币掉落特效
	end

	self.ui.m_tips2:setVisible(false)
	self.ui.m_btnLabel:setVisible(false)
	--btn特效
	CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_registerBtn, "BTN_4year_wish.png")
	CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_registerBtn, getLang("110260"))
	self.ui.m_registerBtn:setPreferredSize(cc.size(114,114))

	self.ui.m_registerBtn:setPositionY(self.ui.m_partcleNode:getPositionY())
	-- self.ui.m_partcleNode:setPositionY(self.ui.m_partcleNode:getPositionY()+10)
	local scale1 = cc.ScaleTo:create(0.5,1.3)
	local scale2 = cc.ScaleTo:create(0.3,1.0)
	local sequence = cc.Sequence:create(scale1,scale2)
	self.ui.m_partcleNode:runAction(sequence)
	self:showBtnParticle()
end


function FourthAnniversaryBlessView:onRefreshView()
	self:updateUI()
end


function FourthAnniversaryBlessView:showFireParticle()
	--点击特效,0,1,2,3
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/xuyuan/"
	local fire = rootPath .. "xuyuan_battlepoint_"
	for i=0,3 do
		local firePart = fire..i
		local particle = callItSelfCallFunc(LuaController, "createParticleForLua", firePart)
		if particle then

			self.ui.m_partcleNode:addChild(particle)
		end

	end

end

function FourthAnniversaryBlessView:showBtnParticle( )
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/xuyuan/"
	
	local btnPart = rootPath.."xuyuan_"
	--加载按钮上的例子特效 1,2,3,4
	self.ui.m_partcleNode:removeAllChildren()
	for i=1,4 do
		local part = btnPart..i
		local particle = callItSelfCallFunc(LuaController, "createParticleForLua", part)
		if particle then
			self.ui.m_partcleNode:addChild(particle)
		end
	end
   
end

function FourthAnniversaryBlessView:goToAncestral()
	
end

function FourthAnniversaryBlessView:onBtnClick( )
	-- self:updateUI()
	if lock then
		return
	end	
	local res = self:checkCondition()
	if res then
		SoundController:call("playEffects", "city_complete")
		self.showGoldRain = false
		self.m_parent:stopGoldParticle()
		self:showFireParticle()
		self.ui.m_registerBtn:setEnabled(false)
		FourthAnniversaryBlessData:FourthAnniversaryLoattery()
	else
		--获取碎片
		-- SoundController:call("playEffects", Music_Sfx_click_button)
		-- self:goToAncestral()
	end
	
end

function FourthAnniversaryBlessView:checkCondition()
	local res = true
	local nodeTbl = self.ui.m_centerNode:getChildren()
	for k, v in pairs(nodeTbl or {}) do
		if v.isHave == false then
			res = false
			break
		end
	end
	local times = FourthAnniversaryBlessData.lotteryTimes

	if times >= FourthAnniversaryBlessData.lotteryTimesLimit then --获取限制次数
		self.ui.m_labelTxt:setString(getLang("110216"))
		self.ui.m_LockNode:setVisible(true)
		lock = true
		res = false
	end
	return res
end


-------------------------FourthAnniversaryBlessView end-------------------
function FourthAnniversaryBlessCell:create(goodsId,index)
	local node = FourthAnniversaryBlessCell.new()
	if node:init(goodsId,index) then
		return node
	end
end

function FourthAnniversaryBlessCell:init(goodsId,index)

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	self.touchNode = cc.Node:create()
	self.touchNode:setContentSize(cc.size(130,80))
	self.touchNode:setAnchorPoint(ccp(0.5,0.5))
	
	self.goodsId = goodsId
	local toolInfo = ToolController:call("getToolInfoForLua", goodsId)
	local goodsName = toolInfo:call("getName")
	if toolInfo == nil then
		return false
	end
	local num = toolInfo:call("getCNT")
	if num <= 0 then
		self.isHave = false
	else
		self.isHave = true
	end

	local pic_node = cc.Node:create()
	pic_node:setAnchorPoint(ccp(0.5,0.5))
	
	local picName = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", tostring(goodsId), "icon")..".png"
	-- dump(picName,"hxq picName is")
	local pic = CCLoadSprite:call("createSprite", picName)
	local picSize = pic:getContentSize()			
	CCCommonUtilsForLua:call("setSpriteGray", pic, not self.isHave)

	pic_node:addChild(pic)
	self:addChild(pic_node)
	self:addChild(self.touchNode)
	return true
end

function FourthAnniversaryBlessCell:onClickCell( )
	-- dump(self.goodsId,"hxq onTouchBegan")
	if not lock then
		if not self.isHave then
			local view = Drequire("game.activity.FourthAnniversary.FourthAnniversarySendMsgView"):create(self.goodsId)
			PopupViewController:addPopupView(view)
		else
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("110237"))
		end
	end
end


function FourthAnniversaryBlessCell:onTouchBegan(x, y)
	if isTouchInside(self.touchNode,x,y) then
		self.touch = true
	end
	return true
end
function FourthAnniversaryBlessCell:onTouchEnded(x, y)
	if isTouchInside(self.touchNode,x,y) and self.touch then
		self:onClickCell()
		-- dump(self.goodsId,"hxq cell is")
	end
	self.touch = false
end

return FourthAnniversaryBlessView