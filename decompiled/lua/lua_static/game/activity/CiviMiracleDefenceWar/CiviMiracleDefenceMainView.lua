--@Description: 奇迹保卫战主界面,三个页签加载三个界面(一个活动详情页,两个排行榜)
--@Author: HanXiaoQiang
--@Date: 2019-12-17 12:05:08
--@LastEditTime: 2019-12-17 15:44:34
--@LastEditors: HanXiaoQiang

local CiviMiracleDefenceMainView = class("CiviMiracleDefenceMainView",PopupBaseView)
function CiviMiracleDefenceMainView:create()
    local view = CiviMiracleDefenceMainView.new()
    Drequire("game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceMainView_ui"):create(view)
    if view:initView() then
        return view
    end
end

function CiviMiracleDefenceMainView:initView()    
    CCLoadSprite:call("loadDynamicResourceByName", "CiviMiracle_face")
    CCLoadSprite:call("loadDynamicResourceByName", CiviMiracleConstData.dynamicRes)    
    self.controller = DataController.CiviMiracleDefenceController
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_toggleBtn1, getLang("150215"))--活动详情
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_toggleBtn2, getLang("10300005"))--个人排名
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_toggleBtn3, getLang("10300006"))--联盟排名
    ---设置配置图文
    local function setShowView()
        local actObj = self.controller:getActEventObj()
        if actObj then
            actObj:loadActivityRes()              
        end        
        --广告图
        local frame = actObj ~= nil and actObj:getAdFrame() or nil
        local bg = nil
        if frame then		 
            bg = cc.Sprite:createWithSpriteFrame(frame)
        else
            bg = utils.getSafeSprite("activityAD.png","activity_ad_beiyong.png")
        end        		
        self.ui.m_upADNode:removeAllChildren()
        bg:setPositionY(44)
        self.ui.m_upADNode:addChild(bg)        
    end
    setShowView()
    self:reqBaseData()
    self.pageViewSize = self.ui.m_pageViewNode:getContentSize()    
    --打开默认第一个页签
    self.onPageIndex = 1
    self:changePage()
    return true
end

function CiviMiracleDefenceMainView:onEnter()
    self:setTitleName(getLang("10300000"))
    registerScriptObserver(self,self.refreshView,CiviMiracleConstData.refreshMainView)
    self:checkGuideState()
end

function CiviMiracleDefenceMainView:onExit()
    unregisterScriptObserver(self,CiviMiracleConstData.refreshMainView)
end

--@description: 请求基础信息
--@param : nil
--@return: nil
function CiviMiracleDefenceMainView:reqBaseData(  )
    self.controller:sendReqServerCmd(CiviMiracleConstData.MESSAGE_TYPE[1])
end

--@description:刷新界面 
--@param : nil
--@return: nil
function CiviMiracleDefenceMainView:refreshView()
    if self.controller:getStage() <= CiviMiracleConstData.StageType.Prepare then
        self.ui.m_toggleNode:setVisible(false)
    else
        self:resetButton()
        self.ui.m_toggleNode:setVisible(true)
    end
end


--@description: 页签切换逻辑处理，三个子界面只创建一次，存不同的Tag值(排行榜数据比较大,避免来回切换的请求和解析)
--@param : nil
--@return: nil
function CiviMiracleDefenceMainView:changePage()
    --设置button状态
    for i=1,3 do
        self.ui["m_toggleBtn"..i]:setEnabled(i~=self.onPageIndex)
    end

    if self.onPageIndex == 1 then
        self:resetButton()
        self.ui.m_btnNode:setVisible(true)        
        -- self.ui.m_pageViewNode:setContentSize(cc.size(self.pageViewSize.width,self.pageViewSize.height-100))
    else
        -- self.ui.m_pageViewNode:setContentSize(self.pageViewSize)        
        self.ui.m_btnNode:setVisible(false)
    end

    local scrollViewSize = self.ui.m_pageViewNode:getContentSize()
    if nil == self.scrollView then
        self.ui.m_pageViewNode:removeAllChildren()       
        self.scrollView = cc.ScrollView:create()
        self.scrollView:setViewSize(scrollViewSize)
        self.scrollView:setDirection(kCCScrollViewDirectionVertical)
        self.ui.m_pageViewNode:addChild(self.scrollView)        
    end
    local hasNode = false --判断是否已经有该子节点
    for i=1,3 do
        local subNode = self.scrollView:getContainer():getChildByTag(i)
        if subNode then
            subNode:setVisible(i==self.onPageIndex)
            if not hasNode then
                hasNode = i == self.onPageIndex
            end
        end
    end

    --如果找到子节点
    if hasNode then
        local node = self.scrollView:getContainer():getChildByTag(self.onPageIndex)
        if node then
            local scrollContentHeight = node:getContentSize().height
            self.scrollView:setContentOffset(cc.p(0, scrollViewSize.height - scrollContentHeight))
            if scrollViewSize.height >= scrollContentHeight then
                self.scrollView:setTouchEnabled(false)
            else
                self.scrollView:setTouchEnabled(true)
            end
        end
        return
    end
    local getAttachNodeByType = {
        [1] = function ( size )
            return Drequire("game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceDetailNode"):create(size)
        end,
        [2] =function (size)
            local params = {
                name = "civi_miracle_def_player_rank",
                id = "35366012",--个人全服
                viewSize = size,
            }
            local rankView = Drequire("game.CommonPopup.commonRank.CommonRankView")
            local node = rankView:createWithConfigId(params.id,params.name,size) 
            node:setPhaseButtonVisible(false)
            return node
        end,
        [3] =function (size)
            local params = {
                name = "civi_miracle_def_alliance_rank",
                id = "35366013",--联盟全服
                viewSize = size,
            }
            local rankView = Drequire("game.CommonPopup.commonRank.CommonRankView")
            local node = rankView:createWithConfigId(params.id,params.name,size) 
            node:setPhaseButtonVisible(false)
            return node
        end,
    }

    local node = getAttachNodeByType[self.onPageIndex] and getAttachNodeByType[self.onPageIndex](scrollViewSize) or nil
    if node then
        local scrollContentHeight = node:getContentSize().height
        node:setTag(self.onPageIndex)
        self.scrollView:addChild(node)
        self.scrollView:setContentSize(cc.size(scrollViewSize.width, scrollContentHeight))
        self.scrollView:setContentOffset(cc.p(0, scrollViewSize.height - scrollContentHeight))
        if scrollViewSize.height >= scrollContentHeight then
            self.scrollView:setTouchEnabled(false)
        else
            self.scrollView:setTouchEnabled(true)
        end
    end
end

function CiviMiracleDefenceMainView:resetButton()
    switch = {
        [CiviMiracleConstData.StageType.Prepare] = function ( ... )           
            self.ui.m_rewardBtnNode:setPositionX(0)
            self.ui.m_joinBtnNode:setVisible(false)
        end,
        [CiviMiracleConstData.StageType.Sign] = function ( ... )           
            self.ui.m_rewardBtnNode:setPositionX(-170)            
            self.ui.m_joinBtnNode:setVisible(true)
            self.ui.m_joinBtnLabel:setString(getLang("115052"))
        end,
        [CiviMiracleConstData.StageType.Defence] = function ( ... )            
            self.ui.m_rewardBtnNode:setPositionX(-170)
            self.ui.m_joinBtnNode:setVisible(true)
            self.ui.m_joinBtnLabel:setString(getLang("623932"))
        end,
        [CiviMiracleConstData.StageType.Result] = function ( ... )            
            self.ui.m_rewardBtnNode:setPositionX(0)
            self.ui.m_joinBtnNode:setVisible(false)            
        end,
    }
    -- dump(self.controller:getStage(),"hxq self.controller:getStage() is ")
    if switch[self.controller:getStage()] then
        switch[self.controller:getStage()]() 
    end
end


--@description: 活动详情页
--@param : nil
--@return: nil
function CiviMiracleDefenceMainView:onClickDetailBtn( )
    self.onPageIndex = 1
    self:changePage()
end

--@description: 个人排行榜
--@param : nil
--@return: nil
function CiviMiracleDefenceMainView:onClickPersonalBtn( )
	self.onPageIndex = 2
    self:changePage()
end

--@description: 联盟排行榜
--@param : nil
--@return: nil
function CiviMiracleDefenceMainView:onClickAllianceBtn( )
	self.onPageIndex = 3
    self:changePage()
end

--@description: 查看奖励
--@param : nil
--@return: PopupBaseView
function CiviMiracleDefenceMainView:onClickReward( )
    local view = Drequire("game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceRewardView"):create()
    if view then
        PopupViewController:addPopupInView(view)
    end
end

--@description: 开启/加入活动
--@param : nil
--@return: PopupBaseView
function CiviMiracleDefenceMainView:onClickJoin( )
    if self.controller:getStage() == CiviMiracleConstData.StageType.Sign then
        local view = Drequire("game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceSignView"):create()
        if view then
            PopupViewController:addPopupInView(view)
        end
    else
        require("game.allianceTerritory.civiMiracle.CiviMiracleManager").jumpToWorldBuildIndex()
    end
end

--@description: 检查是否首次打开活动
--@param : nil
--@return: nil
function CiviMiracleDefenceMainView:checkGuideState()
    self.controller:checkGuideKey()
    if not self.controller:getHasGuided() then
        local guideView = Drequire("game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceGuideView"):create()
        if guideView then
            PopupViewController:addPopupView(guideView)
        end
    end
end

return CiviMiracleDefenceMainView