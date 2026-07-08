local OLegendChapterConditionCell = class("OLegendChapterConditionCell",
    function()
        return cc.Layer:create()
    end
)
OLegendChapterConditionCell.__index = OLegendChapterConditionCell

function OLegendChapterConditionCell:create(data)
    local ret = OLegendChapterConditionCell.new()
    utils.getExtendClass( "Template_ui" ):create(ret,"OLegendChapterConditionCell.ccbi",0,nil,true,{"onClickGoto"})
	if ret:initView(data) then
		return ret
    end
    return nil
end

function OLegendChapterConditionCell:initView(data)
    return true
end

function OLegendChapterConditionCell:refreshCell(data, idx)
    self.data = data
    self.idx = idx
    local cfg = self.data.cfg
    self.ui.m_lbCondition:setString(getLang(cfg.unlock_desc))
	self.ui.m_lbCur:setColor(self.data.cur >= atoi(cfg.num) and cc.c3b(255,255,255) or cc.c3b(255,0,0))
    self.ui.m_lbCur:setString(tostring(self.data.cur))
    self.ui.m_lbTarget:setString("/"..cfg.num)
    local lbSize = self.ui.m_lbTarget:getContentSize()
    local posX = self.ui.m_lbTarget:getPositionX()
    self.ui.m_lbCur:setPositionX(posX-lbSize.width)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGoto, getLang("106228"))
end

function OLegendChapterConditionCell:onClickGoto()
    if self.data.cfg and not string.isNilOrEmpty(self.data.cfg.unlock_method) then
        gNotifierCenter:trigger("outlandLegend_TaskGotoMapPoint",self.data.cfg.unlock_method)
    end
end

return OLegendChapterConditionCell
