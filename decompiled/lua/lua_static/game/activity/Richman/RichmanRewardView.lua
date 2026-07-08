-- @Author:fenghaibin 
-- @Date: 2022-01-18
-- @Description: cok大富翁活动 奖励页面

local RichmanRewardView = class("RichmanRewardView", PopupBaseView)

function RichmanRewardView:ctor(params)
    utils.getExtendClass( "Template_ui" ):create(self,"RichmanRewardView.ccbi",0,nil,true)
	self:initView(params)
end

function RichmanRewardView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.Richman.RichmanMgr").getInstance()
    end
    return self.m_mgrIns
end

function RichmanRewardView:initView(params)
    self.ui.m_curLevelTxt:setString(getLang('351373')) 
    self:registerTouchFuncs()
    self.m_params = params
    local rwdData = self:getMgrIns():getRewards(params.curRwd)
    self:createIcons(rwdData.data, self.ui.m_iconNode1, self.ui.m_iconNode1:getContentSize())
    if params.nextRwd then
        self.ui.m_nextLevelTxt:setString(getLang('351374'))
        local rwdData2 = self:getMgrIns():getRewards(params.nextRwd)
        self:createIcons(rwdData2.data, self.ui.m_iconNode2, self.ui.m_iconNode2:getContentSize())
    else
        self.ui.m_maxLevelTxt:setString(getLang('351375'))
    end
end

function RichmanRewardView:onClickClose()
    PopupViewController:call("removePopupView", self)
end

function RichmanRewardView:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function RichmanRewardView:onTouchMoved(x, y)
    self.touchedInView = false
end

function RichmanRewardView:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_touchNode, x, y) then 
        self:onClickClose()
    end
end

function RichmanRewardView:createIcons(rwdData, rootNode, nodeOriSize)
	local iconWidth = 65
	local iconCellWidth = 80
	local rewardNum = #rwdData
	local c_w = rewardNum * iconCellWidth
	local width = math.min(nodeOriSize.width,c_w)
	rootNode:removeAllChildren()
	local rwdIcons = utils.getMultiRewardNode(rwdData,{width,"icon_kuang.png",
    iconWidth,iconCellWidth,1,{cc.c3b(255, 255, 255),16} , 6})
	rootNode:setContentSize(width,nodeOriSize.height)
    rootNode:addChild(rwdIcons)
    local allChildren = rwdIcons:getContainer():getChildren()
    for _,v in ipairs(allChildren) do
        local bg = CCLoadSprite:call("createSprite", "W_tongyongjianbian01.png")
        bg:setContentSize(cc.size(iconCellWidth, iconCellWidth / 4))
        bg:setScaleX(-1)
        bg:setAnchorPoint(ccp(1, 0))
        bg:setColor(cc.c3b(0,0,0))
        bg:setPosition(ccp(-iconCellWidth / 2 - 8, -iconCellWidth / 2 + 8))
        v.m_sprNode:addChild(bg)
    end
end

return RichmanRewardView