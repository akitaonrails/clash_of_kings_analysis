-- @Author: tangwen
-- @Date:   2019-06-06 16:52:56
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-14 13:08:10

local BasinRateView = class("BasinRateView", PopupBaseView)

function BasinRateView:ctor(data)
    Drequire("game.activity.GoldBasin.BasinRateView_ui"):create(self, 0)
    self:initView(data)
end
   
function BasinRateView:onEnter()

end

function BasinRateView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function BasinRateView:onExit()
  
end

function BasinRateView:prepareData( data )
	local res = {}
	if not table.isNilOrEmpty(data.goodsArray) then
		local total = 0
		for i,v in ipairs(data.goodsArray) do
			total = total + tonumber(v.power)
		end

		for i,v in ipairs(data.goodsArray) do
			local i_name = utils.getItemNameByItemId(v.goodsId)
			if i_name then
				table.insert(res,{i_name,string.format("%.4f%%",tonumber(v.power) / total * 100),v.goodsNum})
			end
		end
	end
	return res
end

function BasinRateView:prepareDataNumber( data )
	return require("game.activity.GoldBasin.GoldBasinController").getInstance():getNumberRate()
	-- return {
	-- 	{'555','1','1.002%'},
	-- 	{'666','1','2.002%'},
	-- 	{'888','1','3.002%'},
	-- }
end

function BasinRateView:initView(data)
	data = data or require("game.activity.GoldBasin.GoldBasinController").getInstance():getCurrentData()

	self.ui.m_titleLabel:setString(getLang("101553"))
	local rate_data = self:prepareData(data)
	local number_data = self:prepareDataNumber(data)

	self.ui:setTableViewDataSource("m_contentTable", rate_data)
	self.ui:setTableViewDataSource("m_contentTable1", number_data)
	self:registerTouchFuncs()

	self.m_contents = {self.ui.m_tableNode,self.ui.m_tableNode1}

	self:setSwitch()
    return true
end

function BasinRateView:onTouchBegan( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		return true
	end
	return false
end

function BasinRateView:onTouchMoved(x, y)

end

function BasinRateView:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		self:closeSelf()
	end
end

function BasinRateView:getSwitchNames(  )
	return {getLang("176311"),getLang("176892")}
end

function BasinRateView:setSwitch(  )
	local touchGroup = self.m_touchGroup
	if not touchGroup then
		local names = self:getSwitchNames()
		local sw = self.ui.nodeccb:getContentSize().width - 140
		local bw = sw / (#names)

		touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names,size_cfg={sw,56,bw}},handler(self,self.toggleIdx))
		self.ui.m_switchroot:addChild(touchGroup)
		self.m_touchGroup = touchGroup
	end
end

function BasinRateView:toggleIdx( idx )
	self.m_curIdx = idx
	for i,v in ipairs(self.m_contents) do
		v:setVisible(i == idx)
	end
end

return BasinRateView