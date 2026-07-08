--[[
    荣耀殿堂历届回顾
    EventCenterHistoryView
]]

local cell_dw = 128 * 0.8
local cell_dh = 149

local EventCenterHistoryView = class("EventCenterHistoryView", PopupBaseView)

function EventCenterHistoryView:create(type, title)
	local view = EventCenterHistoryView.new()
	Drequire("game.EventCenter.EventCenterHistoryView_ui"):create(view)
	if view:initView(type, title) then
		return view
    end
end

function EventCenterHistoryView:initView(type, title)
    self.m_type = type
    self.m_title = title

    self.scrollView = cc.ScrollView:create()
	self.scrollView:setViewSize(self.ui.m_listNode:getContentSize())
	self.ui.m_listNode:addChild(self.scrollView)
	self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.scrollView:setContentSize(self.ui.m_listNode:getContentSize())
	self.scrollView:setDelegate()
	self.scrollView:setPosition(cc.p(0, 0))
	self.scrollView:setAnchorPoint(cc.p(0, 0))
	self.m_cellNode = cc.Node:create()
	self.m_cellNode:setPositionX(320)
	self.m_lineNode = cc.Node:create()
	self.m_lineNode:setPositionX(320)
	self.scrollView:addChild(self.m_lineNode)
	self.scrollView:addChild(self.m_cellNode)

    self:initConfig()
	self:refreshCells()
	self:refreshLines()
    return true
end

function EventCenterHistoryView:initConfig()
    local glory_review = CCCommonUtilsForLua:getGroupByKey("glory_review")
    -- review_icon review_name position relation type
    self.m_glorySeason = {}
    self.m_glorySeasonMap = {}

    for key, value in pairs(glory_review) do
        if self.m_type == value.type then
            local pos = string.split(value.position, ";")
            value.position = {
                x = atoi(pos[1]),
                y = atoi(pos[2]),
            }
            value.type = atoi(value.type)
            value.id = atoi(value.id)
            value.season = atoi(value.review_name)
            value.title = self.m_title
            table.insert(self.m_glorySeason, value)
            self.m_glorySeasonMap[tostring(value.id)] = value
        end
    end

    table.sort(self.m_glorySeason, function (a, b)
        return a.season > b.season
    end)
end

function EventCenterHistoryView:refreshCells()
	self.m_cellNode:removeAllChildren()

	local EventCenterHistoryCell = Drequire("game.EventCenter.EventCenterHistoryCell")
	local totalh = 0
	for index, value in ipairs(self.m_glorySeason) do
		if value ~= nil then
			local cell = EventCenterHistoryCell:create(value)
			if nil ~= cell then
				-- cell:setTouchBoundNode(self.ui.m_listNode)
				local line = value.position.x
				local row = value.position.y
				local posx = -200 + (row - 1) * cell_dw
				local posy = -(line - 1) * cell_dh
				cell:setPosition(cc.p(posx, posy))
				if math.abs(posy) > math.abs(totalh) then
					totalh = math.abs(posy)
				end
				self.m_cellNode:addChild(cell)
			end
		end
	end

	-- 加上上下两半圆
	totalh = totalh + 200

	local listW = self.ui.m_listNode:getContentSize().width
	local listH = self.ui.m_listNode:getContentSize().height

	if totalh > listH then
		self.scrollView:setContentSize(cc.size(listW, totalh))
		self.m_cellNode:setPositionY(totalh - 75)
	else
		self.scrollView:setContentSize(cc.size(listW, listH))
		self.m_cellNode:setPositionY(listH - 75)
	end
	local scrollH = self.scrollView:getContentSize().height
	self.scrollView:setContentOffset(cc.p(0, listH - scrollH))
end

function EventCenterHistoryView:refreshLines()
	self.m_lineNode:removeAllChildren()

    for index, value in ipairs(self.m_glorySeason) do
		if value then
			local relatedData = self.m_glorySeasonMap[value.relation]
			if relatedData then
                self:drawLine(value.position.x, value.position.y, relatedData.position.x, relatedData.position.y)
			end
		end
	end
	
	self.m_lineNode:setPositionX(self.m_cellNode:getPositionX())
	self.m_lineNode:setPositionY(self.m_cellNode:getPositionY())
end

function EventCenterHistoryView:drawLine( sl, sr, el, er)
	local spx = -200 + (sr - 1) * cell_dw
	local spy = -(sl - 1) * cell_dh
	local epx = -200 + (er - 1) * cell_dw
	local epy = -(el - 1) * cell_dh
    local picName = "hightech_line_act.png"

	local length = cc.pGetDistance(cc.p(spx, spy), cc.p(epx, epy))
	local spr = CCLoadSprite:call("createScale9Sprite", picName)
	spr:setAnchorPoint(cc.p(0.5, 0))
	local size = spr:getContentSize()
	spr:setPreferredSize(cc.size(size.width, length))
	spr:setContentSize(cc.size(size.width, length))
	spr:setPosition(cc.p(spx, spy))
	spr:setRotation(90 + (-math.atan2(epy - spy, epx - spx) / math.pi * 180))
	self.m_lineNode:addChild(spr)
end

function EventCenterHistoryView:onEnter()
    self:setTitleName(getLang("9201387", self.m_title)) --  9201387={0}历届回顾
end

function EventCenterHistoryView:onExit()
    
end

return EventCenterHistoryView