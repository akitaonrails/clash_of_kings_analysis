-- @Author:fenghaibin 
-- @Date: 2021-09-03
-- @Description: 魔宠排行榜 技能node

local NCPetRankNode = class("NCPetRankNode", function()
    return cc.Layer:create()
end)

function NCPetRankNode:ctor(params)
    utils.getExtendClass( "Template_ui" ):create(self, "NCPetRankNode.ccbi", 0, nil, true,
    {'onBtnChoose'})
    self:initNode(params)
end

function NCPetRankNode:initNode(params)
    local skillTemp = params
    local NCPetBaseInfo = Drequire('game.NightCity.nightPet.view.NCPetBaseInfo')
    NCPetBaseInfo:setPetSkillInfo({
        level = self.ui.m_lblLv,
        name = self.ui.m_lblName,
        icon_skill = self.ui.m_sprIcon,
    }, skillTemp)
    self.m_skill = params
end

function NCPetRankNode:onBtnChoose()
    local skillTemp = self.m_skill
    local view = Drequire('game.NightCity.nightPet.view.NCPetDialog'):create({title = getLang('102539')})
    view:showPetSkillDesc(skillTemp)
    PopupViewController:addPopupView(view)
end

return NCPetRankNode