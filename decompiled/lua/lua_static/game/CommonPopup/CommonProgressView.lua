
local CommonProgressView = class("CommonProgressView", function (  )
	return cc.Node:create()
end)

--[[
	interval : 均匀长度 默认 100
	如需变长 请在data 中指定 interval 字段
]]

function CommonProgressView:ctor( data, listWidth, interval, maxwidth )
	self.data = data
	self.interval = interval or 100
	maxwidth = maxwidth or 640
	-- 设置滑动条长度
	self.m_listWidth = listWidth or 450
	if self.m_listWidth < 150 then
		self.m_listWidth = 150
	elseif self.m_listWidth > maxwidth then
		self.m_listWidth = maxwidth
	end
end

function CommonProgressView.create( data, listWidth, interval )
	local ret = CommonProgressView.new(data, listWidth, interval)
	if ret:initSelf() ~= true then
		ret = nil
	end
	return ret
end

function CommonProgressView:initSelf(  )
	if nil == self.data then
		return false
	end

	if #self.data == 0 then
		return false
	end

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "CommonProgressView"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
    	MyPrint("CommonProgressView node == nil !!!!!")
        return false
    end
    self:addChild(node)

    -- 调节滑动条长度
    self.m_progressBarLeft:setContentSize(cc.size(self.m_listWidth / 2, self.m_progressBarLeft:getContentSize().height))
    self.m_progressBarRight:setContentSize(cc.size(self.m_listWidth / 2, self.m_progressBarRight:getContentSize().height))
    self.m_listNode:setContentSize(cc.size(self.m_listWidth - 50, self.m_listNode:getContentSize().height))

	-- 基本信息描述滑动
    local scrollView = cc.ScrollView:create()
    local viewSize = self.m_listNode:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setScale(1.0)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    self.m_listNode:addChild(scrollView)
    self.scrollView = scrollView
    local function scrollViewDidScroll( view )
        return self:scrollViewDidScroll(view)
    end
    scrollView:setDelegate()
    scrollView:registerScriptHandler(scrollViewDidScroll, cc.SCROLLVIEW_SCRIPT_SCROLL)

    self.m_mountNode:removeFromParent()
    self.scrollView:addChild(self.m_mountNode)
    self.m_mountNode:setPositionX(5)

    self:refreshPro()
	return true
end

function CommonProgressView:scrollViewDidScroll( view )
    local dx = self.scrollView:getContentOffset().x
    if (dx > 0) then
        self.scrollView:setContentOffset(cc.p(0, 0))
    end
end

function CommonProgressView:getContentOffset()
	return self.scrollView:getContentOffset()
end

function CommonProgressView:setContentOffset(offset)
	self.scrollView:setContentOffset(offset)
end

local const_proLen = 100
function CommonProgressView:refreshPro(  )
	self.m_mountNode:removeAllChildren()
	self.proNodeTbl = {}
	local mark = 0
	local totalW = 0
	local local_proLen = self.interval or const_proLen
	local markLen = 0
	local tailLen = nil
	for i=1,#self.data do
		local tdata = self.data[i]
		-- dump(tdata,"tdata+++")
		local proLen = tdata.interval or local_proLen
		local CommonProgressNode = tdata.CommonProgressNode or Drequire('game.CommonPopup.CommonProgressNode')
		local node = CommonProgressNode.new(tdata,proLen)
		node:setPositionX(totalW)
		table.insert(self.proNodeTbl, #self.proNodeTbl+1, node)
		if i == #self.data - 2 and #self.data > 2 then
			tailLen = totalW
		end
		
		self.m_mountNode:addChild(node)
		if mark == 0 and node:shouldBeShow() then
			if i >= #self.data - 2 and #self.data > 2 then
				mark = #self.data - 2
				markLen = tailLen
			else
				mark = i
				markLen = totalW
			end
			
		end

		totalW = totalW + proLen
	end

	if mark == 0 then
		mark = 1
	end

	-- local totalW = #self.data * proLen
	totalW = totalW + self.m_mountNode:getPositionX() + 100

	self.scrollView:setContentSize(cc.size(totalW, self.m_listNode:getContentSize().height))
	-- self.scrollView:setContentOffset(cc.p(-proLen * (mark - 1), 0))
	self.scrollView:setContentOffset(cc.p(-markLen, 0))
end
---滚动到第一个可领奖的节点
function CommonProgressView:scrollToFirstCanRewardNode()
	local firstIndex = 0 --记录第一个可领奖宝箱的位置

	for i=1,#self.data do

		if self.data[i].state == "2" then
			--可领奖
            firstIndex = i
            break
		end
	end
	local local_proLen = self.interval or const_proLen
	local offset = math.max(-local_proLen * (firstIndex - 1),self.scrollView:getViewSize().width - self.scrollView:getContentSize().width)
    self.scrollView:setContentOffset(cc.p(offset, 0))
end

function CommonProgressView:setBoxSpecialScale(params)
    if not table.isNilOrEmpty(self.proNodeTbl) then
		local len = params.len
		local baseScale = params.baseScale or 0.5
		local specialScale = params.specialScale or 0.5
		for k, v in ipairs(self.proNodeTbl) do
			if k % len == 0 then
				v:setBoxScale(specialScale)
			else
				v:setBoxScale(baseScale)
			end
		end
	end
end

return CommonProgressView

