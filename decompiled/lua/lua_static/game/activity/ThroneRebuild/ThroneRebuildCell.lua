-- @Author:fenghaibin 
-- @Date: 2022-06-17
-- @Description: 王座重建活动 主页面Cell
local ThroneRebuildCell = class("ThroneRebuildCell", cc.TableViewCell)
function ThroneRebuildCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"ThroneRebuildCell.ccbi",0,nil,true)
end

function ThroneRebuildCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
    local txtTbl = {'52247533','52247530','52247531','52247532'}
    self.ui.m_skinName:setString(getLang(txtTbl[idx+1]))
    if idx == 0 then
        local picFrame = CCLoadSprite:call("getSF", "ThroneRebuild_throne.png")
        self.ui.m_thronePic:setSpriteFrame(picFrame)
    else
        local bgInfo = 'ThroneRebuild_' .. idx .. '.png'
        local picFrame = utils.getSafeSpriteFrame( bgInfo, "ThroneRebuild_throne.png" )
        self.ui.m_thronePic:setSpriteFrame(picFrame)
    end
    local scaleTbl = {1, 0.9, 0.7, 0.55}
    self.ui.m_thronePic:setScale(scaleTbl[idx+1])
end

return ThroneRebuildCell