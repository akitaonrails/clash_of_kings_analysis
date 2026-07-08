-- @Author: yanwei
-- @Date: 2021-04-02 11:56:41
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-04-02 12:01:13
-- 信物全部分解
local HeroBadgeBreakAll = class('HeroBadgeBreakAll', function() return PopupBaseView:create() end)

function HeroBadgeBreakAll:create(dataList)
	local view = HeroBadgeBreakAll.new()
	Drequire("game.hero.badge.HeroBadgeBreakAll_ui"):create(view, 0)

	view:initView(dataList)
  	return view
end

function HeroBadgeBreakAll:initView(dataList)
	registerTouchHandler(self)
	self.dataList = dataList
	self.control = HeroBadgeController:getInstance()
	self.badgeModel = self.control:getBadgeModel()
	self.numlist = self.badgeModel:getQualityNums(self.dataList)
	self.selects = {}--选中的条目 
	self.defaultBreakColor = 2 --默认选择分解的颜色
	self:createCells()
end

function HeroBadgeBreakAll:createCells(  )
	-- 创建cell
	local FTBreakAllCell = Drequire('game.hero.badge.HeroBadgeBreakAllCell')
	local h = 0
	for k,v in ipairs4ScatteredT(self.numlist) do
		local state = false
		if k<=self.defaultBreakColor then
			state = true
			self.selects[k] = true
		end
		local cell = FTBreakAllCell:create(state, k, #v, function ( quality,state )
			self:onClickCell(quality, state)
		end)
		self.ui.m_nodeList:addChild(cell)
		cell:setPositionY(h)
		h = h-cell:getContentSize().height -10
	end
end

function HeroBadgeBreakAll:onClickCell(quality, state)
	-- 选择cell
	self.selects[quality] = state
end

function HeroBadgeBreakAll:onClickBreak( ... )
	-- 分解
	local tabList = {}
	for k,v in pairs(self.numlist) do
		if self.selects[k] then
			for i,obj in ipairs(v) do
				if not self.badgeModel:isIncludeState(obj, {'put', 'lock'}) then
					table.insert(tabList, obj.uuid)
				end
			end
		end
	end
	if #tabList>0 then
		YesNoDialog:show(getLang('9711882'), function ( ... )
			local cmdManager = self.control:getCmdManager()
			cmdManager:reqBreak(tabList)

			self:onClickClose()
		end)
	end
end

function HeroBadgeBreakAll:onClickClose( ... )
	-- 关闭
	PopupViewController:call("removePopupView", self)
end

function HeroBadgeBreakAll:onTouchBegan(x, y)
    if not touchInside(self.ui.m_sprBg, x, y) then
        return true
    end

    return false
end

function HeroBadgeBreakAll:onTouchMoved(x, y)

end

function HeroBadgeBreakAll:onTouchEnded(x, y)
    if not touchInside(self.ui.m_sprBg, x, y) then
        self:call("closeSelf")
    end
end

function HeroBadgeBreakAll:onEnter(  )
	-- body
end

function HeroBadgeBreakAll:onExit(  )
	-- body
end

return HeroBadgeBreakAll