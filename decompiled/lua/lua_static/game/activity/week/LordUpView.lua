--[[
	领主提升界面【多页签的周常活动】
	2018.6.4	Awen
]]

local LordUpView = class("LordUpView",
    function()
        return PopupBaseView:create()
    end
)
LordUpView.__index = LordUpView

function LordUpView.create( actId )
	local view = LordUpView.new()
	Drequire("game.activity.week.LordUpView_ui"):create(view, 1)
	if view:initView(actId) == false then
		return nil
	end
  	return view
end

function LordUpView:initView( actId )
	Dprint('LordUpView:initView actId ', actId)
	self.v_actId = actId
	local _obj = ActivityController:call("getInstance"):call("getActObj", actId)

    if not _obj then
    	Dprint('LordUpView:initView | can not get actId =', actId)
    	return false
    end
	-- 标题
	local name = _obj:getProperty("name")
	Dprint('LordUpView:initView name ', name)
	if name then
		self:setTitleName(name)
	end

	-- 广告图
	local spr = nil
	local sf = _obj:getAdFrame()
	if sf ~= nil then
		spr = cc.Sprite:createWithSpriteFrame(sf)
	else
		spr = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
	end
	local nodesize = self.ui.m_picNode:getContentSize()
	local anchorY = CCCommonUtilsForLua:call("getPropById", actId, "anchorY")
	if anchorY == "" then
		anchorY = 0.5
	else
		anchorY = tonumber(anchorY)
		if (1 - anchorY) * spr:getContentSize().height < nodesize.height * 0.5 then
			anchorY = 1 - nodesize.height * 0.5 / spr:getContentSize().height
		elseif anchorY * spr:getContentSize().height < nodesize.height * 0.5 then
			anchorY = nodesize.height * 0.5 / spr:getContentSize().height
		end
	end
	spr:setAnchorPoint(cc.p(0, anchorY))
	spr:setPositionY(nodesize.height * 0.5)

    self.clipNode = CCClipNode:call("create", nodesize.width, nodesize.height)
    local tnode = tolua.cast(self.clipNode, "cc.Node")
    tnode:setAnchorPoint(cc.p(0, 0))
    tnode:addChild(spr)

	self.ui.m_picNode:addChild(tnode)

	-- 页签
	self.v_pageData = ActivityWeekController.getInstance():getCurPage(actId)
	dump(self.v_pageData, "LordUpView:initView v_pageData")
	if self.v_pageData then
		local _tabSize = #self.v_pageData
		self.ui.m_tabNode:setVisible(_tabSize==3 or _tabSize==2)
		self.ui.m_tabListNode:setVisible(_tabSize > 3)

		if _tabSize > 3 then
			Dprint("LordUpView:initView _tabSize", _tabSize)
			local scrollView = cc.ScrollView:create()
		    if scrollView ~= nil then
		        scrollView:setViewSize(self.ui.m_tabListNode:getContentSize())
		        scrollView:setPosition(cc.p(0,0))
		        scrollView:setScale(1.0)
		        scrollView:ignoreAnchorPointForPosition(true)
		        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
		        self.ui.m_tabListNode:addChild(scrollView);

				scrollView:getContainer():removeAllChildren()
			    local _width = 0
			    for i,v in ipairs(self.v_pageData) do
		    		local cell = Drequire("game.activity.week.LordUpTabCell").create(i, v.name, 'LordUpView')
			    	scrollView:addChild(cell)
					cell:setPositionX(_width)
			    	_width = _width + cell:getContentSize().width
			    end

			    scrollView:setContentSize(CCSize(_width, self.ui.m_tabListNode:getContentSize().height))
			    local cW = self.ui.m_tabListNode:getContentSize().width
			    scrollView:setContentOffset(CCPoint(cW - _width, 0))
		    end
		elseif _tabSize==3 then
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab1, getLang(self.v_pageData[1].name))
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab2, getLang(self.v_pageData[2].name))
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab3, getLang(self.v_pageData[3].name))
		elseif _tabSize==2 then
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab1, getLang(self.v_pageData[1].name))
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab2, getLang(self.v_pageData[2].name))
			self.ui.m_tab3:setVisible(false)

			local _size = self.ui.m_tab1:getContentSize()
			local _rowWidth = _size.width * 3
			local _width = _rowWidth / 2
			local _posX = _rowWidth / 4
			self.ui.m_tab1:setPreferredSize(cc.size(_width, _size.height))
			self.ui.m_tab1:setPositionX(-_posX)
			self.ui.m_tab2:setPreferredSize(cc.size(_width, _size.height))
			self.ui.m_tab2:setPositionX(_posX)
		else
			local _offset = self.ui.m_tabListNode:getContentSize().height
			self.ui.m_noTabNode:setPositionY(self.ui.m_noTabNode:getPositionY() + _offset)
			local _size = self.ui.m_tableView:getViewSize()
			self.ui.m_tableView:setContentSize(cc.size(_size.width, _size.height + _offset))
			self.ui.m_tableView:setViewSize(cc.size(_size.width, _size.height + _offset))
		end
	end

	self.ui.m_rankLabel:setString(getLang('108100'))	--108100=排行榜
	
    if self.ui.m_yearNode and (CCLoadSprite:call("loadDynamicResourceByName", "ActivityPage_face")) then
    	local chunjie_1 = CCLoadSprite:createSprite("chunjie_bg_03.png")
    	if chunjie_1 and chunjie_1:getContentSize().width>10 then
    		local winHeight = cc.Director:getInstance():getIFWinSize().height
	    	local yearBgHeight = 0
	    	while yearBgHeight < winHeight do
	    		local yearBgCell = CCLoadSprite:createSprite("chunjie_bg_01.png")
	    		yearBgCell:setAnchorPoint(cc.p(0.5,1))
	    		yearBgCell:setPositionY(-yearBgHeight)
	    		yearBgHeight = yearBgHeight + yearBgCell:getContentSize().height
	    		self.ui.m_yearNode:addChild(yearBgCell)
	    	end

	    	chunjie_1:setAnchorPoint(cc.p(1,1))
	    	chunjie_1:setScale(2.0)
	    	chunjie_1:setFlipX(true)
	    	local chunjie_2 = CCLoadSprite:createSprite("chunjie_bg_03.png")
	    	chunjie_2:setAnchorPoint(cc.p(0,1))
	    	chunjie_2:setScale(2.0)
	    	local chunjie_3 = CCLoadSprite:createSprite("chunjie_bg_04.png")
	    	chunjie_3:setAnchorPoint(cc.p(1,1))
	    	chunjie_3:setScale(2.0)
	    	chunjie_3:setPositionX(320)

	    	local chunjie_4 = CCLoadSprite:createSprite("Recharge_zhuangshi3.png")
	    	chunjie_4:setAnchorPoint(cc.p(0.5,1))
	    	chunjie_4:setScale(4.0)
	    	chunjie_4:setOpacity(180)
	    	chunjie_4:setFlipY(true)
	    	chunjie_4:setColor(cc.c3b(255, 0, 0))

	    	if self.ui.m_tabNode:isVisible() or self.ui.m_tabListNode:isVisible() then
		    	local chunjie_5 = CCLoadSprite:createSprite("technology_11.png")
		    	chunjie_5:setAnchorPoint(cc.p(0.5,1))
		    	chunjie_5:setScaleX(3.0)
		    	chunjie_5:setScaleY(2.0)
		    	self.ui.m_yearNode:addChild(chunjie_5)
		    end

	    	self.ui.m_yearNode:addChild(chunjie_1)
	    	self.ui.m_yearNode:addChild(chunjie_2)
	    	self.ui.m_yearNode:addChild(chunjie_3)
	    	self.ui.m_yearNode:addChild(chunjie_4)
    	end
    end


    self.v_firstTabIndex = 1

	return true
end

-- 刷新奖励和宝箱
function LordUpView:refresh(  )
	if self.v_pageData[self.v_tabIndex] then
		self.ui.m_desLabel:setString(getLang(self.v_pageData[self.v_tabIndex].desc))
		self.ui:setTableViewDataSource('m_tableView', self.v_pageData[self.v_tabIndex].children)
	end
end

function LordUpView:onClickTab1(  )
	-- Dprint('LordUpView:onClickTab1')
	self:changeTab(1)
end

function LordUpView:onClickTab2(  )
	-- Dprint('LordUpView:onClickTab2')
	self:changeTab(2)
end

function LordUpView:onClickTab3(  )
	-- Dprint('LordUpView:onClickTab3')
	self:changeTab(3)
end

function LordUpView:changeTab( index )
	if self.v_tabIndex==index then
		return
	end
	self.v_tabIndex = index

	if self.ui.m_tabNode:isVisible() then
		self.ui.m_tab1:setEnabled(index ~= 1)
		self.ui.m_tab2:setEnabled(index ~= 2)
		self.ui.m_tab3:setEnabled(index ~= 3)
	end

	self:refresh()
end

function LordUpView:changeTabWithData( data )
	local _index = tolua.cast(data,"CCInteger"):getValue()
    Dprint('LordUpView:changeTabWithData', _index)
    self:changeTab(_index)
end

function LordUpView:onRankButtonClick(  )
	local view = Drequire("game.activity.week.LordUpRankView").create(self.v_actId, self.v_tabIndex, self.v_pageData)
	PopupViewController:addPopupInView(view)
end

function LordUpView:onEnter()
	UIComponent:call("showPopupView", 0)
	self = tolua.cast(self, "PopupBaseView")
	self:call("setModelLayerPosition", self.ui.m_topLayer:getPosition())

	if self.v_firstTabIndex>0 then
		self:changeTab(self.v_firstTabIndex)
		CCSafeNotificationCenter:call("postNotification", "LordUpTabCell.refresh", CCInteger:create(self.v_firstTabIndex))
		self.v_firstTabIndex = 0
	end

	registerScriptObserver(self, self.refresh, "LordUpView.refresh")
	registerScriptObserver(self, self.changeTabWithData, "LordUpView.changeTabWithData")
end

function LordUpView:onExit()
	unregisterScriptObserver(self, "LordUpView.refresh")
	unregisterScriptObserver(self, "LordUpView.changeTabWithData")
end

return LordUpView