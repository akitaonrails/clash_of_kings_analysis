--[[
	先祖战场奖励单元格
	2018.6.27	Awen	
]]

local AncestralTrialRewardCell = class("AncestralTrialRewardCell", 
	function ( )
		return cc.TableViewCell:create()
	end
)
AncestralTrialRewardCell.__index = AncestralTrialRewardCell

function AncestralTrialRewardCell.create(  )
    local view = AncestralTrialRewardCell.new()
    Drequire("game.Battlefield.AncestralTrialRewardCell_ui"):create(view, 0)
    return view
end

function AncestralTrialRewardCell:refreshCell( info, idx )
    -- dump(info, 'AncestralTrialRewardCell:refreshCell')
    if info.type=='title' then
        self.ui.m_numNode:setVisible(true)
        self.ui.m_rewardNode:setVisible(false)
        if info.isKill then
            self.ui.m_rankLabel:setString(getLang('3200076',info.rank))         --3200076=击败{0}个玩家城堡
        else
            local ranks = string.split(info.rank, '-')
            if #ranks==1 then
                self.ui.m_rankLabel:setString(getLang('165225',info.rank))         --165225=第{0}名
            else
                self.ui.m_rankLabel:setString(getLang('171083',ranks[1],ranks[2])) --171083={0}-{1}名：
            end
        end
    else
        self.ui.m_numNode:setVisible(false)
        self.ui.m_rewardNode:setVisible(true)

        local itemData = {
            type = 0,
            itemId = info.value.id,
            num = info.value.num
        }
        LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconNode, 60, nil, nil, nil, true)

        self.ui.m_nameLabel:setString(getLang(CCCommonUtilsForLua:call("getPropById", info.value.id, "name")))
        self.ui.m_numLabel:setString('x'..info.value.num)
    end
end


return AncestralTrialRewardCell