local StatisticsCell = class("StatisticsView", cc.Layer)

local SourceDialog = 
{
    "45000758", --杀敌积分：{0}
    "45000759", --开发积分：{0}
}

local OfficerIcon = 
{
    "Avatar_star.png",
    "donate_icon.png",
}

function StatisticsCell:ctor()
    Drequire("game.worldCraft.battle.StatisticsCell_ui"):create(self, 0)
    registerTouchHandler(self)
    self:setSwallowsTouches(false)
end

function StatisticsCell:refreshCell(info, idx)
    self.info = info

    if info.cellType > 0 then
        self.ui.m_openNode:setVisible(true)
        self.ui.m_normalNode:setVisible(false)
        self.ui.m_source1:setString(getLang(SourceDialog[1], CC_CMDITOA(info.source1)))
        self.ui.m_source2:setString(getLang(SourceDialog[2], CC_CMDITOA(info.source2)))
    else
        self.ui.m_openNode:setVisible(false)
        self.ui.m_normalNode:setVisible(true)
        self:refreshArrow()

        self.ui.m_name:setString(info.name)
        self.ui.m_point:setString(getLang("138034", CC_CMDITOA(info.allPoint)))
        self.ui.m_redSign:setVisible(atoi(info.camp) == 1)
        self.ui.m_blueSign:setVisible(atoi(info.camp) == 2)

        if atoi(info.officer) > 0 then
            local sf = CCLoadSprite:call("loadResource", OfficerIcon[atoi(info.officer)])
            if sf then
                self.ui.m_officerSp:setSpriteFrame(sf)
                self.ui.m_officerSp:setVisible(true)
            end
        else
            self.ui.m_officerSp:setVisible(false)
        end
    end
end

function StatisticsCell:refreshArrow()
    if self.info.open then
        self.ui.m_arrow:setRotation(0)
    else
        self.ui.m_arrow:setRotation(-90)
    end
end

function StatisticsCell:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_clickNode, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function StatisticsCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    self:onClickOpen()
end

function StatisticsCell:onClickOpen()
    self.info.open = not self.info.open

    self:refreshArrow()

    if self.info.open then
        self.info.openCb(self.info.uid)
    else
        self.info.hideCb(self.info.uid)
    end
end

return StatisticsCell