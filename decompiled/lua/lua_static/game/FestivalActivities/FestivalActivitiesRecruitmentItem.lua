local FestivalActivitiesRecruitmentItem = class("FestivalActivitiesRecruitmentItem", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesRecruitmentItem_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
	default_ccb_ui = "game.FestivalActivities.FestivalActivitiesRecruitmentItem_v2_ui"
end

function FestivalActivitiesRecruitmentItem:create(activityId, luckyReturnType, hasBind, code, friendServerId, friendName, friendUid)
	local node = FestivalActivitiesRecruitmentItem.new()
	Drequire(default_ccb_ui):create(node, 0)
	if node:initNode(activityId, luckyReturnType, hasBind, code, friendServerId, friendName, friendUid)then
		return node
	end
end

function FestivalActivitiesRecruitmentItem:initNode(activityId, luckyReturnType, hasBind, code, friendServerId, friendName, friendUid)
	self:setData(activityId, luckyReturnType, hasBind, code, friendServerId, friendName, friendUid)

	return true
end

function FestivalActivitiesRecruitmentItem:setData(activityId, luckyReturnType, hasBind, code, friendServerId, friendName, friendUid)
	self.m_activityId = activityId
	self.m_luckyReturnType = luckyReturnType
	self.m_hasBind = hasBind
	self.m_code = code or ""
	self.m_friendServerId = friendServerId or ""
	self.m_friendName = friendName or ""
	self.m_friendUid = friendUid or ""
	self.ui.m_tipsButton:setVisible(false)
	-- 初始化界面
	if self.m_hasBind then
		self.ui.m_codeNode:setVisible(false)
		self.ui.m_titleLabel:setPositionY(self.ui.m_codeNode:getPositionY())
		if self.m_luckyReturnType == 1 then
			self.ui.m_titleLabel:setString(getLang("4249898", self.m_friendServerId, self.m_friendName)) -- 4249898=您与王国{0}的领主{1}绑定为战友，您进行“王者归来”活动时，也将为您的战友提供奖励
		else
			self.ui.m_titleLabel:setString(getLang("4249893", self.m_friendServerId, self.m_friendName)) -- 4249893=您与王国{0}的领主{1}绑定为战友，当他完成任务时，您可以获取奖励
		end
	else
		if self.m_luckyReturnType == 1 then -- 回归玩家
			self.ui.m_titleLabel:setString(getLang("4249895")) -- 4249895=输入其他活跃玩家提供的邀请码，帮助他人获得奖励
			-- 激活码
			self.ui.m_leftLabel:setString(getLang("4249889")) -- 4249889=邀请码
			self.ui.m_rightLabel:setVisible(false)
			-- 输入框
			local editSize = self.ui.m_inputNode:getContentSize()
			local editpic = CCLoadSprite:call("createScale9Sprite", "blankFrame.png")
			editpic:setContentSize(editSize)
			editpic:setInsetBottom(1)
			editpic:setInsetTop(1)
			editpic:setInsetRight(1)
			editpic:setInsetLeft(1)
			self.m_editBox = CCEditBox:create(editSize, editpic) -- 输入框尺寸，背景图片
			self.m_editBox:setPosition(cc.p(editSize.width / 2, editSize.height / 2))
			self.m_editBox:setAnchorPoint(cc.p(0.5, 0.5))
			self.m_editBox:setFontColor(cc.c3b(132, 233, 170))
			self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE) -- 输入键盘返回类型，done，send，go等
			self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY) -- 输入模型，如整数类型，URL，电话号码等，会检测是否符合
			local invitationCode = GlobalData:call("shared"):getProperty("invitationCode")
			
			if invitationCode == "" then  -- 自动填充url的激活码
				self.m_editBox:setPlaceHolder(getLang("4250106"))
			else
				self.m_code = invitationCode
				self.m_editBox:setText(invitationCode)
			end
			self.m_editBox:setMaxLength(16)
			local function editBoxHandler(strEventName, pSender)
				if tostring(pSender) == "began" then
					-- 光标进入，选中全部内容
				elseif tostring(pSender) == "ended" then
					-- 当编辑框失去焦点并且键盘消失的时候被调用
				elseif tostring(pSender) == "return" then
					-- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
					self:editBoxReturn()
				elseif tostring(pSender) == "changed" then
					-- 输入内容改变时调用
				end
			end
			self.m_editBox:registerScriptEditBoxHandler(editBoxHandler)
			self.ui.m_inputNode:addChild(self.m_editBox)
			-- 按钮
			CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_leftBtn, getLang("4249896")) -- 4249896=激活
			CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_rightBtn, getLang("165500")) -- 165500=求助
		else -- 非回归玩家
			self.ui.m_titleLabel:setString(getLang("4249888")) -- 4249888=邀请离线28天，且城堡等级25级以上的玩家输入您的邀请码，即可绑定为战友
			--激活码
			self.ui.m_leftLabel:setString(getLang("4249889")) -- 4249889=邀请码：
			self.ui.m_rightLabel:setString(self.m_code)
			self.ui.m_tipsButton:setVisible(true)
			-- 按钮
			CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_leftBtn, getLang("4249890")) -- 4249890=复制
			CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_rightBtn, getLang("4249506")) -- 4249506=分享
		end
	end

	-- if self.m_luckyReturnType ~= 1 then -- 非回归玩家
	-- 	self.ui.m_leftBtn:setPositionX(0)
	-- 	self.ui.m_rightBtn:setVisible(false)
	-- end

	local height = self.ui.m_titleLabel:getPositionY() + self.ui.m_titleLabel:getContentSize().height + (self.ui.m_codeNode:getPositionY() - self.ui.m_bgPic:getPositionY()) * 2 - self.ui.m_codeNode:getPositionY()
	-- self.ui.m_bgPic:setPreferredSize(cc.size(self.ui.m_bgPic:getPreferredSize().width, height))
	local bgSize = self.ui.m_bgPic:getContentSize()
	self.ui.m_bgPic:setPreferredSize(cc.size(bgSize.width, height))
end

function FestivalActivitiesRecruitmentItem:onClickLeftBtn()
	if self.m_luckyReturnType == 1 then -- 回归玩家
		-- 激活（绑定）
		if string.len(self.m_code) ~= 16 then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("4249897")) -- 4249897=输入的激活码无效请重新输入
			return
		end
		local recruitmentCtl = require("game.FestivalActivities.FestivalActivitiesRecruitmentController").getInstance()
		recruitmentCtl:reqBind(self.m_activityId, self.m_code)
	else -- 非回归玩家
		-- 复制到剪切板
		CCDeviceForLua:call("clipboardSetText", self.m_code)
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("105078")) -- 105078=复制完成
	end
end

function FestivalActivitiesRecruitmentItem:onClickRightBtn()
	if self.m_luckyReturnType == 1 then -- 回归玩家
		-- 求助
		ChatController:call("sendCountryChat", getLang('4249899'), 0, 0) -- 4249899=我是刚回归的老玩家，有朋友能给我一个邀请码吗？
		ChatController:call("openChatViewUI")
	else -- 非回归玩家
		-- 分享
		if ToNewServerController.getInstance().m_shareUrl ~= "" then
			local curLanguage = LocalController:call("getLanguageFileName")
			local link = ToNewServerController.getInstance().m_shareUrl .. "code=" .. self.m_code .. "&lang=" .. curLanguage
		-- local link = "http://cokplayer.elexapp.com:8070/sharecode/test?code=" .. self.m_code .. "&lang=" .. curLanguage

			local view = Drequire("game.CommonPopup.CommonShareView"):create(2, nil, link, nil, "FestivalActivities_" .. self.m_activityId, getLang("4249892", self.m_code))
			if view and view:hasAnyShareChannel() then
				PopupViewController:addPopupView(view)
			end
		end
	end
end

function FestivalActivitiesRecruitmentItem:onTipsButtonClick()
	local view = Drequire("game.FestivalActivities.FestivalActivitiesRecruitmentTipsView"):create(self.m_luckyReturnType == 1)
	PopupViewController:addPopupInView(view)
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_PUSHPOP")	
end

function FestivalActivitiesRecruitmentItem:getHeight()
	return self.ui.m_bgPic:getPreferredSize().height + self.ui.m_bgPic:getPositionY() * 2
end

function FestivalActivitiesRecruitmentItem:editBoxReturn()
	self.m_code = self.m_editBox:getText()
end

return FestivalActivitiesRecruitmentItem