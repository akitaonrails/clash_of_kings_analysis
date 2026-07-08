-- @Author: haoyanwei
-- @Date:   2020-02-28 10:49:54
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-03-11 11:21:53
--阵法分解奖励
local FTRewardView = class('FTRewardView', function() return PopupBaseView:create() end)

function FTRewardView:create( goods )
	CCLoadSprite:doResourceByCommonIndex(11, true)
    CCLoadSprite:doResourceByCommonIndex(7, true)
	local view = FTRewardView.new()
	Drequire("game.formationTrain.common.FTRewardView_ui"):create(view, 0)
	if view:initView(goods) then
		return view
	end
end

function FTRewardView:initView( goods )
	--[[
		{
	        "type"  = "7"
	        "value" = {
	            "count"      = "654"
	            "itemId"     = "214969"
	            "rewardAdd"  = "1"
	            "useDate"    = "0"
	            "uuid"       = "fc6e196e58864309becebb37c7407701"
	            "vanishTime" = "0"
	        }
	    }
	    或
	    {
			道具id = 道具数量
	    }
	]]
	if table.isNilOrEmpty(goods) then
		return false
	end
	registerTouchHandler(self)
	
	self.m_goods = self:convertGoods(goods)
	-- dump(self.m_goods, 'goods--')
	self.ui.m_msg2Label:setString(getLang("119055", self:getTotalNum()));

	self.ui:setTableViewDataSource('m_tbGoods', self.m_goods)
	return true
end

function FTRewardView:convertGoods( goods )
	-- 把goods转换为统一的格式
	local _goods = {}
	for k,v in pairs(goods) do
		if type(v) == 'table' then
			return goods
		else
			table.insert(_goods, {type = 0, value = {rewardAdd = v, itemId = k}})
		end
	end
	return _goods
end

function FTRewardView:getTotalNum(  )
	-- 获取奖励数量
	local num = 0
	for k,v in ipairs(self.m_goods) do
		local itemNum = tonumber(v.value.rewardAdd)
		num = num + itemNum
	end
	return num
end

-- 点击关闭
function FTRewardView:onClickBtnClose()
    PopupViewController:call("removePopupView", self)
end

function FTRewardView:onTouchBegan(x, y)
    if touchInside(self.ui.m_touchNode, x, y) then
        return false
    end
    return true
end

function FTRewardView:onTouchMoved(x, y)
end

function FTRewardView:onTouchEnded(x, y)
    self:onClickBtnClose()
end

return FTRewardView