
-- 英雄卡池界面
local HeroRecruitCardPoolView = class("HeroRecruitCardPoolView",
	function()
		return PopupBaseView:create()
	end
)

function HeroRecruitCardPoolView:create(params)
	local view = HeroRecruitCardPoolView.new()
	Drequire("game.hero.recruit.HeroRecruitCardPoolView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function HeroRecruitCardPoolView:initView(params)
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		-- print("touchHandle", eventType, x, y)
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

	self.params = clone(params)
	self.selectId = self.params.wishHeroId
	self.ctrl = require("game.hero.recruit.HeroRecruitController").getInstance()
	self:addRuleContent()
	self:updateView()
	
	return true
end

function HeroRecruitCardPoolView:updateView(tbl)
	if not table.isNilOrEmpty(tbl) then
		self.params.wishHeroId = tbl.wishHeroId
		if tbl.isUpdateData then
			self.selectId = self.params.wishHeroId
		end
	end
	self:addPoolHero()
	self:addSelectHero()
end

function HeroRecruitCardPoolView:addSelectHero()
	local itemList = {}
	if self.params.wishHeroId ~= "-1" 
	and not string.isNilOrEmpty(self.params.wishHeroId) then
		table.insert(itemList, {
			type = getRewardType(self.params.wishHeroId),
			value = { id = self.params.wishHeroId },
			showFrame = true,
		})
	else
		if string.isNilOrEmpty(self.params.data.keyItem) == false then
			for i,v in ipairs(string.split(self.params.data.keyItem, ";") or {}) do
				table.insert(itemList, {
					type = getRewardType(v),
					value = { id = v }
				})
			end
		end
	end
	self.ui.m_nodeSelect:removeAllChildren()
	self.ui.m_layerPool2:setVisible(false)
	if #itemList > 6 then
		self.ui.m_layerPool2:setVisible(true)
		self.ui:setTableViewDataSource("m_tableView2", itemList)
	else
		local oX = 270 - 80 * #itemList/2
		for k, v in ipairs(itemList) do
			local cell = Drequire("game.hero.recruit.HeroRecruitItemCell"):create()
			cell:refreshCell(v, k)
			cell:setPositionX(oX+80*(k-1))
			self.ui.m_nodeSelect:addChild(cell)
		end
	end
	
end

function HeroRecruitCardPoolView:addPoolHero()
	if string.isNilOrEmpty(self.params.wishPool) == false then
		local itemList = {}
		for i,v in ipairs(string.split(self.params.wishPool, "|") or {}) do
			local strTbl = string.split(v, ";")
			local heroId = HeroManager:getHeroIdByXMLPieceId(strTbl[1])
			table.insert(itemList, {
				type = getRewardType(strTbl[1]),
				value = { id = strTbl[1] },
				canSelect = true,
				isSelected = strTbl[1] == self.params.wishHeroId,
				subtype = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "general_base", heroId, "subtype")),
				color = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "general_base", heroId, "color")),
				display_order = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "general_base", heroId, "display_order"))
			})
		end
		-- self.ui.m_tableView:setTouchEnabled(#itemList > 10)
		table.sort(itemList, function (a, b) 
			if a.subtype == b.subtype then
				if a.color == b.color then

					return a.display_order > b.display_order
				else
					return a.color > b.color
				end
			else
				return a.subtype > b.subtype

			end
		
		end)
		local offset = self.ui.m_tableView:getContentOffset()
		self.ui:setTableViewDataSource("m_tableView", itemList)
        if not self.m_hadInit then
            self.m_hadInit = true
        else
            self.ui.m_tableView:setContentOffset(offset)
        end  
	end
end

function HeroRecruitCardPoolView:addRuleContent()
	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_layerRule:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_layerRule:addChild(scrollView)

    local ruleContent = cc.Label:createWithSystemFont(getLang("683881"), "Helvetica", 20, cc.size(viewSize.width,0))
    ruleContent:setColor(cc.c3b(147, 147, 147))
    scrollView:addChild(ruleContent)
    scrollView:setContentSize(ruleContent:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - ruleContent:getContentSize().height))
end

function HeroRecruitCardPoolView:onEnter( )
	gNotifierCenter:listen("HeroRecruitSetWishPool:refreshView", self.updateView, self)
end

function HeroRecruitCardPoolView:onExit( )
	gNotifierCenter:ignoreScope(self)
end

function HeroRecruitCardPoolView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function HeroRecruitCardPoolView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function HeroRecruitCardPoolView:onCloseButtonClick()
	self:call("closeSelf")
end

function HeroRecruitCardPoolView:onClickBtnConfirm()
	if self.selectId == self.params.wishHeroId then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("683886"))
	else
		local params = {
			drawId = self.params.drawId,
			wishHeroId = self.params.wishHeroId,
		}
		self.ctrl:reqSetWishPool(params)
		self:call("closeSelf")
	end
end

function HeroRecruitCardPoolView:onClickBtnReset()
	if self.selectId == "-1" then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("683886"))
	else
		local params = {
			drawId = self.params.drawId,
			wishHeroId = "-1",
		}
		self.ctrl:reqSetWishPool(params)
		self:call("closeSelf")
	end
end

return HeroRecruitCardPoolView