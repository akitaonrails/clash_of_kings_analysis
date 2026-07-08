local SoildersMarchSettingNode = class("SoildersMarchSettingNode", cc.Node)

function SoildersMarchSettingNode:create(doNotScale,pathName,color)
    local node = SoildersMarchSettingNode.new(doNotScale)
    local path = "game.setting.SoildersMarchSettingNode_ui"
    if pathName == "holy" then
        path =  "game.setting.HLSoildersMarchSettingNode_ui"
    end
    Drequire(path):create(node, 0)
    if node:initNode(doNotScale,color) then return node end
end

function SoildersMarchSettingNode:ctor()
    self.ctrl = require("game.setting.SoildersMarchSettingController").getInstance()
    self.orderNow = 1
end


function SoildersMarchSettingNode:initNode(doNotScale,color)
    -- 城堡荣耀6解锁天使兵
    local mainCityLv = FunBuildController:call("getMainCityLv")
    local is14ArmyOpen = mainCityLv == 30 and FunBuildController:call("getMainCityHonorLv") >= 6
    is14ArmyOpen = is14ArmyOpen and self.ctrl:Army14OpenUnderConditions()
    
    if isFunOpenByKey("14army_attack_anyway") == false and is14ArmyOpen and (isFunOpenByKey("angel_army") or isFunOpenByKey("night_army")) then
        self.is14Army = true
        self.ui.m_sprDiv1:setVisible(true)
        self.ui.m_btn14Army:setVisible(true)
        self.ui.m_spr14Army:setVisible(true)

        local size = cc.size(170, self.ui.m_btn14Army:getPreferredSize().height)
        self.ui.m_btn1:setPreferredSize(size)
        self.ui.m_btn2:setPreferredSize(size)
        self.ui.m_btn3:setPreferredSize(size)

        local x = self.ui.m_btn14Army:getPreferredSize().width
        self.ui.m_btn1:setPositionX(x)
        x = x + self.ui.m_btn1:getPreferredSize().width
        self.ui.m_btn2:setPositionX(x)
        self.ui.m_sprDiv2:setPositionX(x)
        self.ui.m_sp1:setPositionX(x - 20)
        x = x + self.ui.m_btn2:getPreferredSize().width
        self.ui.m_btn3:setPositionX(x)
        self.ui.m_sprDiv3:setPositionX(x)
        self.ui.m_sp2:setPositionX(x - 20)

        self:updateAngelArmy()
    else
        self.ui.m_sprDiv1:setVisible(false)
        self.ui.m_btn14Army:setVisible(false)
        self.ui.m_spr14Army:setVisible(false)
        self.ui.m_nodeArrow:setVisible(false)
    end
    self.ui.m_sp1:setRotation(self.ctrl.lvOrder and -90 or 90)
    self.ui.m_sp2:setRotation(self.ctrl.typeOrder and -90 or 90)
    self.ui.m_sp3:setRotation(self.ctrl.numOrder and -90 or 90)

    local size = self.ui.nodeccb:getContentSize()
    self:setContentSize(size)

    if not doNotScale and CCCommonUtilsForLua:isIosAndroidPad() then
        self:setScale(2.4)
        self:setContentSize(cc.size(size.width * 2.4, size.height * 2.4))
    end

    self:refreshBtn()

    if color then
        self.ui.m_btn1:setColor(color)
        self.ui.m_btn2:setColor(color)
        self.ui.m_btn3:setColor(color)
    end
    return true
end

function SoildersMarchSettingNode:updateAngelArmy()
    if self.is14Army and isFunOpenByKey("angel_army") then
        local instance = require("game.army.angel.AngelArmyController").getInstance()
        local marchArmy = instance:getSettingArmy(self.m_angelArmyType or 1)
        if string.isNilOrEmpty(marchArmy) and isFunOpenByKey("night_army") then
            marchArmy = instance:getSettingArmyByGroup(self.m_angelArmyType or 1, SpecialArmyGroup.NIGHT_ARMY)
        end

        local iconName
        if string.isNilOrEmpty(marchArmy) then
            iconName = "icon_angelarmy.png"
            local move1 = cc.MoveBy:create(0.5, ccp(0, 20))
            local move2 = cc.MoveBy:create(0.5, ccp(0, -20))
            local sequence = cc.Sequence:create(move1, move2)
            local action = cc.RepeatForever:create(sequence)
            self.ui.m_nodeArrow:setPositionY(70)
            self.ui.m_nodeArrow:stopAllActions()
            self.ui.m_nodeArrow:runAction(action)
            self.ui.m_nodeArrow:setVisible(true)
            self.ui.m_nodeArrow:removeChildByName('particleNode')
            local particleNode = cc.Node:create()
            self.ui.m_nodeArrow:addChild(particleNode)
            particleNode:setName('particleNode')
            for i = 2, 3 do
                local particle = ParticleController:call("createParticle", "ArmyFlag_"..i, {0, 0})
                particle:setScale(1.2)
                particleNode:addChild(particle)
            end
        else
            local arm = CCCommonUtilsForLua:call("getPropByIdGroup","arms",marchArmy,"arm")
            iconName = string.format("icon_angelarmy_%s.png", arm)
            self.ui.m_nodeArrow:setVisible(false)
        end

        local spr = CCLoadSprite:call("getSF", iconName)
        self.ui.m_spr14Army:setSpriteFrame(spr)
    end
end

function SoildersMarchSettingNode:updateNode()
    self.ui.m_sp1:setRotation(self.ctrl.lvOrder and -90 or 90)
    self.ui.m_sp2:setRotation(self.ctrl.typeOrder and -90 or 90)
    self.ui.m_sp3:setRotation(self.ctrl.numOrder and -90 or 90)

    self:updateAngelArmy()
    if self.orderNow == 1 then
        self.ctrl:notifyMarchViewUpdateByLv()
    elseif self.orderNow == 2 then
        self.ctrl:notifyMarchViewUpdateByType()
    elseif self.orderNow == 3 then
        self.ctrl:notifyMarchViewUpdateByNum()
    else
        self.ctrl:notifyMarchViewUpdateByLv()
    end
    self:refreshBtn()
end

function SoildersMarchSettingNode:onEnter()
    registerScriptObserver(self, self.updateNode, "msg_soilderSet_nodeUpdate")
    registerScriptObserver(self, self.updateAngelArmy, "msg_soilderSet_angelUpdate")
end

function SoildersMarchSettingNode:onExit()
    unregisterScriptObserver(self, "msg_soilderSet_nodeUpdate")
    unregisterScriptObserver(self, "msg_soilderSet_angelUpdate")
end

function SoildersMarchSettingNode:onClickLvOrder()
    if self.orderNow == 1 then 
        self.ctrl:save({lvOrder = not self.ctrl.lvOrder})
        return 
    end
    self.orderNow = 1
    self.ctrl:notifyMarchViewUpdateByLv()
    self:refreshBtn()
end

function SoildersMarchSettingNode:onClickTypeOrder()
    if self.orderNow == 2 then 
        self.ctrl:save({typeOrder = not self.ctrl.typeOrder})
        return 
    end
    self.orderNow = 2
    self.ctrl:notifyMarchViewUpdateByType()
    self:refreshBtn()
end

function SoildersMarchSettingNode:onClickNumOrder()
    if self.orderNow == 3 then 
        self.ctrl:save({numOrder = not self.ctrl.numOrder})
        return 
    end
    self.orderNow = 3
    self.ctrl:notifyMarchViewUpdateByNum()
    self:refreshBtn()
end

function SoildersMarchSettingNode:setAngelArmyType(tpe)
    -- 设置天使兵出征类型
    self.m_angelArmyType = tpe
end

function SoildersMarchSettingNode:onClickBtn14Army()
    CCSafeNotificationCenter:postNotification("BattleView:resetArmyIdFormat")
    require("game.army.angel.AngelArmyController").getInstance():openSettingView(self.m_angelArmyType or 1)
end

function SoildersMarchSettingNode:refreshBtn()
    self.ui.m_btn1:setHighlighted(self.orderNow == 1)
    self.ui.m_btn2:setHighlighted(self.orderNow == 2)
    self.ui.m_btn3:setHighlighted(self.orderNow == 3)
end

return SoildersMarchSettingNode