--@Description: 挂载在已开启保卫战奇迹建筑上的信息Node
--@Author: HanXiaoQiang
--@Date: 2019-12-27 11:11:03
--@LastEditTime: 2019-12-27 11:11:12
--@LastEditors: HanXiaoQiang

local CiviMiracleDefenceBuildInfoNode = class("CiviMiracleDefenceBuildInfoNode",cc.Layer)

function CiviMiracleDefenceBuildInfoNode:create()
    local node = CiviMiracleDefenceBuildInfoNode.new()
    Drequire("game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceBuildInfoNode_ui"):create(node)
    if node:initNode() then
        return node
    end
end

function CiviMiracleDefenceBuildInfoNode:initNode()
    local world = WorldMapView:call("instance")
    if nil == world then
        return false
    end
    self.ctl = DataController.CiviMiracleDefenceController
    self:initProgress()
    self:refresh()    
    return true
end

function CiviMiracleDefenceBuildInfoNode:onEnter()
    registerScriptObserver(self,self.refresh,CiviMiracleConstData.refreshMiracleBuildInfo)      
end

function CiviMiracleDefenceBuildInfoNode:onExit() 
    unregisterScriptObserver(self,CiviMiracleConstData.refreshMiracleBuildInfo)
end

--刷新显示血槽，波次信息
function CiviMiracleDefenceBuildInfoNode:refresh()
    local curHP = self.ctl:getBuildCurHP()
    local maxHP = self.ctl:getBuildMaxHP()
    maxHP = maxHP <= 0 and 1 or maxHP
    local maxRound = self.ctl:getMaxRound()
    local curRound = self.ctl:getCurRound()
    local percent = math.max(math.min(curHP/maxHP,1), 0)
    self.ui.m_progressSpr:setScaleX(percent)
    -- local scale_to = cc.ScaleTo:create(0.5,percent,1)
    -- self.ui.m_progressSpr:runAction(scale_to)
    self.ui.m_HPTxt:setString(curHP.."/"..maxHP)
    self.ui.m_tipsLabel:setString("防御场次："..curRound.."/"..maxRound)
    self:updateProgress()
end

function CiviMiracleDefenceBuildInfoNode:initProgress()
    if not self.ui.m_inspectorRoot then
        return
    end

    self.ui.m_HPTxt:setPositionY(-30.0)
    self.m_inspectorArr = {}
    self.m_delta = atoi(CCCommonUtilsForLua:getPropByIdGroup("data_config", "civilMiracleDef", "k1"))
    if self.m_delta > 0 then
        self.ui.m_inspectorRoot:removeAllChildren()
        local count = math.round(self.ctl:getBuildMaxHP()/self.m_delta) - 1
        local limit = math.ceil(self.ctl:getBuildCurHP()/self.m_delta) - 1
        for i = 1, count do
            local sprite = CCLoadSprite:createSprite("PRO_huangse.png")
            sprite:setPositionX(549/(count+1)*i)
            sprite:setScale(1, 5)
            -- CCCommonUtilsForLua:setSpriteGray(sprite, true)
            self.ui.m_inspectorRoot:addChild(sprite)
            table.insert(self.m_inspectorArr, sprite)
            if i > limit then
                sprite:setVisible(false)
            end
        end
    end
end

function CiviMiracleDefenceBuildInfoNode:updateProgress()
    if self.ui.m_inspectorRoot and self.m_inspectorArr then
        local limit = math.ceil(self.ctl:getBuildCurHP()/self.m_delta) - 1
        for index, sprite in ipairs(self.m_inspectorArr) do
            sprite:setVisible(index <= limit)
        end
    end
end

return CiviMiracleDefenceBuildInfoNode


