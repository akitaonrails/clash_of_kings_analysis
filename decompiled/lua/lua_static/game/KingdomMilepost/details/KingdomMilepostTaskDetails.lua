

local KingdomMilepostTaskDetails = class("KingdomMilepostTaskDetails",  function( )
    return PopupBaseView:create()
end)

function KingdomMilepostTaskDetails:create(data, callback)
    local view = KingdomMilepostTaskDetails.new()
    view.callback = callback
    Drequire("game.KingdomMilepost.details.KingdomMilepostTaskDetails_ui"):create(view, 0)
    if view:initView(data) then
        return view
    end
    return nil
end

function KingdomMilepostTaskDetails:initView(data)
    self.data = data

    dump(data)
    self.ui.m_titleLabel:setString(getLang("683930")) --683930	任务详情
    
    
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("106228")) -- 106228=前往
    self.ui.m_gotoBtn:setVisible( data.gotype ~= nil )

    self.ui.m_icon:setSpriteFrame(data.icon..".png")
    self.ui.m_desLabel:setString(getLang(data.des, data.task_num, data.task_para))

    if  data.task_grade == nil or #data.task_grade == 0 then 
        self.ui.m_startGroup:setVisible(false)
        self.ui.m_progressC:setVisible(false)
        self.ui.m_proLabel:setVisible(false)
        self.ui.m_processNumLabel:setVisible(false)
    else
        self.progressGroup = Drequire("game.components.DoubleProgress").new()
        self.progressGroup:create(self.ui.m_process1, self.ui.m_process2, data.task_grade[2].min, data.task_grade[3].max)
        self.progressGroup:setProgress(data.process/data.task_num*100)
        self.ui.m_proLabel:setVisible(true)
        local pvalue = data.process/data.task_num*100
        if pvalue > data.task_grade[3].max then 
            pvalue = data.task_grade[3].max
        else
            pvalue = data.process/data.task_num*100
        end
        self.ui.m_proLabel:setString(tostring(math.floor(pvalue)).."%")
        self.ui.m_processNumLabel:setVisible(true)
        self.ui.m_processNumLabel:setString(string.join("","(",tostring(data.process)," / ",tostring(data.task_num),")"))
    end


    if data.total_star == nil then 
        data.total_star = 0
    end
    
    local starNum = data.starNum
    starNum = math.floor(data.process/data.task_num)

    for index = 2, 1,-1 do
        self.ui["m_starC"..index]:setVisible( index <= data.total_star) --处理星星编辑是否显示
        self.ui["m_star"..index]:setVisible( index <= starNum ) --处理星星是否获得
    end

    --倒计时
    if data.leftTime == nil or data.leftTime <= 0 then 
        self.ui.m_finishLabel:setString(getLang("4249604"))--4249604=已结束       
        self.ui.m_finishLabel:setVisible(true)
        self.ui.m_timeTag:setVisible(false)
        self.ui.m_timeLabel:setVisible(false)
    else
        self.ui.m_finishLabel:setVisible(false)
        self.ui.m_timeTag:setVisible(true)
        self.ui.m_timeLabel:setVisible(true)
        --开始计时
        self.ui.m_timeLabel:setString(CC_SECTOA(self.data.leftTime))
        self.entry = scheduleLuaScriptFunc(self, self.updateTime)
    end
    
    --先判定任务类型，看是否开启排行版 【此处只能硬编码，因为没有统一的任务类型系统或者排行榜系统】
    --更新奖励列表
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab1, getLang("42600014"))--42600014=奖励
    self.ui.m_randIndexLabel:setString(getLang("663516")) --663516=排名
    self.showRewardIcon = false

    --NEW_SERVER_POWER_RANK(33), 		    // 新服战力排行
    if data.task_type == "33" then 
        self.ui.m_tab2:setVisible(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab2, getLang("108103")) --108103=战力排行榜
        self.ui.m_rewardTips:setString(getLang("683934")) --683934	进入排行榜的玩家，可以领取奖励
        self.ui.m_rankNameLabel:setString(getLang("9440900")) --9440900=玩家
        self.ui.m_rewardRankList:setVisible(true)
        self.ui.m_rewardIconList:setVisible(false)

        --奖励列表
        self.ui:setTableViewDataSource("m_rewardRandTabView", data.rankRewards)
        
        --读取对应网络数据
        KingdomMilepostController.getInstance():reqRankData( data.task_type ,data.id, function (tbl)
            dump(tbl)
            if tbl.rank == nil then 
                --为什么这里要判断，因为数据可能来资源另外一个接口的记录数据
                tbl.rank = tbl.rankArr
                self.ui.m_selfData:setVisible(false)
                local oldSize = self.ui.m_rankTabview:getViewSize()
                self.ui.m_rankTabview:setViewSize(cc.size(oldSize.width,295))
            end
            for _, rv in pairs(tbl.rank) do
                rv.rankTypeFromKing = "33"
            end
            self.ui:setTableViewDataSource("m_rankTabview", tbl.rank)
            if tbl.selfrank == nil then 
                self.ui.m_selfNickname:setString(getLang("150290")) --150290=未上榜
                self.ui.m_selfIndexLabel:setVisible(false)
                self.ui.m_selfIndexIcon:setVisible(false)
            else
                local rankNum = tonumber(tbl.selfrank.rank)
                if rankNum <=3 then 
                    self.ui.m_selfIndexLabel:setVisible(false)
                    self.ui.m_selfIndexIcon:setVisible(true)
                    local iconName = "Alliance_Ranking"..tostring(rankNum+1)..".png"
                    self.ui.m_selfIndexIcon:setSpriteFrame(CCLoadSprite:call("loadResource", iconName))
                else
                    self.ui.m_selfIndexLabel:setVisible(true)
                    self.ui.m_selfIndexIcon:setVisible(false)
                    self.ui.m_selfIndexLabel:setString( tostring(rankNum) )
                end

                local pic = tbl.selfrank.u_info and tbl.selfrank.u_info.pic
                if not pic or pic == "0" then
                    pic = "g044.png"
                else
                    pic = pic .. ".png"
                end
                self.ui.m_selfAvatar:removeAllChildren()
            
                local picVer = tonumber(tbl.selfrank.u_info and tbl.selfrank.u_info.picVer or 0)
                local uid = tbl.selfrank.uid
                local picfraId = tbl.selfrank.u_info and tbl.selfrank.u_info.picfraId
                picfraId = picfraId or ""

                local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, pic, picfraId, picVer, 68)
                self.ui.m_selfAvatar:addChild(headIcon)
            

                local head = CCLoadSprite:call("createSprite", pic)
                head:setScale(0.5)
                self.ui.m_selfAvatar:addChild(head)
                self.ui.m_selfAvatar:setScale(0.7)
            
                local str = tbl.selfrank.u_info.name
                if tbl.selfrank.u_info.abbr and tbl.selfrank.u_info.abbr ~= "" then
                    -- str = "(" .. tbl.selfrank.u_info.abbr .. ") " .. str
                    str = string.join("","(" , tbl.selfrank.u_info.abbr , ") " , str)
                end
                self.ui.m_selfNickname:setString(str)
            end

        end)

    elseif data.task_type == "34" then 
        --ALLIANCE_POWER_RANK(34), 			// 联盟战力排行
        self.ui.m_tab2:setVisible(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab2, getLang("682700")..getLang("42804538")..getLang("45000316")) --682700=联盟 42804538=战斗力 45000316=排行榜
        self.ui.m_rewardTips:setString(getLang("683936")) --683936	满足条件的联盟所有成员，可以领奖
        self.ui.m_rankNameLabel:setString(getLang("682700")) --682700=联盟
        self.ui.m_rewardRankList:setVisible(true)
        self.ui.m_rewardIconList:setVisible(false)

        --rankReward        String         排行奖励1-1;rewardId|2-3;rewardId 这是网络数据
        --本地是rankRewards [ {}, {index="1-1", rewardId="222222"} ]
        self.ui:setTableViewDataSource("m_rewardRandTabView", data.rankRewards)

        --读取对应网络数据
        -- KingdomMilepostController.getInstance():reqAllianceRankData(self.updateAllianceRank)
        KingdomMilepostController.getInstance():reqRankData( data.task_type , data.id, function ( tbl )
            dump(tbl)
            if tbl.allianceRanking == nil then 
                tbl.allianceRanking = tbl.rankArr
                self.ui.m_selfData:setVisible(false)
                local oldSize = self.ui.m_rankTabview:getViewSize()
                self.ui.m_rankTabview:setViewSize(cc.size(oldSize.width,295))
            end
            for _, rv in pairs(tbl.allianceRanking) do
                rv.rankTypeFromKing = "34"
            end
            self.ui:setTableViewDataSource("m_rankTabview", tbl.allianceRanking)

            if tbl.selfRanking == nil then 
                self.ui.m_selfNickname:setString(getLang("108105")) --108105=未加入联盟
                self.ui.m_selfIndexLabel:setVisible(false)
                self.ui.m_selfIndexIcon:setVisible(false)
            else
                local selfR = tonumber( tbl.selfRanking )
                if selfR < 3 then 
                    self.ui.m_selfIndexLabel:setVisible(false)
                    self.ui.m_selfIndexIcon:setVisible(true)
                    local iconName = "Alliance_Ranking"..tostring(selfR+1)..".png"
                    self.ui.m_selfIndexIcon:setSpriteFrame(CCLoadSprite:call("loadResource", iconName))
                else
                    self.ui.m_selfIndexLabel:setVisible(true)
                    self.ui.m_selfIndexIcon:setVisible(false)
                    self.ui.m_selfIndexLabel:setString(tbl.selfRanking)
                end

                local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
                local allianceInfo = playerInfo:getProperty("allianceInfo")
                self.ui.m_selfNickname:setString(allianceInfo:getProperty("name"))

                self.ui.m_selfAvatar:removeAllChildren()
                self.ui.m_selfAvatar:setAnchorPoint(cc.p(0.5, 0.5))
                self.ui.m_selfAvatar:setContentSize(cc.size(100,100))

                local scaleP = 0.2
                local scaleN = 0.5
                local info_icon = allianceInfo:getProperty("icon")
                if info_icon==nil or info_icon=="" then
                    pic = CCLoadSprite:call("createSprite", "Allance_flay.png")
                    pic:setScale(scaleP)
                    self.ui.m_selfAvatar:addChild(pic)
                    pic:setPosition(100 * scaleN, 100 * scaleN)
                else
                    local mpic = info_icon .. ".png"
                    local flag = AllianceFlagPar:call("create", mpic)
                    local flagLayer = tolua.cast(flag, "cc.Layer")
                    flagLayer:setScale(scaleP)
                    self.ui.m_selfAvatar:addChild(flagLayer)
                    flagLayer:setPosition(100 * scaleN, 100 * scaleN)
                end
            end
        end)
    else  
        -- 1 默认的任务类型，没有排行榜
        self.ui.m_tab2:setVisible(false)
        self.ui.m_rewardTips:setString(getLang("683935")) --683935	满足条件的玩家，可以领取奖励
        self.showRewardIcon = true
        self.ui.m_rewardRankList:setVisible(false)
        self.ui.m_rewardIconList:setVisible(true)
        
        registerScriptObserver(self, self.updateRewardIcon, MSG_GET_REWARD_DETAIL_BACK)
        self:updateRewardIcon()
        if data.isReceived then 
            self.ui.m_getRewardBtn:setEnabled(false)
            self.ui.m_redPoint:setVisible(false)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_getRewardBtn, getLang("45005633"))--45005633=已领取
        else 
            self.ui.m_getRewardBtn:setEnabled((self.data.process/self.data.task_num)>=1)
            self.ui.m_redPoint:setVisible((self.data.process/self.data.task_num)>=1)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_getRewardBtn, getLang("561018"))--561018=领取
        end
    end

    self:onClickPage1()

    local function touchHandle(eventType, x, y)
        if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
     end
    
     self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
     self.ui.m_touchLayer:setTouchEnabled(true)

     local function touchHandle1(eventType, x, y)
        if eventType == "began" then
			return self:onTouchBegan1(x, y)
		elseif eventType == "moved" then
		else
			-- self:onTouchEnded(x, y)
		end
     end
     self.ui.m_touchLayer1:registerScriptTouchHandler(touchHandle1)
     self.ui.m_touchLayer1:setTouchEnabled(true)
     self.ui.m_touchLayer1:setSwallowsTouches(true)
    return true
end

function KingdomMilepostTaskDetails:updateRewardIcon()
    local  rewards = arrayToLuaTable(GlobalData:call("getCachedRewardData", self.data.rewardid))
    if  table.isNilOrEmpty(rewards) then
        unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
        registerScriptObserver(self, self.updateRewardIcon, MSG_GET_REWARD_DETAIL_BACK)
        GlobalData:call("shared"):call("requestRewardData", self.data.rewardid)
    else
        unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
        self.ui.m_rewardIconContent:removeAllChildren()
        -- local csize = self.ui.m_rewardRandTabView:getContentSize()
        local cellNum = math.floor(538 / 80)
        local curCell = 0
        for i, v in pairs(rewards) do
            local icon = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
            icon:refreshCell(v,0)
            icon:setAnchorPoint(0, 1)
            icon:setPositionX((i-1)*80)--(i-1)%cellNum*80)
            icon:setPositionY(curCell*-80)
            if i >= cellNum then curCell = curCell + 1 end
            self.ui.m_rewardIconContent:addChild(icon)
        end
    end
end

function KingdomMilepostTaskDetails:onClickPage1()
    self.ui.m_tab1:setEnabled(false)
    self.ui.m_tab2:setEnabled(true)

    self.ui.m_rewardTips:setVisible(true)
    self.ui.m_randIndexLabel:setVisible(false)
    self.ui.m_rankNameLabel:setVisible(false)

    self.ui.m_rewardGroup:setVisible(true)
    self.ui.m_rankGroup:setVisible(false)
end

function KingdomMilepostTaskDetails:onClickPage2()
    self.ui.m_tab1:setEnabled(true)
    self.ui.m_tab2:setEnabled(false)

    self.ui.m_rewardTips:setVisible(false)
    self.ui.m_randIndexLabel:setVisible(true)
    self.ui.m_rankNameLabel:setVisible(true)

    self.ui.m_rewardGroup:setVisible(false)
    self.ui.m_rankGroup:setVisible(true)
end

function KingdomMilepostTaskDetails:updateTime()
    if self.data.leftTime <= 0 then 
        -- 任务结束了
        unscheduleLuaScriptFunc(self.entry)
        self.ui.m_finishLabel:setString(getLang("4249604"))--4249604=已结束       
        self.ui.m_finishLabel:setVisible(true)
        self.ui.m_timeTag:setVisible(false)
        self.ui.m_timeLabel:setVisible(false)
    end

    self.ui.m_timeLabel:setString(CC_SECTOA(self.data.leftTime))
    self.data.leftTime = self.data.leftTime - 1
end

function KingdomMilepostTaskDetails:onTouchBegan(x, y)
	self.touchType = 0
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.touchType = 1
        self.touchPoint = ccp(x, y)
    end    
	return true
end

function KingdomMilepostTaskDetails:onTouchBegan1(x, y)
	self.touchType = 0
    if isTouchInside(self.ui.m_touchLayer1,x,y) then
        return true
    end    
	return false
end

function KingdomMilepostTaskDetails:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    if isTouchInside(self.ui.m_touchLayer,x,y) and self.touchType == 1 then
        self:call("closeSelf")
    end
end

function KingdomMilepostTaskDetails:onGotoClick()
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget( self.data.gotype, self.data.gotype_para)
end

function KingdomMilepostTaskDetails:onExit()
    if self.entry ~= nil then 
        unscheduleLuaScriptFunc(self.entry)
    end
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

function KingdomMilepostTaskDetails:onGetRewardClick()
    if self.callback ~= nil then 
        self.callback:subTaskRewardGettedHandle(self.data.id)
    end
    KingdomMilepostController.getInstance():getReqGetReward(self.data.stage, self.data.id, function()
        self.ui.m_getRewardBtn:setEnabled(false)
        self.ui.m_redPoint:setVisible(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getRewardBtn, getLang("45005633"))--45005633=已领取
        CCSafeNotificationCenter:call("postNotification", "KingdomMilepostSubTaskRewardGetted", self.data.id)
    end)
end

return KingdomMilepostTaskDetails