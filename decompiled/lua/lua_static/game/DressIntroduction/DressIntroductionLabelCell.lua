local DressIntroductionLabelCell = class("DressIntroductionLabelCell", function()
    return cc.Layer:create()
end)

function DressIntroductionLabelCell:create(idx)
    local ret = DressIntroductionLabelCell.new()
    require("game.DressIntroduction.DressIntroductionLabelCell_ui"):create(ret)
    return ret
end

function DressIntroductionLabelCell:refreshCell(info , idx)
    -- dump(info,"DressIntroductionLabelCell:refreshCell+++"..idx)
    self.m_info = info
    if nil == info then 
        return
    end

    local  function getBuf( buffer )
        local tbl = string.split(buffer,";")
        if tbl and #tbl >=1 then 
            local buf = tbl[1]
            return buf
        end
        return ""
    end

    self.ui.m_pLabelLeft:setVisible(false)
    self.ui.m_pLabelRight:setVisible(false)
    if info.isNextTargetBuf  then
    	if info.isFirstOne then
    		self.ui.m_pLabelLeft:setString(getLang("9200277")) --9200277=下档加成：
    		self.ui.m_pLabelLeft:setVisible(true)
    	end
    	if info.bufData and info.bufData ~= "" then 
    		self.ui.m_pLabelRight:setString(getBuf(info.bufData))
    		self.ui.m_pLabelRight:setVisible(true)
    	end
    	self.ui.m_pLabelRight:setColor(cc.c3b(147,147,147))
    end

    if info.isTotalBuf then
    	if info.isFirstOne then
    		self.ui.m_pLabelLeft:setString(getLang("9200294")) --9200294=当前总加成：
    		self.ui.m_pLabelLeft:setVisible(true)
    	end
    	if info.bufData and info.bufData ~= "" then 
    		self.ui.m_pLabelRight:setString(getBuf(info.bufData))
    		self.ui.m_pLabelRight:setVisible(true)
    	end
    	self.ui.m_pLabelRight:setColor(cc.c3b(132,233,170))
    end
end

return DressIntroductionLabelCell