-- @Author: yanwei
-- @Date: 2022-07-08 14:07:30
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-07-08 14:07:30
-- 战报图表
local MailExtraGraphic = class('MailExtraGraphic', cc.Node)
local MailExtraManager = require('game.Mail.extra.MailExtraManager')
local Utils = Drequire('game.formationTrain.utils.Utils')

function MailExtraGraphic:create(mailInfo, isAtk)
    local view = MailExtraGraphic.new()
    CCBLoadFile('MailExtraGraphic', view)
    if view:initView(mailInfo, isAtk) then
        return view
    end
end

function MailExtraGraphic:initView(mailInfo, isAtk)
    -- registerTouchHandler(self)
    registerNodeEventHandler(self)
    self.m_mailInfo = mailInfo
    self.m_uid = mailInfo:getProperty('uid')
    self.m_isAtk = isAtk
    self.control = MailExtraManager:getInstance()
    self.m_graphicWidth = 450 --图表宽高
    self.m_graphicHeight = 500
    self.control:getExtraGraphic(self.m_uid, isAtk, function (data)
        self.m_data = data
        if table.isNilOrEmpty(data) then
            return
        end
        self.m_killList = data.kill_ration
        self.m_survivalList = data.survival_ration
        self:updateView()
    end)

    local sprWhite = cc.Sprite:create("white_block.png")
    self.m_sprRate1:setSpriteFrame(sprWhite:getSpriteFrame())
    self.m_sprRate1:setColor(cc.c3b(50,124,175))
    self.m_sprRate2:setSpriteFrame(sprWhite:getSpriteFrame())
    self.m_sprRate2:setColor(cc.c3b(202,67,31))
    self.m_titleLabel:setString(getLang('360700')) --360700=战斗详情图
    self.m_lblRound:setString(getLang('360701')) --360701=回合
    self.m_lblRate1:setString(getLang('360702')) --360702=存活比例
    self.m_lblRate2:setString(getLang('360703')) --360703=击杀比例
    return true
end

function MailExtraGraphic:updateView()
    self:refreshMark()
    self:refreshLine()
    self:refreshIcon()
end

function MailExtraGraphic:refreshMark()
    -- 坐标轴刻度
    --col
    self.m_nodeCol:removeAllChildren()
    for i = 0, 10 do
        local value = i*10
        local y = self.m_graphicHeight*i/10
        local lbl = cc.Label:create()
        self.m_nodeCol:addChild(lbl)
        lbl:setColor(cc.c3b(85,62,31))
        lbl:setSystemFontSize(18)
        lbl:setAnchorPoint(cc.p(0, 0.5))
        lbl:setPosition(cc.p(-50, y))
        lbl:setString(value..'%')
    end
    --row 最大10个点
    local round = #self.m_killList-1
    local space = 0
    if round<=10 then
        space = 1
    else
        space = math.floor(round/10)
        if(round%10>0) then
            space = space+1
        end
    end
    space = math.max(space, 1)
    local curr = 0
    while(curr<=round) do
        local x = curr/round*self.m_graphicWidth
        local lbl = cc.Label:create()
        self.m_nodeRow:addChild(lbl)
        lbl:setColor(cc.c3b(0,0,0))
        lbl:setSystemFontSize(18)
        lbl:setPosition(cc.p(x, 0))
        lbl:setString(curr)
        if curr+2*space>round and curr<round then
            --last
            curr = round
        else
            curr = curr+space
        end
    end

end

function MailExtraGraphic:refreshLine()
    -- 刷新画线
    self.m_nodePoint:removeAllChildren()
    local draw = cc.DrawNode:create()
    self.m_nodePoint:addChild(draw)
    -- draw:setLineWidth(2)
    local color4f = ccc4f(50/255,124/255,175/255,1)
    self:drawLine(self.m_survivalList, draw, color4f)

    draw = cc.DrawNode:create()
    self.m_nodePoint:addChild(draw)
    color4f = ccc4f(202/255,67/255,31/255,1)
    -- draw:setLineWidth(2)
    self:drawLine(self.m_killList, draw, color4f)
end

function MailExtraGraphic:drawLine(list, draw, color)
    -- 画线
    local round = #self.m_killList-1
    local lastPoint = nil
    for i,v in ipairs(list) do
        local point = cc.p((i-1)/round*self.m_graphicWidth, tonumber(v)*self.m_graphicHeight)
        if lastPoint ~=nil then
            draw:drawSegment(lastPoint, point, 2, color)
        end
        lastPoint = point
    end
end


function MailExtraGraphic:refreshIcon()
    self.m_nodeIcon:removeAllChildren()
    local dealRound = self.control:getDealRound(self.m_uid, self.m_isAtk)
    local round = #self.m_killList-1
    local prevPos = nil
    local width = 30
    local height = 40
    local roundTbl = {}
    for i = #dealRound, 1, -1 do
        local v = dealRound[i]
        local nowRound = tonumber(v.round)
        local x = nowRound/round*self.m_graphicWidth
        if nowRound+1 > #self.m_survivalList then
            break
        end
        local y = self.m_survivalList[nowRound+1]*self.m_graphicHeight
        local startPos = cc.p(x, y)
        if prevPos then
            -- check碰撞
            local prevX = prevPos.x
            if x-width<=prevX+width and x+width>=prevX-width then
                local prevY = prevPos.y
                local y0 = prevY+height
                y = math.max(y, y0)
            end
        end
        local path = self.control:getArmyIconByType(v.type)
        local node = cc.Node:create()
        local icon = CCLoadSprite:createSprite(path..'.png')
        icon:setAnchorPoint(cc.p(0.5, 0))
        icon:setScale(0.45)
        node:addChild(icon)
        icon = CCLoadSprite:createSprite('mailextra_kulou2.png')
        icon:setAnchorPoint(cc.p(0, 0))
        node:addChild(icon)
        self.m_nodeIcon:addChild(node)
        node:setPosition(cc.p(x, y))
        prevPos = {x = x, y = y}
        
        -- 虚线
        if not roundTbl[nowRound] then
            Utils.drawDottedLine({
                parent = self.m_nodePoint,
                startPos = cc.p(startPos.x, 0),
                endPos = startPos,
                lineWidth = 1,
                lineColor = ccc4f(50/255,124/255,175/255,1),
                len = 10,
            })
        end
        roundTbl[nowRound] = true
    end
end

function MailExtraGraphic:onClickClose()
    PopupViewController:call("removePopupView", self)
end

function MailExtraGraphic:onTouchBegan(x, y)
	return true
end

function MailExtraGraphic:onTouchMoved(x, y)
end

function MailExtraGraphic:onTouchEnded(x, y)
	if (not isTouchInside(self.m_widget, x, y)) then
		PopupViewController:call("removePopupView", self)
	end
end

function MailExtraGraphic:onEnter()
    -- body
end

function MailExtraGraphic:onExit()
    -- body
end

return MailExtraGraphic