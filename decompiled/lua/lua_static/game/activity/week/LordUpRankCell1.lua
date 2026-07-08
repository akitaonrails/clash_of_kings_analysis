--[[
	领主提升活动排名单元格
	2018.6.5	Awen
]]

local LordUpRankCell1 = class("LordUpRankCell1", 
    function ( )
        return cc.TableViewCell:create()
    end
)
LordUpRankCell1.__index = LordUpRankCell1

function LordUpRankCell1.create(  )
    local view = LordUpRankCell1.new()
    Drequire("game.activity.week.LordUpRankCell1_ui"):create(view, 1)
    return view
end

function LordUpRankCell1:refreshCell( info, idx )
    -- dump(info, 'LordUpRankCell1:refreshCell info')
    
    self.ui.m_text2:setString('('..info.allianceShortName..')'..info.name)
    self.ui.m_text3:setString(info.value)
    idx = idx + 1
    self.ui.m_numspr1:setVisible( idx==1 )
    self.ui.m_numspr2:setVisible( idx==2 )
    self.ui.m_numspr3:setVisible( idx==3 )
    if idx>3 then
    	self.ui.m_numText:setString(idx)
    else
    	self.ui.m_numText:setString('')
    end
end


return LordUpRankCell1