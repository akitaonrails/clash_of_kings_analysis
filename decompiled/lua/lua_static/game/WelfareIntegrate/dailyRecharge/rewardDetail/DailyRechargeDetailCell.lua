local DailyRechargeDetailCell = class("DailyRechargeDetailCell",
    function()
        return cc.Layer:create()
    end
)

DailyRechargeDetailCell.__index = DailyRechargeDetailCell
function DailyRechargeDetailCell:create(idx)
    local ret = DailyRechargeDetailCell.new()
    Drequire("game.WelfareIntegrate.dailyRecharge.rewardDetail.DailyRechargeDetailCell_ui"):create(ret)
    return ret
end

local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
function DailyRechargeDetailCell:refreshCell(info , idx)
    -- dump(info,"DailyRechargeDetailCell:refreshCell+++")
    self.celldata = {}
    if info then --200333;15
    	self.iconWidth = self.ui.m_iconTouchBg:getContentSize().width * self.ui.m_iconTouchBg:getScale()
    	local pair = string.split(info, ';')
    	if pair then 
    		self.celldata["itemId"] = tostring(pair[1])
    		self.celldata["num"] = tostring(pair[2])
    		self.celldata["type"] = pair[3] and tonumber(pair[3]) or 0
    		LibaoCommonFunc.createItemInfoShow(self.celldata, self.ui.m_iconNode, self.iconWidth - 10, self.ui.m_nameLabel, self.ui.m_numLabel, nil, true)
    	end
    end
end

return DailyRechargeDetailCell