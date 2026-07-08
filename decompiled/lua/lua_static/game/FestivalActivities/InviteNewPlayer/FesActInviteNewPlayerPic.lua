local FesActInviteNewPlayerPic = class("FesActInviteNewPlayerPic",
	function()
		return cc.Node:create()
	end
)

function FesActInviteNewPlayerPic:create( info )
	local node = FesActInviteNewPlayerPic.new()
	Drequire("game.FestivalActivities.InviteNewPlayer.FesActInviteNewPlayerPic_ui"):create(node, 0)
	if node:initNode(info) then 
		return node
	end
	return nil
end

function FesActInviteNewPlayerPic:initNode( info )
	self:setData(info)
	return true
end

function FesActInviteNewPlayerPic:setData( info )
	-- 输入框
	self.m_info = info
	self.m_activityId = info.activityId
	self.m_code = "" --输入的邀请码
	if info.isNewUser then 
		if info.useCode == nil or info.useCode == "" then 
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
			self.ui.m_leftLabelU:setString(getLang("9700324"))
			self.ui.m_bindBtn:setVisible(true)
		else 
			self.ui.m_leftLabelU:setString(getLang("9700443"))
			self.ui.m_rightLabelU:setString(info.useCode)
			self.ui.m_bindBtn:setVisible(false)
		end
	else
		self.ui.m_bindBtn:setVisible(false)
		self.ui.m_upCodeNode:setVisible(false)
		self.ui.m_upNode:setPosition(cc.p(0,-90))
		self.ui.m_bgPic:setContentSize(cc.size(550, 260))
	end
	self.ui.m_rightLabelD:setString(info.code)	
	local dialogParam = "<s 18><c 84e9aaff>" .. self.m_info.inviteNum .. "/" .. self.m_info.inviteNumMax
	local hyperText = "<s 18><c ecdcaaff>" .. getLang("9700319") .. dialogParam
	local numLabel = IFHyperlinkText:call("create",hyperText,cc.size(600,0),true)
	self.ui.m_downLabelNode:removeAllChildren()
	self.ui.m_downLabelNode:addChild(numLabel)
end

function FesActInviteNewPlayerPic:onClickBindBtn(  )
	if string.len(self.m_code) ~= 16 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("4249897")) -- 4249897=输入的激活码无效请重新输入
		return
	end
	local inviteNewPlayerCtl = require("game.FestivalActivities.InviteNewPlayer.FesActInviteNewPlayerController").getInstance()
	inviteNewPlayerCtl:reqBind(self.m_activityId, self.m_code)
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_CLOSE")	
end

function FesActInviteNewPlayerPic:onClickCopyBtn()
	CCDeviceForLua:call("clipboardSetText", self.m_info.code)
	CCCommonUtilsForLua:call("flyHint", "", "", getLang("105078")) -- 105078=复制完成
end

function FesActInviteNewPlayerPic:onClickShareBtn(  )
	local shareCtr = require("game.FestivalActivities.FestivalActivitiesShareController").getInstance()
	local inviteNewPlayerCtl = require("game.FestivalActivities.InviteNewPlayer.FesActInviteNewPlayerController").getInstance()
	
	local shareId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "para1")		
	shareCtr:setActityAndShardId(self.m_activityId,shareId)

	local url = inviteNewPlayerCtl:getActivityShareUrl() or ""
	if url == "" then
		--当邀请码分享还未配置时，走普通分享
		shareCtr:showShareView()
	else
		local curLanguage = LocalController:call("getLanguageFileName")
		local link = url .. self.m_info.code .. "&lang=" .. curLanguage
		local txt = getLang("9700514", self.m_info.code)
		shareCtr:shareCodeByLinkAndTxt(link,txt)		
	end		

end

function FesActInviteNewPlayerPic:onTipsButtonClick( )
	local view = Drequire("commonView.commonTipsView"):create({
            text = getLang("9700516"),
        })
    PopupViewController:call("addPopupView", view)
end
function FesActInviteNewPlayerPic:editBoxReturn()
	self.m_code = self.m_editBox:getText()
end

return FesActInviteNewPlayerPic