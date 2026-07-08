-- @Author:fenghaibin 
-- @Date: 2019-12-23
-- @Description: 连续特惠进度宝箱定制显示类

local superClass = Drequire("game.CommonPopup.CommonProgressView")
local RechargeEveryDayProgressNode = Drequire("game.activity.RechargeEveryDay.RechargeEveryDayProgressNode")
local RechargeEveryDayProgressView = class("RechargeEveryDayProgressView", superClass)

function RechargeEveryDayProgressView:ctor( data, listWidth, interval, maxwidth )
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

function RechargeEveryDayProgressView.create( data, listWidth, interval )
	local ret = RechargeEveryDayProgressView.new(data, listWidth, interval)
	if ret:initSelf() ~= true then
		ret = nil
	end
	return ret
end

function RechargeEveryDayProgressView:refreshPro(  )
	self.m_mountNode:removeAllChildren()
	local mark = 0
	local totalW = 0
	local local_proLen = self.interval or const_proLen
	local markLen = 0
	local tailLen = nil
	for i=1,#self.data do
		local tdata = self.data[i]
		-- dump(tdata,"tdata+++")
		local proLen = tdata.interval or local_proLen
		local node = RechargeEveryDayProgressNode.new(tdata,proLen)
		node:setPositionX(totalW)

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

	totalW = totalW + self.m_mountNode:getPositionX() + 100
	self.scrollView:setContentSize(cc.size(totalW, self.m_listNode:getContentSize().height))
	self.scrollView:setContentOffset(cc.p(-markLen, 0))
end

return RechargeEveryDayProgressView

