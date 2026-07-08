local KingdomWarDiceView =
    class(
    "KingdomWarDiceView",
    function()
        return PopupBaseView:create()
    end
)

function KingdomWarDiceView:create(actId)
    CCLoadSprite:call("loadDynamicResourceByName", "dice_face")
    local view = KingdomWarDiceView.new()
    Drequire("game.activity.KingdomWar.KingdomWarDiceView_ui"):create(view, 1)
    if view:initView(actId) then
        return view
    end
end

function KingdomWarDiceView:initView(actId)
    -- if CCCommonUtilsForLua:call("checkBeIphoneX") then
    --     local _height = 10
    --     self.ui.m_nodeActive:setContentSize(
    --         cc.size(self.ui.m_nodeActive:getContentSize().width, self.ui.m_nodeActive:getContentSize().height - _height)
    --     )
    --     self.ui.m_nodeActive:setPositionY(self.ui.m_nodeActive:getPositionY() - _height)
    -- end
    self.actId = actId
    self.showTask = false
    self.isDouble = false
    self.diceCtl = require("game.FestivalActivities.FestivalActivitiesDiceController").getInstance()

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_throwBtn, getLang("550084"))
    
    local _touchLayer = cc.Layer:create()
    self:addChild(_touchLayer)
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "ended" then
            self:onTouchEnded(x, y)
        end
    end
    _touchLayer:registerScriptTouchHandler(touchHandle)
    _touchLayer:setTouchEnabled(true)
    _touchLayer:setSwallowsTouches(false)

    -- 双倍按钮粒子
    local tblParticle = {
        {"shaizi_qizi1"},
        {"shaizi_qizi2"}
    }
    for i, v in ipairs(tblParticle) do
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local plistPath = rootPath .. "skinparticle/" .. v[1] .. ".plist"
        local particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
            particle:setContentSize(999999, 9999999)
            if v[1] == "shaizi_qizi1" then
                self.ui.m_doublePar1:addChild(particle)
            elseif v[1] == "shaizi_qizi2" then
                self.ui.m_doublePar2:addChild(particle)
            end
        end
    end
    self:updateUI()
    self:initChessboard()

    return true
end

function KingdomWarDiceView:onEnter()
    -- local function callback()
    --     self:getDiceNum()
	-- end
	-- local handler = self:registerHandler(callback)
    -- CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_RRFERSH_DICE")
    
    local function callback1(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:updateUI()
		end
	end
	local handler1 = self:registerHandler(callback1)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_FESTIVAL_ACTIVITIES_DATA")
    
    local function callback2()
        self.chessboard:setContentOffset(self.topOffset)
	end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "MSG_DICE_BACK_TO_START")
end

function KingdomWarDiceView:onExit()
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_RRFERSH_DICE")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_DICE_BACK_TO_START")
end

function KingdomWarDiceView:updateUI()
    local data = self.diceCtl:getData(self.actId)
    self:initTask(data.missionArray)

    self.ui.m_titleLabel1:setString(getLang("550082")..data.curRound)
    self.ui.m_titleLabel2:setString(getLang("550083")..data.totalTimes)
    self.ui.m_throwNum:setString(getLang("550085")..data.curTimes)
    if data.curTimes <= 0 then
        self.ui.m_throwBtn:setEnabled(false)
    end
    
    local nextDoubleTime = data.nextDoubleTime/1000
    if nextDoubleTime ~= 0 then
        local now = getTimeStamp()
        if now < nextDoubleTime then
            self.isDouble = false
            self.ui.m_doubleBtn:setEnabled(false)
            self.ui.m_doublePar1:setVisible(false)
            self.ui.m_doublePar2:setVisible(false)
            self.ui.m_doubleTimeNode:setVisible(true)
            self.ui.m_doubleTimeLabel:setString(format_time(nextDoubleTime - now))
        end
    end
    if atoi(data.avaSend) > 0 then
        self.ui.m_redDot:setVisible(true)
        self.ui.m_giftNum:setString(data.avaSend)
    end
end

function KingdomWarDiceView:initChessboard()
    local _scrollSize = self.ui.m_chessScroll:getContentSize()
    local _scrollView = cc.ScrollView:create()
    _scrollView:setViewSize(_scrollSize)
    _scrollView:setDirection(kCCScrollViewDirectionVertical)
    self.ui.m_chessScroll:addChild(_scrollView)

    local _node = Drequire("game.activity.KingdomWar.KingdomWarDiceChessboardLayer"):create(self.actId)
    local _nodeHeight = _node:getContentSize().height
    _scrollView:addChild(_node)
    _scrollView:setContentSize(cc.size(_scrollSize.width, _nodeHeight))
    _scrollView:setContentOffset(cc.p(0, _scrollSize.height - _nodeHeight))
    self.topOffset = _scrollView:getContentOffset()
    _scrollView:setTouchEnabled(_scrollSize.height < _nodeHeight)
    self.chessboard = _scrollView
    local data = self.diceCtl:getData(self.actId)
    if data.curBox then
        local rows = 0
        if data.curBox < 6 then
            rows = 1
        elseif data.curBox % 6 == 0 then
            rows = math.floor(data.curBox / 6) * 2
        elseif data.curBox % 6 >= 1 then
            rows = math.floor(data.curBox / 6) * 2 + 1
        end
        if rows > 3 then
            _scrollView:setContentOffset(cc.p(0, self.topOffset.y + (rows - 3) * 117))
        end
    end
end

function KingdomWarDiceView:initTask(param)
    local data = {}
    for k, v in pairs(param) do
        if CCCommonUtilsForLua:getPropById(v.missionId, "show") == "1" then
            table.insert(data, v)
        end
    end
    self.ui:setTableViewDataSource("m_taskList", data)
end

function KingdomWarDiceView:onClickClose()
    PopupViewController:call("removePopupView", self)
end

function KingdomWarDiceView:onClickDouble()
    if self.showTask then return end
    if self.isDouble then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("550111"))
    else
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("550110"))
    end
    self.isDouble = not self.isDouble
    self.ui.m_doublePar1:setVisible(self.isDouble)
    self.ui.m_doublePar2:setVisible(self.isDouble)
end

function KingdomWarDiceView:onClickthrow()
    if self.showTask then return end
    self.ui.m_throwBtn:setEnabled(false)
    self.diceCtl:reqDice(self.actId, self.isDouble)
    
    -- 骰子动画
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json = rootPath .. "dice.json"
    local atlas = rootPath .. "sk_kingdomWar_dice.atlas"
    if cc.FileUtils:getInstance():isFileExist(json) and cc.FileUtils:getInstance():isFileExist(atlas) then
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then
            animationObj:setToSetupPose()
            animationObj:setAnimation(0, "kaishi", false)
            animationObj:registerSpineEventHandler(function(event) self:diceCompleteHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)
            self.ui.m_diceNode:addChild(animationObj)
            self.m_diceObj = animationObj
            Dprint("KingdomWarDiceView start animation")
        end
    end
    local uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
    local now = getTimeStamp()
	local des = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "desc_info")
end

function KingdomWarDiceView:getDiceNum()
    self.scoreDice = self.diceCtl:getData(self.actId).scoreDice
    self.curTimes = self.diceCtl:getData(self.actId).curTimes
    self.rewardArr = self.diceCtl:getData(self.actId).rewardArr
    -- dump(self.scoreDice, "KingdomWarDiceView:getDiceNum")
    if self.scoreDice and self.m_diceObj then
        self.ui.m_diceParNode:removeAllChildren()
        local tblParticle = {
            {"sz_shaizi_1"},
            {"sz_shaizi_2"},
            {"sz_shaizi_3"},
            {"sz_shaizi_4"},
            {"sz_shaizi_5"}
        }
        for i, v in ipairs(tblParticle) do
            local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
            local plistPath = rootPath .. "skinparticle/" .. v[1] .. ".plist"
            local particle = ParticleController:call("createParticleForLua", plistPath)
            if particle then
                particle:setContentSize(999999, 9999999)
                self.ui.m_diceParNode:addChild(particle)
                particle:setPositionY(-70)
            end
        end
        self.m_diceObj:setToSetupPose()
        self.m_diceObj:setAnimation(0, "shaizi0"..self.scoreDice, false)
    end
end

function KingdomWarDiceView:diceCompleteHandler(event)
    -- dump(event.animation, "KingdomWarDiceView:diceCompleteHandler:")
    if event.animation == "kaishi" then
        self.m_diceObj:setAnimation(0, "Loop", true)
        -- self:getDiceNum()
    elseif event.animation == "Loop" then
        self:getDiceNum()
    elseif event.animation ~= "Loop" and event.animation ~= "kaishi" then
        self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt)
            if self.ui.m_throwBtn then
                if self.curTimes > 0 then
                    self.ui.m_throwBtn:setEnabled(true)
                end
                if self.rewardArr then
                    createTableFlyReward(self.rewardArr, false)
                end
            end
			if self.m_entryId then
				self:getScheduler():unscheduleScriptEntry(self.m_entryId)
				self.m_entryId = nil
			end
		end, 0.8 * self.scoreDice, false)
        self.m_diceObj:setVisible(false)
        self.ui.m_diceNode:removeAllChildren()
        -- 通知棋子跳动
        local dict = CCDictionary:create()
        dict:setObject(CCInteger:create(self.scoreDice), "jumpNum")
        CCSafeNotificationCenter:postNotification("MSG_CHESS_JUMP", dict)
    end
end

function KingdomWarDiceView:onClickGift()
    local view = Drequire("game.activity.KingdomWar.KingdomWarDiceGiveView"):create(self.actId)
    PopupViewController:call("addPopupView", view)
end

function KingdomWarDiceView:onTouchBegan(x, y)
    
     
    return true
end

function KingdomWarDiceView:onTouchEnded(x, y)
    if isTouchInside(self.ui.m_taskArrow, x, y) then
        if self.showTask then
            self.ui.m_taskNode:setPositionY(self.ui.m_taskTitleBg:getContentSize().height*2)
            self.ui.m_taskArrow:setFlippedY(true)
            self.showTask = false
           
          
        else
            self.ui.m_taskNode:setPositionY(self.ui.m_taskBg:getContentSize().height)
            self.ui.m_taskArrow:setFlippedY(false)
            self.showTask = true           

        end
    end
    if not isTouchInside(self.ui.m_taskBg, x, y) and self.showTask then
        self.ui.m_taskNode:setPositionY(self.ui.m_taskTitleBg:getContentSize().height*2)
        self.ui.m_taskArrow:setFlippedY(true)
        self.showTask = false
    end

    self.ui.m_btnMask:setVisible(self.showTask == false)
    if  self.showTask == false then

         local offset = self.ui.m_taskList:getViewSize().height - self.ui.m_taskList:getContentSize().height 
         self.ui.m_taskList:setContentOffset(cc.p(0,offset))          
    end


end

return KingdomWarDiceView
