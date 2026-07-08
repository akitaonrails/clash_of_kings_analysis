-- @Author: yanwei
-- @Date: 2021-10-11 15:11:41
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-10-11 15:11:41
-- 宠物之力进度节点
local NCPetPowerNode = class('NCPetPowerNode', cc.Node)
local Utils = Drequire('game.formationTrain.utils.Utils')

function NCPetPowerNode:create()
    local node = NCPetPowerNode.new()
    CCBLoadFile('NCPetPowerNode', node)
    node:initView()
    return node
end

function NCPetPowerNode:initView()
    registerNodeEventHandler(self)
    self.control = NCPetController:getInstance()
    self.petModel = self.control:getPetModel()
    self.configModel = self.control:getConfigModel()
    tolua.cast(self.m_progress, "cc.ProgressTimer")
    self.m_lblDetail:setString(getLang('52237414')) --52237414=查看
end

function NCPetPowerNode:updateView(pos)
    self.m_power = self.petModel:getPetPower()
    if pos then
        self:showAnimation(pos)
    else
        self:updateProgress()
        self:updateOther()
    end
end

function NCPetPowerNode:updateOther()
    -- 更新其他信息
    local level = tonumber(self.m_power.level)
    local maxLevel = tonumber(self.m_power.lvLimit)
    local powerConfig = self.configModel:getNightPetPowerByLevel(level)
    self.m_lblLv:setString(level)
    local strExp = ''
    if level>=maxLevel then
        strExp = 'MAX'
    else
        strExp = self.m_power.exp..'/'..powerConfig.exp
    end
    self.m_lblPower:setString(strExp)
end

function NCPetPowerNode:updateProgress()
    -- 进度
    local level = tonumber(self.m_power.level)
    local maxLevel = tonumber(self.m_power.lvLimit)
    local powerConfig = self.configModel:getNightPetPowerByLevel(level)
    local percent = 0
    if level>=maxLevel then
        percent = 100
    else
        percent = tonumber(self.m_power.exp)/tonumber(powerConfig.exp)*100
    end
    self.m_progress:setPercentage(percent)
end

function NCPetPowerNode:showAnimation(pos)
    -- 动画
    local node = Utils.createParticle('petupgrade_lizituowei1')
    node:setPosition(pos)
    self:addChild(node)
    local beziercofig = {}
    -- end
	beziercofig[3] = cc.p(0, 0)
    -- control
    beziercofig[1] = cc.p(pos.x+100, pos.y/2)
    beziercofig[2] = beziercofig[1]
    local forward = cc.BezierTo:create(0.8, beziercofig)
    forward = tolua.cast(forward, "cc.ActionInterval")
    self.control:setDelayShowPowerLevel(true)
    node:runAction(cc.Sequence:create(forward, cc.CallFunc:create(function ()
        self.m_nodePar:removeAllChildren()
        local particle = Utils.createParticle('petupgrade_lizituowei2')
        particle:setPosition(node:getPosition())
        self.m_nodePar:addChild(particle)

        self:updateProgressAni()
    end), cc.RemoveSelf:create()))
end

function NCPetPowerNode:updateProgressAni()
    -- 进度
    local originLevel = tonumber(self.m_power.originLevel)
    local originExp = tonumber(self.m_power.originExp)

    local level = tonumber(self.m_power.level)
    local exp = tonumber(self.m_power.exp)
    local maxLevel = tonumber(self.m_power.lvLimit)
    if level>=maxLevel then
        level = level-1
        local powerConfig = self.configModel:getNightPetPowerByLevel(level)
        exp = tonumber(powerConfig.exp)
        originLevel = math.min(originLevel, level)
        originExp = tonumber(powerConfig.exp)
    end
    local ret = {}
    if level>originLevel then
        -- 跨等级
        local powerConfig = self.configModel:getNightPetPowerByLevel(originLevel)
        local from = originExp/tonumber(powerConfig.exp)*100
        ret[#ret+1] = {from = from, to = 100}
        powerConfig = self.configModel:getNightPetPowerByLevel(level)
        local to = exp/tonumber(powerConfig.exp)*100
        ret[#ret+1] = {from = 0, to = to}
    else
        local powerConfig = self.configModel:getNightPetPowerByLevel(originLevel)
        local from = originExp/tonumber(powerConfig.exp)*100
        local to = exp/tonumber(powerConfig.exp)*100
        ret[#ret+1] = {from = from, to = to}
    end
    local actions = {}
    local t = 0.5/#ret
    for i,v in ipairs(ret) do
        local action = cc.Sequence:create(cc.CallFunc:create(function ()
            self.m_progress:setPercentage(v.from)
        end), cc.ProgressTo:create(t, v.to))
        table.insert(actions, action)
    end
    local endAction = cc.CallFunc:create(function ()
        self:updateOther()
        self.control:showPowerLevel()
    end)
    table.insert(actions, endAction)
    local sequence = cc.Sequence:create(unpack(actions))
    self.m_progress:runAction(sequence)
    self.petModel:showPetPowerEnd()
end

function NCPetPowerNode:onClickDetail()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 查看
    local view = Drequire('game.NightCity.nightPet.view.NCPetPowerView'):create()
    PopupViewController:addPopupView(view)
end


function NCPetPowerNode:onEnter()
end

function NCPetPowerNode:onExit()
    self.control:setDelayShowPowerLevel(false)
end

return NCPetPowerNode