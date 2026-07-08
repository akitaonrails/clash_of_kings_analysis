local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
local HolyLandBPView = class("HolyLandBPView",
	function()
		return PopupBaseView:create()
	end
)

HolyLandBPView.__index = HolyLandBPView

function HolyLandBPView:create(actId,data)
	local view = HolyLandBPView.new()
	Drequire("game.holyland.bp.HolyLandBPView_ui"):create(view, 1)
	self.actId = actId;
	self.m_data = data
	self.actBlessingCtl = require("game.holyland.bp.HolyLandBPCtl").getInstance()

	if view:initView() then
		return view
	else
		return nil
	end
end

function HolyLandBPView:ctor()
	self.m_tab = 0;
	self.arrLevelTasks = {} --等级任务
	self.arrDailyTasks = {} --每日任务
	self.arrPeriodicTasks = {} --每期任务
	self.curLevel = 0 --当前等级
	self.curExp = 0 --当前经验
	self.curMaxExp = 0 --当前等级总经验
	self.endTime = 0 --活动结束时间
	self.m_arrRewardIds = {} --所有的奖励列表
	self.giftInfo = {} --解锁高级档位需要充值的礼包信息
	self.unlockBP1 = false --高级档位是否解锁
	self.unlockBP2 = false --超级档位是否解锁
	self.isExistReward1 = false --是否存在可以领取的奖励
	self.isExistReward2 = false
	self.isExistDailyTaskReward = false
	
	self.showAni = false --展示升级动画
	self.keeyPos1 = false --tableview是否保持位置
	self.keeyPos2 = false
	
	self.originalHeight = 507

	CCLoadSprite:call("loadDynamicResourceByName", "ActivityBlessing_face")
	CCLoadSprite:call("loadDynamicResourceByName", "CivilizationCarnival_face")
	CCLoadSprite:call("loadDynamicResourceByName", "Common_3")
	CCLoadSprite:call("loadDynamicResourceByName", "RamadanTheme2024_face")
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_01")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_03")
end

function HolyLandBPView:onEnter()
	registerScriptObserver(self, self.updateView, "MsgActivityHolyLandGetData")
	registerScriptObserver(self, self.refreshGiftBoxStatus, GOLDEXCHANGE_SHOW_COMMAND)
	registerScriptObserver(self, self.paySucc, "MsgActivityBlessingPaySucc")
	registerScriptObserver(self, self.getTasksRewardSucc, "MsgActivityBlessingGetTasksRewardSucc")
	registerScriptObserver(self, self.getLevelRewardSucc, "MsgActivityBlessingGetLevelRewardSucc")
	registerScriptObserver(self, self.buyLevelSucc, "MsgActivityBlessingBuyLevelSucc")
	registerScriptObserver(self, self.showPayView, "MsgActivityBlessingOpenPayView")
	registerScriptObserver(self, self.getRewardConfigSucc, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
	registerScriptObserver(self, self.getLevelReward, "MsgActivityBlessingGetLevelReward")
	registerScriptObserver(self, self.buyLevel, "MsgActivityBlessingBuyLevel")

	LuaScriptGuideController:getInstance():addUI("SanBattle_Reward_Close", self.ui.m_returnButton)
	if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end      
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false))
end

function HolyLandBPView:onExit()
	unregisterScriptObserver(self, GOLDEXCHANGE_SHOW_COMMAND)
	unregisterScriptObserver(self, "MsgActivityBlessingBuyLevel")
	unregisterScriptObserver(self, "MsgActivityBlessingPaySucc")
	unregisterScriptObserver(self, "MsgActivityBlessingOpenPayView")
	unregisterScriptObserver(self, "MsgActivityHolyLandGetData")
	unregisterScriptObserver(self, "MsgActivityBlessingGetTasksRewardSucc")
	unregisterScriptObserver(self, "MsgActivityBlessingBuyLevelSucc")
	unregisterScriptObserver(self, "MsgActivityBlessingGetLevelRewardSucc")
	unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
	unregisterScriptObserver(self, "MsgActivityBlessingGetLevelReward")

	if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function HolyLandBPView:initView()
	self.actBlessingCtl.isActOutTime1 = false
	self.actBlessingCtl.isActOutTime2 = false

	local titleKey = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "name")
	self.ui.m_lblTitle:setString(getLang(titleKey))

	self.ui.m_lblLevel:setString("Lv."..self.curLevel)
	self.ui.m_lblProgress:setString(self.curExp.."/"..self.curMaxExp)
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab1, getLang("52689932"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab2, getLang("52689934"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDailyTask, getLang("167543"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnRecharge, getLang("52689931"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetAll, getLang("164205"))
	self.ui.m_lblSubTitle1:setString(getLang('52689943'))
	self.ui.m_lblSubTitle2:setString(getLang('52689944'))
    self.ui.m_lblSubTitle3:setString(getLang('52689945'))

	
	self.ui.m_btnRecharge:setVisible(isFunOpenByKey("activity_new_sage_bp_buy_exp"));
	self.ui.m_sprBanner:setSpriteFrame(CCLoadSprite:call("loadResource", "BP_hanshuang_banner.png"))
	self.ui.m_sprLevel:setSpriteFrame(CCLoadSprite:call("loadResource", "xianzhe03.png"))
	self.ui.m_sprBg:setSpriteFrame(CCLoadSprite:call("loadResource", "xianzhe08.png"))
	self.ui.m_sprProcess:setColor(cc.c3b(218, 146, 15))

	self.ui.m_btnGiftBox:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","xianzhe02.png"), CCControlStateNormal)
	self.ui.m_btnGiftBox:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","xianzhe02.png"), CCControlStateHighlighted)
	self.ui.m_btnGiftBox:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","xianzhe02.png"), CCControlStateDisabled)
	self.ui.m_btnGiftBox:setPreferredSize(cc.size(94, 94))
	self.ui.m_btnGiftBox:setScale(1.2)
	
	local winSize = cc.Director:getInstance():getIFWinSize()
	self.ui.m_sprBg:setAnchorPoint(ccp(0.5, 1))
	self.ui.m_sprBg:setPreferredSize(self.ui.m_nodeBg:getContentSize())
	self.originalHeight = self.ui.m_nodeList1:getContentSize().height
	self.ui.m_btnGetAll:setVisible(false)
	self:refreshGiftBoxStatus()

	self:showBannerAni()
	self:setProgress(0)
	
	self:onBtnTab2Click()
	self:updateView(self.m_data)
	return true
end

function HolyLandBPView:paySucc()
	 HolyLandController.getInstance():getCmdManager():sendCmdGetData(self.actId,1)
end

--点击帮助
function HolyLandBPView:onBtnHelpClick()
	local ruleKey = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "desc")
	local params = {}
	params.title = getLang("53107918")
    params.info = getLang("53107917") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end

function HolyLandBPView:onReturnButtonClick()
    PopupViewController:call("goBackPopupView")
end

function HolyLandBPView:onBtnRechargeClick()
    local params = {}
	params.maxLevel = #self.arrLevelTasks
	params.curLevel = self.curLevel
	if self.curLevel >= params.maxLevel then --已满级
		return
	end
	params.levelInfo = self.arrLevelTasks
    params.unlockBP1 = self.unlockBP1
	params.unlockBP2 = self.unlockBP2
	params.moneyIcon = self.getCurrencyIcon and self:getCurrencyIcon() or 'blankFrame.png'

	
end

--点击礼物盒子
function HolyLandBPView:onBtnGiftBoxClick()
	local giftId = ""
	if self.actId == ActivityBlessingType.BLESS_TYPE_1 then
		giftId = "ancestor_bp"
	else
		giftId = "sage_bp"
	end

	local remainTimes = self:getGiftRemainTimes(giftId)
	if remainTimes > 0 or remainTimes == -1 then
		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
		local view = ItemGetMethodView:create(giftId)
		if view then
			view:resetTitle("")
			PopupViewController:call("addPopupView", view)
		end
	end
end

function HolyLandBPView:onBtnTab1Click()
	self:resetKeepPositionStatus()
	self.ui.m_nodeList1:removeAllChildren()
	self.ui.m_nodeList2:removeAllChildren()
	self.ui.m_nodeList3:removeAllChildren()
	self.m_tableView1 = nil
	self.m_tableView2 = nil
	self.m_tableView3 = nil
	self:updateTabView(1);
end

function HolyLandBPView:onBtnTab2Click()
	self:resetKeepPositionStatus()
	self.ui.m_nodeList1:removeAllChildren()
	self.ui.m_nodeList2:removeAllChildren()
	self.ui.m_nodeList3:removeAllChildren()
	self.m_tableView1 = nil
	self.m_tableView2 = nil
	self.m_tableView3 = nil
	self:updateTabView(2)
end

function HolyLandBPView:onBtnDailyTaskClicked()
	self:resetKeepPositionStatus()
	self.ui.m_nodeList1:removeAllChildren()
	self.ui.m_nodeList2:removeAllChildren()
	self.ui.m_nodeList3:removeAllChildren()
	self.m_tableView1 = nil
	self.m_tableView2 = nil
	self.m_tableView3 = nil
	self:updateTabView(3)
end

--点击一键领取
function HolyLandBPView:onBtnGetAllClick()
	if self.m_tab == 1 then
		self:getLevelReward()
	elseif self.m_tab == 2 then

		self.keeyPos2 = true
		 HolyLandController.getInstance():getCmdManager():sendCmdGetTasksReward(self.actId, "-1", self.m_tab-1)
	end
end

--购买等级
function HolyLandBPView:buyLevel(param)
	local level = tolua.cast(param, "CCInteger"):getValue()
	self.keeyPos1 = true
	self.keeyPos2 = true

	--self.actBlessingCtl:sendCmdBuyLevel(self.actId, level)
end

--获取等级奖励
function HolyLandBPView:getLevelReward()
	if self.m_tab == 1 then
		self.keeyPos1 = true
		 HolyLandController.getInstance():getCmdManager():sendCmdGetLevelReward(self.actId)
	end
end

--获取等级奖励成功
function HolyLandBPView:getLevelRewardSucc(params)
	if params == nil then
		return
	end

	local tbl = dictToLuaTable(params)
	--活动ID不匹配不做处理
	if tbl.activityId ~= self.actId then
		return
	end

	local total = {}
	local function merge(rewardArray, idx)
		if rewardArray then
			for _, rwd in ipairs(rewardArray) do
				rwd.value.useDate = tostring(rwd.value.useDate)
				rwd.value.count = tostring(rwd.value.count)
				rwd.value.rewardAdd = tostring(rwd.value.rewardAdd)
				rwd.type = tostring(rwd.type)
				table.insert(total, rwd)
			end
		end
	end
	
	merge(tbl.rewardArray0,1)
	merge(tbl.rewardArray1,2)
	merge(tbl.rewardArray2,3)
	if table.getn(total) > 0 then
		createTableFlyReward(total)
	end

	self:updateView(params)
end

--获取task奖励成功
function HolyLandBPView:buyLevelSucc(params)
	if params == nil then
		return
	end

	local tbl = dictToLuaTable(params)
	--活动ID不匹配不做处理
	if tbl.activityId ~= self.actId then
		return
	end

	if tbl.rewardExp then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("165823", tbl.rewardExp))
	end
	self.showAni = true
	self:updateView(params)
end

--获取task奖励成功
function HolyLandBPView:getTasksRewardSucc(params)
	if params == nil then
		return
	end

	local tbl = dictToLuaTable(params)
	--活动ID不匹配不做处理
	if tbl.activityId ~= self.actId then
		return
	end

	if tbl.rewardExp then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("165823", tbl.rewardExp))
	end
	self.showAni = true
	self:updateView(params)
end

--更新主界面信息
function HolyLandBPView:updateView(params)
	if params == nil then
		return
	end

	local tbl = dictToLuaTable(params)
	--活动ID不匹配不做处理
	if tbl.activityId ~= self.actId then
		return
	end

	local oldLevel = self.curLevel
	local oldExp = self.curExp
	local oldMaxExp = self.curMaxExp
	self.arrLevelTasks = tbl.levelInfo or {}
	self.arrDailyTasks = tbl.dailyTasks or {}
	self.arrPeriodicTasks = tbl.periodicTasks or {}
	self.curLevel = tonumber(tbl.curLevel) or 0 --当前等级
	self.curExp = tonumber(tbl.curExp) or 0	--当前经验
	self.curMaxExp = tonumber(tbl.exp) or 0 --当前等级总经验
	self.endTime = tonumber( tbl.endTime) or 0 --活动结束时间
	self.giftInfo = tbl.giftInfo or {} --解锁需要充值的礼包信息
	self.unlockBP1 = false --高级档位是否解锁
	self.unlockBP2 = false --超级档位是否解锁
	if #self.giftInfo > 0 then
		 local exchangeArray = self.giftInfo[1].exchangeArray or {}
		 if #exchangeArray >= 2 then
			if exchangeArray[1].isBuy == false then
				exchangeArray[1].isBuy = "0"
			end
			if exchangeArray[2].isBuy == false then
				exchangeArray[2].isBuy = "0"
			end
			self.unlockBP1 = exchangeArray[1].isBuy ~= "0"
			self.unlockBP2 = exchangeArray[2].isBuy ~= "0"
		 end
	end

	--排序：可领->不可领->已领
	table.sort(self.arrDailyTasks, function(a, b)
		if tonumber(a.state) == tonumber(b.state) then
			return tonumber(a.taskId) < tonumber(b.taskId)
		else
			return tonumber(a.state) < tonumber(b.state)
		end
	end)

	--排序：可领->不可领->已领
	table.sort(self.arrPeriodicTasks, function(a, b)
		if tonumber(a.state) == tonumber(b.state) then
			return tonumber(a.taskId) < tonumber(b.taskId)
		else
			return tonumber(a.state) < tonumber(b.state)
		end
	end)

	if self.actId == ActivityBlessingType.BLESS_TYPE_1 then
		self.ui.m_btnRecharge:setVisible(isFunOpenByKey("activity_new_ancestor_bp_buy_exp") and self.curLevel < #self.arrLevelTasks)
	else
		self.ui.m_btnRecharge:setVisible(isFunOpenByKey("activity_new_sage_bp_buy_exp") and self.curLevel < #self.arrLevelTasks)
	end
	self.ui.m_lblLevel:setString("Lv."..self.curLevel)
	if self.showAni then
		self.showAni = false
		self:showLevelAni()
		if self.curLevel > oldLevel then --升级了，进度从0开始播放动画
			if self.curExp == 0 then --升级后经验条归0的话，则展示经验从当前到满的效果
				self:showProgressAni(oldExp, oldMaxExp, 1, true)
			else
				self:showProgressAni(0, self.curExp, 1, false)
			end
		else
			self:showProgressAni(oldExp, self.curExp, 1, false)
		end
	else
		if next(self.arrLevelTasks) and self.curLevel == #self.arrLevelTasks then
			self:setMaxLevelStatus()
		else
			self.ui.m_lblProgress:setString(self.curExp.."/"..self.curMaxExp)
			self:setProgress(self.curExp/self.curMaxExp)
		end
	end
	
	
	self.isExistReward1 = self:isExistCanGetReward(1)
	self.isExistReward2 = self:isExistCanGetReward(2)
	self.isExistDailyTaskReward = self:isExistCanGetReward(3)

	self.ui.m_sprRed1:setVisible(self.isExistReward1)
	self.ui.m_sprRed2:setVisible(self.isExistReward2)
	self.ui.m_pDailyTaskRedDot:setVisible(self.isExistDailyTaskReward)

	self:checkRewardIds()
	self:updateTabView(self.m_tab);
end

function HolyLandBPView:setMaxLevelStatus()
	local info = self.arrLevelTasks[#self.arrLevelTasks];
	self.ui.m_lblProgress:setString(info.exp.."/"..info.exp)
	self.ui.m_sprProcess:setScaleX(1)
end

--显示banner动画
function HolyLandBPView:showBannerAni()
	-- if not self.bannerAni then
    --     local ani = utils.createSpine("ActivityBlessing_banner"..self.actBlessingCtl:getAniIdxByActId(self.actId), "animation")
    --     if ani then
    --         self.ui.m_nodeBanner:addChild(ani)
    --         self.bannerAni = ani
	-- 		self.ui.m_sprBanner:setVisible(false)
	-- 	else
	-- 		self.ui.m_sprBanner:setVisible(true)
    --     end
    -- end
end

--显示等级动画
function HolyLandBPView:showLevelAni()
	if not self.levelAni then
        local ani = utils.createSpine("ActivityBlessing_level"..self.actBlessingCtl:getAniIdxByActId(self.actId))
        if ani then
			self.ui.m_sprLevel:setVisible(false)
			self.ui.m_nodeLevelAni:setVisible(true)
            self.ui.m_nodeLevelAni:addChild(ani)
            self.levelAni = ani
			ani:setAnimation(0, "animation", true)
			local function animationCallBack(event)
				self.ui.m_nodeLevelAni:setVisible(false)
				self.ui.m_sprLevel:setVisible(true)
			end
			ani:registerSpineEventHandler(animationCallBack, spEventType.SP_ANIMATION_COMPLETE)
        end
    end
end


--进度条动画
function HolyLandBPView:showProgressAni(curExp, tagNum, showTime, resetZero)
	local curProgress = curExp/self.curMaxExp
	local tagProgress = tagNum/self.curMaxExp
	self:setProgress(curProgress)

	if not self.m_progressAni then
		local params = {}
		params.tblParticles = {"ActivityBlessing_progressLight.plist"}
		params.tblPositions = {cc.p(0,0)}
		params.isCreateNewParNode = true

		local ani = createParticlesNode(params)
		self.m_progressAni = ani
		self.ui.m_nodeProgressAni:addChild(ani)
	end

	self.m_progressAni:setVisible(true)
	tagProgress = tagProgress < 0 and 0 or tagProgress
	tagProgress = tagProgress > 1 and 1 or tagProgress
	tagProgress = tagProgress < curProgress and curProgress or tagProgress

	local action = cc.Sequence:create(cc.ScaleTo:create(showTime, tagProgress, 1), cc.CallFunc:create(function ()
        self.m_progressAni:removeFromParentAndCleanup()
		self.m_progressAni = nil
		if resetZero then
			self:setProgress(0)
		end
		if next(self.arrLevelTasks) and self.curLevel == #self.arrLevelTasks then
			self:setMaxLevelStatus()
		end
    end))
	self.ui.m_sprProcess:stopAllActions()
	self.ui.m_sprProcess:runAction(action)

	self.m_progressAni:setPositionX(self.ui.m_nodeProgressAni:getContentSize().width * curProgress)
	local mt = cc.MoveTo:create(showTime, ccp(tagProgress*self.ui.m_nodeProgressAni:getContentSize().width, 0))
	self.m_progressAni:runAction(mt)
	
	--文本动画
	self:setProgressTextAni(curExp, tagNum, showTime, resetZero)
end

--设置进度文本动画
function HolyLandBPView:setProgressTextAni(curExp, tagNum, showTime, resetZero)
	self.ui.m_lblProgress:setScale(1)
	self.ui.m_lblProgress:stopAllActions()
	local tempNum = curExp
	local callFunc1 = cc.CallFunc:create(function ()
		tempNum = tempNum + 1
		self.ui.m_lblProgress:setString(tempNum.."/"..self.curMaxExp)
   	end)

	local callFunc2 = cc.CallFunc:create(function ()
		self.ui.m_lblProgress:stopAllActions()
		self.ui.m_lblProgress:setString(tagNum.."/"..self.curMaxExp)
		self.ui.m_lblProgress:setScale(1)
		if resetZero then
			self.ui.m_lblProgress:setString("0/"..self.curMaxExp)
		end
		if next(self.arrLevelTasks) and self.curLevel == #self.arrLevelTasks then
			self:setMaxLevelStatus()
		end
   	end)
	local times = tagNum - curExp
	local oneTime = showTime/times
	local sc1 = cc.ScaleTo:create(oneTime/2, 1.1)
	local sc2 = cc.ScaleTo:create(oneTime/2, 1)
	local fadeAction = cc.Sequence:create(sc1, sc2, callFunc1)
	local repeatAction = cc.Repeat:create(fadeAction, times)
	self.ui.m_lblProgress:runAction(cc.Sequence:create(repeatAction, callFunc2))
end

--设置当前进度
function HolyLandBPView:setProgress(curProgress)
	self.ui.m_sprProcess:stopAllActions()

	--边界值处理
	curProgress = curProgress < 0 and 0 or curProgress
	curProgress = curProgress > 1 and 1 or curProgress

	self.ui.m_sprProcess:setScaleX(curProgress)
	if self.m_progressAni then
		self.m_progressAni:removeFromParentAndCleanup()
		self.m_progressAni = nil
	end
end



--设置tab页签信息
function HolyLandBPView:updateTabView(tab)
	self.m_tab = tab;
	self.ui.m_btnTab1:setEnabled(self.m_tab ~= 1)
	self.ui.m_btnTab2:setEnabled(self.m_tab ~= 2)
	self.ui.m_btnDailyTask:setEnabled(self.m_tab ~= 3)
	self.ui.m_nodeSubTitle:setVisible(self.m_tab == 1)

	if self.m_tab == 1 then
		self.ui.m_nodeGetAll:setVisible(self.isExistReward1)
		self:showTableView1(self.keeyPos1, not self.isExistReward1)
	elseif self.m_tab == 2 then
		self.ui.m_nodeGetAll:setVisible(self.isExistReward2)
		self:showTableView2(self.keeyPos2, not self.isExistReward2)
	elseif self.m_tab == 3 then
		self.ui.m_nodeGetAll:setVisible(self.isExistDailyTaskReward)
		self:showTableView3(self.keeyPos3, not self.isExistDailyTaskReward)
	end

	self:resetKeepPositionStatus()
end

function HolyLandBPView:resetKeepPositionStatus()
	self.keeyPos1 = false
	self.keeyPos2 = false
	self.keeyPos3 = false
end

---------------------------------------------------------------------------
-- 试炼奖励
function HolyLandBPView:showTableView1(keepPos, isHideBottom)
	local listHeight = 95 --有底部【获取所有】横幅时候的列表高度
	if self.ui.m_nodeGetAll:isVisible() then
		self.ui.m_nodeList1:setPositionY(listHeight)
		self.ui.m_nodeList1:setContentSize(cc.size(self.ui.m_nodeList1:getContentSize().width, self.originalHeight))

	else
		self.ui.m_nodeList1:setPositionY(0)
		self.ui.m_nodeList1:setContentSize(cc.size(self.ui.m_nodeList1:getContentSize().width, self.originalHeight + listHeight))
	end

	local viewSize = self:getListSize()
	if not self.m_tableView1 then
		local bg = CCLoadSprite:createSprite("shengyu_biandui_bg.png")
		bg:setAnchorPoint(0,0)
		self.ui.m_nodeList1:addChild(bg)

		-- local leftBG = CCLoadSprite:createSprite("BP_hanshuang_zuodi.png")
		-- leftBG:setAnchorPoint(0, 1)
		-- leftBG:setPositionY(viewSize.height)
		-- self.ui.m_nodeList1:addChild(leftBG)
		
		self.m_tableView1 = cc.TableView:create(viewSize)
		self.m_tableView1:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)                                                                                                                                                                                                                                                                                                                                                                                           
		self.m_tableView1:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_tableView1:setDelegate()
		self.m_tableView1:registerScriptHandler(function(tab, idx) return self:cellSizeForTable1(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
		self.m_tableView1:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex1(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
		self.m_tableView1:registerScriptHandler(function(tab) return self:numberOfCellsInTableView1(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
		self.ui.m_nodeList1:addChild(self.m_tableView1)
		self.m_tableView1:reloadData()
		self:setTab1ContentOffset(viewSize)
	else
		local offSet = self.m_tableView1:getContentOffset()
		self.m_tableView1:setViewSize(viewSize)
		if keepPos then
			if isHideBottom then
				local conSize = self.m_tableView1:getContentSize()
				offSet.y = offSet.y + self.ui.m_nodeGetAll:getContentSize().height
				if offSet.y > 0  and conSize.height > viewSize.height then
					offSet.y = 0
				end
			end
			self.m_tableView1:reloadData()
			self.m_tableView1:setContentOffset(offSet)
		else
			self.m_tableView1:reloadData()
			self:setTab1ContentOffset(viewSize)
		end
	end
end

function HolyLandBPView:setTab1ContentOffset(viewSize)
	if self.arrLevelTasks == nil then
        return
    end

	local len = #self.arrLevelTasks
    if self.m_tab ~= 1 or len == 0 or self.curLevel < 0 or self.curLevel > len then
		return
	end
	local offSet = ccp(0, 0)
	local cellY = self.curLevel - 1
	if cellY < 0 then
		cellY = 0
	end
	offSet.y = viewSize.height - (len - cellY)*150
	if len * 150 > viewSize.height and offSet.y > 0 then --列表高度超出视图高度情况下，当上滑超过视图底部，默认显示到底部位置
		offSet.y = 0
	end
	self.m_tableView1:setContentOffset(offSet)
end

function HolyLandBPView:cellSizeForTable1(view, idx)
    return 640, 150
end

function HolyLandBPView:tableCellAtIndex1(view, idx)
    idx = idx+1
    if idx > #self.arrLevelTasks then
        return nil
    end
    local cell = view:dequeueCell()
    if not cell then
		cell = Drequire("game.holyland.bp.HolyLandBPTab1Cell"):create(self.actId)
    end
	self.arrLevelTasks[idx]["view"] = self.ui.m_nodeList1
	cell:refreshCell(self.arrLevelTasks[idx], self.curLevel, self.curExp/self.curMaxExp, self.unlockBP1, self.unlockBP2, idx == #self.arrLevelTasks)
	
    return cell
end

function HolyLandBPView:numberOfCellsInTableView1(view, idx)
	local num = 0
    if self.arrLevelTasks ~= nil then
        num = #self.arrLevelTasks
    end
    return num
end

-----------------------------------------------------------------------------
-- 本期任务

function HolyLandBPView:showTableView2(keepPos, isHideBottom)
	local viewSize = self:getListSize()
	if not self.m_tableView2 then
		self.m_tableView2 = cc.TableView:create(viewSize)
		self.m_tableView2:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)                                                                                                                                                                                                                                                                                                                                                                                                   
		self.m_tableView2:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_tableView2:setDelegate()
		self.m_tableView2:registerScriptHandler(function(tab, idx) return self:cellSizeForTable2(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
		self.m_tableView2:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex2(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
		self.m_tableView2:registerScriptHandler(function(tab) return self:numberOfCellsInTableView2(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
		self.ui.m_nodeList2:addChild(self.m_tableView2)
		self.m_tableView2:reloadData()
		
		self.m_originalOffsetYTab3 = self.m_tableView2:getContentOffset().y --原始的偏移量
		
	else
		local offSet = self.m_tableView2:getContentOffset()
		local conSize = self.m_tableView2:getContentSize()
		self.m_tableView2:setViewSize(viewSize)
		if keepPos then
			if isHideBottom then
				offSet.y = offSet.y + self.ui.m_nodeGetAll:getContentSize().height
			end

			if offSet.y > 0 and conSize.height > viewSize.height then
				offSet.y = 0
			end

			self.m_tableView2:reloadData()
			self.m_tableView2:setContentOffset(offSet)
		else
			self.m_tableView2:reloadData()
		end
	end

	if self.ui.m_nodeGetAll:isVisible() then
		self.ui.m_nodeList2:setPositionY(95)
	else
		self.ui.m_nodeList2:setPositionY(0)
	end
end

function HolyLandBPView:cellSizeForTable2(view, idx)
    return 640, 146
end

function HolyLandBPView:tableCellAtIndex2(view, idx)
    idx = idx+1
    local data = {}
	if self.m_tab == 2 then
	
		data = self.arrPeriodicTasks
	end

    if idx > #data then
        return nil
    end
    local cell = view:dequeueCell()
    if not cell then
		cell = Drequire("game.holyland.bp.HolyLandBPTab2Cell"):create(self.actId)
    end
	
	cell:refreshCell(data[idx], 2)	-- 2是本期奖励的类型

    return cell
end

function HolyLandBPView:numberOfCellsInTableView2(view, idx)
    local num = 0
	local data = {}
	if self.m_tab == 2 then

		data = self.arrPeriodicTasks
	end
    if data ~= nil then
        num = #data
    end
    return num
end

-----------------------------------------------------------------------------------------
-- 每日任务
function HolyLandBPView:showTableView3(keepPos, isHideBottom)
	local viewSize = self:getListSize()
	if not self.m_tableView3 then
		self.m_tableView3 = cc.TableView:create(viewSize)
		self.m_tableView3:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)                                                                                                                                                                                                                                                                                                                                                                                                   
		self.m_tableView3:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_tableView3:setDelegate()
		self.m_tableView3:registerScriptHandler(function(tab, idx) return self:cellSizeForTable3(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
		self.m_tableView3:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex3(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
		self.m_tableView3:registerScriptHandler(function(tab) return self:numberOfCellsInTableView3(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
		self.ui.m_nodeList3:addChild(self.m_tableView3)
		self.m_tableView3:reloadData()
		
		self.m_originalOffsetYTab3 = self.m_tableView3:getContentOffset().y --原始的偏移量
		
	else
		local offSet = self.m_tableView3:getContentOffset()
		local conSize = self.m_tableView3:getContentSize()
		self.m_tableView3:setViewSize(viewSize)
		if keepPos then
			if isHideBottom then
				offSet.y = offSet.y + self.ui.m_nodeGetAll:getContentSize().height
			end

			if offSet.y > 0 and conSize.height > viewSize.height then
				offSet.y = 0
			end

			self.m_tableView3:reloadData()
			self.m_tableView3:setContentOffset(offSet)
		else
			self.m_tableView3:reloadData()
		end
	end

	if self.ui.m_nodeGetAll:isVisible() then
		self.ui.m_nodeList3:setPositionY(95)
	else
		self.ui.m_nodeList3:setPositionY(0)
	end
end

function HolyLandBPView:cellSizeForTable3(view, idx)
    return 640, 146
end

function HolyLandBPView:tableCellAtIndex3(view, idx)
    idx = idx+1
    local data = {}
	if self.m_tab == 3 then
	
		data = self.arrDailyTasks
	end

    if idx > #data then
        return nil
    end
    local cell = view:dequeueCell()
    if not cell then
		cell = Drequire("game.holyland.bp.HolyLandBPTab2Cell"):create(self.actId)
    end
	
	cell:refreshCell(data[idx], 1)	-- 1是每日任务的类型

    return cell
end

function HolyLandBPView:numberOfCellsInTableView3(view, idx)
    local num = 0
	local data = {}
	if self.m_tab == 3 then

		data = self.arrDailyTasks
	end
    if data ~= nil then
        num = #data
    end
    return num
end

-----------------------------------------------------------------------------------------

--获取列表最新的尺寸
function HolyLandBPView:getListSize()
    local size = nil
    if self.m_tab == 1 then
        if self.ui.m_nodeGetAll:isVisible() then
			size = self.ui.m_nodeList1:getContentSize()
		else
			size = self.ui.m_nodeList:getContentSize()
		end
	else
		if self.ui.m_nodeGetAll:isVisible() then
			size = self.ui.m_nodeList2:getContentSize()
		else
			size = self.ui.m_nodeList:getContentSize()
			size.height = size.height + 51
		end
    end
    return size
end

--检查奖励配置是否存在，不存在请求
function HolyLandBPView:checkRewardIds()
	local rewardArr = {}
	for k,v in pairs(self.arrLevelTasks or {}) do
        local levelRewardIds = {v.freeReward, v.payReward, v.superPayReward}
		for i=1,3 do
			local rwd = GlobalData:call("getCachedRewardData", levelRewardIds[i])
			local rwdData = arrayToLuaTable(rwd)
			if #rwdData == 0 then
				table.insert(rewardArr, levelRewardIds[i])
			end
		end
    end
	
	if #rewardArr > 0 then
		GlobalData:call("shared"):call("requestMultiRewardData", rewardArr)
	end
 end

--获取奖励配置成功
function HolyLandBPView:getRewardConfigSucc()
	if self.m_tab ~= 1 then
		return
	end
	self:updateTabView(self.m_tab);
end

--某页是否存在可以领取的奖励
function HolyLandBPView:isExistCanGetReward(tab)
	local isExist = false
	if tab == 1 then
		for k,v in pairs(self.arrLevelTasks or {}) do
			local receivesStatus = CCCommonUtilsForLua:splitString(v.receives, ",");
			for i=1, #receivesStatus do
				local state = tonumber(receivesStatus[i])
				if state == ActivityBlessingRewardStatus.REWARD_STATUS_YES then
					isExist = true
					break
				end
			end

			if isExist then
				break
			end
		end

	elseif tab == 2 then
		for k,v in pairs(self.arrPeriodicTasks or {}) do
			if tonumber(v.state) == ActivityBlessingRewardStatus.REWARD_STATUS_YES then
				isExist = true
				break
			end
		end
	elseif tab == 3 then
		for k,v in pairs(self.arrDailyTasks or {}) do
			if tonumber(v.state) == ActivityBlessingRewardStatus.REWARD_STATUS_YES then
				isExist = true
				break
			end
		end
	end
	return isExist
end


--显示购买令牌界面
function HolyLandBPView:showPayView()
	if next(self.giftInfo) then
		if #self.giftInfo > 0 then
			local exchangeArray = self.giftInfo[1].exchangeArray or {}
			if #exchangeArray >= 2 then
				--exchangeArray[1].isHide = true
				local view = Drequire("game.civilization.BlessingNew.ActivityBlessingPayView").create(exchangeArray)
				PopupViewController:addPopupView(view)
			end
	   end
	end
end

--活动倒计时
function HolyLandBPView:updateTime(dt)
	local isOutTime = false
	local now = WorldController:call("getInstance"):call("getTime")
    if self.endTime and self.endTime >= 0 and self.endTime > now then
        local leftTime = self.endTime/1000 - now/1000
		self.ui.m_lblTime:setString(getLang("623057") .. CC_SECTOA(leftTime))
		isOutTime = false
	else
		self.ui.m_lblTime:setString(getLang("105801"))
        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
		end
		isOutTime = true
    end

	if self.actId == ActivityBlessingType.BLESS_TYPE_1 then
		self.actBlessingCtl.isActOutTime1 = isOutTime
	else
		self.actBlessingCtl.isActOutTime2 = isOutTime
	end
end

function HolyLandBPView:getGiftRemainTimes(itemId)
	local m_itemId = tostring(itemId)
  	local m_getMethodId = ""
	local remainTimes = 0

	-- 读前台表获取数据
	local tempData = CCCommonUtilsForLua:getGroupByKey("staff_get")
	if tempData == nil then
		return remainTimes
	end

	local staffGetMethodData = CCCommonUtilsForLua:getGroupByKey("staff_get_method")
	if staffGetMethodData == nil then
		return remainTimes
	end
	
	for k,v in pairs(tempData) do
		if v.item_id == nil then 
			dump(v,"nil id tempData")
		end
		if v.item_id ~= nil and string.find(v.item_id, m_itemId) ~= nil then
			m_getMethodId = k
			break
		end
	end

	if m_getMethodId == "" then
		MyPrint("ItemGetMethodView:find no itemId with "..m_itemId)
		return remainTimes
	end

	local method = CCCommonUtilsForLua:call("getPropByIdGroup","staff_get", m_getMethodId, "method")
  	local data = string.split(method, "|")
	local showType = ""
	for i,v in ipairs(data) do
		local methodData = staffGetMethodData[v]
		if methodData then
			showType = methodData.para1 --通过giftId(如ancestor_bp)获取到show_type(如"474")
			break
		end
	end

	if showType == "" then
		return remainTimes
	end

	--通过show_type获取到礼包数据
    local inst_arr = {ModifyLibaoMgrInst}
    for i,mgrIns in ipairs(inst_arr) do
        local giftData = nil
        local tbl_item, sg = mgrIns:getCurLiBaoMapInLua(showType)
		-- LiBaoController.getInstance():getCurLiBaoMapInLua(v)
		-- utils.dump(tbl_item,"tbl_item is,,," .. show_type)
		for _, v2 in pairs(tbl_item or {}) do
			giftData = v2
			break
		end

		if giftData == nil then --没有招到对应的礼包
			return remainTimes
		end

		if giftData.id == "" then --配置错误
			return remainTimes
		end

		remainTimes = self:getGiftBoxRemainTimes(giftData.id)
	end
	return remainTimes
end

function HolyLandBPView:getGiftBoxRemainTimes(giftId)
	local libaoIns = LiBaoController.getInstance()
    local itemData = libaoIns:getGoldExchangeItemById(giftId)
	local remainTimes = 0
    if itemData then
        local mgrIns = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
        local cur,max = mgrIns:getLiBaoBuyTimes(itemData),libaoIns:getLiBaoMaxCount(itemData)

		if max == -1 then
			remainTimes = -1
		else
			remainTimes = max - cur
		end
    end

	return remainTimes
end

function HolyLandBPView:refreshGiftBoxStatus()
	local giftId = ""
	local isOpen = false
	if self.actId == ActivityBlessingType.BLESS_TYPE_1 then
		giftId = "ancestor_bp"
		isOpen = isFunOpenByKey("activity_new_ancestor_bp_gift")
	else
		giftId = "sage_bp"
		isOpen = isFunOpenByKey("activity_new_sage_bp_gift")
	end

	local remainTimes = self:getGiftRemainTimes(giftId)
	if isOpen and (remainTimes > 0 or remainTimes == -1) then
		self.ui.m_nodeGiftBox:setVisible(false)
		self:addBoxGiftAni();
	else
		self.ui.m_nodeGiftBoxAni:removeAllChildren()
		self.ui.m_nodeGiftBox:setVisible(false)
	end
	
	CCSafeNotificationCenter:postNotification("ItemGetMethodView_closeself")
end

function HolyLandBPView:addBoxGiftAni()
	-- self.ui.m_nodeGiftBoxAni:removeAllChildren()
    -- for i = 0, 2 do
	-- 	local resName = string.format("QueueGlow_%d", i)
	-- 	local particle = ParticleController:call("createParticle", resName)
	-- 	if particle then
	-- 		particle:setPosition(ccp(0, 0))
	-- 		self.ui.m_nodeGiftBoxAni:addChild(particle)
	-- 	end
	-- end
end

return HolyLandBPView