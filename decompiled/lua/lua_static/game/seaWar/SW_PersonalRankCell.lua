-- 新海域个人积分排行cell

local SW_PersonalRankCell = class("SW_PersonalRankCell", cc.TableViewCell)

local processTxt = {
    [0] = "4249603", -- 未开启
    [1] = "681896", -- 进行中
    [2] = "4249604", -- 已结束
}

function SW_PersonalRankCell:create()
    local cell = SW_PersonalRankCell.new()
    Drequire("game.seaWar.SW_PersonalRankCell_ui"):create(cell, 0)
    cell:initView()
    return cell
end

function SW_PersonalRankCell:initView()
    local touchLayer = cc.Layer:create()
    local function onTouch(eventType, x, y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:addChild(touchLayer)
    touchLayer:setTouchEnabled(true)
    touchLayer:registerScriptTouchHandler(onTouch)
    touchLayer:setSwallowsTouches(false)
    self._touchLayer = touchLayer
    self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
end

function SW_PersonalRankCell:refreshCell(info, idx)
    self.info = info
    self.parent = info.parent
    self.type = info.type
    self.idx = idx
    self.ui.m_node1:setVisible(info.type == 1)
    self.ui.m_node2:setVisible(info.type == 2)
    self.ui.m_nodeAni:removeAllChildren()
    if info.type == 1 then
        self.ui.m_lblDes1:setString(getLang(info.title))
    else
        self.ui.m_titleLabel1:setString(getLang(info.title))
        self.ui.m_titleLabel2:setString(getLang(processTxt[info.process] or ""))
        self.ui.m_titleLabel2:setColor(info.process == 1 and cc.c3b(0,255,0) or cc.c3b(236,220,170))

        if info.process == 1 then
            for i = 2, 4 do
                local particle = ParticleController:call("createParticle", "Feedback_"..i, {0, 0})
                self.ui.m_nodeAni:addChild(particle)
            end
        end
    end
end

function SW_PersonalRankCell:onTouchBegan(x, y)
    self.m_touchPoint = cc.p(x, y)
    if self.type == 2 
    and self.parent 
    and self.parent:isVisible()
    and ((self.ui.m_touchLayer and isTouchInside(self.ui.m_touchLayer, x, y)) 
        or (self.ui.m_boxClose and isTouchInside(self.ui.m_boxClose, x, y)))then
        return true
    end
    return false
end

function SW_PersonalRankCell:onTouchMoved(x, y)
end

function SW_PersonalRankCell:onTouchEnded(x, y)
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    if isTouchInside(self.ui.m_touchLayer, x, y) then
        if self.info.process == 0 then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("164560"))
        else
            local params = {
                name = self.swCtrl:getSubStateRankKey(self.info.phase),
                title = self.info.title,
                spePara = self.info.spePara,
                id = self.info.spePara.rankId,
            }
            local view = Drequire('game.seaWar.SW_PersonalRankView'):create(params)
            PopupViewController:addPopupInView(view)
        end
    elseif isTouchInside(self.ui.m_boxClose, x, y) then
        self.swCtrl:getRankRewardData(self.info.spePara.rankId)
    end
end

return SW_PersonalRankCell