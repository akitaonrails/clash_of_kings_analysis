local DressIntroductionIconCell = class("DressIntroductionIconCell", function()
    return cc.Layer:create()
end)

function DressIntroductionIconCell:create(idx)
    local ret = DressIntroductionIconCell.new()
    require("game.DressIntroduction.DressIntroductionIconCell_ui"):create(ret)
    return ret
end

function DressIntroductionIconCell:refreshCell(info , idx)
    -- dump(info,"DressIntroductionIconCell:refreshCell+++"..idx)
    if nil == info then 
        return
    end
	self.m_info = info
	local name = ""
	if self.m_info.dialog then 
        name = self.m_info.dialog 
		self.ui.m_objName:setString(getLang(name))
	end
    local picName = ""
	if self.m_info.icon and self.m_info.icon ~= "" then
        picName = self.m_info.icon
        local adSprSF = CCLoadSprite:call("getSF", self.m_info.icon)
        if adSprSF then
            dump("pic ok+++")
            picName = self.m_info.icon
        else
            picName=""
            dump(self.m_info.icon, "error: all store cell icon not found+++")
        end
	end
    if picName == "" then
        picName = "new_buttonAll1.png"
    end
    dump(picName,"picName+++")
    self.ui.m_iconNode:removeAllChildren()
    local pic = CCLoadSprite:call("createSprite", picName)
    self.ui.m_iconNode:addChild(pic)
    self:setSelectState(self.m_info.beSelect)
end

function DressIntroductionIconCell:getDataInfo()
    return self.m_info
end


function DressIntroductionIconCell:setSelectState(selectState)
    self.m_info.beSelect = selectState
    self.ui.m_beSelectSpr:setVisible(selectState)
    if selectState then
        self.ui.m_objName:setColor(cc.c3b(244, 221, 105))
    else
        self.ui.m_objName:setColor(cc.c3b(247, 231, 200))
    end
end

return DressIntroductionIconCell