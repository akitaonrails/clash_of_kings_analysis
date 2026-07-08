
local HolyLandMatchView = class("HolyLandMatchView", function()
	return PopupBaseView:create()
end)

function HolyLandMatchView:create(data)
    local view = HolyLandMatchView.new()
    Drequire("game.holyland.ui.HolyLandMatch_ui"):create(view, 1)
    view:initView(data)
	return view
end

function HolyLandMatchView:ctor()
  
end

function HolyLandMatchView:initView(data)
    self:initTouchLayer()
	self.m_time = tonumber(data.mainEndTime)/1000
	--self:call("setModelLayerOpacity", 10)
    --self:setHDPanelFlag(true)
    self:initTitles()
	self.ui.m_stageLab:setString(getLang("80000021"))
	--self.ui.m_desLab:setString(getLang("53107838"))
    self.ui.m_desLab1:setString(getLang("53107922"))
    self.ui.m_desLab2:setString(getLang("53107923"))
    self.ui.m_desLab3:setString(getLang("53107924"))

    local width1 = self.ui.m_desLab1:getContentSize().width
    local width2 = self.ui.m_desLab2:getContentSize().width
    local width3 = self.ui.m_desLab3:getContentSize().width

    self.ui.m_labNode:setContentSize(cc.size(width1+width2+width3))
    self.ui.m_desLab1:setPositionX(0)
    self.ui.m_desLab2:setPositionX(width1)
    self.ui.m_desLab3:setPositionX(width1 + width2)
    self.ui.m_underLine:setPositionX(width1)
    self.ui.m_underLine:setContentSize(cc.size(width2,1))
    self.ui.m_goBtn:setContentSize(cc.size(width2 + 20,self.ui.m_desLab2:getContentSize().height + 20))
    self.ui.m_goBtn:setPositionX(width1)
    
    self.m_arrData = {}
	local list = {}
    local data = HolyLandController.getInstance():getConfigModel():getSanReward()
	for key, v in pairs(data) do
		if table.isNilOrEmpty(self.m_arrData[tonumber(v.type)]) then
			self.m_arrData[tonumber(v.type)] = {}
			table.insert(self.m_arrData[tonumber(v.type)],v)
		else
			table.insert(self.m_arrData[tonumber(v.type)],v)
		end
		local rewards = GlobalData:call("getCachedRewardData", v.free_reward)
        if not rewards then
           table.insert(list,v.reward)
        end
		
	end


	if #list > 0 then
		GlobalData:call("shared"):call("requestMultiRewardData", list)
	end

    local params = {}
    params.tblParticles ={"tx_xue_shapan.plist"}
    params.tblPositions = {cc.p(0,0),cc.p(0,0)}
    params.isCreateNewParNode = true
    params.scale =1
    local par = createParticlesNode(params)
    self.ui.m_labelTitle2:addChild(par)

	local _winSize = cc.Director:getInstance():getIFWinSize()
	self:setContentSize(_winSize)

   
   
    return true
end

function HolyLandMatchView:initTitles()
    local span = 10
    local totalWidth = 0
    self.ui.m_labelTitle1:setString(getLang("52803108"))
    local sz1 = self.ui.m_labelTitle1:getContentSize()
    totalWidth = totalWidth + sz1.width
    self.ui.m_labelTitle2:setString("Battle for Scanctuary")
    self.ui.m_labelTitle2:setString(getLang("53107839"))
    local sz2 = self.ui.m_labelTitle2:getContentSize()
    totalWidth = totalWidth + sz2.width
    local sz3 = self.ui.m_pHelpBtn:getContentSize()
    totalWidth = totalWidth + sz3.width
    totalWidth = totalWidth + span * 2

    local screenSize = cc.Director:getInstance():getVisibleSize()
    local margin = (screenSize.width - totalWidth) / 2
    local currX = margin
    self.ui.m_labelTitle1:setPositionX(currX)
    currX = currX + sz1.width + span
    self.ui.m_labelTitle2:setPositionX(currX)
    currX = currX + sz2.width + span
    self.ui.m_pHelpBtn:setPositionX(currX)
end

function HolyLandMatchView:initTouchLayer()
    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            --self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end

    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
end

function HolyLandMatchView:onTouchBegan(x,y)
	return true
end

function HolyLandMatchView:onTouchEnded(x,y)
	if not touchInside(self.ui.m_touchNode, x, y) then
		self:closeSelf()
	end
end

function HolyLandMatchView:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function HolyLandMatchView:onHelpClick()
    local HolyLandFAQView = Drequire("game.holyland.ui.HolyLandFAQView")
    local view = HolyLandFAQView:create()
    PopupViewController:call("addPopupView", view)
end

function HolyLandMatchView:onClickGoTo()
    PopupViewController:call("removePopupView", self)
    local view = Drequire("game.rank.PlayerRankListViewNew"):create(1)
    --PopupViewController:addPopupInView(view,true,false,false,true,4)
    PopupViewController:call("addPopupInView", view)
end

function HolyLandMatchView:onRewardClick()
    print("onRewardClick")
    local view = Drequire("game.holyland.ui.HolyLandRewardView"):create(self.m_arrData)
    PopupViewController:addPopupView(view)

end

function HolyLandMatchView:onEnter()
	--registerScriptObserver(self, self.onWarSituation, "sanctuaryCross.warSituation")
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
	self.hasInit = true
	self:update()
end

function HolyLandMatchView:onExit()
	--unregisterScriptObserver(self, "sanctuaryCross.warSituation")
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function HolyLandMatchView:update()
    if not self.hasInit then
        return
    end
    local curTime = getTimeStamp()    
    if curTime >= self.m_time then
        -- 结束
        self.hasInit = false
        --
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        --self:call("closeSelf")
        return
    elseif curTime < self.m_time then
        -- 剩余时间
        self.ui.m_timeLbl:setString(format_time(self.m_time - curTime))
    end
end

return HolyLandMatchView