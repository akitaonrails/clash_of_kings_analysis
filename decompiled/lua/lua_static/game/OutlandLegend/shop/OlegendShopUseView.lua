
local OlegendShopUseView = class("OlegendShopUseView", PopupBaseView)
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()
local OLegendBattleEffectCell = require("game.OutlandLegend.battle.OLegendBattleEffectCell")

function OlegendShopUseView:create(data)
    local view = OlegendShopUseView.new()
	local config = OLegendItemController:getInstance():getItemModle():getExchangeGroupById(data.groupId)
	local name = "OLegendShopUsePopup_ui"
	if config and config.type ~= "2" then
		name = "OLegendShopUsePopup2_ui"
	end
    Drequire("game.OutlandLegend.shop."..name):create(view, 1)
    if view:initView(data) then return view end
end

function OlegendShopUseView:ctor()
  
end

function OlegendShopUseView:initView(data)
    self.m_data = data
	self.curBuyNum = 1
	self.maxBuyNum = 0
	
    self.ui.m_titleName:setString(getLang("52903009"))
    self:registerTouchFuncs()
  
	self.model = OLegendItemController:getInstance():getItemModle()
	local exchange_group = self.model:getExchangeGroupById(data.groupId)
	local name = exchange_group.shop_name
	self.ui.m_nameLab:setString(getLang(name))

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, getLang("52660815"))
	if data then
		local tool = self.model:getItemById(data.target)
		local count = 0
		if tool then
			count = atoi(tool.info.count)
		end
		-- 物品框
		local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
		self.ui.m_iconSpNode:addChild(itemkuang)
		CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, 105, true)
		-- 物品node
		local iconNode = cc.Node:create()
		self.ui.m_iconSpNode:addChild(iconNode)
		local itemData = {itemId = data.target, type = 47}
		LibaoCommonFunc.createItemInfoShow(itemData, iconNode, 90)

		local config = self.model:getItemConfig(data.target)
		self.ui.m_toolNameLab:setString(getLang(config.name))
		self.ui.m_toolDesLab:setString(getLang(config.desc))
		local typename = OLegendItemController:getInstance():getItemTypeName(config.type)
		self.ui.m_lblType:setString(getLang(typename))
		self.ui.m_lblOwn:setString(getLang("52903010",count))
		-- self.ui.m_pLabelTTF22:setString(getLang("52903011"))
		
		self:addAttribute(exchange_group.type == "2")
		self:refreshScrollView(data)
		self:initSolider()
	end

    return true
end

function OlegendShopUseView:addAttribute(isEquip)
    self.ui.m_attributeNode:setVisible(isEquip) 
    if not isEquip then
        return
    end
    local tbl = OLegendItemController:getInstance():getEffectList(self.m_data.target)
	if #tbl < 1 then
		return
	end
    local size = self.ui.m_attributeNode:getContentSize()
	local count = #tbl
	local offset = 640/(count+1)
	local startPosX = 640*0.5-offset
	for idx = 1,count do
		local effectNode = OLegendBattleEffectCell:create(tbl[idx])
		local x = -startPosX+offset*(idx-1)+210
		effectNode:setPositionX(x)
		self.ui.m_attributeNode:addChild(effectNode)
	end
end

function OlegendShopUseView:refreshScrollView(data)
	self.ui.m_listNode:removeAllChildren()
	local toolArr = string.split(data.consume,"|")
	local offset = 120
    local curX = 0
	local width = #toolArr * offset 
	local itemCountArr = {}
    for key, v in pairs(toolArr) do
		local arr = string.split(v,";")
		local item = self.model:getItemById(arr[1])
		local count = item and tonumber(item.info.count) or 0
		if #arr >= 2 then
			self:createTool(arr[1],arr[2]*self.curBuyNum,curX + 45)
        	curX = curX + offset
			local data = {
				itemId = arr[1],
				count = tonumber(count),
				consume = tonumber(arr[2])
			}
			table.insert(itemCountArr,data)
		end
    end
	
	table.sort(itemCountArr,function(a,b)
		return a.count < b.count
	end)
	
	if #itemCountArr > 0 then
		self.maxBuyNum = math.floor(itemCountArr[1].count/itemCountArr[1].consume)
	end
	if data.quota and tonumber(data.quota) > 0 then
		self.maxBuyNum = math.min(tonumber(data.quota),self.maxBuyNum)
	end
	local cfg = self.model:getExchangeById(data.configId)
	if cfg and atoi(cfg.times)>0 then
		self.maxBuyNum = math.min(atoi(cfg.times),self.maxBuyNum) 
	end
end

function OlegendShopUseView:createTool(itemId,count,x)
	local config = self.model:getItemConfig(itemId)

	local scale = 0.3
	local bg = CCLoadSprite:createSprite(config.icon..".png")
	bg:setScale(scale)
	bg:setPosition(ccp(x, 15))
	CCCommonUtilsForLua:call("setSpriteMaxSize", bg, 35, true)
	self.ui.m_listNode:addChild(bg)
	
	local lbl = cc.Label:create()
    lbl:setString('x '..count)
    lbl:setColor(cc.c3b(255,255,255))
    lbl:setSystemFontSize(18)
    lbl:setAnchorPoint(cc.p(0,0.5))
    lbl:setPosition(cc.p(x+bg:getContentSize().width/2*scale+10,15))
    self.ui.m_listNode:addChild(lbl)
end

function OlegendShopUseView:initSolider()
	local sliderMin = 1
	local sliderMax = math.max(sliderMin, self.maxBuyNum)
	local lastText = tostring(sliderMin)
	self.sliderMin = sliderMin
	self.sliderMax = sliderMax
    --文本框
	local img = CCLoadSprite:call("createScale9Sprite", "Common666_BG_xinxi.png")
	img:setAnchorPoint(0.5, 0.5)
	self.m_editBox = cc.EditBox:create(self.ui.m_editNode:getContentSize(), img)  --输入框尺寸，背景图片
	self.m_editBox:setPosition(self.ui.m_editNode:getContentSize().width / 2,self.ui.m_editNode:getContentSize().height / 2)
	self.m_editBox:setAnchorPoint(cc.p(0.5,0.5))
	self.m_editBox:setFontSize(22)
	self.m_editBox:setFontColor(cc.c3b(255,255,255))
	self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
	self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
	-- self.m_editBox:setText("0")
	self.m_editBox:setPlaceHolder(tostring(sliderMin))
	self.m_editBox:setText(tostring(sliderMin))
	
	local function editCB (strEventName,pSender)
		if pSender == "began" then
			self.m_editBox:selectedAll()
		elseif pSender == "changed" then
			local text = self.m_editBox:getText()
			if text:len() == 0 then
				lastText = tostring(sliderMin)
			else
				if tonumber(text) == nil then
					self.m_editBox:setText(lastText)
				else
					lastText = self.m_editBox:getText()
				end
			end
		elseif pSender == "ended" or pSender == "return" then
			local tempNum = tonumber(self.m_editBox:getText())
			if tempNum then
				lastText = tostring(math.min(math.max(tempNum, sliderMin), sliderMax))
			else
				lastText = tostring(sliderMin)
			end
			self.m_editBox:setText(lastText)
			self.m_controlSlider:setValue(tonumber(lastText))
		end
	end
	self.m_editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
	self.ui.m_editNode:addChild(self.m_editBox)

    --滑动条
	local thunmImg = CCLoadSprite:createSprite("huadongtiao.png")
	local progImg = CCLoadSprite:createSprite( "Common666_1tili.png") 
	local m_sliderBg = CCLoadSprite:call("createScale9Sprite", "prestige_jindutiao_bg2.png")
	local size = self.ui.m_barNode:getContentSize()
    m_sliderBg:setContentSize(self.ui.m_barNode:getContentSize())
    m_sliderBg:setVisible(false)
    progImg:setScaleY((self.ui.m_barNode:getContentSize().height - 6) / progImg:getContentSize().height)
	self.m_controlSlider = CCSliderBar:call("createSlider",m_sliderBg,progImg,thunmImg) 
	self.m_controlSlider:call("setProgressScaleX", self.ui.m_barNode:getContentSize().width / progImg:getContentSize().width)
	self.m_controlSlider:setAnchorPoint(CCPoint(0.5,0.5))
	self.m_controlSlider:setPosition(CCPoint(self.ui.m_barNode:getContentSize().width / 2,self.ui.m_barNode:getContentSize().height / 2))
	self.m_controlSlider:setEnabled( true )
	self.m_controlSlider:setMinimumValue(sliderMin)
	self.m_controlSlider:setMaximumValue(sliderMax)
	--注册
  	local function valueChanged(pSender)
		self:sliderCallBack(pSender)
	end
	self.m_controlSlider:addHandleOfControlEvent(valueChanged, 256) 
	self.ui.m_barNode:addChild(self.m_controlSlider)

	self:updatePurchaseState()
end

function OlegendShopUseView:updatePurchaseState()
	local sliderValue = math.floor(self.m_controlSlider:getValue())
	if sliderValue > self.maxBuyNum then
		self.m_editBox:setFontColor(cc.c3b(255,0,0))
		self.ui.m_useBtn:setEnabled(false)
	else
		self.m_editBox:setFontColor(cc.c3b(255,255,255))
		self.ui.m_useBtn:setEnabled(true)
	end
end

function OlegendShopUseView:onReduceClick()
    if self.curBuyNum > 1 then 
        self.m_controlSlider:setValue(self.curBuyNum - 1)
    end
end

function OlegendShopUseView:onAddClick()
    if self.curBuyNum < self.maxBuyNum then 
        self.m_controlSlider:setValue(self.curBuyNum + 1)
    end
end

function OlegendShopUseView:sliderCallBack( pSender )
	if nil == pSender then
		return
	end           
	local changedInt = math.ceil(pSender:getValue())
	self.m_editBox:setText(tostring(changedInt))
	self.curBuyNum = changedInt
	self:refreshScrollView(self.m_data)
end

function OlegendShopUseView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchNode, x, y) then
        self.touchType = 1
    end
    return true
end

function OlegendShopUseView:onTouchMoved(x, y)
end

function OlegendShopUseView:onTouchEnded(x, y)
    if touchInside(self.ui.m_touchNode, x, y)==false then
        self:closeSelf()
    end
end

function OlegendShopUseView:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function OlegendShopUseView:onUseClick()
	gNotifierCenter:trigger("outlandLegend_ShopBuyItem", {data=self.m_data,buyNum=self.curBuyNum})
	self:closeSelf()
end

function OlegendShopUseView:onConfirmClick()
    self:closeSelf()
end

function OlegendShopUseView:onCloseButtonClick()
    self:closeSelf()
end

return OlegendShopUseView