--[[ 
    领主死斗：投票界面
    @author: Awen
    @date: 2019-12-18
 ]]
local FightDeathVoteView = class("FightDeathVoteView", function() return PopupBaseView:create() end)
local FightDeathController = require("game.fightDeath.FightDeathController").getInstance()

function FightDeathVoteView.create(uuid, data)
    local view = FightDeathVoteView.new()
    Drequire("game.fightDeath.FightDeathVoteView_ui"):create(view, 0)
    if view:initView(uuid, data) == false then
        return nil
    end
    return view
end

function FightDeathVoteView:initView(uuid, data)
    Dprint("FightDeathVoteView:initView")
    if data == nil then return end

    registerTouchHandler(self)
    self.v_uuid = uuid
    self.v_data = data

    local viewSize = self.ui.m_nodeList:getContentSize()
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_nodeList:addChild(scrollView)
    local mainNode = cc.Node:create();
    
    local _height = 0

    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", data.uid, data.pic, data.picfraId, data.picVer, 95)
    self.ui.m_nodeHead:removeAllChildren()
    self.ui.m_nodeHead:addChild(headIcon)
    self.ui.m_labelPower:setString(CC_CMDITOA(data.power))
    self.ui.m_labelName:setString(data.userName)

    self.ui.m_nodePlayer:removeFromParent()
    mainNode:addChild(self.ui.m_nodePlayer)
    self.ui.m_nodePlayer:setAnchorPoint(cc.p(0, 1))
    self.ui.m_nodePlayer:setPositionY(-_height)
    _height = _height + self.ui.m_nodePlayer:getContentSize().height

    local _arrCost = FightDeathController:getArrCost()
    self.v_price = atoi(_arrCost[1])
    -- 9900227=是否花费{0}金币，为领主{1}增加{2}人气值？
    self.ui.m_labelDesc1:setString(getLang("9900227", self.v_price, data.userName, _arrCost[2]))
    self.ui.m_labelDesc1:setPositionY(-_height)
    self.ui.m_labelDesc1:setAnchorPoint(cc.p(0, 1))
    self.ui.m_labelDesc1:setDimensions(viewSize.width, 0)
    self.ui.m_labelDesc1:removeFromParent()
    mainNode:addChild(self.ui.m_labelDesc1)
    _height = _height + self.ui.m_labelDesc1:getContentSize().height

    local _arrTransform = FightDeathController:getArrTransform()
    -- 9900228=每{0}人气值战后为该领主救援阵亡士兵的{1}转换为伤病，每场战斗只能选择一名玩家支持，支持后不可更改！
    self.ui.m_labelDesc2:setString(getLang("9900228", _arrTransform[1], _arrTransform[2]..'%'))
    self.ui.m_labelDesc2:setPositionY(-_height)
    self.ui.m_labelDesc2:setAnchorPoint(cc.p(0, 1))
    self.ui.m_labelDesc2:setDimensions(viewSize.width, 0)
    self.ui.m_labelDesc2:removeFromParent()
    mainNode:addChild(self.ui.m_labelDesc2)
    _height = _height + self.ui.m_labelDesc2:getContentSize().height

    scrollView:addChild(mainNode);
    mainNode:setPosition(cc.p(0, _height))
    mainNode:setAnchorPoint(cc.p(0, 1))
    scrollView:setContentSize(cc.size(viewSize.width, _height))
    scrollView:setContentOffset(cc.p(0, viewSize.height - _height))
    return true
end

function FightDeathVoteView:onClickBtnClose()
    self:closeSelf()
end

function FightDeathVoteView:onClickBtnCancel()
    self:onClickBtnClose()
end

function FightDeathVoteView:onClickBtnSupport()
    if self.v_price <= GlobalData:call("getPlayerInfo"):getProperty("gold") then
        self:onClickBtnClose()
        FightDeathController:reqSupport(self.v_uuid, self.v_data.uid)
    else
        YesNoDialog:call("gotoPayTips")
    end
end
-------------------------------------------------------------- 
function FightDeathVoteView:onTouchBegan(x, y)
    if not isTouchInsideVis(self.ui.m_sprBg, x, y) then
        return true
    end
    return false
end

function FightDeathVoteView:onTouchMoved(x, y)
end

function FightDeathVoteView:onTouchEnded(x, y)
    if not isTouchInsideVis(self.ui.m_sprBg, x, y) then
        self:onClickBtnClose()
    end
end

return FightDeathVoteView