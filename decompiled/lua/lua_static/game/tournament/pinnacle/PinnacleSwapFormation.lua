-- @Author: yanwei
-- @Date: 2021-03-05 13:58:07
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-03-05 13:58:07
-- 交换编队
local PinnacleSwapFormation = class('PinnacleSwapFormation', PopupBaseView)

function PinnacleSwapFormation:create(firstIdx, callFunc)
    local view = PinnacleSwapFormation.new()
    Drequire("game.tournament.pinnacle.PinnacleSwapFormation_ui"):create(view, 1)
    if view:initView(firstIdx, callFunc) then
        return view
    end
end

function PinnacleSwapFormation:initView(firstIdx, callFunc)
    self:registerTouchFuncs()
    self.m_firstIdx = firstIdx --第一个编队下标
    self.m_callFunc = callFunc
    self.m_pinnacleGroupNum = PinnacleControllerInst:getCurMarchNum() -- 可以编辑的组

    local mid = math.ceil(self.m_pinnacleGroupNum/2)
    local cellW = 80
    for i = 1, 5 do
        self.ui['m_forPin'..i]:setVisible(i<=self.m_pinnacleGroupNum)
        self.ui['m_forPin'..i]:setPositionX((i-mid)*cellW)
        self.ui['m_forPinBtn'..i]:setEnabled(i~=self.m_firstIdx)
        local path = 'pinnacle_def1.png'
        if self.m_firstIdx == i then
            path = 'pinnacle_def2.png'
        end
        self.ui['m_forPinSpr'..i]:setSpriteFrame(CCLoadSprite:call("loadResource", path))
    end

    self.ui.m_title:setString(getLang('52045049'))--52045049=选择要调换的队列
    return true
end

function PinnacleSwapFormation:onTouchBegan(x,y)
    if not isTouchInside(self.ui.m_touchNode, x, y) then
        return true
    end

    return false
end

function PinnacleSwapFormation:onTouchMoved(x,y)
    
end

function PinnacleSwapFormation:onTouchEnded(x,y)
    if not isTouchInside(self.ui.m_touchNode, x, y) then
        self:call('closeSelf')
    end
end

function PinnacleSwapFormation:onFormationChangeClick(pSender)
    local idx = tonumber(pSender:getTag())
    if self.m_callFunc then
        self.m_callFunc(idx)
    end
    self:call('closeSelf')
end



return PinnacleSwapFormation