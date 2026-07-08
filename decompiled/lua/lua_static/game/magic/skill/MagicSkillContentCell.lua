local MagicSkillContentCell = class("MagicSkillContentCell", function()
    return cc.Layer:create()
end)

MagicSkillContentCell.__index = MagicSkillContentCell
function MagicSkillContentCell:create(idx)
    local ret = MagicSkillContentCell.new()
    Drequire("game.magic.skill.MagicSkillContentCell_ui"):create(ret)
    return ret
end

function MagicSkillContentCell:refreshCell(info , idx)
    if nil == info then 
        return
    end
	self.m_info = info
    dump(self.m_info, "self.m_infoself.m_infoself.m_infoself.m_info")
    if #self.m_info == 3 then
        --center
        self.ui.node_center:setVisible(false)
        self.ui.node_side:setVisible(true)
        self.ui.txt_content1:setString(getLang(self.m_info[1]))
        self.ui.txt_content2:setString(getLang(self.m_info[1]))
        self.ui.txt_value2:setString("+" .. self.m_info[3])
        self.ui.txt_value1:setString("+" .. self.m_info[2])
    else
        --side
        self.ui.node_center:setVisible(true)
        self.ui.node_side:setVisible(false)

        self.ui.txt_content3:setString(getLang(self.m_info[1]))
        self.ui.txt_value3:setString("+" .. self.m_info[2])

        if #self.m_info == 4 and self.m_info[4] == "single" then
            self.ui.txt_value3:setString("+" .. self.m_info[2] .. " (max: " .. self.m_info[3] .. ")")
        elseif #self.m_info == 5 then
            self.ui.txt_value3:setString("+" .. self.m_info[2] .. " (max: " .. self.m_info[3] .. ")")
            if self.m_info[5] == false then
                self.ui.txt_value3:setColor(cc.c3b(255, 255, 255))
            else
                self.ui.txt_value3:setColor(cc.c3b(132, 233, 170))
            end
        end
    end
end


function MagicSkillContentCell:onEnter()
    Dprint("MagicSkillContentCell:onEnter")
end

function MagicSkillContentCell:onExit()
    Dprint("MagicSkillContentCell:onExit")
end

return MagicSkillContentCell