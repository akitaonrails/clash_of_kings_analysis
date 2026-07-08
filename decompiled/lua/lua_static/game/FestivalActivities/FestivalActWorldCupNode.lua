--[[ 
    激战CoK世界杯活动界面
    @author: Awen
    @date: 2020-03-02
 ]]
local FestivalActWorldCupNode = class("FestivalActWorldCupNode", cc.Node)
local FestivalActWorldCupCtr = require("game.FestivalActivities.FestivalActWorldCupCtr").getInstance()

function FestivalActWorldCupNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or "game.FestivalActivities.FestivalActWorldCupNode_ui"
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
end

function FestivalActWorldCupNode:create(actId, ccb_ui)
	local node = FestivalActWorldCupNode.new(actId, shareId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActWorldCupNode:initNode( )
    FestivalActWorldCupCtr:reqData(self.actId)

    -- 加载宣传图
    local actObj = ActivityController:call("getInstance"):call("getActObj", tostring(self.actId))
    if actObj  then
        actObj:loadActivityRes()
        
        local frame = actObj:getAdFrame()
        if frame then		 
            local bg = cc.Sprite:createWithSpriteFrame(frame)
            CCCommonUtilsForLua:setSpriteMaxSize(bg, 560, false)
            self.ui.m_bgNode:removeAllChildren()
            self.ui.m_bgNode:addChild(bg)
        end	
	end

    self:refreshUI(1)
    return true
end

function FestivalActWorldCupNode:refreshUI(index)
    if index == nil or index ~= self.index then
        self.index = index or self.index
        self.ui.m_btn1:setEnabled(self.index ~= 1)
        self.ui.m_btn2:setEnabled(self.index ~= 2)

        if self.index == 1 then
            self.ui.m_labelMarchDesc:setString(getLang("670803"))    --670803=当前比赛中累计获得积分达到指定分数时，即可领取奖励。
        elseif self.index == 2 then
            self.ui.m_labelMarchDesc:setString(getLang("670805"))    --670805=活动期间，累计参与比赛的场次达到指定次数时，即可领取奖励。
        end

        self.ui.m_nodeDot1:setVisible(false)
        self.ui.m_nodeDot2:setVisible(false)
        if FestivalActWorldCupCtr.Chests then
            local _nodeBoxSize = self.ui.m_nodeBox:getContentSize()
            local _progressView = createACommonProgressView(
                FestivalActWorldCupCtr.Chests[self.index],
                FestivalActWorldCupCtr.CurProcess[self.index],
                function(one)
                    FestivalActWorldCupCtr:reqReward(self.actId, one.type, one.index)
                end,
                _nodeBoxSize.width - 60
            )
            if _progressView then
                self.ui.m_nodeBox:removeAllChildren()
                _progressView:setPosition(ccp(_nodeBoxSize.width * 0.5, _nodeBoxSize.height * 0.35))
                self.ui.m_nodeBox:addChild(_progressView)
            end

            self:refreshRedDot()
        end
    end
end

function FestivalActWorldCupNode:refreshRedDot()
    local scoreDot = FestivalActWorldCupCtr:getScoreRedDotNum()
    if scoreDot > 0 then
        self.ui.m_nodeDot1:setVisible(true)
        self.ui.m_labelDot1:setString(scoreDot)
    else
        self.ui.m_nodeDot1:setVisible(false)
    end

    local roundDot = FestivalActWorldCupCtr:getRoundRedDotNum()
    if roundDot > 0 then
        self.ui.m_nodeDot2:setVisible(true)
        self.ui.m_labelDot2:setString(roundDot)
    else
        self.ui.m_nodeDot2:setVisible(false)
    end
end

function FestivalActWorldCupNode:onEnter( )
	registerScriptObserver(self, self.refreshUI, "FestivalActWorldCupNode:refreshUI")
	registerScriptObserver(self, self.refreshRedDot, "FestivalActWorldCupNode:refreshRedDot")
end

function FestivalActWorldCupNode:onExit( )
   unregisterScriptObserver(self, "FestivalActWorldCupNode:refreshUI")
   unregisterScriptObserver(self, "FestivalActWorldCupNode:refreshRedDot")
end

-- 点击信息
function FestivalActWorldCupNode:onClickBtnInfo()
    local view = Drequire('game.FestivalActivities.FestivalActivitiesExplainView'):create(getLang('670800'), 
        {btns = {{image = "BTN_lvanniu.png", title = "670808", size = cc.size(210, 56), cb = function() LuaController:call("showFAQ","20232") end}}
    })
    PopupViewController:addPopupView(view)
end

-- 点击查看场次
function FestivalActWorldCupNode:onClickBtnCheckMarch()
    local view = Drequire('game.FestivalActivities.FestivalActWorldCupSessionView').create(self.actId)
    PopupViewController:addPopupView(view)
end

function FestivalActWorldCupNode:onClickBtn1()
    self:refreshUI(1)
end

function FestivalActWorldCupNode:onClickBtn2()
    self:refreshUI(2)
end


return FestivalActWorldCupNode