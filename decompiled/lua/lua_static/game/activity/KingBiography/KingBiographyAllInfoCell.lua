

local KingBiographyAllInfoCell = class("KingBiographyAllInfoCell", cc.Layer)

function KingBiographyAllInfoCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"KingBiographyAllInfoCell.ccbi",0,nil,true)
end

function KingBiographyAllInfoCell:refreshCell(data, idx)
    self.ui.m_bg:setVisible(idx%2 == 0)
    self.ui.m_curLevelBg:setVisible(false)
    self.ui.m_name:setString(data.text)
end

return KingBiographyAllInfoCell