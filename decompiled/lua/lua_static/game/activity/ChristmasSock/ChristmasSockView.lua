local ChristmasSockView = class("ChristmasSockView", PopupBaseView)
local ChristmasSockCell = class("ChristmasSockCell", cc.TableViewCell)

function ChristmasSockCell:create(listNode)
    local cell = ChristmasSockCell.new(listNode)
    Drequire("game.activity.ChristmasSock.ChristmasSockCell_ui"):create(cell, 0)
    return cell
end

function ChristmasSockCell:ctor()
    self.m_data = {}
    self.ctrl = require("game.activity.ChristmasSock.ChristmasSockController").getInstance()
    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then	
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
    self.skins = {"shengdanwa03.png","shengdanwa04.png","shengdanwa05.png"}
    self.aniName = {"redSock","greenSock","yellowSock"}
    -- 打点
    LogController:postEventLog("BI_CHARISTMAS_SOCK_PANEL", {uid=PlayerInfoController:getUid(), time=getTimeStamp()})
end

function ChristmasSockCell:showSpine(type)
    local function CallBack(event)
        if event.animation == "XZ" and event.type == "complete" then 
            self.animationObj:setAnimation(0, "DJ", true)
        end
    end
	local utils = cc.FileUtils:getInstance()
	local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
	local json = dpath..self.aniName[type]..".json"
    local atlas = dpath.."sk_"..self.aniName[type]..".atlas"
	if utils:isFileExist(json) and utils:isFileExist(atlas) then
		self.animationObj = IFSkeletonAnimation:call("create", json, atlas)
		MyPrint("animationObj added is ok ani_name  ","DJ")
		self.ui.m_cardSp:addChild(self.animationObj,65535)
		self.animationObj:setPosition(ccp(0.5,0.5))
        self.animationObj:setToSetupPose()
        self.animationObj:setAnimation(0, "DJ", true)
        self.animationObj:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
    else
        local icon = CCLoadSprite:call("createSprite", self.skins[type])
        icon:setAnchorPoint(ccp(0.5, 0.5))
        self.ui.m_cardSp:addChild(icon)
        icon:setPosition(0,0)
	end
end

function ChristmasSockCell:refreshCell(data,index,type)
    self:showSpine(type)
	if self.ctrl:isInAlliance() == 0 then
		return
	end
	self.m_data = data
	self.index = index
    self.m_select = false
    --self.ui.m_nameLab:setString("")
end

function ChristmasSockCell:onEnter()
    registerScriptObserver(self, self.refreshSelect, "GodGift.SelectDone")
end

function ChristmasSockCell:onExit()
    unregisterScriptObserver(self, "GodGift.SelectDone")
end

function ChristmasSockCell:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_touchNode, x, y) then
        self.m_touchPoint = ccp(x, y)
        return true
    end
end

function ChristmasSockCell:onTouchEnded(x, y)
    if isTouchInside(self.ui.m_touchNode, x, y) and self.m_touchPoint~= nil and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) then
		if self.ctrl:isInAlliance() == 0 then
			return
		end
        if self.m_select then
            self:openView()
            self.m_select = false
            self.animationObj:setAnimation(0, "DJ", true)
        end
        CCSafeNotificationCenter:postNotification("RESET")
        self.m_select = not self.m_select
        self.animationObj:setAnimation(0, "XZ", true)
    end
end
-- 打开领取界面
function ChristmasSockCell:openView()
    if self.ctrl.m_receiveGiftCount >= self.ctrl.m_maxDailyGift then
        LuaController:flyHint("", "", getLang("52665522"))
        return
    end
    if self.ctrl.m_sendGiftCount < self.ctrl.m_maxDailyGift and self.ctrl.m_receiveGiftCount >= self.ctrl.m_sendGiftCount then
        LuaController:flyHint("", "", getLang("52665521"))
        return
    end
  
    self.ctrl:reqGetGift(self.m_data,self.m_data.uuid)
end
-- 设置选中状态
function ChristmasSockCell:setSelect(state)
    self.m_select = state
end

function ChristmasSockView:create(viewSize)
    CCLoadSprite:doResourceByCommonIndex(101,true)
    CCLoadSprite:call("loadDynamicResourceByName", "hero")
    local view = ChristmasSockView.new()
    Drequire("game.activity.ChristmasSock.ChristmasSockView_ui"):create(view, 1, viewSize)
    if view:initView() then return view end
end

function ChristmasSockView:ctor()
    self.ctrl = require("game.activity.ChristmasSock.ChristmasSockController").getInstance()
end

function ChristmasSockView:onEnter()
    registerScriptObserver(self, self.updateView, "CHRISTMAS_SOCK_INFO") 
    registerScriptObserver(self, self.onSendSockSuccess, "SEND_SOCK_SUCCESS") 
    registerScriptObserver(self, self.updateTaskRed, "UPDATE_TASK_RED") 
    registerScriptObserver(self, self.onResetCellState, "RESET") 
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
        self:updateTime(dt)
            end, 1, false))
    self:updateTime(0)
end

function ChristmasSockView:onExit()
    unregisterScriptObserver(self, "CHRISTMAS_SOCK_INFO")
    unregisterScriptObserver(self, "SEND_SOCK_SUCCESS")
    unregisterScriptObserver(self, "RESET")
    unregisterScriptObserver(self, "UPDATE_TASK_RED")
    self:closeSchedule()
end

function ChristmasSockView:initView()
    local delegate = {}
    self.CellTbl = {}
    self.m_giftMaxCount = 12
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end
    self.ui.m_listNode:setContentSize(self.ui.m_listNode:getContentSize())
    local size =self.ui.m_listNode:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_listNode:addChild(self.m_tableView)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang("52665508")) -- 挂上圣诞袜
    
    self.ctrl:requestInfo()-- 界面数据
    self.ui.m_lbTime:setColor(cc.c3b(255,196,0))
    self.ui.m_giftDes:setColor(cc.c3b(255,196,0))
    self.ui.m_leftCount:setColor(cc.c3b(255,196,0))
    self.ui.m_titleTxt:setString(getLang("52665503")) -- 标题
    self.ui.m_giftDes:setString(getLang("52665506"))  -- 选择想要的礼物
    self.ui.m_haveDes:setString(getLang("52665507"))  -- 拥有
    --self.ui.m_lbDes:setString(getLang("52665507", self.ctrl.m_sockCount))

    self.m_rewardScoreArr = {
        self.ui.m_rewardScore1,
        self.ui.m_rewardScore2,
        self.ui.m_rewardScore3,
        self.ui.m_rewardScore4,
    }
    self.m_rewardBoxArr = {
        self.ui.m_rewardBox1,
        self.ui.m_rewardBox2,
        self.ui.m_rewardBox3,
        self.ui.m_rewardBox4,
    }
    tolua.cast(self.ui.m_progressBar, "cc.ProgressTimer")
    self.m_giftType = {1,2,3,1,3,1,2,3,2,3,1,2}
    self:showSpine()
    return true
end
-- 背景动画
function ChristmasSockView:showSpine()
    self.ui.m_background:setVisible(false)
	local utils = cc.FileUtils:getInstance()
	local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
	local json = dpath .."charistmasSockBg.json"
    local atlas = dpath .. "sk_christmasSockBg.atlas"
	if utils:isFileExist(json) and utils:isFileExist(atlas) then
		self.animationObj = IFSkeletonAnimation:call("create", json, atlas)
		self.ui.m_bgNode:addChild(self.animationObj,65535)
		self.animationObj:setPosition(ccp(0.5,0.5))
        self.animationObj:setToSetupPose()
        self.animationObj:setAnimation(0, "animation", true)
    else
        self.ui.m_background:setVisible(true)
	end
    local json = dpath .."damage.json"
    local atlas = dpath .. "sk_damage.atlas"
	if utils:isFileExist(json) and utils:isFileExist(atlas) then
		self.damageAin = IFSkeletonAnimation:call("create", json, atlas)
		self.ui.m_rootNode:addChild(self.damageAin)
		self.damageAin:setPosition(cc.p(self.ui.m_bgNode:getPositionX()-60,self.ui.m_bgNode:getPositionY()+110))
        self.damageAin:setToSetupPose()
        self.damageAin:setVisible(false)
	end
end
-- 刷新任务
function ChristmasSockView:updateTask()
    local totalScore = tonumber(self.ctrl.m_scoreBoxList[#self.ctrl.m_scoreBoxList].score)
    local percent = self.ctrl.m_currentScore / totalScore * 100
    self.ui.m_progressBar:setPercentage(percent)
    self.ui.m_progressLab:setString(self.ctrl.m_currentScore.."/"..totalScore)
    self:updateTaskRed()
    local params = self.ctrl.m_scoreBoxList
    if params then
        for index, value in ipairs(params) do
            if index > #self.m_rewardScoreArr then
                break;
            end
            CCCommonUtilsForLua:call("setSpriteGray", self.m_rewardBoxArr[index], false)
            self.m_rewardScoreArr[index]:setString(value.score)
            if value.status == "1" then
                self.m_rewardBoxArr[index]:setSpriteFrame(CCLoadSprite:call("loadResource", "quest_box.png"))
                self.m_rewardBoxArr[index]:setScale(0.5)
            else
                self.m_rewardBoxArr[index]:setSpriteFrame(CCLoadSprite:call("loadResource", "item302.png"))
                CCCommonUtilsForLua:call("setSpriteGray", self.m_rewardBoxArr[index], true)
            end
            self.m_rewardBoxArr[index]:removeAllChildren()
            self.ui["m_rewardNode"..index]:setPositionX(self.ui.m_rewardNode:getContentSize().width * (value.score/totalScore))
            if atoi(self.ctrl.m_currentScore) >= atoi(value.score) and value.status ~= "1" then -- 已达到未领取
                self:addParticle(self.m_rewardBoxArr[index])     
                self.m_rewardBoxArr[index]:setSpriteFrame(CCLoadSprite:call("loadResource", "item302.png"))    
                CCCommonUtilsForLua:call("setSpriteGray", self.m_rewardBoxArr[index],false)    
            end
        end
    end
end
-- 刷新界面
function ChristmasSockView:updateView()
    self.m_giftCount = #self.ctrl.m_giftList > self.m_giftMaxCount and self.m_giftMaxCount or #self.ctrl.m_giftList
   --刷新礼物列表
   self.m_tableView:reloadData()
   -- 剩余道具数量
   local count = 0
   local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.ctrl.m_christmasSockItemId))
   if toolInfo then
        count = toolInfo:call("getCNT")
        self.ui.m_toolSp:setSpriteFrame(CCLoadSprite:call("loadResource", toolInfo:getProperty("icon") .. ".png"))
        CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_itemIconSp, 50, true)
   end
   self.ui.m_haveNum:setString(count)
   -- 今日剩余礼物次数
   local maxReceiveCount = self.ctrl.m_sendGiftCount >= self.ctrl.m_maxDailyGift and self.ctrl.m_maxDailyGift or self.ctrl.m_sendGiftCount
   local giftCount = maxReceiveCount - self.ctrl.m_receiveGiftCount
   self.ui.m_leftCount:setString(getLang("52665509",giftCount))
   self:updateTask()
end
-- 刷新任务红点
function ChristmasSockView:updateTaskRed()
    self.ui.m_redDot:setVisible(self.ctrl:getTaskRed()> 0 and true or false)
end
---活动倒计时
function ChristmasSockView:updateTime(dt)
	if not self.ctrl.m_endTime then return end
	 local leftTime = self.ctrl.m_endTime/1000 -  getWorldTime()
	if leftTime > 0 then
		self.ui.m_lbTime:setString(getLang("52665504").."  "..CC_SECTOA(leftTime))
	else
		self.ui.m_lbTime:setString(getLang("41576280"))
        --self:closeSchedule()
	end
end
-- 赠送圣诞袜成功回调
function ChristmasSockView:onSendSockSuccess()
    self:updateView()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/skinparticle/"  
    local particle = ParticleController:call("createParticleForLua", rootPath.."feixing.plist")
    if particle then 
        particle:setContentSize(cc.size(9999, 9999))
        particle:setPosition(cc.p(self.ui.m_getBtn:getPositionX(),self.ui.m_getBtn:getPositionY()))
        self.ui.m_rootNode:addChild(particle)
    end
    local moveto = cc.MoveTo:create(1, cc.p(self.ui.m_bgNode:getPositionX()-50,self.ui.m_bgNode:getPositionY()+100))
    local callFunc = cc.CallFunc:create(function ( ... ) 
        if self.damageAin then
            self.damageAin:setAnimation(0, "animation", false)
            self.damageAin:setVisible(true)
            LuaController:flyHint("", "", getLang("101004"))
        end
        particle:removeFromParentAndCleanup()
    end)
    local sequence = cc.Sequence:create(moveto,callFunc)
    particle:runAction(sequence)
end
-- 宝箱可领取特效
function ChristmasSockView:addParticle(parent)
    -- 显示可领取特效
    local prefix = "Feedback_"
    local count = 4
    for i = 2, count do
        local particle = ParticleController:call("createParticle", prefix .. i)
        particle:setPositionType(1)
        particle:setContentSize(cc.size(1000, 1000))
        particle:setPosition(cc.p(80,50))
        parent:addChild(particle)
    end
    local particle2 = ParticleController:call("createParticle", "Feedback_1")
    particle2:setContentSize(cc.size(1000, 1000))
    particle2:setPositionType(1)
    particle2:setPosition(cc.p(20,50))
    parent:addChild(particle2)
end
-- 重置袜子选中状态
function ChristmasSockView:onResetCellState()
    for k, v in pairs(self.CellTbl) do
        v:setSelect(false)
    end
end

function ChristmasSockView:closeSchedule()
	-- body
	if  self.entry then
		self:getScheduler():unscheduleScriptEntry( self.entry)
        self.entry = nil
	end
end

function ChristmasSockView:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > self.m_giftCount then return end
    local  cell = ChristmasSockCell:create(self.ui.m_listNode) 
    if cell then
        cell:refreshCell(self.ctrl.m_giftList[luaIdx],luaIdx,self.m_giftType[luaIdx])
        self.CellTbl[luaIdx] = cell
    end
	return cell
end

function ChristmasSockView:numberOfCellsInTableView()
    return math.ceil(self.m_giftCount / 4)
end

function ChristmasSockView:numberOfGridsInCell()
    return 4
end

function ChristmasSockView:gridSizeForTable()
    return 140, 120
end
-- 领取记录
function ChristmasSockView:onRecordClick()
    if self.ctrl:isInAlliance() == 0 then
		return
	end
   self.ctrl:getRecord()
end
-- 加道具资源
function ChristmasSockView:onAddResBtnClick()
    if self.ctrl:isInAlliance() == 0 then
		return
	end
  
    self.ctrl:getTasks()-- 任务数据
end
-- 挂圣诞袜
function ChristmasSockView:onHangSockClick()
    if self.ctrl:isInAlliance() == 0 then
		return
	end
     -- 道具数量
    local count = 0
    local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.ctrl.m_christmasSockItemId))
    if toolInfo then
        count = toolInfo:call("getCNT")
    end
    if count <= 0 then
        LuaController:flyHint("", "", getLang("9711429"))
        return
    end
    local view = Drequire("game.activity.ChristmasSock.ChristmasSockSendGiftView"):create()
	PopupViewController:addPopupView(view)
end

function ChristmasSockView:onGetReward1()
    self:onGetReward(1)
end

function ChristmasSockView:onGetReward2()
    self:onGetReward(2)
end

function ChristmasSockView:onGetReward3()
    self:onGetReward(3)
end

function ChristmasSockView:onGetReward4()
    self:onGetReward(4)
end

function ChristmasSockView:onGetReward(index)
    local data = self.ctrl.m_scoreBoxList[index]
    if data then
        if atoi(self.ctrl.m_currentScore) >= atoi(data.score) and data.status == "0" then
            -- 可以领取且未领取
            self.ctrl:getScoreBox(atoi(data.score))
        else
            local rwdData = self:getDataTable(data.rewardId)
            if table.isNilOrEmpty(rwdData) then
                return
            end
            local view = Drequire("commonView.RewardListShowView"):create({rewardId = data.reward, reward = rwdData, btnName = getLang("101274"), titleName = getLang("102139"), extReward = data.extReward})
            if not view then 
                return 
            end
            view:setRateBtnStatus(false)
            PopupViewController:call("addPopupView", view)
        end
    end
end

function ChristmasSockView:onClickHelp()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("52665505"))
    PopupViewController:addPopupView(view)
end

function ChristmasSockView:getDataTable( rewardId )
    local rwdData = {}
	if rewardId  then
		rwdData = GlobalData:call("getCachedRewardData", rewardId)
		rwdData = arrayToLuaTable(rwdData)
		if not table.isNilOrEmpty(rwdData) then
			self.m_rwdData = rwdData
		else
			self.m_needRequstReward = true
		end
	end
	return rwdData
end
return ChristmasSockView