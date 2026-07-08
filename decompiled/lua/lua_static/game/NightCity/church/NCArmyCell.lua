local NCArmyCell = class("NCArmyCell", cc.TableViewCell)

function NCArmyCell:ctor(armyId, skillArr)
    self.mgr = require("game.NightCity.control.NCArmyController").getInstance()
    Drequire("game.NightCity.church.NCArmyCell_ui"):create(self, 0)
    self.ui.m_armyBtn:setSwallowsTouches(false)
    self:refreshCell(armyId, skillArr)
end

function NCArmyCell:refreshCell(armyId, skillArr)
    self.armyId = armyId
    self.skillArr = skillArr

    local flagId = CCCommonUtilsForLua:call("getPropByIdGroup", "arms", self.armyId, "flag_bg")
    local bgConfig = BACKGROUND_CONFIG[atoi(flagId)]

    self.ui.node_cellBg:removeAllChildren()
    
    local bg1 = CCLoadSprite:createSprite("glory6-kuang8.png")
    local bg2 = CCLoadSprite:createSprite(bgConfig.flag_bg)
    local bg3 = CCLoadSprite:createSprite(bgConfig.flag_bg)

    bg2:setAnchorPoint(ccp(1, 1))
    bg3:setAnchorPoint(ccp(1, 1))
    bg3:setScaleX(-1)
    self.ui.node_cellBg:addChild(bg2)
    self.ui.node_cellBg:addChild(bg3)
    self.ui.node_cellBg:addChild(bg1)

    self.ui.m_lvNode:removeAllChildren()
	local num = CCCommonUtilsForLua:call("getPropByIdGroup","arms", self.armyId, "level")
    local romanSp = CCCommonUtilsForLua:call("getRomanSprite", atoi(num))
    self.ui.m_lvNode:addChild(romanSp)
    
    local function sortByLevel(s1, s2)
        return atoi(s1.level) < atoi(s2.level)
    end
    table.sort(skillArr, sortByLevel)


    self.ui.node_armyHead:removeAllChildren()
    
    if bgConfig.icon_bg_1 and bgConfig.icon_bg_2 then
        local iconBg1 = CCLoadSprite:createSprite(bgConfig.icon_bg_1)
        local iconBg2 = CCLoadSprite:createSprite(bgConfig.icon_bg_2)

        iconBg1:setOpacity(51)
        iconBg2:setAnchorPoint(ccp(0, 0))
        iconBg2:setBlendFunc(cc.blendFunc(gl.ONE, gl.ONE))
        iconBg1:addChild(iconBg2)
        iconBg1:setScale(1.25)
        self.ui.node_armyHead:addChild(iconBg1)
    end
    
    local armyHeadPic = ArmyController:call("getArmyIconById", self.armyId)
    local armySp = CCLoadSprite:createSprite(armyHeadPic)
    self.ui.node_armyHead:addChild(armySp)

    local armySkillNum = table.getn(skillArr)
    for index, data in ipairs(skillArr) do
        local nodeKey = string.join("", "m_skillNode", index)
        local nameKey = string.join("", "m_nameLabel", index)
        local levelKey = string.join("", "m_lvLabel", index)

        local node = self.ui[nodeKey]
        local nameText = self.ui[nameKey]
        local lvText = self.ui[levelKey]

        if node then
            node:removeAllChildren()
            
            local icon = CCCommonUtilsForLua:call("getPropByIdGroup", "p6_arms", data.skillId, "icon")
            local iconSp = CCLoadSprite:createSprite(icon .. ".png")
            CCCommonUtilsForLua:setSpriteMaxSize(iconSp, 94)
            node:addChild(iconSp)

            local strenType = self.mgr:getStrenType(data.uuid)
            if strenType == StrenType.TopMax then
                local maxSp = CCLoadSprite:createSprite("TxtMax.png")
                maxSp:setPositionY(-maxSp:getContentSize().height)
                node:addChild(maxSp)
                lvText:setVisible(false)
            else
                lvText:setVisible(true)
            end
        end

        if nameText then
            local name = CCCommonUtilsForLua:call("getPropByIdGroup", "p6_arms", data.skillId, "name")
            nameText:setString(getLang(name))
        end

        if lvText then lvText:setString(data.level) end
    end
end

function NCArmyCell:onClickArmy()
    local view = Drequire("game.NightCity.church.NCArmyView").new(self.armyId, self.skillArr)
    PopupViewController:addPopupInView(view)
end

return NCArmyCell