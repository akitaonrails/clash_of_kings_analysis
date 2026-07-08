--@Description: 回归召回界面
--@Author: HanXiaoQiang
--@Date: 2020-04-21 15:04:49
--@LastEditTime: 2020-04-21 15:05:18
--@LastEditors: HanXiaoQiang

local InviteFriendsView = class("InviteFriendsView",cc.Layer)

local ActivityUser = 0 --活跃玩家
local BackUser = 1  --回归玩家

function InviteFriendsView:create( viewSize )    
    local view = InviteFriendsView.new()
    Drequire("game.callFriends_v2.inviteFriends.InviteFriendsView_ui"):create(view,0,viewSize)    
    if view:initView(viewSize) then
        return view
    end
end

function InviteFriendsView:initView( viewSize )
    local currentHeight = viewSize.height
    local offset_y = currentHeight - 852
    local oldSize = self.ui.m_invitePlayerTV:getViewSize()
    self.ui.m_invitePlayerTV:setViewSize(cc.size(oldSize.width,oldSize.height + offset_y))
    local oldPositionY = self.ui.m_invitePlayerTV:getPositionY()
    self.ui.m_invitePlayerTV:setPositionY(oldPositionY - offset_y)

    local labelSize = self.ui.m_scoreNumTitle:getContentSize()
    self.ui.m_scoreNumTxt:setPositionX(-300 + labelSize.width + 10)
    labelSize = self.ui.m_totalScoreTitle:getContentSize()
    self.ui.m_totalScoreNum:setPositionX(40 + labelSize.width)
    
    self.ui.m_acitivtyNode:setVisible(false)
    self.ui.m_oldNode:setVisible(false)

    self.controller = require("game.callFriends_v2.inviteFriends.InviteFriendsController"):getInstance()
    self.m_code = nil
    self.controller:reqBaseData()
    return true
end

function InviteFriendsView:onEnter()
	registerScriptObserver(self,self.refreshData,INVITE_FRIENDS_NOTIFI.UPDATE_VIEW)
end

function InviteFriendsView:onExit()
	unregisterScriptObserver(self,INVITE_FRIENDS_NOTIFI.UPDATE_VIEW)
end

function InviteFriendsView:refreshData()
    self.ui.m_acitivtyNode:setVisible(self.controller:getUserType() == ActivityUser)
    self.ui.m_oldNode:setVisible(self.controller:getUserType() == BackUser)
    self.ui.m_myCodeTxt:setString(self.controller:getMyCode())
    local tvData = self.controller:getBindPlayerList()
    local inviteNum = #tvData
    if inviteNum == 0 then
        self.ui.m_tipsLabel:setVisible(true)
    else
        self.ui:setTableViewDataSource("m_invitePlayerTV",tvData)
        self.ui.m_tipsLabel:setVisible(false)
    end
    self.ui.m_inviteNumTxt:setString(inviteNum)    
    self.ui.m_scoreNumTxt:setString(CC_CMDITOA(self.controller:getCurrentScore()))
    self.ui.m_totalScoreNum:setString(CC_CMDITOA(self.controller:getTotalScore()))    
    if self.controller:getUserType() == BackUser then
        self:setEditBoxNode()
    end

    -- 进度宝箱
    local _precessData = self.controller:getProgressData()
    -- dump(_precessData,"hxq _precessData is ")
	if _precessData and #(_precessData) > 0 then
        local _view = Drequire("game.CommonPopup.CommonProgressView").create(_precessData, 600)
        if _view then
            self.ui.m_progreeNode:removeAllChildren()            
            self.ui.m_progreeNode:addChild(_view)
        end
    end
end

function InviteFriendsView:setEditBoxNode( )
    -- 输入框
	if self.controller:getBindCode() == nil or self.controller:getBindCode() == "" then 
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
        self.m_editBox:setMaxLength(30)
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
        self.ui.m_leftLabelU:setString(getLang("45005602"))
        self.ui.m_bindBtn:setVisible(true)

        --聊天点击传过来的绑定码
        if self.controller.cacheBindCode then
            self.m_code = self.controller.cacheBindCode
            self.m_editBox:setText(self.controller.cacheBindCode)
            self.controller.cacheBindCode = nil --清除
        end
    else 
        self.ui.m_inputNode:removeAllChildren()
        self.ui.m_leftLabelU:setString(getLang("9700443"))
        self.ui.m_rightLabelU:setString(self.controller:getBindCode())
        self.ui.m_bindBtn:setVisible(false)
    end
end

--点击提示按钮
function InviteFriendsView:onTipsButtonClick()
	local view = Drequire("commonView.commonTipsView"):create({
        text = getLang("45005612"),
    })
    PopupViewController:call("addPopupView", view)
end

function InviteFriendsView:editBoxReturn()
	self.m_code = self.m_editBox:getText()
end

--点击绑定
function InviteFriendsView:onClickBindBtn()
    if self.m_code and self.m_code ~= "" then
        self.controller:reqBindCommand(self.m_code)
    end
end

--点击邀请
function InviteFriendsView:onClickInviteBtn()
    self.controller:openFriendsListView()
end

--点击分享
function InviteFriendsView:onClickShareBtn()
	local shareId = self.controller:getPara1()    
    local url = self.controller:getPara2()
	if url == "" then
		--当邀请码分享还未配置时，走普通分享
		local view = Drequire("game.CommonPopup.CommonShareView"):create(1, shareId, nil, nil, "InviteFriendsView_share")
	    if view and view:hasAnyShareChannel() then
			PopupViewController:addPopupView(view)
		end
	else
		local curLanguage = LocalController:call("getLanguageFileName")
		local link = url .. self.controller:getMyCode() .. "&lang=" .. curLanguage
		local txt = getLang("9700514", self.controller:getMyCode())
		local view = Drequire("game.CommonPopup.CommonShareView"):create(2, nil, link, nil, "InviteFriendsView_share", txt)
	    if view and view:hasAnyShareChannel() then
			PopupViewController:addPopupView(view)
		end		
	end	
end

--点击拷贝code
function InviteFriendsView:onClickCopyBtn()    
    CCDeviceForLua:call("clipboardSetText", self.controller:getMyCode())
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("105078")) -- 105078=复制完成
end

return InviteFriendsView