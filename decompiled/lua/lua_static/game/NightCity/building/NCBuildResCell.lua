-- @Author: yanwei
-- @Date: 2021-06-04 18:41:32
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-06-04 18:41:32
-- 建筑详情cell
local NCBuildResCell = class("NCBuildResCell", cc.Node)

function NCBuildResCell:create(icon, desc, value)
    local cell = NCBuildResCell.new()
    CCBLoadFile("NCBuildResCell", cell)
    cell:initCell(icon, desc, value)
    return cell
end

function NCBuildResCell:initCell(icon, desc, value)
    -- icon图标  desc描述  value值
    self.m_helpBtn:setVisible(false)

    self.m_picNode:removeAllChildren()
    local pic = CCLoadSprite:createSprite(icon)
    CCCommonUtilsForLua:call('setSpriteMaxSize', pic, 40, true)
    self.m_picNode:addChild(pic)
    self.m_nameLabel:setString(desc)
    self.m_valueLabel:setString(value)
end

function NCBuildResCell:setAddInfo(addMsg)
    -- add 的值
    self.m_addLabel:setString(addMsg)
    local width = self.m_valueLabel:getContentSize().width*self.m_valueLabel:getScale()
    local space = 10
    self.m_addLabel:setPositionX(self.m_valueLabel:getPositionX()+space+width)
end

function NCBuildResCell:showHelpBtn(helpMsg)
    -- 展示帮助按钮
    self.m_helpBtn:setVisible(true)
    self.m_helpMsg = helpMsg
end

function NCBuildResCell:onHelpBtnClick()
    if self.m_helpBtn:isVisible() then
        local view = TipsView:call("create", self.m_helpMsg, 0)
        PopupViewController:addPopupView(view)
    end
end

return NCBuildResCell