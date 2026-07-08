local DragonSkillListCell_New = class("DragonSkillListCell_New", function()
    return cc.Layer:create()
end
)
DragonSkillListCell_New.__index = DragonSkillListCell_New

------------------------------------------ DragonSkillListCell_New Start --------------------------------------------

function DragonSkillListCell_New:create(idx)
    local view = DragonSkillListCell_New.new()
    Drequire("game.NewDragon.DragonSkillListCell_New_ui"):create(view)
    if view:initView() == false then
        return nil
    end
    return view
end

function DragonSkillListCell_New:initView()
    self.controller =  require("game.NewDragon.NewDragon_V2.DragonSoulTreasureCtr").getInstance()
    for i=1,4 do
        self.ui["m_skillNode"..i]:setVisible(false)
    end

    return true
end

function DragonSkillListCell_New:refreshCell(info, idx)
    for i=1,4 do
        self.ui["m_skillNode"..i]:setVisible(false)
    end
    local num = #info
    for i=1,num do
        self.ui["m_skillNode"..i]:setVisible(true)        
        self:createSkillNode(info[i],i)
    end

    if info[1] and info[1].showTitle then
        if info[1].obtain == 1 then
            self.ui.m_ownerText:setString(getLang("350186"))
        else
            self.ui.m_ownerText:setString(getLang("350185"))
        end
    else
        self.ui.m_ownerText:setString("")
    end
end

function DragonSkillListCell_New:createSkillNode(info,index)
    local skillItemId = info.skillId
    self.ui["m_picNode"..index]:removeAllChildren()
    self.controller:createDragonSkillInfoShow(skillItemId, 70, self.ui["m_picNode"..index],true,true)
    local spr = self.ui["m_picNode"..index]:getChildByTag(1)
    if info.obtain == 0 then
        CCCommonUtilsForLua:call("setSpriteGray", spr, true)
        self.ui["m_picNode"..index]:removeChildByTag(3)
    else        
        CCCommonUtilsForLua:call("setSpriteGray", spr, false)
    end
    self.ui["m_nameLabel"..index]:setString(CCCommonUtilsForLua:call("getNameById", skillItemId).." Lv."..tostring(info.level))
end

return DragonSkillListCell_New







