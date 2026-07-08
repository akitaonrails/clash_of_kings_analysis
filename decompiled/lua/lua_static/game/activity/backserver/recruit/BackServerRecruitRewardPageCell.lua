--[[********************************************************************************************
 ***                                        COK - 回归服                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                    回归招募 普通玩家奖励列表                                     *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local BackServerRecruitRewardPageCell = class("BackServerRecruitRewardPageCell",
function()
    return cc.Layer:create()
end
)

 --[[********************************************************************************************
 * create -- 创建                                                                               *
 *                                                                                             *
 *=============================================================================================]]
 function BackServerRecruitRewardPageCell:create(idx)
	local cell = BackServerRecruitRewardPageCell.new()
    cell.ctl = require("game.activity.backserver.recruit.BackServerRecruitController").getInstance()
	Drequire("game.activity.backserver.recruit.BackServerRecruitRewardPageCell_ui"):create(cell)
	return cell
end

 --[[********************************************************************************************
 * refreshCell -- 刷新数据                                                                       *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitRewardPageCell:refreshCell(info, idx)
	self.data = info
	self.ui.m_numLabel:setString( info.curNum .. "/" .. info.totalNum )
	self.ui.m_getRewardBtn:setEnabled( info.geted == "0" and info.canget == "1")
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_getRewardBtn, getLang("164234"))

	if self.richText ~= nil and (not tolua.isnull(self.richText) ) then 
		self.richText:removeFromParent()
	end
	self.richText = IFHyperlinkText:call("create", "<s 18><c b8ac84ff>"..info.title, cc.size(400,40), false)
	self.richText:setAnchorPoint(ccp(0, 1))
	self.richText:setPosition(ccp(10,120))
	self:addChild( self.richText )

	if not info.rewardid or info.rewardid == "" then return end
	local reward = GlobalData:call("getCachedRewardData", tostring(info.rewardid))
    if reward == nil then
        GlobalData:call("requestRewardData", info.rewardid)
	else
        local rewardData = arrayToLuaTable(reward)
		if not table.isNilOrEmpty(rewardData) then
            self.ui:setTableViewDataSource("m_rewardList",rewardData)
        end
    end
end

function BackServerRecruitRewardPageCell:onGetRewardClick()
	local rewardids = {}
	table.insert(rewardids, self.data.id)
    self.ctl:getReward(rewardids, self.data.star, self.data.slotId, false, function()
		self.ui.m_getRewardBtn:setEnabled(false)
	end)
end

return BackServerRecruitRewardPageCell