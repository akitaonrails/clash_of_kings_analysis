-- 前往地图cell
local OLegendChapterTaskGoCell = class("OLegendChapterTaskGoCell",
    function()
        return cc.Layer:create()
    end
)
OLegendChapterTaskGoCell.__index = OLegendChapterTaskGoCell

function OLegendChapterTaskGoCell:create(data)
    local ret = OLegendChapterTaskGoCell.new()
    utils.getExtendClass( "Template_ui" ):create(ret,"OLegendChapterTaskGoCell.ccbi",0,nil,true,{"onClickGoto"})
	if ret:initView(data) then
		return ret
    end
    return nil
end

function OLegendChapterTaskGoCell:initView(data)
    return true
end

function OLegendChapterTaskGoCell:refreshCell(data, idx)
    self.data = data
    self.idx = idx
    local frame = CCLoadSprite:call("getSF", self.data.area_icon .. ".png")
    if frame then
        self.ui.m_icon:setSpriteFrame(frame)
    end
    CCCommonUtilsForLua:setSpriteMaxSize(self.ui.m_icon, 103, true)
    self.ui.m_lblName:setString(getLang(self.data.area_name))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGoto, getLang("106228"))
end

function OLegendChapterTaskGoCell:onClickGoto()
    gNotifierCenter:trigger("outlandLegend_taskgroupGotoMapPoint",self.data.point_Id)
end

return OLegendChapterTaskGoCell
