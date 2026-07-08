--[[
	领主提升排行榜奖励单元格
    2018.6.4    Awen
]]

local LordUpRankCell2 = class("LordUpRankCell2", 
	function ( )
		return cc.TableViewCell:create()
	end
)
LordUpRankCell2.__index = LordUpRankCell2

function LordUpRankCell2.create(  )
    local view = LordUpRankCell2.new()
    Drequire("game.activity.week.LordUpRankCell2_ui"):create(view, 1)
    return view
end

function LordUpRankCell2:refreshCell( info, idx )
    -- dump(info, 'LordUpRankCell2:refreshCell')
    if info.type=='title' then
        self.ui.m_titleNode:setVisible(true)
        self.ui.m_itemNode:setVisible(false)

        local ranks = string.split(info.rank, '-')
        if #ranks==1 then
            self.ui.m_titleLabel:setString(getLang('171082',info.rank))         --171082=第{0}名：
        else
            self.ui.m_titleLabel:setString(getLang('171083',ranks[1],ranks[2])) --171083={0}-{1}名：
        end
        self.ui.m_stateLabel:setString(getLang('140041')) --140041=排名奖励
    else
        self.ui.m_titleNode:setVisible(false)
        self.ui.m_itemNode:setVisible(true)

        CCCommonUtilsForLua:call("createGoodsIcon", tonumber(info.value.id), self.ui.m_iconNode, CCSizeMake(45, 45))
        self.ui.m_nameLabel:setString(getLang(CCCommonUtilsForLua:call("getPropById", info.value.id, "name")))
        -- self.ui.m_numLabel:setFntFile("pve_fnt_title.fnt");
        if self._numLabel==nil then
            self._numLabel = cc.LabelBMFont:create('', "pve_fnt_title.fnt")
            self._numLabel:setAnchorPoint(cc.p(1, 0.5))
            self.ui.m_nodeNum:addChild(self._numLabel)
        end
        self._numLabel:setString('X'..info.value.num)
    end
end


return LordUpRankCell2