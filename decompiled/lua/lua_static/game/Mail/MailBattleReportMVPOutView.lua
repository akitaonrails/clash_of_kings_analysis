-- @Author: yanwei
-- @Date: 2020-12-17 17:31:25
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-12-24 18:26:36
--战报MVP输出排行
local MailBattleReportMVPOutView = class('MailBattleReportMVPOutView', PopupBaseView)

function MailBattleReportMVPOutView:create(sortArmyParams)
    local view = MailBattleReportMVPOutView.new()
    if not view:init(true, 0) then
        return nil
    end
    CCBLoadFile('NEW_BattleReport2_MVP_OutDetai', view)
    if view:initView(sortArmyParams) then
        return view
    end
end

function MailBattleReportMVPOutView:initView(sortArmyParams)
    local showArmyList = sortArmyParams.showArmyList
    local race = sortArmyParams.race
    self.m_titleLabel:setString(getLang('6200019'))
    self:createScrollView()
    local height = 0
    local MVPOutCell = Drequire('game.Mail.MailBattleReportMVPOutCell')
    local rootNode = cc.Node:create()
    local space = 2
    for i,v in ipairs(showArmyList) do
        --兵种名字
        local cell = MVPOutCell:create({armyInfo = v, race = race,idx = i})
        rootNode:addChild(cell)
        height = height-cell:getContentSize().height-space
        cell:setPositionY(height)
    end
    local viewSize = self.m_content:getContentSize();
    local contentSize = cc.size(viewSize.width, -height)
    self.swDetail:setContentSize(contentSize)
    self.swDetail:addChild(rootNode)
    rootNode:setPositionY(-height)
    self.swDetail:setContentOffset(ccp(0, viewSize.height - contentSize.height));

    self.m_lblDesc:setString(getLang('6200036'))----6200036=杀伤敌方战力值最高的兵种排序：

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    return true
end

function MailBattleReportMVPOutView:createScrollView()
    --创建详情的滑动
    local viewSize = self.m_content:getContentSize();
    self.swDetail = CCScrollView:create(viewSize)
    self.swDetail:setDirection(kCCScrollViewDirectionVertical)
    self.swDetail:setPosition(cc.size(viewSize.width/2, viewSize.height/2))
    self.m_content:addChild(self.swDetail)
end

function MailBattleReportMVPOutView:createCell(content)
    local lbl = cc.Label:create()
    lbl:setAnchorPoint(cc.p(0, 1))
    lbl:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    lbl:setContentSize(cc.size(460, 0))
    lbl:setSystemFontSize(20)
    lbl:setString(content)
    return lbl
end

function MailBattleReportMVPOutView:onClickClose()
    PopupViewController:call("removePopupView", self)
end

function MailBattleReportMVPOutView:onTouchBegan(x, y)
	return true
end

function MailBattleReportMVPOutView:onTouchMoved(x, y)
end

function MailBattleReportMVPOutView:onTouchEnded(x, y)
	if (not isTouchInside(self.m_widget, x, y)) then
		PopupViewController:call("removePopupView", self)
	end
end

return MailBattleReportMVPOutView