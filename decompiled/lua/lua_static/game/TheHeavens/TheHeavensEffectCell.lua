local TheHeavensEffectCell = class("TheHeavensEffectCell",
    function()
        return cc.Layer:create()
    end
)

TheHeavensEffectCell.__index = TheHeavensEffectCell

local colorType = {
    white=cc.c3b(249,243,227),
    gray=cc.c3b(147,147,147),
    green=cc.c3b(124,230,87),
}

function TheHeavensEffectCell:create()
    local ret = TheHeavensEffectCell.new()
	Drequire("game.TheHeavens.TheHeavensEffectCell_ui"):create(ret)
	if ret:initView() then
		return ret
    end
    return nil
end

function TheHeavensEffectCell:initView()
    self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
    return true
end

function TheHeavensEffectCell:refreshCell(data, idx)
    if data.isBuffEfc then
        self:refreshCellBuff(data, idx)
        return
    end
    
    local isV2Newopen = self.thCtrl:isUIV2NewOpen()
    self.ui.m_buffNode:setVisible(false)
    self.ui.m_lbValue:setVisible(isV2Newopen)
    self.ui.m_lbl1:setColor(colorType.white)
    if isV2Newopen then
        self.ui.m_lbl2:setVisible(false)
        self.ui.m_lbl1:setFontSize(20)
        self.ui.m_lbl1:setContentSize(cc.size(300,30))
        self.ui.m_lbValue:setSystemFontSize(20)
        self.ui.m_lbValue:setVisible(data.type ~= 0)
        if data.type == 0 then 
            self.ui.m_lbl1:setColor(cc.c3b(239, 220, 163))
            self.ui.m_lbl1:setString(getLang(data.dialog_lbl1))
        elseif data.type == 1 then 
            self.ui.m_lbl1:setString(getLang(data.name))
            if data.isMax then 
                self.ui.m_lbValue:setString(getLang("9200287"))
                self.ui.m_lbValue:setColor(colorType.gray)
            else
                self.ui.m_lbValue:setString(data.value)
            end
        else
            self.ui.m_lbl1:setString(getLang(data.name))
            self.ui.m_lbValue:setString(data.value)
            self.ui.m_lbl1:setColor(cc.c3b(89, 237, 165))
            self.ui.m_lbValue:setColor(cc.c3b(89, 237, 165))
        end
        return
    end

    if data.type == 1 then 
        self.ui.m_lbl1:setVisible(true)
        self.ui.m_lbl1:setString(getLang("9200277"))
        if data.isMax  then 
            self.ui.m_lbl2:setString(getLang("9200287"))
            self.ui.m_lbl2:setColor(colorType.gray)
        else
            self.ui.m_lbl2:setString(getLang(data.name) .. data.value)
            self.ui.m_lbl2:setColor(colorType.white)
        end
    else
        self.ui.m_lbl1:setString(getLang("9200294"))
        self.ui.m_lbl2:setString(getLang(data.name) .. data.value)
        self.ui.m_lbl2:setColor(colorType.green)
        self.ui.m_lbl1:setVisible( (data.isViewTittle and data.isViewTittle == true) )
    end
end

-- 编队描述
function TheHeavensEffectCell:refreshCellBuff(data, idx)
    self.ui.m_lbl1:setVisible(false)
    self.ui.m_lbl2:setVisible(false)
    self.ui.m_lbValue:setVisible(false)
    self.ui.m_buffNode:setVisible(true)
    self:createFormatDesc(data)
end

function TheHeavensEffectCell:createFormatDesc(data)
    local desc1 = data.desc1
    local desc2 = data.desc2
    local numColor = data.numColor
    local lbFontSize = data.lbFontSize

	if not lbFontSize then lbFontSize = 16 end
	local clolor2 = numColor and numColor or "<c 59eda5ff>"
	local desc = desc1..desc2
	local text = "<s 16><c b8ac84ff>"..desc1..clolor2..desc2
    local langCode = CCCommonUtilsForLua:call("getLanguage") 
    if langCode == 'fa' or langCode == "ar" then--阿拉伯语
        text = "<s 16>"..clolor2..desc2.."<c b8ac84ff>"..desc1
    end
	local tempLb = cc.Label:createWithSystemFont(desc, "Helvetica", lbFontSize)
	local width = tempLb:getContentSize().width
	width = width > 450 and 450 or width+35
	local contentLabel = IFHyperlinkText:call("create",text,cc.size(width,0), false, false)
	self.ui.m_buffNode:removeAllChildren()
	self.ui.m_buffNode:addChild(contentLabel)
end

function TheHeavensEffectCell:onEnter()
end

function TheHeavensEffectCell:onExit()
end

return TheHeavensEffectCell
