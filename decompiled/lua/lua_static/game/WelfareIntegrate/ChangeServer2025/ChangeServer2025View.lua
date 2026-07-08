--飞区2025转服
local ChangeServer2025View = class("ChangeServer2025View", cc.Node)

local itemDataId = 211094
function ChangeServer2025View:create(id,viewSize)
	local view = ChangeServer2025View.new()
	Drequire("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025View_ui"):create(view,1,viewSize)
	if view:initView(id) == false then
		return nil
	end
  	return view
end

function ChangeServer2025View:initView(id)
	CCLoadSprite:call("loadDynamicResourceByName", "ChangeServer2025_face")
	self.ctrl = require("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025Controller").getInstance()
	self.m_id = id
	self.showInvitedRed = true -- 每次打开活动时，默认显示邀请红点
	self.m_isKing = GlobalData:call("getPlayerInfo"):getProperty("officer") == KINGDOM_KING_ID and true or false
	self.ui.m_giftText:setString(getLang("101133"))
	self.ui.m_faqText:setString(getLang("190371"))
	self.ui.m_rankText:setString(getLang("175406"))
	self.ui.m_lbState:setString(getLang("383000"))
	self.ui.m_lbTime:setString(getLang("383001"))
	self.ui.m_faqText:setString(getLang("383002"))
	self.ui.m_rankText:setString(getLang("383003"))

    self.actObj = ActivityController:call("getActObj", tostring(id))
	if not self.actObj then
		return false
	end

    return true
end

-- CHANGE_SREVER_PHASE = {
--     CLOSE = 0, -- 关闭阶段
--     PREPARE = 1, -- 准备阶段
--     SIGNUP = 2, -- 报名阶段
--     TRANSFER = 3, -- 转移阶段
--     INVITE = 4, -- 邀请阶段
--     RECOVERY = 5, -- 补飞阶段
-- }

function ChangeServer2025View:refrshView()
	self.v_endTime = self.ctrl.m_phaseEndTime / 1000
	self.applyServer = self.ctrl.applyServer or 0
	self.m_inviteNum = self.ctrl.m_inviteNum or 0
	self.m_inviteLimit = self.ctrl.m_inviteLimit or 0
	self.m_remainingNum = self.ctrl.m_remainingNum or 0
	local titleText = ""
	local infoText = ""
	local applyText = ""
	local appltTextColor = cc.c3b(255, 255, 255)
	self.ui.m_inviteNode:setVisible(false)
	self.ui.m_btnKingdomList:setVisible(true)
	self.ui.m_inviteNum:setVisible(false)
	if CHANGE_SREVER_PHASE.PREPARE == self.ctrl.m_phase then
		titleText = getLang("383004")
		infoText = getLang("383006")
	elseif CHANGE_SREVER_PHASE.SIGNUP == self.ctrl.m_phase then
		titleText = getLang("383027")
		infoText = getLang("383029")
		if self.ctrl.applyState == 0 then
			applyText = getLang("173326")
			appltTextColor = cc.c3b(255, 35, 35)
		elseif self.ctrl.applyState == 1 then
			applyText = getLang("173327")
			appltTextColor = cc.c3b(236, 220, 170)
		elseif self.ctrl.applyState == 2 then
			applyText = getLang("173330", self.applyServer)
			appltTextColor = cc.c3b(61, 164, 198)
		elseif self.ctrl.applyState == 3 then
			applyText = getLang("383031")
			appltTextColor = cc.c3b(61, 164, 198)
		elseif self.ctrl.applyState == 4 then
			applyText = getLang("173329")
			appltTextColor = cc.c3b(255, 35, 35)
		end
	elseif CHANGE_SREVER_PHASE.SHOW == self.ctrl.m_phase then
		titleText = getLang("383040")
		infoText = getLang("383042")
	elseif CHANGE_SREVER_PHASE.TRANSFER == self.ctrl.m_phase then
		titleText = getLang("383043")
		infoText = getLang("383045")
	elseif CHANGE_SREVER_PHASE.INVITE == self.ctrl.m_phase then
		titleText = getLang("383049")
		infoText = getLang("383051")
		self.ui.m_inviteNode:setVisible(true)
		self.ui.m_btnKingdomList:setVisible(false)
		self.ui.m_btnInvitePlayer:setVisible(self.m_isKing)
		self.ui.m_btnInviteList:setVisible(self.m_isKing)
		self.ui.m_inviteNum:setVisible(self.m_isKing)
		local fixPosX = self.m_isKing and 150 or 0
		self.ui.m_btnInvitedList:setPositionX(fixPosX)
		self.ui.m_inviteNum:setString(self.ctrl.m_inviteNum.."/"..self.ctrl.m_inviteLimit)

		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnInvitePlayer, getLang("383053"))
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnInvitedList, getLang("383054"))

		if self.showInvitedRed then
			self.ctrl:reqInvitedList() -- 用于红点刷新
		else
			self.ui.m_invitedRedNode:setVisible(false)
		end

		if self.m_isKing then
			applyText = getLang("383052", self.m_remainingNum)
			appltTextColor = cc.c3b(255, 35, 35)
		end
	elseif CHANGE_SREVER_PHASE.RECOVERY == self.ctrl.m_phase then
		titleText = getLang("383063")
		infoText = getLang("383065")
	else
		-- 不处于任何阶段，关闭活动
		CCSafeNotificationCenter:postNotification("WelfareIntegrateMainView:initHeadTableView") 
		return
	end
	self.ui.m_phaseTitle:setString(titleText)
	self.ui.m_phaseInfo:setString(infoText)
	self.ui.m_applyInfo:setString(applyText)
	self.ui.m_applyInfo:setColor(appltTextColor)
	self:updateActityTime()
end

function ChangeServer2025View:updateActityTime()
    local _stamp = GlobalData:call("getTimeStamp")
    if self.v_endTime > GlobalData:call("getTimeStamp") then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
    end
end

function ChangeServer2025View:updateStamp()
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp + 3 -- 加3秒延迟 再去请求服务器数据
    if _time >= 0 then
        local str = CC_SECTOA(_time)
        self.ui.m_phaseTime:setString(str)
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
            self.v_scheduleId = nil
        end
        if self.ctrl.m_phase > 0 and self.ctrl.m_phase ~= CHANGE_SREVER_PHASE.RECOVERY then
            self.ctrl:reqData()-- 切换阶段，主动请求数据
        else
            CCSafeNotificationCenter:postNotification("WelfareIntegrateMainView:initHeadTableView") --展示期结束活动关闭 刷新界面
        end
    end
end

-- 更新报名费信息
function ChangeServer2025View:updateEnrollInfo()
	local enrollInfo = self.ctrl.enrollInfo
	if enrollInfo.canReturn and enrollInfo.canReturn == "1" then
		self.ui.m_nodeBackReward:setVisible(true)
		self.enrollInfo = self.ctrl.enrollInfo
	else
		self.ui.m_nodeBackReward:setVisible(false)
	end
end

-- 刷新被邀请红点显示
function ChangeServer2025View:refreshInvitedRed()
	if not self.showInvitedRed then return end
	
	local m_inviteList = self.ctrl.m_inviteList
	if m_inviteList and #m_inviteList > 0 then
		self.ui.m_invitedRedNode:setVisible(true)
		self.ui.m_questTipNum:setString(#m_inviteList)
		self.ui.m_btnInvitedList:setEnabled(true)
	else
		self.ui.m_invitedRedNode:setVisible(false)
		self.ui.m_btnInvitedList:setEnabled(false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnInvitedList, getLang("361100"))
	end
end

function ChangeServer2025View:onEnter()
	self.ctrl:reqData()
	self.ctrl:reqEnrollFeeInfo()
	registerScriptObserver(self, self.refrshView, "GET_CHANGESERVER2025_DATA_BACK")
	registerScriptObserver(self, self.updateEnrollInfo, "GET_CHANGESERVER2025_ENROLLFEEINFO_BACK")
	registerScriptObserver(self, self.refreshInvitedRed,'GET_CHANGESERVER2025_INVITED_LIST_BACK')
end

function ChangeServer2025View:onExit()
	if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        self.v_scheduleId = nil
    end
	unregisterScriptObserver(self, "GET_CHANGESERVER2025_DATA_BACK")
	unregisterScriptObserver(self, "GET_CHANGESERVER2025_ENROLLFEEINFO_BACK")
	unregisterScriptObserver(self, "GET_CHANGESERVER2025_INVITED_LIST_BACK")
end

-- 购买飞区道具
function ChangeServer2025View:onClickBuy()
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
	local view = ItemGetMethodView:create(itemDataId)
	PopupViewController:addPopupView(view)
end

-- 打开帮助界面
function ChangeServer2025View:onClickFaq()
    FaqHelper:call("showSingleFAQ", "45281")
end

-- 查看排行榜
function ChangeServer2025View:onClickRank()
    local view = Drequire("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025RankView"):create()
    PopupViewController:addPopupInView(view)
end

-- 打开王国列表
function ChangeServer2025View:onKingdomListClick()
	if self.ctrl.m_phase == CHANGE_SREVER_PHASE.RECOVERY then
		if self.ctrl.m_isInCdTime or self.m_isKing then
			-- 飞区冷却中或者国王不能补飞
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("383072"))
			return
		end
		if not self.ctrl.m_isTop100 and not self.ctrl.m_beInvited then
			-- 不是top100，且没有被邀请
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("383072"))
			return
		end
	end
	local now = GlobalData:call("getTimeStamp")
	local remain = self.v_endTime - now
	if remain <= 0 then 
		YesNoDialogExp(getLang("107527"), getLang("52661161"), nil, {oneBtnOK = true})
		return
	end
	local view = Drequire("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025InfoView"):create()
    PopupViewController:addPopupInView(view)
end

-- 查看邀请领主列表
function ChangeServer2025View:onInvitePlayerClick()
	if self.m_inviteNum >= self.m_inviteLimit then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("383076"))
		return	
	end
    local view = Drequire("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025InviteView"):create()
    PopupViewController:addPopupInView(view)
end

-- 查看已邀请列表
function ChangeServer2025View:onInviteListClick()
    local view = Drequire("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025InviteListView"):create(1)
    PopupViewController:addPopupInView(view)
end

-- 查看被邀请列表
function ChangeServer2025View:onInvitedListClick()
	self.showInvitedRed = false
    local view = Drequire("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025InviteListView"):create(2)
    PopupViewController:addPopupInView(view)
end

-- 回归奖励
function ChangeServer2025View:onBackRewardButtonClick()
	if not table.isNilOrEmpty(self.enrollInfo) then
		local param = {
			itemId = self.enrollInfo.itemId,
			num = 0,
			itemName = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","goods",self.enrollInfo.itemId,"name")),
			btnTitle = getLang("683918"),
			callBack = function ()
				self.ctrl:getEnrollFee()
			end
		}
		local view = Drequire("game.NewDragon.DragonSkillOwn.DragonSkillResolveShow"):create(param)
		PopupViewController:addPopupView(view)
	end
end

return ChangeServer2025View







