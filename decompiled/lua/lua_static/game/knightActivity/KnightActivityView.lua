--@Description: 骑士活动框架界面
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-05-26 11:40:38
local KnightActivityView = class("KnightActivityView",PopupBaseView)
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")

local DAILYVIEW = 1 --活动阶段
local LEVEL = 2 --骑士等级
local RANK = 3 --排行榜


--@index: 默认值1-骑士活动界面 2-骑士等级 3-排行榜
function KnightActivityView:create(index)
    local view = KnightActivityView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"KnightActivityView.ccbi",5,nil,true,{"onClickBtn1","onClickBtn2","onClickBtn3","onClickClose","onClickFaqBtn"})    
    if view:initView(index) then
        return view
    end
end

function KnightActivityView:initView(index)
    self.ctl = require("game.knightActivity.KnightActivityController"):getInstance()
    self._index = index
    if index == nil then
        self._index = DAILYVIEW
    end
    self.ui.m_btnLabel1:setString(getLang("681934")) --681934=骑士活动
    self.ui.m_btnLabel2:setString(getLang("681935")) --681935=骑士等级
    self.ui.m_btnLabel3:setString(getLang("681936")) --681936=排行榜
    self.ui.m_titleTxt:setString(getLang("681886")) --681886=骑士大厅
    self:subViewHandle()
    return true
end

function KnightActivityView:onEnter( )
    self:updateRedDot()
    registerScriptObserver(self,self.getKnightActInfoNode,KnightActConstData.NOTIFI.openKnightActInfoView)
    registerScriptObserver(self,self.updateRedDot,KnightActConstData.NOTIFI.updateRedDotNum)
end

function KnightActivityView:onExit( )
    unregisterScriptObserver(self,KnightActConstData.NOTIFI.openKnightActInfoView)
    unregisterScriptObserver(self,KnightActConstData.NOTIFI.updateRedDotNum)
end

function KnightActivityView:updateRedDot(  )
    for i=1,3 do
        self.ui["m_redDotSpr"..i]:setVisible(false)
    end
    if self.ctl:getRedDotNum() > 0 then
        self.ui.m_redDotSpr1:setVisible(true)
    end
    local levelCtl = require("game.knightActivity.knightLevel.KnightActLevelController"):getInstance()
    if levelCtl:getRedDotNum() > 0 then
        self.ui.m_redDotSpr2:setVisible(true)
    end
end

function KnightActivityView:getKnightActInfoNode( )
    local node = self.ui.m_nodeList:getChildByTag(DAILYVIEW)
    if node ~= nil then
        return
    end
    local state = self.ctl:getState() == KnightActConstData.ActState.Running
    local stage = self.ctl:getStage()
    local loadPath = "KnightActPreView" 
    if state and stage > 0 then
        loadPath = "KnightDailyView"
    end
    local viewSize = self.ui.m_nodeList:getContentSize()
    node = Drequire("game.knightActivity.mainView."..loadPath):create(viewSize)                
    node:setTag(DAILYVIEW)
    self.ui.m_nodeList:addChild(node)
end

function KnightActivityView:subViewHandle( )
    local viewSize = self.ui.m_nodeList:getContentSize()
    for i=1,3 do
        if i ~= self._index then
            self.ui["m_btn"..i]:setEnabled(true)
            local node = self.ui.m_nodeList:getChildByTag(i)
            if node then
                node:setVisible(false)
            end
        end        
    end
    local switch = {
        [DAILYVIEW] = function (  )
            local node = self.ui.m_nodeList:getChildByTag(DAILYVIEW)
            if node then
                node:setVisible(true)
            else
                self.ctl:openActDailyView() --请求一次获取状态，在getKnightActInfoNode中加载            
            end
        end,

        [LEVEL] = function (  )
            local node = self.ui.m_nodeList:getChildByTag(LEVEL)
            if node then
                node:setVisible(true)
            else
                node = Drequire("game.knightActivity.knightLevel.KnightActLevelView"):create(viewSize)
                node:setTag(LEVEL)
                self.ui.m_nodeList:addChild(node)
            end
        end,

        [RANK] = function (  )
            local node = self.ui.m_nodeList:getChildByTag(RANK)
            if node then
                node:setVisible(true)
            else
                node = Drequire("game.knightActivity.rank.KnightActRankView").new(viewSize)
                node:setTag(RANK)
                self.ui.m_nodeList:addChild(node)
            end                        
        end,
    }
    if switch[self._index] then
        self.ui["m_btn"..self._index]:setEnabled(false)
        switch[self._index]()
    end
    
end

function KnightActivityView:onClickClose( )
    self:call("closeSelf")
end

--骑士训练
function KnightActivityView:onClickBtn1( )
    if self._index ~= DAILYVIEW then
        self._index = DAILYVIEW
        self:subViewHandle()
    end
end

--骑士等级
function KnightActivityView:onClickBtn2( )
    if self._index ~= LEVEL then
        self._index = LEVEL
        self:subViewHandle()
    end
end

--排行榜
function KnightActivityView:onClickBtn3( )
    if CCCommonUtilsForLua:isFunOpenByKey(KnightActConstData.rankViewFunKey) then
        if self._index ~= RANK then
            self._index = RANK
            self:subViewHandle()
        end
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
end

--FAQ
function KnightActivityView:onClickFaqBtn( )
    FaqHelper:call("getInstance"):call("showSingleFAQ", "45315")
end

return KnightActivityView