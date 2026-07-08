--众志成城（士兵消耗活动）活动主界面
--[[
    两种类型: m_openType
    0.内城打开，界面上端显示内城NPC，添加ArcPopupBaseView
    1.世界打开，界面上端显示图片
]]
local COSMainView = class("COSMainView",
function ( )
    return ArcPopupBaseView:call("create", 5)
end)

COSMainView.__index = COSMainView

function COSMainView:create(openType)
    local view = COSMainView.new()
    Drequire("game.activity.CallOfSoldiresAct.COSMainView_ui"):create(view)
    if view:initView(openType) then
        return view
    end
end

function COSMainView:ctor()
    self.ctl = COSDataController.getInstance()
    self.ctl:initInfo() 
end

function COSMainView:initView(openType)   
    self.ctl:reqDragonLeaderInfo()
    CCLoadSprite:call("loadDynamicResourceByName", "COSAct_face")  
    self.m_openType = openType or 0
    self.NpcPos = self.ctl.NpcPosition
    local viewSize = self:getContentSize()
    local realSize = cc.Director:getInstance():getIFWinSize()
    local base_height = 852
    if CCCommonUtilsForLua:isIosAndroidPad() then
        base_height = 2048                
    end
    local dis_height = realSize.height - base_height    
    if dis_height > 0 then
        --节点适配调整
        self.ui.m_loardInfoNode:setPositionY(self.ui.m_loardInfoNode:getPositionY() + dis_height)
        
        local bgSize = self.ui.m_bgSpr:getContentSize()        
        self.ui.m_bgSpr:setContentSize(cc.size(bgSize.width,bgSize.height + dis_height))

        self.ui.m_upCellNode:setPositionY(self.ui.m_upCellNode:getPositionY() + dis_height)

        local listNodeSize = self.ui.m_listNode:getContentSize()
        self.ui.m_listNode:setContentSize(cc.size(listNodeSize.width,listNodeSize.height + dis_height))

        self.ui.m_rankOneHeadNode:setPositionY(self.ui.m_rankOneHeadNode:getPositionY() + dis_height)
        
        local nodeSize = self.ui.m_countryRankListNode:getContentSize()
        self.ui.m_countryRankListNode:setContentSize(cc.size(nodeSize.width,nodeSize.height + dis_height))
        self.ui.m_ServerRankNode:setPositionY(self.ui.m_ServerRankNode:getPositionY() + dis_height)

        nodeSize = self.ui.m_playerRankListNode:getContentSize()
        self.ui.m_playerRankListNode:setContentSize(cc.size(nodeSize.width,nodeSize.height + dis_height))        
    end
    if self.m_openType == 0 then
        self.ui.m_AdViewNode:setVisible(false)
    else
        self.ui.m_bgSpr:setContentSize(realSize)
        self.ui.m_AdViewNode:setVisible(true)
    end
    --限时活动
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(self.ui.m_listNode:getContentSize())
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    scrollView:setTouchEnabled(true)
    self.ui.m_listNode:addChild(scrollView)
    self.m_actScrollView = scrollView
    
    --服务器排行
    local scrollView2 = cc.ScrollView:create()
    scrollView2:setViewSize(self.ui.m_countryRankListNode:getContentSize())
    scrollView2:ignoreAnchorPointForPosition(true)
    scrollView2:setDirection(1)
    scrollView2:setClippingToBounds(true)
    scrollView2:setBounceable(true)
    scrollView2:setTouchEnabled(true)
    self.ui.m_countryRankListNode:addChild(scrollView2)
    self.m_countryRankScrollView = scrollView2

    --玩家排行
    local scrollView3 = cc.ScrollView:create()
    scrollView3:setViewSize(self.ui.m_playerRankListNode:getContentSize())
    scrollView3:ignoreAnchorPointForPosition(true)
    scrollView3:setDirection(1)
    scrollView3:setClippingToBounds(true)
    scrollView3:setBounceable(true)
    scrollView3:setTouchEnabled(true)
    self.ui.m_playerRankListNode:addChild(scrollView3)
    self.m_playerRankScrollView = scrollView3

    self.btn_index = 1
    self:setButtonState()
    self.ui.m_rankNode:setVisible(false)
    self.ui.m_rankBGNode:setVisible(false)
    self.ui.m_playerRankListNode:setVisible(false)
    self.ui.m_countryRankListNode:setVisible(false) 
    self.ui.m_ServerRankNode:setVisible(false)  
    self.ui.m_btnCountry:setEnabled(false)
    self.ui.m_btnPlayer:setEnabled(false)
    return true
end

function COSMainView:onEnter()
    self.ui.m_titleTxt:setString(getLang("182160"))
    local scene = ImperialScene:call("getInstance")
    if self.m_openType == 0 and nil ~= scene then       
        scene:call("onMoveToPos", self.NpcPos.x, self.NpcPos.y-300, 2, 0, 0.8, true) 
    end    
    registerScriptObserver(self,self.refreshView,"msg.COSMainView.refreshView")
    registerScriptObserver(self,self.getRankInfo,"msg.CommonRankAct.getRankInfo")
    self:onEnterFrame(0)
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
	end
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:onEnterFrame(dt)
	end, 1, false))   
end

function COSMainView:onExit()
    unregisterScriptObserver(self,"msg.COSMainView.refreshView")
    unregisterScriptObserver(self,"msg.CommonRankAct.getRankInfo")
    self:getScheduler():unscheduleScriptEntry(self.entry)
end

function COSMainView:onEnterFrame(dt)
    --m_timeLabel
    local nowtime = getTimeStamp()
    local eT = self.ctl.endTime/1000
    local sT = self.ctl.startTime/1000
    local lessTime = eT - nowtime
    if lessTime >= 0 then
        self.ui.m_timeLabel:setString(CC_SECTOA(lessTime))
    else
        self.ui.m_timeLabel:setString(getLang("4249604"))
        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
        end
    end
end

function COSMainView:refreshView()
    self:setViewCells()
    self:setLoardInfoCell()
end

--数据封装完毕，加载排行榜各组件
function COSMainView:setViewCells()
    --限时活动
    local cellTbl = {
        --积分获取列表
        "RankActMethodCell",
        --活动积分宝箱列表
        "RankActScoreCell",
    }
    local viewSize = self:getContentSize()
    local curY = 0
    local filePath = "game.CommonPopup.RankActComponent."
    for index = 1,#cellTbl do
        self.m_actScrollView:removeChildByTag(index)        
        local cell = Drequire(filePath..cellTbl[index]):create(viewSize)
        cell:setPositionY(curY)
        curY = curY + cell:getContentSize().height
        cell:setTag(index)
        self.m_actScrollView:addChild(cell)
    end
    self.m_actScrollView:setContentSize(cc.size(viewSize.width,curY))
    self.m_actScrollView:setContentOffset(ccp(0,self.ui.m_listNode:getContentSize().height - curY))

    --headNodeCell
    local HeadNodeCell = Drequire(filePath.."RankActKingHeadCell"):create(data,viewSize)
    self.ui.m_rankOneHeadNode:removeChildByTag(25)
    self.ui.m_rankOneHeadNode:addChild(HeadNodeCell,2000,25)

end

function COSMainView:setButtonState()
    for index = 1,3 do
        if index ~= self.btn_index then
            self.ui['m_btn'..index]:setEnabled(true)
        end
    end
    self.ui['m_btn'..self.btn_index]:setEnabled(false)
end

--限时活动
function COSMainView:onClickBtnActive( )
    self.btn_index = 1
    self:setButtonState()
    self.ui.m_activityNode:setVisible(true)
    self.ui.m_rankNode:setVisible(false)
    self.ui.m_rankBGNode:setVisible(false)
    self.ui.m_playerRankListNode:setVisible(false)
    self.ui.m_countryRankListNode:setVisible(false)    
end

--全服
function COSMainView:onClickBtnALL( )
    self:onClickCountry()
	self.btn_index = 2
    self:setButtonState()
    self.ui.m_activityNode:setVisible(false)
    self.ui.m_rankNode:setVisible(true)
    self.ui.m_rankBGNode:setVisible(true)
    self.ui.m_playerRankListNode:setVisible(false)
    self.ui.m_countryRankListNode:setVisible(true)  
    self.ui.m_ServerRankNode:setVisible(true)   
end

--全服服务器排行
function COSMainView:onClickCountry()
    self.ui.m_btnPlayer:setEnabled(true)
    self.ui.m_btnCountry:setEnabled(false)
    CCSafeNotificationCenter:call("postNotification", "msg.RankActPlayerRankListCell.close")
    CCSafeNotificationCenter:call("postNotification", "msg.RankActCountryRankListCell.close")
    --服务器排行
    local filePath = "game.CommonPopup.RankActComponent."
    local rankActCountryRankListCell = Drequire(filePath.."RankActCountryRankListCell"):create(self:getContentSize())    
    self.m_countryRankScrollView:addChild(rankActCountryRankListCell)        
    local nodeSize = self.ui.m_countryRankListNode:getContentSize()    
    local offsetY = nodeSize.height - self:getContentSize().height
    self.m_countryRankScrollView:setContentSize(self:getContentSize())
    self.m_countryRankScrollView:setContentOffset(ccp(0,offsetY)) 


end

--全服玩家排行
function COSMainView:onClickBtnPlayer()
    self.ui.m_btnPlayer:setEnabled(false)
    self.ui.m_btnCountry:setEnabled(true)
    CCSafeNotificationCenter:call("postNotification", "msg.RankActCountryRankListCell.close")
    CCSafeNotificationCenter:call("postNotification", "msg.RankActPlayerRankListCell.close")
    --全服玩家排行    
    local viewType = 2
    local filePath = "game.CommonPopup.RankActComponent."
    local rankActPlayerRankListCell = Drequire(filePath.."RankActPlayerRankListCell"):create(viewType,self:getContentSize())  
    rankActPlayerRankListCell:setTag(45)      
    self.m_countryRankScrollView:addChild(rankActPlayerRankListCell)
    local nodeSize = self.ui.m_countryRankListNode:getContentSize()    
    local offsetY = nodeSize.height - self:getContentSize().height
    self.m_countryRankScrollView:setContentSize(self:getContentSize())
    self.m_countryRankScrollView:setContentOffset(ccp(0,offsetY))

end


--本服
function COSMainView:onClickBtnLocal( )
    CCSafeNotificationCenter:call("postNotification", "msg.RankActPlayerRankListCell.close")
    --玩家排行
    local viewType = 1
    local filePath = "game.CommonPopup.RankActComponent."
    local rankActPlayerRankListCell = Drequire(filePath.."RankActPlayerRankListCell"):create(viewType,self:getContentSize())
    rankActPlayerRankListCell:setTag(25)        
    self.m_playerRankScrollView:addChild(rankActPlayerRankListCell)
    
    local nodeSize = self.ui.m_playerRankListNode:getContentSize()    
    local offsetY = nodeSize.height - self:getContentSize().height
    self.m_playerRankScrollView:setContentSize(self:getContentSize())
    self.m_playerRankScrollView:setContentOffset(ccp(0,offsetY))


	self.btn_index = 3
    self:setButtonState()
    self.ui.m_activityNode:setVisible(false)
    self.ui.m_rankNode:setVisible(true)
    self.ui.m_rankBGNode:setVisible(true)
    self.ui.m_playerRankListNode:setVisible(true)
    self.ui.m_countryRankListNode:setVisible(false)
    self.ui.m_ServerRankNode:setVisible(false) 
end

function COSMainView:onClickBtnInfo( )
    -- local view = Drequire("game.activity.CallOfSoldiresAct.COSDonateSoldireInfoView"):create()
    -- PopupViewController:addPopupView(view)
    --数据来源
    local actId = "57370"
	local view = Drequire('game.CommonPopup.RankActComponent.RankActInfoView').create(actId)
    PopupViewController:addPopupView(view)
    
end

--设置玩家信息Node: m_loardInfoNode
function COSMainView:setLoardInfoCell()
    --头像设置
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local info_pic      = playerInfo:getProperty("pic")
	local info_picVer   = playerInfo:getProperty("picVer")
	local info_uid      = playerInfo:getProperty("uid")
	local info_picfraId = playerInfo:getProperty("picfraId")
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 95)
    self.ui.m_nodeHead:removeAllChildren()
    self.ui.m_nodeHead:addChild(headIcon)
    
    --信息设置    
    -- 全服排名
    local _globalRank = self.ctl.myGlobalRankNum
    if _globalRank <= 0 then
        self.ui.m_rankGlobal:setString(getLang("138014"))	--182079=全服排名	138014=当前没有排名		
    else
        self.ui.m_rankGlobal:setString(getLang("182079")..": ".. CC_CMDITOAL(_globalRank))--182079=全服排名
    end

    -- 本服排名
    local _localRank = self.ctl.myLocalRankNum
    if _localRank <= 0 then
        self.ui.m_rankLocal:setString(getLang("138014"))	--182080=本服排名	138014=当前没有排名	
    else		
        self.ui.m_rankLocal:setString(getLang("182080")..": ".. CC_CMDITOAL(_localRank))--182080=本服排名
    end

    -- 本期总积分
    local _totalScore = self.ctl.myScoreNum
    self.ui.m_valuePower:setString(CC_CMDITOAL(_totalScore))    
end

--没有排行数据时收到的通知，根据不同的类型，发送获取排行协议
function COSMainView:getRankInfo(dict)
    local data = dictToLuaTable(dict)
    local type = data.type
    local pageOn = tonumber(data.pageOn)
    --type: 0 服务器排行  1:本服玩家排行  2:全服玩家排行
    if type == "0" then
        self.ctl:reqServerRankData(pageOn)
    elseif type == "1" or type == "2" then
        self.ctl:reqPlayerRankData(tonumber(type),pageOn)    
    end
end

return COSMainView